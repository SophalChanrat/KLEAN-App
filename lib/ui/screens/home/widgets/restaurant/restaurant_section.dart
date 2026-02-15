import 'package:flutter/material.dart';
import 'package:klean_app/ui/screens/home/widgets/restaurant/restaurant_card.dart';
import 'package:klean_app/ui/theme/theme.dart';

class RestaurantSection extends StatelessWidget {
  RestaurantSection({super.key});

  final List<Map<String, dynamic>> _restaurants = [
    {
      'name': 'Pizza Restaurant',
      'asset': 'assets/images/pizza_res.png',
      'rating': 4.5,
    },
    {
      'name': 'Vegan Restaurant',
      'asset': 'assets/images/vegan_res.png',
      'rating': 4.5,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Restaurant Nearby',
              style: KleanTextStyles.body.copyWith(
                fontWeight: FontWeight.w600,
                color: KleanColors.textPrimary,
              ),
            ),
            Text(
              'See more',
              style: KleanTextStyles.label.copyWith(
                color: KleanColors.textSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: KleanSpacings.s),
        SizedBox(
          height: 150,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: _restaurants.map((item) {
              return RestaurantCard(
                name: item['name'] as String,
                assetPath: item['asset'] as String,
                rating: item['rating'] as double,
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}
