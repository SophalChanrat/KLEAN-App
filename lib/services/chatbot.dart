import 'dart:convert';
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

  /// Send a message to the chatbot and get a response
  Future<String> sendMessage(
    String message, {
    String? userId,
    double? latitude,
    double? longitude,
  }) async {
    final uri = Uri.parse(_chatEndpoint);

    final body = <String, dynamic>{'message': message};

    if (userId != null) body['userId'] = userId;
    if (latitude != null && longitude != null) {
      body['location'] = {'latitude': latitude, 'longitude': longitude};
    }

    if (kDebugMode) {
      print('🤖 Sending to: $uri');
      print('📤 Body: ${json.encode(body)}');
    }

    try {
      final response = await http
          .post(
            uri,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: json.encode(body),
          )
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
