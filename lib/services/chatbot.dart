import 'package:klean_app/core/config/api_config.dart';
import 'package:klean_app/core/network/api_client.dart';

class ChatMessage {
  ChatMessage({
    required this.content,
    required this.isUser,
    DateTime? timestamp,
    this.isLoading = false,
  }) : timestamp = timestamp ?? DateTime.now();

  final String content;
  final bool isUser;
  final DateTime timestamp;
  final bool isLoading;

  ChatMessage copyWith({
    String? content,
    bool? isUser,
    DateTime? timestamp,
    bool? isLoading,
  }) => ChatMessage(
    content: content ?? this.content,
    isUser: isUser ?? this.isUser,
    timestamp: timestamp ?? this.timestamp,
    isLoading: isLoading ?? this.isLoading,
  );
}

class ChatbotService {
  ChatbotService({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  /// Model responses are slow; this needs far longer than the client default.
  static const Duration _replyTimeout = Duration(seconds: 30);

  /// Short on purpose — this only decides whether to warn the user up front.
  static const Duration _healthTimeout = Duration(seconds: 4);

  /// Throws [AppException] on failure so the caller can distinguish offline
  /// from a backend fault.
  Future<String> sendMessage(
    String message, {
    String? userId,
    double? latitude,
    double? longitude,
  }) async {
    final body = <String, dynamic>{'message': message};

    // Forgeable, and duplicated by the verified bearer token the interceptor
    // attaches. Drop once the backend reads the uid from the token.
    if (userId != null) body['userId'] = userId;
    if (latitude != null && longitude != null) {
      body['location'] = {'latitude': latitude, 'longitude': longitude};
    }

    final data = await _client.postJson(
      ApiConfig.chatPath,
      body: body,
      timeout: _replyTimeout,
    );

    return (data['reply'] ?? data['response'] ?? data['message'])?.toString() ??
        'No response received';
  }

  Future<bool> healthCheck() =>
      _client.ping(ApiConfig.chatHealthPath, timeout: _healthTimeout);
}
