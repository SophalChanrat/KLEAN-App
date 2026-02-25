// filepath: lib/models/chat_message.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:klean_app/core/constants/app_constants.dart';

/// Represents a single chat message stored in Firestore.
///
/// Firestore path: chats/{uid}/messages/{messageId}
class ChatMessage {
  /// Firestore document ID (null before the first write).
  final String? id;

  /// The message body.
  final String text;

  /// `"user"` or `"bot"`.
  final String sender;

  /// Server‑side timestamp (may be null while the write is pending).
  final DateTime? createdAt;

  /// `"sending"` → `"sent"` → (or `"failed"`).
  final String status;

  const ChatMessage({
    this.id,
    required this.text,
    required this.sender,
    this.createdAt,
    this.status = AppConstants.statusSending,
  });

  // ── Firestore serialisation ────────────────────────────────────

  /// Create a [ChatMessage] from a Firestore document snapshot.
  factory ChatMessage.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return ChatMessage(
      id: doc.id,
      text: data['text'] as String? ?? '',
      sender: data['sender'] as String? ?? AppConstants.senderBot,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      status: data['status'] as String? ?? AppConstants.statusSent,
    );
  }

  /// Convert to a Firestore‑compatible map.
  Map<String, dynamic> toFirestore() {
    return {
      'text': text,
      'sender': sender,
      'createdAt': FieldValue.serverTimestamp(),
      'status': status,
    };
  }

  // ── Convenience helpers ────────────────────────────────────────

  /// Returns a copy of this message with the given fields replaced.
  ChatMessage copyWith({
    String? id,
    String? text,
    String? sender,
    DateTime? createdAt,
    String? status,
  }) {
    return ChatMessage(
      id: id ?? this.id,
      text: text ?? this.text,
      sender: sender ?? this.sender,
      createdAt: createdAt ?? this.createdAt,
      status: status ?? this.status,
    );
  }

  /// Whether this message was sent by the current user.
  bool get isUser => sender == AppConstants.senderUser;

  /// Whether this message is still being delivered.
  bool get isSending => status == AppConstants.statusSending;

  /// Whether the send failed.
  bool get isFailed => status == AppConstants.statusFailed;

  @override
  String toString() =>
      'ChatMessage(id: $id, sender: $sender, status: $status, text: "$text")';
}
