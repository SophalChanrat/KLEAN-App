import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:klean_app/models/restaurant_model.dart';
import 'package:klean_app/router/app_router.dart';
import 'package:klean_app/ui/theme/theme.dart';
import 'package:klean_app/ui/widgets/display/async_state_view.dart';
import 'package:klean_app/ui/widgets/display/custom_header.dart';
import 'package:klean_app/ui/widgets/display/custom_filter_tab.dart';
import 'package:klean_app/ui/screens/favourite/viewmodels/favourite_viewmodel.dart';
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
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<FavouriteViewModel>().loadFavourites();
    });
  }

  double _asDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0.0;
  }

  String? _asNullableText(dynamic value) {
    if (value == null) return null;
    final text = value.toString().trim();
    return text.isEmpty ? null : text;
  }

  Color _asColor(dynamic value) {
    if (value is Color) return value;
    if (value is int) return Color(value);
    if (value is num) return Color(value.toInt());
    if (value is String) {
      final parsed = int.tryParse(value);
      if (parsed != null) return Color(parsed);
    }
    return KleanCategoryColors.fallback;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: KleanColors.surfaceMuted,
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
                                  right: index == _tabs.length - 1
                                      ? 0
                                      : KleanSpacings.xs,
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
                              return AsyncStateView<Map<String, dynamic>>(
                                isLoading: vm.isLoading,
                                error: vm.errorMessage,
                                data: vm.favouriteMenus,
                                emptyMessage:
                                    "You don't have any favourite menus yet!",
                                onRetry: vm.loadFavourites,
                                builder: (context, menus) => ListView.separated(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: KleanSpacings.l,
                                  ),
                                  itemCount: menus.length,
                                  separatorBuilder: (_, _) =>
                                      const SizedBox(height: KleanSpacings.l),
                                  itemBuilder: (context, index) {
                                    final menu = menus[index];
                                    return MenuCard(
                                      name: (menu['name'] ?? 'Menu').toString(),
                                      shortDescription:
                                          (menu['shortDescription'] ?? '')
                                              .toString(),
                                      rating: _asDouble(menu['rating']),
                                      discountedPrice:
                                          (menu['discountedPrice'] ??
                                                  menu['price'] ??
                                                  '0')
                                              .toString(),
                                      originalPrice: _asNullableText(
                                        menu['originalPrice'],
                                      ),
                                      imageUrl:
                                          (menu['imageUrl'] ??
                                                  'assets/images/restaurant_test.png')
                                              .toString(),
                                      color: _asColor(menu['color']),
                                      isFavourite: true,
                                      onTap: () async {
                                        await context.push(
                                          AppRouter.food,
                                          extra: {
                                            'title': (menu['name'] ?? 'Menu')
                                                .toString(),
                                            'description':
                                                (menu['shortDescription'] ?? '')
                                                    .toString(),
                                            'imageUrl':
                                                (menu['imageUrl'] ??
                                                        'assets/images/restaurant_test.png')
                                                    .toString(),
                                            'price': _asDouble(
                                              menu['price'] ??
                                                  menu['discountedPrice'],
                                            ),
                                            'foodRating': _asDouble(
                                              menu['rating'],
                                            ),
                                            'cookTime': '10 - 20 mins',
                                            'restaurantId': menu['restaurantId']
                                                ?.toString(),
                                            'menuId': menu['menuId']
                                                ?.toString(),
                                          },
                                        );
                                        if (!context.mounted) return;
                                        await vm.loadFavourites();
                                      },
                                      onFavouritePressed: () =>
                                          vm.toggleMenuFavourite(menu),
                                    );
                                  },
                                ),
                              );
                            } else {
                              // Restaurant Tab
                              return AsyncStateView<Restaurant>(
                                isLoading: vm.isLoading,
                                error: vm.errorMessage,
                                data: vm.favouriteRestaurants,
                                emptyMessage:
                                    "You don't have any favourite restaurants yet!",
                                onRetry: vm.loadFavourites,
                                builder: (context, restaurants) =>
                                    ListView.separated(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: KleanSpacings.l,
                                      ),
                                      itemCount: restaurants.length,
                                      separatorBuilder: (_, _) =>
                                          const SizedBox(
                                            height: KleanSpacings.l,
                                          ),
                                      itemBuilder: (context, index) {
                                        final r = restaurants[index];
                                        return RestaurantCard(
                                          name: r.name,
                                          shortDescription:
                                              r.description.isNotEmpty
                                              ? r.description
                                              : r.address,
                                          rating: vm.ratingForRestaurant(
                                            r.uid,
                                            fallback: r.avgRating ?? 0.0,
                                          ),
                                          distance: vm.distanceForRestaurant(
                                            r.uid,
                                          ),
                                          priceRange:
                                              r.affordability ??
                                              r.avgSetPrice ??
                                              'N/A',
                                          imageUrl: r.coverImageUrl ?? '',
                                          color: KleanCategoryColors.fallback,
                                          isFavourite: true,
                                          onFavouritePressed: () =>
                                              vm.toggleRestaurantFavourite(r),
                                          onPressed: () async {
                                            final id = r.uid;
                                            if (id == null || id.isEmpty) {
                                              return;
                                            }
                                            await context.push(
                                              AppRouter.restaurantDetailsById(
                                                id,
                                              ),
                                            );
                                            if (!context.mounted) return;
                                            await vm.loadFavourites();
                                          },
                                        );
                                      },
                                    ),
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
          ],
        ),
      ),
    );
  }
}
