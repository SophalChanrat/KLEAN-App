import 'package:flutter/material.dart';
import 'package:klean_app/models/review_model.dart' as model;
import 'package:klean_app/ui/screens/restaurant_details/widgets/review_tile.dart';
import 'package:klean_app/ui/theme/theme.dart';
import 'package:klean_app/ui/widgets/actions/button.dart';

class Review extends StatelessWidget {
  final List<model.Review> reviews;
  final VoidCallback? onAddReview;
  final VoidCallback? onOpenReviews;

  const Review({
    super.key,
    required this.reviews,
    this.onAddReview,
    this.onOpenReviews,
  });

  @override
  Widget build(BuildContext context) {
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
              const Icon(Icons.message, size: 24, color: KleanColors.primary),
              const SizedBox(width: KleanSpacings.m),
              Expanded(
                child: GestureDetector(
                  onTap: onOpenReviews,
                  child: Text(
                    'Reviews',
                    style: KleanTextStyles.body.copyWith(
                      color: KleanColors.textPrimary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

              AppButton(
                text: 'Add Review',
                onPressed: onAddReview,
                type: ButtonType.text,
              ),
            ],
          ),
        ),
        if (reviews.isEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              KleanSpacings.m,
              KleanSpacings.s,
              KleanSpacings.m,
              0,
            ),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(KleanSpacings.m),
              decoration: BoxDecoration(
                color: KleanColors.surfaceMuted,
                borderRadius: BorderRadius.circular(KleanSpacings.radius),
              ),
              child: Text(
                'No reviews yet. Be the first to review this restaurant.',
                style: KleanTextStyles.label.copyWith(
                  color: KleanColors.textSecondary,
                ),
              ),
            ),
          )
        else
          ...reviews.map(
            (r) => ReviewTile(
              reviewContent: r.comment,
              reviewRating: r.rating.toDouble(),
              name: r.userName,
              avatarImageUrl: r.userAvatarUrl,
            ),
          ),
      ],
    );
  }
}
