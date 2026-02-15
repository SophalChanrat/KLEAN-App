import 'package:flutter/material.dart';
import 'package:klean_app/ui/theme/theme.dart';

class TopBar extends StatelessWidget {
  const TopBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            CircleAvatar(
              backgroundColor: KleanColors.textWhite,
              child: Icon(Icons.person, color: KleanColors.textPrimary),
            ),
            const SizedBox(width: 10),
            Text('Let\'s order food, Sok!', style: KleanTextStyles.body),
          ],
        ),
        Icon(Icons.notifications, color: KleanColors.textPrimary),
      ],
    );
  }
}
