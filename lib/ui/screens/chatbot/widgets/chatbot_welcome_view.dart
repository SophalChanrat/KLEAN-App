import 'package:flutter/material.dart';
import 'package:klean_app/ui/theme/theme.dart';
import 'typing_indicator.dart';

class ChatbotWelcomeView extends StatelessWidget {
  final String userName;
  final List<String> quickActions;
  final void Function(String) onQuickAction;

  const ChatbotWelcomeView({
    super.key,
    required this.userName,
    required this.quickActions,
    required this.onQuickAction,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(KleanSpacings.l),
      child: Column(
        children: [
          const SizedBox(height: KleanSpacings.xl),
          
          // Chatbot logo
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: KleanColors.primary,
              borderRadius: BorderRadius.circular(24),
            ),
            child: const Icon(
              Icons.smart_toy_outlined,
              size: 64,
              color: Colors.white,
            ),
          ),
          
          const SizedBox(height: KleanSpacings.l),
          
          // Greeting
          Text(
            'Hello $userName!,',
            style: KleanTextStyles.heading.copyWith(
              color: KleanColors.textPrimary,
            ),
          ),
          const SizedBox(height: KleanSpacings.xs),
          Text(
            'How Can I help You?',
            style: KleanTextStyles.heading.copyWith(
              color: KleanColors.textPrimary,
              fontWeight: FontWeight.w400,
            ),
          ),
          
          const SizedBox(height: KleanSpacings.xl),
          
          // Quick action chips
          Wrap(
            spacing: KleanSpacings.xs,
            runSpacing: KleanSpacings.xs,
            alignment: WrapAlignment.center,
            children: quickActions.map((action) {
              return _QuickActionChip(
                label: action,
                onPressed: () => onQuickAction(action),
              );
            }).toList(),
          ),
          
          const SizedBox(height: KleanSpacings.xxl),
          
          // Typing indicator placeholder
          const TypingIndicator(isStatic: true),
        ],
      ),
    );
  }
}

class _QuickActionChip extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;

  const _QuickActionChip({
    required this.label,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      label: Text(
        label,
        style: KleanTextStyles.label.copyWith(
          color: KleanColors.textPrimary,
        ),
      ),
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: KleanColors.inactive),
      ),
      onPressed: onPressed,
    );
  }
}
