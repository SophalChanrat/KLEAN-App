import 'package:flutter/material.dart';
import 'package:klean_app/models/review.dart' as model;
import 'package:klean_app/ui/screens/restaurant_details/widgets/review_tile.dart';
import 'package:klean_app/ui/theme/theme.dart';

class Review extends StatelessWidget {
  final List<model.Review> reviews;
  const Review({super.key, required this.reviews});

  @override
  Widget build(BuildContext context) {
    if (reviews.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            KleanSpacings.m,
            KleanSpacings.m,
            KleanSpacings.m,
            0,
          ),
          child: Row(
            children: [
              Icon(Icons.message, size: 24, color: KleanColors.primary),
              SizedBox(width: KleanSpacings.m),
              Text(
                    'Reviews',
                    style: KleanTextStyles.body.copyWith(
                      color: KleanColors.textPrimary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
            ],
          ),
        ),
        ...reviews.map(
          (r) => ReviewTile(
            reviewContent: r.comment,
            reviewRating: r.rating.toDouble(),
          ),
        ),
      ],
    );
  }
}
