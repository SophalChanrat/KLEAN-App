// filepath: lib/services/firestore_service.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:klean_app/core/constants/app_constants.dart';
import 'package:klean_app/models/chat_message.dart';

/// Handles all Firestore CRUD operations for the chat feature.
///
/// Firestore schema:
///   chats/{uid}/messages/{messageId}
class FirestoreService {
  final FirebaseFirestore _firestore;

  FirestoreService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  // ── Private helpers ────────────────────────────────────────────

  /// Reference to the messages sub‑collection for the given user.
  CollectionReference<Map<String, dynamic>> _messagesRef(String uid) {
    return _firestore
        .collection(AppConstants.chatsCollection)
        .doc(uid)
        .collection(AppConstants.messagesSubCollection);
  }

  // ── Write operations ──────────────────────────────────────────

  /// Adds a message document and returns its auto‑generated ID.
  Future<String> addMessage({
    required String uid,
    required ChatMessage message,
  }) async {
    final docRef = await _messagesRef(uid).add(message.toFirestore());
    return docRef.id;
  }

  /// Updates the `status` field of an existing message document.
  Future<void> updateMessageStatus({
    required String uid,
    required String messageId,
    required String status,
  }) async {
    await _messagesRef(uid).doc(messageId).update({'status': status});
  }

  // ── Read operations ───────────────────────────────────────────

  /// Returns a **real‑time** stream of messages ordered by creation time.
  Stream<List<ChatMessage>> messagesStream(String uid) {
    return _messagesRef(uid)
        .orderBy('createdAt', descending: false)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => ChatMessage.fromFirestore(doc)).toList();
    });
  }

  // ── Delete operations (optional) ──────────────────────────────

  /// Deletes a single message. Useful for a future "unsend" feature.
  Future<void> deleteMessage({
    required String uid,
    required String messageId,
  }) async {
    await _messagesRef(uid).doc(messageId).delete();
  }

  /// Deletes the entire message history for a user.
  Future<void> clearChat(String uid) async {
    final batch = _firestore.batch();
    final snapshot = await _messagesRef(uid).get();
    for (final doc in snapshot.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }
}
