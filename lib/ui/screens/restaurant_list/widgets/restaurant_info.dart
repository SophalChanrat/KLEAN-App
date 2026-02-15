import 'package:flutter/material.dart';
import 'package:klean_app/ui/theme/theme.dart';

class RestaurantInfo extends StatelessWidget {
  final String name;
  final String shortDescription;
  final double rating;
  final double distance;
  final String priceRange;

  const RestaurantInfo({
    super.key,
    required this.name,
    required this.shortDescription,
    required this.rating,
    required this.distance,
    required this.priceRange,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            name,
            style: KleanTextStyles.body.copyWith(fontWeight: FontWeight.bold),
          ),
          SizedBox(height: KleanSpacings.xs),
          Text(shortDescription, style: Theme.of(context).textTheme.bodyMedium),
          SizedBox(height: KleanSpacings.xs),
          Text('$rating', style: Theme.of(context).textTheme.bodyMedium),
          SizedBox(height: KleanSpacings.xs),
          Text('$distance km', style: Theme.of(context).textTheme.bodyMedium),
          SizedBox(height: KleanSpacings.xs),
          Text(priceRange, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}
