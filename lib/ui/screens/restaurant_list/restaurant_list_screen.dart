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
  final String category;
  const RestaurantListScreen({super.key, this.category = 'BBQ'});

  @override
  State<RestaurantListScreen> createState() => _RestaurantListScreenState();
}

class _RestaurantListScreenState extends State<RestaurantListScreen> {
  @override
  void initState() {
    super.initState();
    // Fetch on first frame so context is available
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<RestaurantListViewModel>().fetchRestaurantsByCategory(
        widget.category,
      );
    });
  }

  Color _colorForCategory(String? category) {
    switch (category?.toLowerCase()) {
      case 'bbq':
        return Colors.deepOrange;
      case 'burger':
        return Colors.red;
      case 'sushi':
        return Colors.lightBlue;
      case 'pizza':
        return Colors.orange;
      case 'vegan':
        return Colors.green;
      case 'dessert':
        return Colors.pink;
      default:
        return Colors.amber;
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
                    Text(
                      widget.category,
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
              hasScrollBody: true,
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(40)),
                ),
                child: Consumer<RestaurantListViewModel>(
                  builder: (context, vm, _) {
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
                              style: const TextStyle(color: Colors.red),
                            ),
                            const SizedBox(height: 12),
                            ElevatedButton(
                              onPressed: () => vm.fetchRestaurantsByCategory(
                                widget.category,
                              ),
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
                      separatorBuilder: (_, __) =>
                          const SizedBox(height: KleanSpacings.l),
                      itemBuilder: (context, index) {
                        final Restaurant r = vm.restaurants[index];
                        final favouriteVm = context.watch<FavouriteViewModel>();
                        return GestureDetector(
                          onTap: () {
                            context.push(
                              '${AppRouter.restaurantDetails}/${r.uid!}',
                            );
                          },
                          child: RestaurantCard(
                            name: r.name,
                            shortDescription: r.description.isNotEmpty
                                ? r.description
                                : r.address,
                            rating: r.avgRating ?? 0.0,
                            distance: 0.0,
                            priceRange:
                                r.affordability ?? r.avgSetPrice ?? 'N/A',
                            imageUrl: r.coverImageUrl ?? '',
                            color: _colorForCategory(r.cuisineType),
                            isFavourite: favouriteVm.isRestaurantFavourite(r),
                            onFavouritePressed: () => favouriteVm.toggleRestaurantFavourite(r),
                          ),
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
