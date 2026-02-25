// filepath: lib/features/chat/widgets/chat_bubble.dart

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:klean_app/core/constants/app_constants.dart';
import 'package:klean_app/models/chat_message.dart';

/// A single message bubble aligned left (bot) or right (user).
class ChatBubble extends StatelessWidget {
  final ChatMessage message;

  /// If non‑null the bubble shows a "Tap to retry" label and calls
  /// this callback when tapped.
  final VoidCallback? onRetry;

  const ChatBubble({
    super.key,
    required this.message,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final isUser = message.isUser;
    final alignment = isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start;
    final color = isUser
        ? Theme.of(context).colorScheme.primary
        : Colors.grey.shade200;
    final textColor = isUser ? Colors.white : Colors.black87;
    final borderRadius = BorderRadius.only(
      topLeft: const Radius.circular(16),
      topRight: const Radius.circular(16),
      bottomLeft: isUser ? const Radius.circular(16) : Radius.zero,
      bottomRight: isUser ? Radius.zero : const Radius.circular(16),
    );

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        crossAxisAlignment: alignment,
        children: [
          // ── Bubble ──
          GestureDetector(
            onTap: message.isFailed ? onRetry : null,
            child: Container(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * 0.75,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: message.isFailed ? Colors.red.shade100 : color,
                borderRadius: borderRadius,
              ),
              child: Text(
                message.text,
                style: TextStyle(
                  fontSize: 15,
                  color: message.isFailed ? Colors.red.shade900 : textColor,
                ),
              ),
            ),
          ),

          const SizedBox(height: 2),

          // ── Meta line: timestamp + status ──
          Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment:
                isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
            children: [
              // Timestamp
              if (message.createdAt != null)
                Text(
                  DateFormat.Hm().format(message.createdAt!),
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
                ),

              // Status icon for user messages
              if (isUser) ...[
                const SizedBox(width: 4),
                _buildStatusIcon(),
              ],
            ],
          ),

          // ── Retry label ──
          if (message.isFailed)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                AppConstants.retryLabel,
                style: TextStyle(fontSize: 11, color: Colors.red.shade400),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildStatusIcon() {
    switch (message.status) {
      case AppConstants.statusSending:
        return SizedBox(
          width: 12,
          height: 12,
          child: CircularProgressIndicator(
            strokeWidth: 1.5,
            color: Colors.grey.shade400,
          ),
        );
      case AppConstants.statusFailed:
        return Icon(Icons.error_outline, size: 14, color: Colors.red.shade400);
      case AppConstants.statusSent:
      default:
        return Icon(Icons.done, size: 14, color: Colors.grey.shade400);
    }
  }
}
