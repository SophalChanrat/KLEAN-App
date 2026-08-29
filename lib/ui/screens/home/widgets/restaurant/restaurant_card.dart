import 'package:flutter/material.dart';
import 'package:klean_app/ui/theme/theme.dart';
import 'package:go_router/go_router.dart';
import 'package:klean_app/router/app_router.dart';

class RestaurantCard extends StatelessWidget {
  final String name;
  final String imagePath;
  final double rating;
  final String restaurantId;
  final double? distanceKm;

  const RestaurantCard({
    super.key,
    required this.name,
    required this.imagePath,
    required this.rating,
    required this.restaurantId,
    this.distanceKm,
  });

  @override
  Widget build(BuildContext context) {
    final isNetworkImage = imagePath.startsWith('http');

    return SizedBox(
      width: 170,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: () {
              if (restaurantId.isEmpty) return;
              context.push(AppRouter.restaurantDetailsById(restaurantId));
            },
            child: ClipRRect(
              borderRadius: BorderRadius.circular(KleanSpacings.radius),
              child: isNetworkImage
                  ? Image.network(
                      imagePath,
                      height: 110,
                      width: 170,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => _imagePlaceholder(),
                    )
                  : Image.asset(
                      imagePath,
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
                  const Icon(Icons.star, size: 16, color: KleanColors.primary),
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

  Widget _imagePlaceholder() {
    return Container(
      height: 110,
      width: 170,
      color: KleanColors.backgroundAccent,
      child: const Icon(Icons.restaurant, color: KleanColors.textSecondary),
    );
  }
}
