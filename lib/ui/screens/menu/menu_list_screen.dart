import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:klean_app/ui/screens/menu/widgets/menu_card.dart';
import 'package:klean_app/ui/theme/theme.dart';

class MenuListScreen extends StatefulWidget {
  const MenuListScreen({super.key});

  @override
  State<MenuListScreen> createState() => _MenuListScreenState();
}

class _MenuListScreenState extends State<MenuListScreen> {
  final Set<int> _favouriteIndexes = <int>{};

  final List<Map<String, dynamic>> _dummyMenus = [
    {
      'name': 'Roasted Veggie Bowl',
      'shortDescription': 'A hearty bowl filled with roasted...',
      'rating': 4.5,
      'price': '8',
      'imageUrl': 'assets/images/restaurant_image/image.png',
      'color': Colors.amber,
    },
    {
      'name': 'Vegan Breakfast Plate',
      'shortDescription': 'A nutritious mix of scrambled tofu...',
      'rating': 4.5,
      'price': '10.00',
      'imageUrl': 'assets/images/restaurant_image/image copy.png',
      'color': Colors.green.shade700,
    },
    {
      'name': 'Avocado & Egg Brunch Plate',
      'shortDescription': 'Creamy avocado slices paired...',
      'rating': 4.5,
      'price': '5.50',
      'imageUrl': 'assets/images/restaurant_image/image copy 2.png',
      'color': Colors.brown.shade400,
    },
    {
      'name': 'Green Goddess Veggie Plate',
      'shortDescription': 'A vibrant dish featuring avocado...',
      'rating': 4.5,
      'price': '8.80',
      'imageUrl': 'assets/images/restaurant_image/image copy 3.png',
      'color': Colors.lightGreenAccent.shade400,
    },
    {
      'name': 'Veggie Wrap Roll',
      'shortDescription': 'A fresh whole-wheat wrap stuffed...',
      'rating': 4.5,
      'price': '9.00',
      'imageUrl': 'assets/images/restaurant_image/image copy 4.png',
      'color': Colors.purpleAccent,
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
                      onPressed: () => context.pop(),
                      icon: const Icon(Icons.arrow_back_ios_new, size: 20),
                      color: KleanColors.textPrimary,
                    ),
                    const SizedBox(width: KleanSpacings.s),
                    Text(
                      'Menu',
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
                    children: List.generate(_dummyMenus.length, (index) {
                      final menu = _dummyMenus[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: KleanSpacings.l),
                        child: MenuCard(
                          name: menu['name'],
                          shortDescription: menu['shortDescription'],
                          rating: menu['rating'],
                          price: menu['price'],
                          imageUrl: menu['imageUrl'],
                          color: menu['color'],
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
