import 'package:flutter/material.dart';
import 'package:klean_app/ui/screens/restaurant_list/widgets/restaurant_card.dart';
import 'package:klean_app/ui/theme/theme.dart';

class RestaurantListScreen extends StatefulWidget {
  const RestaurantListScreen({super.key});

  @override
  State<RestaurantListScreen> createState() => _RestaurantListScreenState();
}

class _RestaurantListScreenState extends State<RestaurantListScreen> {
  final Set<int> _favouriteIndexes = <int>{};

  final List<Map<String, dynamic>> _dummyRestaurants = [
    {
      'name': 'Burger King',
      'shortDescription': 'A cozy burger spot serving freshly...',
      'rating': 4.5,
      'distance': 4.0,
      'priceRange': '2.00 - 10.00',
      'imageUrl': 'assets/images/restaurant_image/image.png',
      'color': Colors.red,
    },
    {
      'name': 'Burger',
      'shortDescription': 'A premium burger house offering...',
      'rating': 3.5,
      'distance': 4.0,
      'priceRange': '2.00 - 10.00',
      'imageUrl': 'assets/images/restaurant_image/image copy.png',
      'color': Colors.lightBlue,
    },
    {
      'name': 'Dexter Burger',
      'shortDescription': 'A chill, urban burger joint known...',
      'rating': 4.0,
      'distance': 10.0,
      'priceRange': '10.00 - 20.00',
      'imageUrl': 'assets/images/restaurant_image/image copy 2.png',
      'color': Colors.orange,
    },
    {
      'name': 'HamBurger',
      'shortDescription': 'A warm, welcoming burger place...',
      'rating': 4.5,
      'distance': 5.0,
      'priceRange': '5.00 - 15.00',
      'imageUrl': 'assets/images/restaurant_image/image copy 3.png',
      'color': Colors.yellow,
    },
    {
      'name': 'PEC Burger',
      'shortDescription': 'A farm-to-table burger restaurant...',
      'rating': 2.5,
      'distance': 8.0,
      'priceRange': '9.00 - 18.00',
      'imageUrl': 'assets/images/restaurant_image/image copy 4.png',
      'color': Colors.black87,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: KleanColors.primary,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // Scrollable yellow header
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: KleanSpacings.m,
                  vertical: KleanSpacings.l,
                ),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back_ios_new, size: 20),
                      color: KleanColors.textPrimary,
                    ),
                    const SizedBox(width: KleanSpacings.s),
                    Text(
                      'Burger',
                      style: KleanTextStyles.heading.copyWith(
                        fontWeight: FontWeight.bold,
                        color: KleanColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // White list area
            SliverFillRemaining(
              hasScrollBody: false,
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(40)),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(KleanSpacings.l),
                  child: Column(
                    children: List.generate(_dummyRestaurants.length, (index) {
                      final restaurant = _dummyRestaurants[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: KleanSpacings.l),
                        child: RestaurantCard(
                          name: restaurant['name'],
                          shortDescription: restaurant['shortDescription'],
                          rating: restaurant['rating'],
                          distance: restaurant['distance'],
                          priceRange: restaurant['priceRange'],
                          imageUrl: restaurant['imageUrl'],
                          color: restaurant['color'],
                          isFavourite: _favouriteIndexes.contains(index),
                          onFavouritePressed: () {
                            setState(() {
                              if (_favouriteIndexes.contains(index)) {
                                _favouriteIndexes.remove(index);
                              } else {
                                _favouriteIndexes.add(index);
                              }
                            });
                          },
                        ),
                      );
                    }),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
