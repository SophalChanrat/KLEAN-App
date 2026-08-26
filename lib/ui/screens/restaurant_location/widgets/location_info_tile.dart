import 'package:flutter/material.dart';
import 'package:klean_app/ui/theme/theme.dart';

class LocationInfoTile extends StatelessWidget {
  const LocationInfoTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: KleanColors.primary, size: 24),
        const SizedBox(width: KleanSpacings.s),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: KleanTextStyles.body.copyWith(
                  color: KleanColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: KleanTextStyles.label.copyWith(
                  color: KleanColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
