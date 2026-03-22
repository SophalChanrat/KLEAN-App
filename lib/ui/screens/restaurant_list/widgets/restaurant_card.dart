import 'package:flutter/material.dart';
import 'package:klean_app/ui/screens/restaurant_list/widgets/restaurant_image.dart';
import 'package:klean_app/ui/screens/restaurant_list/widgets/restaurant_info.dart';
import 'package:klean_app/ui/theme/theme.dart';
import 'package:klean_app/ui/widgets/actions/favourite_button.dart';

class RestaurantCard extends StatelessWidget {
  final String name;
  final String shortDescription;
  final double rating;
  final double distance;
  final String priceRange;
  final String imageUrl;
  final Color color;
  final bool isFavourite;
  final VoidCallback onFavouritePressed;
  final VoidCallback onPressed;

  const RestaurantCard({
    super.key,
    required this.name,
    required this.shortDescription,
    required this.rating,
    required this.distance,
    required this.priceRange,
    required this.imageUrl,
    required this.color,
    required this.isFavourite,
    required this.onFavouritePressed,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: InkWell(
              onTap: onPressed,
              borderRadius: BorderRadius.circular(KleanSpacings.radius),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  RestaurantImage(
                    imageUrl: imageUrl,
                    color: color,
                  ),
                  const SizedBox(width: KleanSpacings.m),
                  RestaurantInfo(
                    name: name,
                    shortDescription: shortDescription,
                    rating: rating,
                    distance: distance,
                    priceRange: priceRange,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: KleanSpacings.s),
          FavouriteButton(
            onPressed: onFavouritePressed,
            isFavourite: isFavourite,
          )
        ],
      ),
    );
  }
}
