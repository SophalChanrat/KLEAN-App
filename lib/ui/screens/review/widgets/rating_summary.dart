import 'package:flutter/material.dart';
import 'package:klean_app/ui/theme/theme.dart';

class RatingSummary extends StatelessWidget {
  const RatingSummary({
    super.key,
    required this.averageRating,
    required this.totalReviews,
    required this.starDistribution,
  }) : assert(
         starDistribution.length == 5,
         'starDistribution must have 5 values',
       );

  final double averageRating;
  final int totalReviews;
  final List<double> starDistribution;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(KleanSpacings.l),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            flex: 3,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  averageRating.toStringAsFixed(1),
                  style: KleanTextStyles.heading.copyWith(
                    color: KleanColors.textPrimary,
                    fontSize: 48,
                    fontWeight: FontWeight.w700,
                    height: 1,
                  ),
                ),
                const SizedBox(height: KleanSpacings.s),
                _RatingStars(rating: averageRating),
                const SizedBox(height: KleanSpacings.s),
                Text(
                  '($totalReviews)',
                  style: KleanTextStyles.body.copyWith(
                    color: KleanColors.textSecondary,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: KleanSpacings.l),
          Expanded(
            flex: 6,
            child: Column(
              children: List.generate(
                5,
                (index) => Padding(
                  padding: EdgeInsets.only(
                    bottom: index == 4 ? 0 : KleanSpacings.s,
                  ),
                  child: _RatingBar(fill: starDistribution[index]),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RatingStars extends StatelessWidget {
  const _RatingStars({required this.rating});

  final double rating;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        final fullStarThreshold = index + 1;
        final hasFullStar = rating >= fullStarThreshold;
        final hasHalfStar = !hasFullStar && rating > index;

        return Padding(
          padding: EdgeInsets.only(right: index == 4 ? 0 : KleanSpacings.xs),
          child: Icon(
            hasFullStar
                ? Icons.star
                : hasHalfStar
                ? Icons.star_half
                : Icons.star_border,
            color: KleanColors.primary,
            size: 14,
          ),
        );
      }),
    );
  }
}

class _RatingBar extends StatelessWidget {
  const _RatingBar({required this.fill});

  final double fill;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(99),
      child: LinearProgressIndicator(
        minHeight: 10,
        value: fill.clamp(0, 1),
        backgroundColor: KleanColors.inactive,
        valueColor: const AlwaysStoppedAnimation<Color>(KleanColors.primary),
      ),
    );
  }
}
