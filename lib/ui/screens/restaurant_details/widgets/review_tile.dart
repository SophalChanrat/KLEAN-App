import 'package:flutter/material.dart';
import 'package:klean_app/ui/theme/theme.dart';

class ReviewTile extends StatelessWidget {
  const ReviewTile({
    super.key,
    required this.reviewContent,
    required this.reviewRating,
    this.hasTrailing = false,
    this.name,
    this.avatarImageUrl,
  });
  final String? name;
  final String? avatarImageUrl;
  final String reviewContent;
  final double reviewRating;
  final bool hasTrailing;

  ImageProvider<Object>? _avatarProvider() {
    final url = avatarImageUrl?.trim();
    if (url == null || url.isEmpty) {
      return null;
    }

    if (url.startsWith('http')) {
      return NetworkImage(url);
    }

    return AssetImage(url);
  }

  @override
  Widget build(BuildContext context) {
    final avatarProvider = _avatarProvider();

    return ListTile(
      leading: CircleAvatar(
        backgroundImage: avatarProvider,
        backgroundColor: KleanColors.backgroundAccent,
        child: avatarProvider == null
            ? const Icon(Icons.person, color: KleanColors.textSecondary)
            : null,
      ),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (name != null)
            Text(
              name!,
              style: KleanTextStyles.label.copyWith(
                color: KleanColors.textPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
          Text(
            reviewContent,
            style: KleanTextStyles.label.copyWith(
              color: KleanColors.textPrimary,
            ),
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
      trailing: hasTrailing
          ? const Icon(
              Icons.arrow_forward_ios,
              color: KleanColors.textPrimary,
              size: 16,
            )
          : null,
    );
  }
}
