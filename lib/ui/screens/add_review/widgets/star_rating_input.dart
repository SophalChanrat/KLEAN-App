import 'package:flutter/material.dart';
import 'package:klean_app/ui/theme/theme.dart';

class StarRatingInput extends StatelessWidget {
  const StarRatingInput({
    super.key,
    required this.rating,
    required this.onRatingChanged,
    this.starCount = 5,
  });

  final int rating;
  final int starCount;
  final ValueChanged<int> onRatingChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: List.generate(starCount, (index) {
        final starValue = index + 1;
        final selected = starValue <= rating;

        return InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: () => onRatingChanged(starValue),
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: Icon(
              selected ? Icons.star : Icons.star_outline,
              color: selected ? KleanColors.primary : KleanColors.textSecondary,
              size: 38,
            ),
          ),
        );
      }),
    );
  }
}
