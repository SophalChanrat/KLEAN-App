import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:klean_app/ui/theme/theme.dart';
import 'package:klean_app/ui/widgets/display/custom_filter_tab.dart';
import 'package:klean_app/ui/screens/special_offers/widgets/special_offer_card.dart';

class SpecialOffersScreen extends StatefulWidget {
  const SpecialOffersScreen({super.key});

  @override
  State<SpecialOffersScreen> createState() => _SpecialOffersScreenState();
}

class _SpecialOffersScreenState extends State<SpecialOffersScreen> {
  int _selectedTabIndex = 0;
  final List<String> _tabs = ['All', 'Buy 1 get 1', 'Promotion'];

  final List<Map<String, dynamic>> _dummyOffers = [
    {
      'name': 'Burger King',
      'rating': 3.5,
      'distance': 4.0,
      'priceRange': '2.00 - 10.00',
      'imageUrl': 'assets/images/restaurant_image/image.png',
      'badgeColor': const Color(0xFFFF4848), // Red
      'discount': '15%',
    },
    {
      'name': 'Burger',
      'rating': 3.5,
      'distance': 4.0,
      'priceRange': '2.00 - 10.00',
      'imageUrl': 'assets/images/restaurant_image/image copy.png',
      'badgeColor': const Color(0xFF00CBE5), // Cyan/Blue
      'discount': '15%',
    },
    {
      'name': 'Dexter Burger',
      'rating': 3.5,
      'distance': 4.0,
      'priceRange': '2.00 - 10.00',
      'imageUrl': 'assets/images/restaurant_image/image copy 2.png',
      'badgeColor': const Color(0xFFFF9533), // Orange
      'discount': '15%',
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
                      'Special Offers',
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
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Tabs
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: List.generate(_tabs.length, (index) {
                            return Padding(
                              padding: const EdgeInsets.only(
                                right: KleanSpacings.xs,
                              ),
                              child: CustomFilterTab(
                                label: _tabs[index],
                                isSelected: _selectedTabIndex == index,
                                onTap: () {
                                  setState(() {
                                    _selectedTabIndex = index;
                                  });
                                },
                              ),
                            );
                          }),
                        ),
                      ),
                      const SizedBox(height: KleanSpacings.l),
                      // List of Cards
                      ...List.generate(_dummyOffers.length, (index) {
                        final offer = _dummyOffers[index];
                        return Padding(
                          padding: const EdgeInsets.only(
                            bottom: KleanSpacings.m,
                          ),
                          child: SpecialOfferCard(
                            name: offer['name'],
                            rating: offer['rating'],
                            distance: offer['distance'],
                            priceRange: offer['priceRange'],
                            imageUrl: offer['imageUrl'],
                            badgeColor: offer['badgeColor'],
                            discount: offer['discount'],
                          ),
                        );
                      }),
                    ],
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
