import 'package:flutter/material.dart';
import 'package:klean_app/ui/theme/theme.dart';

class ChatInputArea extends StatelessWidget {
  final TextEditingController controller;
  final void Function(String) onSend;
  final VoidCallback? onAgentTap;
  final VoidCallback? onAttachTap;

  const ChatInputArea({
    super.key,
    required this.controller,
    required this.onSend,
    this.onAgentTap,
    this.onAttachTap,
  });

  void _handleSend() {
    if (controller.text.trim().isNotEmpty) {
      onSend(controller.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        left: KleanSpacings.m,
        right: KleanSpacings.m,
        top: KleanSpacings.s,
        bottom: MediaQuery.of(context).padding.bottom + KleanSpacings.s,
      ),
      color: KleanColors.primary,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Text input
          _MessageTextField(
            controller: controller,
            onSubmitted: onSend,
            onSendPressed: _handleSend,
          ),

          const SizedBox(height: KleanSpacings.s),

          // Bottom action buttons
        ],
      ),
    );
  }
}

class _MessageTextField extends StatelessWidget {
  final TextEditingController controller;
  final void Function(String) onSubmitted;
  final VoidCallback onSendPressed;

  const _MessageTextField({
    required this.controller,
    required this.onSubmitted,
    required this.onSendPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: KleanColors.surface,
        borderRadius: BorderRadius.circular(KleanSpacings.radius),
      ),
      child: Row(
        children: [
          const SizedBox(width: KleanSpacings.m),
          const Icon(Icons.search, color: KleanColors.textSecondary),
          const SizedBox(width: KleanSpacings.xs),
          Expanded(
            child: TextField(
              controller: controller,
              decoration: InputDecoration(
                hintText: 'Ask Something',
                hintStyle: KleanTextStyles.body.copyWith(
                  color: KleanColors.textSecondary,
                ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  vertical: KleanSpacings.s,
                ),
              ),
              style: KleanTextStyles.body,
              textInputAction: TextInputAction.send,
              onSubmitted: onSubmitted,
            ),
          ),
          IconButton(
            onPressed: onSendPressed,
            icon: const Icon(Icons.send, color: KleanColors.primary),
          ),
        ],
      ),
    );
  }
}
