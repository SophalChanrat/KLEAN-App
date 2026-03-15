import 'package:flutter/material.dart';
import 'package:klean_app/ui/theme/theme.dart';
import 'package:go_router/go_router.dart';
import 'package:klean_app/router/app_router.dart';

class RestaurantCard extends StatelessWidget {
  final String name;
  final String assetPath;
  final double rating;

  const RestaurantCard({
    super.key,
    required this.name,
    required this.assetPath,
    required this.rating,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 170,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: () {
              context.push(AppRouter.restaurantDetails);
            },
            child: ClipRRect(
              borderRadius: BorderRadius.circular(KleanSpacings.radius),
              child: Image.asset(
                assetPath,
                height: 110,
                width: 170,
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  name,
                  style: KleanTextStyles.label.copyWith(
                    color: KleanColors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Row(
                children: [
                  Icon(Icons.star, size: 16, color: KleanColors.primary),
                  const SizedBox(width: 4),
                  Text(
                    rating.toStringAsFixed(1),
                    style: KleanTextStyles.label.copyWith(
                      color: KleanColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
