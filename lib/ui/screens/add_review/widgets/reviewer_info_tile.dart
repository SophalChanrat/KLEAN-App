import 'package:flutter/material.dart';
import 'package:klean_app/ui/theme/theme.dart';

class ReviewerInfoTile extends StatelessWidget {
  const ReviewerInfoTile({
    super.key,
    required this.reviewerName,
    this.avatarImageUrl,
    this.avatarImagePath,
  });

  final String reviewerName;
  final String? avatarImageUrl;
  final String? avatarImagePath;

  ImageProvider<Object>? _buildAvatarProvider() {
    final network = avatarImageUrl?.trim();
    if (network != null && network.isNotEmpty) {
      return NetworkImage(network);
    }

    final asset = avatarImagePath?.trim();
    if (asset != null && asset.isNotEmpty) {
      return AssetImage(asset);
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    final imageProvider = _buildAvatarProvider();

    return Row(
      children: [
        CircleAvatar(
          radius: 16,
          backgroundImage: imageProvider,
          child: imageProvider == null
              ? const Icon(Icons.person, size: 16)
              : null,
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
