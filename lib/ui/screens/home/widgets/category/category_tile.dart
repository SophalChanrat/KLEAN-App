import 'package:flutter/material.dart';
import 'package:klean_app/ui/theme/theme.dart';
import 'package:go_router/go_router.dart';
import 'package:klean_app/router/app_router.dart';

class CategoryTile extends StatelessWidget {
  final String label;
  final String? assetPath;
  final String? imageUrl;

  const CategoryTile({
    super.key,
    required this.label,
    this.assetPath,
    this.imageUrl,
  });

  Widget _buildCategoryImage() {
    if (imageUrl != null && imageUrl!.trim().isNotEmpty) {
      return Image.network(
        imageUrl!,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _assetOrIconFallback(),
      );
    }

    return _assetOrIconFallback();
  }

  Widget _assetOrIconFallback() {
    final path = assetPath?.trim();
    if (path != null && path.isNotEmpty) {
      return Image.asset(path, fit: BoxFit.contain);
    }

    return const Icon(Icons.fastfood, size: 24, color: KleanColors.primary);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        context.push(AppRouter.restaurantList, extra: label);
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 48,
            height: 48,
            padding: const EdgeInsets.all(6),
            child: ClipOval(child: _buildCategoryImage()),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: KleanTextStyles.label.copyWith(
              color: KleanColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
