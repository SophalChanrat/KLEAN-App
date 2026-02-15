import 'package:flutter/material.dart';
import 'package:klean_app/ui/screens/restaurant_list/widgets/restaurant_image.dart';
import 'package:klean_app/ui/screens/restaurant_list/widgets/restaurant_info.dart';
import 'package:klean_app/ui/theme/theme.dart';
import 'package:klean_app/ui/widgets/actions/favourite_button.dart';

class RestaurantCard extends StatelessWidget {
  const RestaurantCard({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 200,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          RestaurantImage(
            imageUrl: 'images/circle_image/circle1.jpg',
            color: Colors.red,
          ),
          SizedBox(width: KleanSpacings.l),
          RestaurantInfo(
            name: 'Burger King',
            shortDescription: 'Fast food restaurant',
            rating: 4.5,
            distance: 1.2,
            priceRange: '10-20\$',
          ),
          SizedBox(width: KleanSpacings.s,),
          FavouriteButton(onPressed: () {}, isFavourite: false)
        ],
      ),
    );
  }
}
