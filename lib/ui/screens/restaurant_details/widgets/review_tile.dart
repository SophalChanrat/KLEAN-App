import 'package:flutter/material.dart';
import 'package:klean_app/ui/theme/theme.dart';

class ReviewTile extends StatelessWidget {
  const ReviewTile({
    super.key,
    required this.reviewContent,
    required this.reviewRating,
  });
  final String reviewContent;
  final double reviewRating;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: CircleAvatar(
        backgroundImage: AssetImage('assets/images/coffee.png'),
      ),
      title: Text(
        reviewContent,
        style: KleanTextStyles.label.copyWith(color: KleanColors.textPrimary),
      ),
      subtitle: Row(
        children: List.generate(
          5,
          (index) => Icon(
            index < reviewRating.toInt() ? Icons.star : Icons.star_outline,
            size: 16,
            color: KleanColors.primary,
          ),
        ),
      ),
    );
  }
}
