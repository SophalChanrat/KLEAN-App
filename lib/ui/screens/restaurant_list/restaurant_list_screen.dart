import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:klean_app/models/restaurant.dart';
import 'package:klean_app/router/app_router.dart';
import 'package:klean_app/ui/screens/restaurant_list/widgets/restaurant_card.dart';
import 'package:klean_app/ui/theme/theme.dart';
import 'package:klean_app/ui/screens/restaurant_list/viewmodels/restaurant_list_viewmodel.dart';
import 'package:klean_app/ui/screens/favourite/viewmodel/favourite_viewmodel.dart';
import 'package:provider/provider.dart';

class RestaurantListScreen extends StatefulWidget {
  final String title;
  final String? category;
  final List<Restaurant>? initialRestaurants;

  const RestaurantListScreen({
    super.key,
    required this.title,
    this.category,
    this.initialRestaurants,
  });

  @override
  State<RestaurantListScreen> createState() => _RestaurantListScreenState();
}

class _RestaurantListScreenState extends State<RestaurantListScreen> {
  @override
  void initState() {
    super.initState();
    // Fetch on first frame so context is available
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final vm = context.read<RestaurantListViewModel>();

      if (widget.initialRestaurants != null) {
        vm.useProvidedRestaurants(widget.initialRestaurants!);
      } else {
        vm.fetchRestaurantsByCategory(widget.category ?? 'BBQ');
      }
    });
  }

  Color _colorForCategory(String? category) {
    switch (category?.toLowerCase()) {
      case 'bbq':
        return KleanCategoryColors.deepOrange;
      case 'burger':
        return KleanCategoryColors.red;
      case 'sushi':
        return KleanCategoryColors.lightBlue;
      case 'pizza':
        return KleanCategoryColors.orange;
      case 'vegan':
        return KleanCategoryColors.green;
      case 'dessert':
        return KleanCategoryColors.pink;
      default:
        return KleanCategoryColors.fallback;
    }
  }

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
                    Expanded(
                      child: Text(
                        widget.title,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: KleanColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // White list area
            SliverFillRemaining(
              hasScrollBody: true,
              child: Container(
                decoration: const BoxDecoration(
                  color: KleanColors.surface,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(40)),
                ),
                child: Consumer2<RestaurantListViewModel, FavouriteViewModel>(
                  builder: (context, vm, favouriteVm, _) {
                    if (vm.isLoading) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (vm.errorMessage != null) {
                      return Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              vm.errorMessage!,
                              style: const TextStyle(color: KleanColors.danger),
                            ),
                            const SizedBox(height: 12),
                            ElevatedButton(
                              onPressed: () {
                                if (widget.initialRestaurants != null) {
                                  vm.useProvidedRestaurants(
                                    widget.initialRestaurants!,
                                  );
                                } else {
                                  vm.fetchRestaurantsByCategory(
                                    widget.category ?? 'BBQ',
                                  );
                                }
                              },
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      );
                    }
                    if (vm.restaurants.isEmpty) {
                      return const Center(child: Text('No restaurants found.'));
                    }
                    return ListView.separated(
                      padding: const EdgeInsets.all(KleanSpacings.l),
                      itemCount: vm.restaurants.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: KleanSpacings.l),
                      itemBuilder: (context, index) {
                        final Restaurant r = vm.restaurants[index];
                        return RestaurantCard(
                          name: r.name,
                          shortDescription: r.description.isNotEmpty
                              ? r.description
                              : r.address,
                          rating: vm.ratingFor(r),
                          distance: vm.distanceFor(r.uid),
                          priceRange: r.affordability ?? r.avgSetPrice ?? 'N/A',
                          imageUrl: r.coverImageUrl ?? '',
                          color: _colorForCategory(r.cuisineType),
                          isFavourite: favouriteVm.isRestaurantFavourite(r),
                          onFavouritePressed: () =>
                              favouriteVm.toggleRestaurantFavourite(r),
                          onPressed: () {
                            final id = r.uid;
                            if (id == null || id.isEmpty) return;
                            context.push('${AppRouter.restaurantDetails}/$id');
                          },
                        );
                      },
                    );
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
