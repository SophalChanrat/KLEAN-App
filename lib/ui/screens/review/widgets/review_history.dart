import 'package:flutter/material.dart';
import 'package:klean_app/ui/theme/theme.dart';

class ReviewHistory extends StatelessWidget {
  const ReviewHistory({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ListTile(
          leading: const CircleAvatar(
            backgroundImage: AssetImage('assets/images/coffee.png'),
          ),
          title: Text(
            "ehll",
            style: KleanTextStyles.body.copyWith(
              fontWeight: FontWeight.bold,
              color: KleanColors.textPrimary,
            ),
          ),
        ),
        const SizedBox(height: KleanSpacings.s),
        Padding(
          padding: const EdgeInsets.only(left: KleanSpacings.m),
          child: Row(
            children: [
              Row(
                children: List.generate(
                  5,
                  (index) => Icon(
                    index < 4 ? Icons.star : Icons.star_outline,
                    size: 16,
                    color: KleanColors.primary,
                  ),
                ),
              ),
              const SizedBox(width: KleanSpacings.m),
              Text(
                "2 days ago",
                style: KleanTextStyles.label.copyWith(
                  color: KleanColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: KleanSpacings.s),
        Padding(
          padding: const EdgeInsets.only(
            left: KleanSpacings.m,
            right: KleanSpacings.m,
          ),
          child: Text(
            "This is a good food",
            style: KleanTextStyles.label.copyWith(
              color: KleanColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}
