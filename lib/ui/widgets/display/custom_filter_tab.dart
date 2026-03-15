import 'package:flutter/material.dart';
import 'package:klean_app/ui/theme/theme.dart';

class CustomFilterTab extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const CustomFilterTab({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: KleanSpacings.m,
          vertical: KleanSpacings.xs,
        ),
        decoration: BoxDecoration(
          color: isSelected ? KleanColors.primary : KleanColors.inactive,
          borderRadius: BorderRadius.circular(KleanSpacings.radiusLarge),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: KleanTextStyles.label.copyWith(
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
            color: isSelected
                ? KleanColors.textPrimary
                : KleanColors.textSecondary,
          ),
        ),
      ),
    );
  }
}
