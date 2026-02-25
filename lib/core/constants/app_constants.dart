// filepath: lib/core/constants/app_constants.dart

/// Centralised application constants.
/// Keep ALL magic strings, paths, and config values here.
class AppConstants {
  AppConstants._(); // prevent instantiation

  // ── Firestore paths ──────────────────────────────────────────────
  /// Top‑level collection that holds per‑user chat sub‑collections.
  static const String chatsCollection = 'chats';

  /// Sub‑collection under each user document.
  static const String messagesSubCollection = 'messages';

  // ── Cloud Function names ─────────────────────────────────────────
  /// The callable Cloud Function that proxies requests to the AI backend.
  static const String chatFunctionName = 'chatProxy';

  // ── Message sender identifiers ───────────────────────────────────
  static const String senderUser = 'user';
  static const String senderBot = 'bot';

  // ── Message status identifiers ───────────────────────────────────
  static const String statusSending = 'sending';
  static const String statusSent = 'sent';
  static const String statusFailed = 'failed';

  // ── UI constants ─────────────────────────────────────────────────
  static const String appTitle = 'KLEAN Chat';
  static const String hintText = 'Type a message…';
  static const String anonymousUser = 'Anonymous';
  static const String retryLabel = 'Tap to retry';
  static const String errorGeneric = 'Something went wrong. Please try again.';

  // ── Node backend URL (used ONLY inside the Cloud Function) ───────
  /// Flutter never calls this directly; it is here for documentation only.
  static const String nodeBackendUrl = 'https://your-domain.com/api/chat';
}
