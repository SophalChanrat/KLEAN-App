import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart' show kIsWeb, kDebugMode;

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
  // Toggle this for development vs production
  // Set to true to use local emulator, false for production
  static const bool _useLocalEmulator = true;

  // Local emulator URLs
  static const String _localUrlAndroid = 'http://10.0.2.2:5001/klean-ba62e/us-central1/api';
  static const String _localUrlWeb = 'http://127.0.0.1:5001/klean-ba62e/us-central1/api';
  
  // Production URL
  static const String _productionUrl = 'https://us-central1-klean-ba62e.cloudfunctions.net/api';
  
  // Get the appropriate base URL
  static String get _baseUrl {
    if (!_useLocalEmulator) {
      return _productionUrl;
    }
    // Use web URL for web, Android emulator URL for mobile
    return kIsWeb ? _localUrlWeb : _localUrlAndroid;
  }

  /// Send a message to the chatbot and get a response
  Future<String> sendMessage(String message, {String? userId, double? latitude, double? longitude}) async {
    final uri = Uri.parse('$_baseUrl/chat');
    
    final body = <String, dynamic>{
      'message': message,
    };
    
    if (userId != null) body['userId'] = userId;
    if (latitude != null && longitude != null) {
      body['location'] = {
        'latitude': latitude,
        'longitude': longitude,
      };
    }

    if (kDebugMode) {
      print('🤖 Sending to: $uri');
      print('📤 Body: ${json.encode(body)}');
    }

    try {
      final response = await http.post(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: json.encode(body),
      ).timeout(const Duration(seconds: 30));

      if (kDebugMode) {
        print('📥 Response status: ${response.statusCode}');
        print('📥 Response body: ${response.body}');
      }

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['reply'] ?? data['response'] ?? data['message'] ?? 'No response received';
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
    final uri = Uri.parse('$_baseUrl/chat/health');
    
    try {
      final response = await http.get(uri).timeout(const Duration(seconds: 10));
      return response.statusCode == 200;
    } catch (e) {
      if (kDebugMode) {
        print('❌ Health check failed: $e');
      }
      return false;
    }
  }
}
