import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:klean_app/models/restaurant.dart';
import 'package:klean_app/router/app_router.dart';
import 'package:klean_app/ui/screens/home/widgets/recommendation/viewmodels/recommendation_section_viewmodel.dart';
import 'package:klean_app/ui/screens/home/widgets/restaurant/restaurant_card.dart';
import 'package:klean_app/ui/theme/theme.dart';
import 'package:provider/provider.dart';

class RecommendationSection extends StatefulWidget {
  const RecommendationSection({super.key});

  @override
  State<RecommendationSection> createState() => _RecommendationSectionState();
}

class _RecommendationSectionState extends State<RecommendationSection> {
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
      create: (_) => RecommendationSectionViewModel(),
      child: Consumer<RecommendationSectionViewModel>(
        builder: (context, vm, _) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Recommended For You',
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
                          'title': 'Recommended For You',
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
              if (vm.isRefreshingRatings && !vm.isLoading)
                const SizedBox(height: KleanSpacings.s),
              SizedBox(height: 200, child: _buildBody(vm)),
            ],
          );
        },
      ),
    );
  }

  Widget _buildBody(RecommendationSectionViewModel vm) {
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
          'No recommendations yet',
          style: KleanTextStyles.label.copyWith(
            color: KleanColors.textSecondary,
          ),
        ),
      );
    }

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
          ),
        );
      },
    );
  }
}
