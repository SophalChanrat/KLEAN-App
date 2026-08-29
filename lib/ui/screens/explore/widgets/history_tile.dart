import 'package:flutter/material.dart';
import 'package:klean_app/ui/theme/theme.dart';

class HistoryTile extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final VoidCallback? onClear;

  const HistoryTile({super.key, required this.label, this.onTap, this.onClear});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        child: Row(
          children: [
            const Icon(
              Icons.history,
              color: KleanColors.textSecondary,
              size: 20,
            ),
            const SizedBox(width: KleanSpacings.s),
            Expanded(
              child: Text(
                label,
                style: KleanTextStyles.body.copyWith(
                  color: KleanColors.textSecondary,
                ),
              ),
            ),
            IconButton(
              icon: const Icon(
                Icons.close,
                color: KleanColors.textPrimary,
                size: 20,
              ),
              onPressed: onClear,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
          ],
        ),
      ),
    );
  }
}
