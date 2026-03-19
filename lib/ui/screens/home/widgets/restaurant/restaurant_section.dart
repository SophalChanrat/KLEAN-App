import 'package:flutter/material.dart';
import 'package:klean_app/models/restaurant.dart';
import 'package:klean_app/ui/screens/home/widgets/restaurant/restaurant_card.dart';
import 'package:klean_app/ui/screens/home/widgets/restaurant/viewmodels/restaurant_section_viewmodel.dart';
import 'package:klean_app/ui/theme/theme.dart';
import 'package:go_router/go_router.dart';
import 'package:klean_app/router/app_router.dart';
import 'package:provider/provider.dart';

class RestaurantSection extends StatelessWidget {
  RestaurantSection({super.key});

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
                  GestureDetector(
                    onTap: () {
                      context.push(AppRouter.restaurantList);
                    },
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
                height: 340,
                child: _buildBody(context, vm),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildBody(BuildContext context, RestaurantSectionViewModel vm) {
    if (vm.isLoading) {
      return const Center(child: CircularProgressIndicator(strokeWidth: 2));
    }

    if (vm.errorMessage != null) {
      return Center(
        child: Text(
          vm.errorMessage!,
          style: KleanTextStyles.label.copyWith(
            color: KleanColors.textSecondary,
          ),
        ),
      );
    }

    final restaurants = vm.restaurants;
    if (restaurants.isEmpty) {
      return Center(
        child: Text(
          'No restaurants nearby',
          style: KleanTextStyles.label.copyWith(
            color: KleanColors.textSecondary,
          ),
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.only(right: KleanSpacings.xs),
      itemCount: restaurants.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: KleanSpacings.s,
        mainAxisSpacing: KleanSpacings.s,
        childAspectRatio: 0.95,
      ),
      itemBuilder: (context, index) {
        final Restaurant restaurant = restaurants[index];
        final imagePath = (restaurant.coverImageUrl != null &&
                restaurant.coverImageUrl!.trim().isNotEmpty)
            ? restaurant.coverImageUrl!
            : 'assets/images/restaurant_test.png';

        return RestaurantCard(
          restaurantId: restaurant.uid ?? '',
          name: restaurant.name,
          imagePath: imagePath,
          rating: vm.ratingFor(restaurant),
          distanceKm: vm.distanceFor(restaurant),
        );
      },
    );
  }
}
