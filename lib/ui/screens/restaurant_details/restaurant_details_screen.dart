import 'package:flutter/material.dart';
import 'package:klean_app/ui/screens/restaurant_details/widgets/location_tile.dart';
import 'package:klean_app/ui/screens/restaurant_details/widgets/menu_tile.dart';
import 'package:klean_app/ui/screens/restaurant_details/widgets/offer.dart';
import 'package:klean_app/ui/screens/restaurant_details/widgets/restaurant_details_tile.dart';
import 'package:klean_app/ui/screens/restaurant_details/widgets/review.dart';
import 'package:klean_app/ui/theme/theme.dart';
import 'package:klean_app/ui/widgets/actions/button.dart';

class RestaurantDetailsScreen extends StatelessWidget {
  const RestaurantDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        child: Column(
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(24),
                bottomRight: Radius.circular(24),
              ),
              child: Image.asset(
                'assets/images/restaurant_test.png',
                width: double.infinity,
                height: 220,
                fit: BoxFit.cover,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(KleanSpacings.m),
              child: Column(
                children: [
                  RestaurantDetailsTile(
                    restaurantName: "The Diddy Kitchen",
                    restaurantDescription:
                        "Foods for Everyone for the price of their willing.",
                    rating: 4.5,
                  ),
                  LocationTile(
                    distance: 4.0,
                    address: "123 Main Street, City, Country",
                  ),
                  Review(),
                  Offer(),
                  MenuTile(),
                  AppButton(
                    text: "Book a Reservation",
                    onPressed: () {},
                    type: ButtonType.primary,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
