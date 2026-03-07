import 'package:flutter/material.dart';
import 'package:klean_app/ui/screens/menu/widgets/menu_image.dart';
import 'package:klean_app/ui/screens/menu/widgets/menu_info.dart';
import 'package:klean_app/ui/theme/theme.dart';
import 'package:klean_app/ui/widgets/actions/favourite_button.dart';

class MenuCard extends StatelessWidget {
  final String name;
  final String shortDescription;
  final double rating;
  final String price;
  final String imageUrl;
  final Color color;
  final bool isFavourite;
  final VoidCallback onFavouritePressed;

  const MenuCard({
    super.key,
    required this.name,
    required this.shortDescription,
    required this.rating,
    required this.price,
    required this.imageUrl,
    required this.color,
    required this.isFavourite,
    required this.onFavouritePressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          MenuImage(imageUrl: imageUrl, color: color),
          const SizedBox(width: KleanSpacings.m),
          MenuInfo(
            name: name,
            shortDescription: shortDescription,
            rating: rating,
            price: price,
          ),
          const SizedBox(width: KleanSpacings.s),
          FavouriteButton(
            onPressed: onFavouritePressed,
            isFavourite: isFavourite,
          ),
        ],
      ),
    );
  }
}
