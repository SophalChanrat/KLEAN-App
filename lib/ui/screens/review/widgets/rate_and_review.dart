import 'package:flutter/material.dart';
import 'package:klean_app/ui/theme/theme.dart';

class RateAndReview extends StatelessWidget {
  const RateAndReview({super.key});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const CircleAvatar(
        backgroundImage: AssetImage('assets/images/coffee.png'),
      ),
      title: Padding(
        padding: const EdgeInsets.only(left: KleanSpacings.l),
        child: Row(
          children: List.generate(
            5,
            (index) => Icon(
              index < 0 ? Icons.star : Icons.star_outline,
              size: 28,
              color: KleanColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}
