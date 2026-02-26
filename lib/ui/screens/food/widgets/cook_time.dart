import 'package:flutter/material.dart';
import 'package:klean_app/ui/theme/theme.dart';

class CookTime extends StatelessWidget {
  const CookTime({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(KleanSpacings.m),
      child: Row(
        children: [
          Icon(Icons.timer, size: 20, color: KleanColors.primary),
          SizedBox(width: KleanSpacings.s),
          Text("10 - 20 mins", style: KleanTextStyles.body.copyWith(color: KleanColors.textPrimary, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}