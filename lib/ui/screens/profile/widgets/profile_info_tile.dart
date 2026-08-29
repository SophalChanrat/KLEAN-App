import 'package:flutter/material.dart';
import 'package:klean_app/ui/theme/theme.dart';

class ProfileInfoTile extends StatelessWidget {
  final String label;
  final String? value;
  final VoidCallback? onTap;

  const ProfileInfoTile({
    super.key,
    required this.label,
    this.value,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: KleanSpacings.m,
          ),
          title: Text(
            label,
            style: KleanTextStyles.body.copyWith(
              color: KleanColors.textPrimary,
            ),
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (value != null)
                Text(
                  value!,
                  style: KleanTextStyles.body.copyWith(
                    color: KleanColors.textSecondary,
                  ),
                ),
              if (onTap != null) const SizedBox(width: 4),
              if (onTap != null)
                const Icon(
                  Icons.chevron_right,
                  color: KleanColors.textSecondary,
                  size: 20,
                ),
            ],
          ),
          onTap: onTap,
        ),
        const Divider(height: 1, indent: KleanSpacings.m),
      ],
    );
  }
}
