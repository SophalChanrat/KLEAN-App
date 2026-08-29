import 'package:flutter/material.dart';
import 'package:klean_app/ui/theme/theme.dart';

class RestaurantDetailsTile extends StatelessWidget {
  const RestaurantDetailsTile({
    super.key,
    required this.restaurantName,
    required this.restaurantDescription,
    required this.rating,
  });
  final String restaurantName;
  final String restaurantDescription;
  final double rating;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(KleanSpacings.m),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                restaurantName,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: KleanColors.primary,
                ),
              ),
              Row(
                children: [
                  const Icon(Icons.star, color: KleanColors.primary, size: 16),
                  const SizedBox(width: KleanSpacings.xs),
                  Text(
                    rating.toStringAsFixed(1),
                    style: KleanTextStyles.body.copyWith(
                      color: KleanColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: KleanSpacings.m),
          Text(
            restaurantDescription,
            style: KleanTextStyles.label.copyWith(
              color: KleanColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
