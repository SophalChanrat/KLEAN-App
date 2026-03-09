import 'package:flutter/material.dart';
import 'package:klean_app/ui/screens/restaurant_details/viewmodels/restaurant_details_viewmodel.dart';
import 'package:klean_app/ui/screens/restaurant_details/widgets/location_tile.dart';
import 'package:klean_app/ui/screens/restaurant_details/widgets/menu_tile.dart';
import 'package:klean_app/ui/screens/restaurant_details/widgets/offer.dart';
import 'package:klean_app/ui/screens/restaurant_details/widgets/restaurant_details_tile.dart';
import 'package:klean_app/ui/screens/restaurant_details/widgets/review.dart';
import 'package:klean_app/ui/theme/theme.dart';
import 'package:klean_app/ui/widgets/actions/button.dart';
import 'package:provider/provider.dart';

class RestaurantDetailsScreen extends StatelessWidget {
  final String restaurantId;
  const RestaurantDetailsScreen({super.key, required this.restaurantId});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => RestaurantDetailsViewModel(restaurantId),
      child: const _RestaurantDetailsView(),
    );
  }
}

class _RestaurantDetailsView extends StatelessWidget {
  const _RestaurantDetailsView();

  @override
  Widget build(BuildContext context) {
    return Consumer<RestaurantDetailsViewModel>(
      builder: (context, vm, _) {
        if (vm.isLoading) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (vm.errorMessage != null) {
          return Scaffold(
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(vm.errorMessage!, style: const TextStyle(color: Colors.red)),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: vm.fetchAll,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          );
        }

        final r = vm.restaurant;
        if (r == null) {
          return const Scaffold(
            body: Center(child: Text('Restaurant not found.')),
          );
        }

        final bool isNetwork = (r.coverImageUrl ?? '').startsWith('http');

        return Scaffold(
          body: SafeArea(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(24),
                      bottomRight: Radius.circular(24),
                    ),
                    child: isNetwork
                        ? Image.network(
                            r.coverImageUrl!,
                            width: double.infinity,
                            height: 220,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => _imagePlaceholder(),
                          )
                        : Image.asset(
                            'assets/images/restaurant_test.png',
                            width: double.infinity,
                            height: 220,
                            fit: BoxFit.cover,
                          ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(KleanSpacings.m),
                    child: Column(
                      children: [
                        RestaurantDetailsTile(
                          restaurantName: r.name,
                          restaurantDescription: r.description.isNotEmpty
                              ? r.description
                              : r.address,
                          rating: r.avgRating ?? 0.0,
                        ),
                        LocationTile(
                          distance: 0.0,
                          address: r.address,
                        ),
                        Review(reviews: vm.reviews),
                        const Offer(),
                        MenuTile(menus: vm.menus),
                        AppButton(
                          text: 'Book a Reservation',
                          onPressed: () {},
                          type: ButtonType.primary,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _imagePlaceholder() {
    return Container(
      width: double.infinity,
      height: 220,
      color: Colors.grey[200],
      child: const Icon(Icons.restaurant, size: 60, color: Colors.grey),
    );
  }
}
