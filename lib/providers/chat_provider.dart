// filepath: lib/providers/chat_provider.dart

import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:klean_app/core/constants/app_constants.dart';
import 'package:klean_app/models/chat_message.dart';
import 'package:klean_app/services/chatbot_api_service.dart';
import 'package:klean_app/services/firestore_service.dart';

/// Manages authentication state, message list, and the send→reply flow.
///
/// Provides a single source of truth consumed by the Chat UI via
/// [ChangeNotifier] + [Provider].
class ChatProvider extends ChangeNotifier {
  final FirestoreService _firestoreService;
  final ChatbotApiService _chatbotApiService;
  final FirebaseAuth _auth;

  // ── State ──────────────────────────────────────────────────────

  List<ChatMessage> _messages = [];
  List<ChatMessage> get messages => List.unmodifiable(_messages);

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  User? _user;
  User? get user => _user;

  String get _uid => _user?.uid ?? '';

  StreamSubscription<List<ChatMessage>>? _messagesSub;

  // ── Constructor ────────────────────────────────────────────────

  ChatProvider({
    FirestoreService? firestoreService,
    ChatbotApiService? chatbotApiService,
    FirebaseAuth? auth,
  })  : _firestoreService = firestoreService ?? FirestoreService(),
        _chatbotApiService = chatbotApiService ?? ChatbotApiService(),
        _auth = auth ?? FirebaseAuth.instance;

  // ── Authentication ─────────────────────────────────────────────

  /// Signs the user in anonymously and starts listening to Firestore.
  Future<void> signInAnonymously() async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      final credential = await _auth.signInAnonymously();
      _user = credential.user;

      // Start the real‑time Firestore listener.
      _listenToMessages();
    } on FirebaseAuthException catch (e) {
      _errorMessage = e.message ?? 'Authentication failed.';
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ── Real‑time Firestore stream ────────────────────────────────

  void _listenToMessages() {
    _messagesSub?.cancel();
    _messagesSub = _firestoreService.messagesStream(_uid).listen(
      (msgs) {
        _messages = msgs;
        notifyListeners();
      },
      onError: (error) {
        _errorMessage = 'Failed to load messages.';
        notifyListeners();
      },
    );
  }

  // ── Send message flow ─────────────────────────────────────────

  /// Full send flow:
  /// 1. Save user message (status: sending).
  /// 2. Call Cloud Function proxy → get bot reply.
  /// 3. Mark user message as sent.
  /// 4. Save bot reply in Firestore.
  /// On failure → mark user message as failed.
  Future<void> sendMessage(String text) async {
    if (text.trim().isEmpty || _uid.isEmpty) return;

    final userMessage = ChatMessage(
      text: text.trim(),
      sender: AppConstants.senderUser,
      status: AppConstants.statusSending,
    );

    String? userMessageId;

    try {
      // 1️⃣  Persist the user message immediately so the UI shows it.
      userMessageId = await _firestoreService.addMessage(
        uid: _uid,
        message: userMessage,
      );

      // 2️⃣  Call the Cloud Function proxy.
      final botReplyText = await _chatbotApiService.getBotReply(text.trim());

      // 3️⃣  Mark user message as sent.
      await _firestoreService.updateMessageStatus(
        uid: _uid,
        messageId: userMessageId,
        status: AppConstants.statusSent,
      );

      // 4️⃣  Save the bot reply.
      final botMessage = ChatMessage(
        text: botReplyText,
        sender: AppConstants.senderBot,
        status: AppConstants.statusSent,
      );
      await _firestoreService.addMessage(uid: _uid, message: botMessage);
    } on ChatbotApiException catch (e) {
      _errorMessage = e.message;
      // Mark the user message as failed so the UI can offer retry.
      if (userMessageId != null) {
        await _firestoreService.updateMessageStatus(
          uid: _uid,
          messageId: userMessageId,
          status: AppConstants.statusFailed,
        );
      }
      notifyListeners();
    } catch (e) {
      _errorMessage = AppConstants.errorGeneric;
      if (userMessageId != null) {
        await _firestoreService.updateMessageStatus(
          uid: _uid,
          messageId: userMessageId,
          status: AppConstants.statusFailed,
        );
      }
      notifyListeners();
    }
  }

  // ── Retry a failed message ────────────────────────────────────

  /// Deletes the failed message and re‑sends its text.
  Future<void> retryMessage(ChatMessage failedMessage) async {
    if (failedMessage.id == null) return;

    await _firestoreService.deleteMessage(
      uid: _uid,
      messageId: failedMessage.id!,
    );

    await sendMessage(failedMessage.text);
  }

  // ── Clear chat ────────────────────────────────────────────────

  Future<void> clearChat() async {
    await _firestoreService.clearChat(_uid);
  }

  // ── Cleanup ───────────────────────────────────────────────────

  @override
  void dispose() {
    _messagesSub?.cancel();
    super.dispose();
  }
}
