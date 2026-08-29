import 'package:flutter/material.dart';
// import 'package:go_router/go_router.dart';
import 'package:klean_app/ui/theme/theme.dart';

class ChatbotHeader extends StatelessWidget {
  const ChatbotHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(KleanSpacings.m),
      child: Row(
        children: [
          const SizedBox(width: KleanSpacings.xs),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Chatbot',
                style: KleanTextStyles.heading.copyWith(
                  color: KleanColors.textPrimary,
                  fontSize: 22,
                ),
              ),
              Text(
                'Explore more restaurants with our Chatbot',
                style: KleanTextStyles.label.copyWith(
                  color: KleanColors.textSecondary,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
