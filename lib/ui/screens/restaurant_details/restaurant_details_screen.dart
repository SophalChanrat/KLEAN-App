import 'package:flutter/material.dart';
import 'package:klean_app/ui/screens/restaurant_details/widgets/location_tile.dart';
import 'package:klean_app/ui/screens/restaurant_details/widgets/menu_tile.dart';
import 'package:klean_app/ui/screens/restaurant_details/widgets/offer.dart';
import 'package:klean_app/ui/screens/restaurant_details/widgets/restaurant_details_tile.dart';
import 'package:klean_app/ui/screens/restaurant_details/widgets/review.dart';
import 'package:klean_app/ui/widgets/actions/button.dart';

class RestaurantDetailsScreen extends StatelessWidget {
  const RestaurantDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        child: Column(
          children: [
            Image(
              image: AssetImage('assets/images/restaurant_test.png'),
              width: double.infinity,
              height: 200,
              fit: BoxFit.cover,
            ),
            RestaurantDetailsTile(
              restaurantName: "restaurantName",
              restaurantDescription:
                  "This is a detailed description of the restaurant. It includes information about the cuisine, ambiance, and other relevant details that customers might find useful.",
              rating: 4.5,
            ),
            LocationTile(distance: 4.0, address: "123 Main Street, City, Country"),
            Review(),
            Offer(),
            MenuTile(),
            AppButton(text: "Book a Reservation", onPressed: (){}, type: ButtonType.primary)
          ],
        ),
      ),
    );
  }
}
