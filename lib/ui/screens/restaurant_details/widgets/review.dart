import 'package:flutter/material.dart';
import 'package:klean_app/ui/screens/restaurant_details/widgets/review_tile.dart';
import 'package:klean_app/ui/theme/theme.dart';

class Review extends StatelessWidget {
  const Review({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(KleanSpacings.m, KleanSpacings.m, KleanSpacings.m, 0),
          child: Row(
            children: [
              Icon(Icons.message, size: 24, color: KleanColors.primary),
              SizedBox(width: KleanSpacings.m),
              Text("Reviews", style: KleanTextStyles.body.copyWith(color: KleanColors.textPrimary, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
        SizedBox(height: KleanSpacings.xs),
        ReviewTile(
          reviewContent: "Great food and ambiance!",
          reviewRating: 4.5,
        ),
      ],
    );
  }
}