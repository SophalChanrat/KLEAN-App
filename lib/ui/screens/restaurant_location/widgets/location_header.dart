import 'package:flutter/material.dart';
import 'package:klean_app/ui/theme/theme.dart';

class LocationHeader extends StatelessWidget {
  const LocationHeader({
    super.key,
    required this.title,
    required this.onBack,
  });

  final String title;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          onPressed: onBack,
          icon: const Icon(Icons.arrow_back_ios_new, size: 18),
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(),
        ),
        const SizedBox(width: KleanSpacings.s),
        Text(
          title,
          style: KleanTextStyles.body.copyWith(
            color: KleanColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}