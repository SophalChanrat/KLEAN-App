import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:klean_app/router/app_router.dart';
import 'package:klean_app/ui/theme/theme.dart';
import 'package:klean_app/ui/widgets/display/custom_header.dart';
import 'package:klean_app/ui/widgets/display/custom_filter_tab.dart';
import 'package:klean_app/ui/widgets/display/nav_bar.dart';
import 'package:klean_app/ui/screens/favourite/viewmodel/favourite_viewmodel.dart';
import 'package:klean_app/ui/screens/restaurant_list/widgets/restaurant_card.dart';
import 'package:klean_app/ui/screens/menu/widgets/menu_card.dart';
import 'package:provider/provider.dart';

class FavouriteScreen extends StatefulWidget {
  const FavouriteScreen({super.key});

  @override
  State<FavouriteScreen> createState() => _FavouriteScreenState();
}

class _FavouriteScreenState extends State<FavouriteScreen> {
  int _selectedTabIndex = 0;
  final List<String> _tabs = ['Menu', 'Restaurant'];
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5), // Light gray background
      body: SafeArea(
        bottom: false,
        top: false,
        child: Stack(
          children: [
            Column(
              children: [
                const CustomHeader(
                  title: 'Favourite',
                  subtitle: 'Your favourite picks',
                ),
                Expanded(
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: KleanSpacings.l,
                          vertical: KleanSpacings.m,
                        ),
                        child: Row(
                          children: List.generate(_tabs.length, (index) {
                            return Expanded(
                              child: Padding(
                                padding: EdgeInsets.only(
                                  right: index == _tabs.length - 1 ? 0 : KleanSpacings.xs,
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
                              ),
                            );
                          }),
                        ),
                      ),
                      Expanded(
                        child: Consumer<FavouriteViewModel>(
                          builder: (context, vm, _) {
                            if (_selectedTabIndex == 0) {
                              // Menu Tab
                              if (vm.favouriteMenus.isEmpty) {
                                return Center(
                                  child: Text(
                                    "You don't have any favourite menus yet!",
                                    style: KleanTextStyles.body.copyWith(
                                      color: KleanColors.textSecondary,
                                    ),
                                  ),
                                );
                              }
                              return ListView.separated(
                                padding: const EdgeInsets.symmetric(horizontal: KleanSpacings.l),
                                itemCount: vm.favouriteMenus.length,
                                separatorBuilder: (_, __) => const SizedBox(height: KleanSpacings.l),
                                itemBuilder: (context, index) {
                                  final menu = vm.favouriteMenus[index];
                                  return MenuCard(
                                    name: menu['name'],
                                    shortDescription: menu['shortDescription'],
                                    rating: menu['rating'],
                                    price: menu['price'],
                                    imageUrl: menu['imageUrl'],
                                    color: menu['color'],
                                    isFavourite: true,
                                    onFavouritePressed: () => vm.toggleMenuFavourite(menu),
                                  );
                                },
                              );
                            } else {
                              // Restaurant Tab
                              if (vm.favouriteRestaurants.isEmpty) {
                                return Center(
                                  child: Text(
                                    "You don't have any favourite restaurants yet!",
                                    style: KleanTextStyles.body.copyWith(
                                      color: KleanColors.textSecondary,
                                    ),
                                  ),
                                );
                              }
                              return ListView.separated(
                                padding: const EdgeInsets.symmetric(horizontal: KleanSpacings.l),
                                itemCount: vm.favouriteRestaurants.length,
                                separatorBuilder: (_, __) => const SizedBox(height: KleanSpacings.l),
                                itemBuilder: (context, index) {
                                  final r = vm.favouriteRestaurants[index];
                                  return RestaurantCard(
                                    name: r.name,
                                    shortDescription: r.description.isNotEmpty ? r.description : r.address,
                                    rating: r.avgRating ?? 0.0,
                                    distance: 0.0,
                                    priceRange: r.affordability ?? r.avgSetPrice ?? 'N/A',
                                    imageUrl: r.coverImageUrl ?? '',
                                    color: Colors.amber, // Fallback color
                                    isFavourite: true,
                                    onFavouritePressed: () => vm.toggleRestaurantFavourite(r),
                                  );
                                },
                              );
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            
            // Bottom Nav Bar
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: SafeArea(
                top: false,
                child: KleanNavBar(
                  items: const [
                    NavBarItem(icon: Icons.home, label: 'Home'),
                    NavBarItem(icon: Icons.search, label: 'Search'),
                    NavBarItem(icon: Icons.chat_bubble_outline, label: 'Chat'),
                    NavBarItem(icon: Icons.favorite_border, label: 'Favourite'),
                    NavBarItem(icon: Icons.person, label: 'Profile'),
                  ],
                  currentIndex: 3, // Favourite tab selected
                  onTap: (index) {
                    context.go(AppRouter.routeForBottomTab(index));
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
