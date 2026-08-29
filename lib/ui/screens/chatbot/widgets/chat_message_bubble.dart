import 'package:flutter/material.dart';
import 'package:klean_app/services/chatbot.dart';
import 'package:klean_app/ui/theme/theme.dart';
import 'typing_indicator.dart';

class ChatMessageBubble extends StatelessWidget {
  final ChatMessage message;

  const ChatMessageBubble({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    final isUser = message.isUser;

    return Padding(
      padding: const EdgeInsets.only(bottom: KleanSpacings.s),
      child: Row(
        mainAxisAlignment: isUser
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isUser) ...[
            _BotAvatar(),
            const SizedBox(width: KleanSpacings.xs),
          ],
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: KleanSpacings.m,
                vertical: KleanSpacings.s,
              ),
              decoration: BoxDecoration(
                color: isUser
                    ? KleanColors.primary
                    : KleanColors.backgroundAccent,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(KleanSpacings.radius),
                  topRight: const Radius.circular(KleanSpacings.radius),
                  bottomLeft: Radius.circular(
                    isUser ? KleanSpacings.radius : 4,
                  ),
                  bottomRight: Radius.circular(
                    isUser ? 4 : KleanSpacings.radius,
                  ),
                ),
              ),
              child: Text(
                message.content,
                style: KleanTextStyles.body.copyWith(
                  color: isUser ? Colors.black : KleanColors.textPrimary,
                ),
              ),
            ),
          ),
          if (isUser) ...[
            const SizedBox(width: KleanSpacings.xs),
            _UserAvatar(),
          ],
        ],
      ),
    );
  }
}

class ChatLoadingBubble extends StatelessWidget {
  const ChatLoadingBubble({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: KleanSpacings.s),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _BotAvatar(),
          const SizedBox(width: KleanSpacings.xs),
          const TypingIndicator(),
        ],
      ),
    );
  }
}

class _BotAvatar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: KleanColors.primary,
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Icon(
        Icons.smart_toy_outlined,
        size: 20,
        color: KleanColors.textWhite,
      ),
    );
  }
}

class _UserAvatar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return const CircleAvatar(
      radius: 16,
      backgroundColor: KleanColors.backgroundAccent,
      child: Icon(Icons.person, size: 20, color: KleanColors.textSecondary),
    );
  }
}
