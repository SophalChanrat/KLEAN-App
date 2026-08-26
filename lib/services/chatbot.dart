import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Message model for chat conversations
class ChatMessage {
  final String content;
  final bool isUser;
  final DateTime timestamp;
  final bool isLoading;

  ChatMessage({
    required this.content,
    required this.isUser,
    DateTime? timestamp,
    this.isLoading = false,
  }) : timestamp = timestamp ?? DateTime.now();

  ChatMessage copyWith({
    String? content,
    bool? isUser,
    DateTime? timestamp,
    bool? isLoading,
  }) {
    return ChatMessage(
      content: content ?? this.content,
      isUser: isUser ?? this.isUser,
      timestamp: timestamp ?? this.timestamp,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

/// Service for communicating with the chatbot API
class ChatbotService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  static String _normalizePath(String base, String suffix) {
    final b = base.endsWith('/') ? base.substring(0, base.length - 1) : base;
    final s = suffix.startsWith('/') ? suffix : '/$suffix';
    return '$b$s';
  }

  static String _expandEnvTemplate(String? value) {
    if (value == null) return '';
    final apiBase = dotenv.env['API_BASE_URL'] ?? '';
    return value.replaceAll(r'${API_BASE_URL}', apiBase);
  }

  static String get _chatEndpoint {
    final explicit = _expandEnvTemplate(dotenv.env['CHAT_ENDPOINT']);
    if (explicit.trim().isNotEmpty) return explicit.trim();

    final apiBase = (dotenv.env['API_BASE_URL'] ?? '').trim();
    if (apiBase.isNotEmpty) return _normalizePath(apiBase, '/chat');

    final direct = (dotenv.env['CHAT_DIRECT_URL'] ?? '').trim();
    if (direct.isNotEmpty) return _normalizePath(direct, '/chat');

    return 'https://us-central1-klean-ba62e.cloudfunctions.net/api/chat';
  }

  static String get _chatHealthEndpoint {
    final explicit = _expandEnvTemplate(dotenv.env['CHAT_HEALTH_ENDPOINT']);
    if (explicit.trim().isNotEmpty) return explicit.trim();

    final apiBase = (dotenv.env['API_BASE_URL'] ?? '').trim();
    if (apiBase.isNotEmpty) return _normalizePath(apiBase, '/chat/health');

    final direct = (dotenv.env['CHAT_DIRECT_URL'] ?? '').trim();
    if (direct.isNotEmpty) return _normalizePath(direct, '/chat/health');

    return 'https://us-central1-klean-ba62e.cloudfunctions.net/api/chat/health';
  }

  /// Builds request headers, attaching the signed-in user's Firebase ID token.
  ///
  /// `getIdToken()` hands back the cached token and transparently exchanges the
  /// refresh token for a new one when the current token is near its one-hour
  /// expiry, so nothing here needs to manage refresh itself.
  ///
  /// Fails open: a signed-out caller sends no token, which matches the previous
  /// behaviour of omitting `userId` when nobody is signed in. Deciding whether
  /// to serve an unauthenticated request belongs to the backend.
  Future<Map<String, String>> _buildHeaders() async {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    final user = _auth.currentUser;
    if (user == null) return headers;

    try {
      final token = await user.getIdToken();
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }
    } catch (e) {
      // A refresh needs the network, so this can fail while offline. Send the
      // request without the token rather than blocking chat outright; the
      // backend still gets to reject it. Never log the token itself.
      if (kDebugMode) {
        print('⚠️ Could not attach ID token: $e');
      }
    }

    return headers;
  }

  /// Send a message to the chatbot and get a response
  Future<String> sendMessage(
    String message, {
    String? userId,
    double? latitude,
    double? longitude,
  }) async {
    final uri = Uri.parse(_chatEndpoint);

    final body = <String, dynamic>{'message': message};

    // Still sent so the current backend keeps working, but it is caller-supplied
    // and therefore forgeable. The Authorization header below carries the same
    // identity in verified form; drop this field once the backend reads the uid
    // from the token instead of from the body.
    if (userId != null) body['userId'] = userId;
    if (latitude != null && longitude != null) {
      body['location'] = {'latitude': latitude, 'longitude': longitude};
    }

    final headers = await _buildHeaders();

    if (kDebugMode) {
      // Body only, never `headers` -- that map holds the bearer token, and
      // logging it would leak credentials into device logs.
      print('🤖 Sending to: $uri');
      print('📤 Body: ${json.encode(body)}');
    }

    try {
      final response = await http
          .post(uri, headers: headers, body: json.encode(body))
          .timeout(const Duration(seconds: 30));

      if (kDebugMode) {
        print('📥 Response status: ${response.statusCode}');
        print('📥 Response body: ${response.body}');
      }

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['reply'] ??
            data['response'] ??
            data['message'] ??
            'No response received';
      } else if (response.statusCode == 400) {
        final data = json.decode(response.body);
        return data['message'] ?? 'Invalid request. Please try again.';
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Chatbot API error: $e');
      }
      rethrow;
    }
  }

  /// Check if the chatbot service is healthy
  Future<bool> healthCheck() async {
    final uri = Uri.parse(_chatHealthEndpoint);

    try {
      final response = await http.get(uri).timeout(const Duration(seconds: 4));
      return response.statusCode == 200;
    } catch (e) {
      if (kDebugMode) {
        print('❌ Health check failed: $e');
      }
      return false;
    }
  }
}
