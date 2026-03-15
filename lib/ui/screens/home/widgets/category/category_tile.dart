import 'package:flutter/material.dart';
import 'package:klean_app/ui/theme/theme.dart';
import 'package:go_router/go_router.dart';
import 'package:klean_app/router/app_router.dart';

class CategoryTile extends StatelessWidget {
  final String label;
  final String assetPath;

  const CategoryTile({super.key, required this.label, required this.assetPath});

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
            child: ClipOval(child: Image.asset(assetPath, fit: BoxFit.contain)),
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
