import 'package:flutter/foundation.dart';
import 'package:klean_app/core/errors/app_exception.dart';
import 'package:klean_app/data/repository/auth_repository.dart';
import 'package:klean_app/services/chatbot.dart';

class ChatbotViewModel extends ChangeNotifier {
  ChatbotViewModel({ChatbotService? service, AuthRepository? authRepository})
    : _service = service ?? ChatbotService(),
      _auth = authRepository ?? AuthRepository();

  final ChatbotService _service;
  final AuthRepository _auth;

  final List<ChatMessage> _messages = [];
  bool _isSending = false;
  bool _isBackendReachable = true;
  String _userName = 'User';
  String? _userId;

  List<ChatMessage> get messages => List.unmodifiable(_messages);
  bool get isSending => _isSending;
  bool get isBackendReachable => _isBackendReachable;
  bool get hasMessages => _messages.isNotEmpty;
  String get userName => _userName;

  Future<void> init() async {
    final user = _auth.currentUser;
    if (user != null) {
      _userName = user.displayName ?? user.email?.split('@').first ?? 'User';
      _userId = user.uid;
      notifyListeners();
    }
    await checkConnection();
  }

  Future<void> checkConnection() async {
    _isBackendReachable = await _service.healthCheck();
    notifyListeners();
  }

  Future<void> send(String text) async {
    final message = text.trim();
    if (message.isEmpty || _isSending) return;

    _messages.add(ChatMessage(content: message, isUser: true));
    _isSending = true;
    notifyListeners();

    try {
      final reply = await _service.sendMessage(message, userId: _userId);
      _messages.add(ChatMessage(content: reply, isUser: false));
    } on AppException catch (e) {
      // The old screen reported every failure as "check your internet", so a
      // 500 or an expired token told the user to fix something that was not
      // broken.
      _messages.add(ChatMessage(content: e.message, isUser: false));
    } finally {
      _isSending = false;
      notifyListeners();
    }
  }
}
