import 'package:flutter/material.dart';
import 'package:klean_app/ui/theme/theme.dart';

class CustomHeader extends StatelessWidget {
  final String title;
  final String subtitle;

  const CustomHeader({super.key, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: KleanColors.primary,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
      ),
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + KleanSpacings.l,
        bottom: KleanSpacings.l,
        left: KleanSpacings.l,
        right: KleanSpacings.l,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            title,
            style: KleanTextStyles.heading.copyWith(
              fontWeight: FontWeight.bold,
              color: KleanColors.textPrimary,
            ),
          ),
          const SizedBox(height: KleanSpacings.xs),
          Text(
            subtitle,
            style: KleanTextStyles.body.copyWith(
              color: KleanColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
