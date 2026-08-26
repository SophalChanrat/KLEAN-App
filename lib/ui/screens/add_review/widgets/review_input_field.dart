import 'package:flutter/material.dart';
import 'package:klean_app/ui/theme/theme.dart';

class ReviewInputField extends StatelessWidget {
  const ReviewInputField({
    super.key,
    required this.controller,
    required this.enabled,
  });

  final TextEditingController controller;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(
          color: KleanColors.textSecondary.withValues(alpha: 0.5),
        ),
        borderRadius: BorderRadius.circular(KleanSpacings.radius),
      ),
      child: TextField(
        controller: controller,
        enabled: enabled,
        minLines: 4,
        maxLines: 4,
        style: KleanTextStyles.label.copyWith(color: KleanColors.textPrimary),
        decoration: InputDecoration(
          hintText: enabled
              ? 'Share your experience...'
              : 'Choose a rating first, then add a review',
          hintStyle: KleanTextStyles.label.copyWith(
            color: KleanColors.textSecondary,
          ),
          contentPadding: const EdgeInsets.all(KleanSpacings.m),
          border: InputBorder.none,
        ),
      ),
    );
  }
}
