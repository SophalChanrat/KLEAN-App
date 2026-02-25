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
          Row(
            children: [
              _ActionButton(
                icon: Icons.add,
                label: 'Agent',
                onTap: onAgentTap ?? () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Agent feature coming soon!')),
                  );
                },
              ),
              const Spacer(),
              _ActionButton(
                icon: Icons.attach_file,
                label: 'Attach',
                onTap: onAttachTap ?? () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Attach feature coming soon!')),
                  );
                },
              ),
            ],
          ),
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
        color: Colors.white,
        borderRadius: BorderRadius.circular(KleanSpacings.radius),
      ),
      child: Row(
        children: [
          const SizedBox(width: KleanSpacings.m),
          Icon(
            Icons.search,
            color: KleanColors.textSecondary,
          ),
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
            icon: Icon(
              Icons.send,
              color: KleanColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: KleanSpacings.xs,
          vertical: KleanSpacings.xs,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 20, color: Colors.black),
            const SizedBox(width: 4),
            Text(
              label,
              style: KleanTextStyles.label.copyWith(
                color: Colors.black,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
