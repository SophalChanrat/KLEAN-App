import 'package:flutter/material.dart';
import 'package:klean_app/ui/theme/theme.dart';

class ReviewTile extends StatelessWidget {
  const ReviewTile({
    super.key,
    required this.reviewContent,
    required this.reviewRating,
    this.hasTrailing = false,
    this.name,
  });
  final String? name;
  final String reviewContent;
  final double reviewRating;
  final bool hasTrailing;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: CircleAvatar(
        backgroundImage: AssetImage('assets/images/coffee.png'),
      ),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (name != null)
            Text(
              name!,
              style: KleanTextStyles.label.copyWith(color: KleanColors.textPrimary, fontWeight: FontWeight.bold),
            ),
          Text(
            reviewContent,
            style: KleanTextStyles.label.copyWith(color: KleanColors.textPrimary),
          ),
        ],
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
      trailing: hasTrailing ? Icon(Icons.arrow_forward_ios, color: KleanColors.textPrimary, size: 16,) : null,
    );
  }
}
