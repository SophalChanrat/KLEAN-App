import 'package:flutter/material.dart';
import 'package:klean_app/ui/theme/theme.dart';

class ReviewerInfoTile extends StatelessWidget {
  const ReviewerInfoTile({
    super.key,
    required this.reviewerName,
    required this.avatarImagePath,
  });

  final String reviewerName;
  final String avatarImagePath;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        CircleAvatar(
          radius: 16,
          backgroundImage: AssetImage(avatarImagePath),
        ),
        const SizedBox(width: KleanSpacings.s),
        Text(
          reviewerName,
          style: KleanTextStyles.body.copyWith(
            fontWeight: FontWeight.w600,
            color: KleanColors.textPrimary,
          ),
        ),
      ],
    );
  }
}