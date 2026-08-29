import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:klean_app/models/restaurant_model.dart';
import 'package:klean_app/router/app_router.dart';
import 'package:klean_app/ui/screens/home/widgets/restaurant/restaurant_card.dart';
import 'package:klean_app/ui/screens/home/widgets/restaurant/viewmodels/restaurant_section_viewmodel.dart';
import 'package:klean_app/ui/theme/theme.dart';
import 'package:klean_app/ui/widgets/display/async_state_view.dart';
import 'package:provider/provider.dart';

class RestaurantSection extends StatefulWidget {
  const RestaurantSection({super.key});

  @override
  State<RestaurantSection> createState() => _RestaurantSectionState();
}

class _RestaurantSectionState extends State<RestaurantSection> {
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 0.5);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => RestaurantSectionViewModel(),
      child: Consumer<RestaurantSectionViewModel>(
        builder: (context, vm, _) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Restaurant Nearby',
                    style: KleanTextStyles.body.copyWith(
                      fontWeight: FontWeight.w600,
                      color: KleanColors.textPrimary,
                    ),
                  ),
                  if (vm.restaurants.length > 2)
                    GestureDetector(
                      onTap: () => context.push(
                        AppRouter.restaurantList,
                        extra: {
                          'title': 'Restaurant Nearby',
                          'restaurants': vm.restaurants,
                        },
                      ),
                      child: Text(
                        'See more',
                        style: KleanTextStyles.label.copyWith(
                          color: KleanColors.textSecondary,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: KleanSpacings.s),
              SizedBox(
                height: 220,
                child: AsyncStateView<Restaurant>(
                  isLoading: vm.isLoading,
                  error: vm.errorMessage,
                  data: vm.restaurants,
                  emptyMessage: 'No restaurants nearby',
                  onRetry: vm.load,
                  compact: true,
                  builder: (context, restaurants) =>
                      _buildCarousel(vm, restaurants),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildCarousel(
    RestaurantSectionViewModel vm,
    List<Restaurant> restaurants,
  ) {
    final visibleRestaurants = restaurants.take(2).toList();

    return PageView.builder(
      controller: _pageController,
      padEnds: false,
      itemCount: visibleRestaurants.length,
      itemBuilder: (context, index) {
        final Restaurant restaurant = visibleRestaurants[index];
        final imagePath =
            (restaurant.coverImageUrl != null &&
                restaurant.coverImageUrl!.trim().isNotEmpty)
            ? restaurant.coverImageUrl!
            : 'assets/images/restaurant_test.png';

        return Padding(
          padding: const EdgeInsets.only(right: KleanSpacings.s),
          child: RestaurantCard(
            restaurantId: restaurant.uid ?? '',
            name: restaurant.name,
            imagePath: imagePath,
            rating: vm.ratingFor(restaurant),
            distanceKm: vm.distanceFor(restaurant),
          ),
        );
      },
    );
  }
}
