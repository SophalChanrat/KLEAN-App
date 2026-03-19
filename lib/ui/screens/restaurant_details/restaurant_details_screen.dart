import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:klean_app/router/app_router.dart';
import 'package:klean_app/ui/screens/restaurant_details/viewmodels/restaurant_details_viewmodel.dart';
import 'package:klean_app/ui/screens/restaurant_details/widgets/location_tile.dart';
import 'package:klean_app/ui/screens/restaurant_details/widgets/menu_tile.dart';
import 'package:klean_app/ui/screens/restaurant_details/widgets/offer.dart';
import 'package:klean_app/ui/screens/restaurant_details/widgets/restaurant_details_tile.dart';
import 'package:klean_app/ui/screens/restaurant_details/widgets/review.dart';
import 'package:klean_app/ui/theme/theme.dart';
import 'package:klean_app/ui/widgets/actions/button.dart';
import 'package:klean_app/ui/widgets/dialogs/location_permission_dialog.dart';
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

class _RestaurantDetailsView extends StatefulWidget {
  const _RestaurantDetailsView();

  @override
  State<_RestaurantDetailsView> createState() => _RestaurantDetailsViewState();
}

class _RestaurantDetailsViewState extends State<_RestaurantDetailsView> {
  bool _didShowLocationDialog = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_didShowLocationDialog) return;
    _didShowLocationDialog = true;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      showLocationPermissionDialogIfNeeded(context);
    });
  }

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
                          rating: vm.displayRating,
                        ),
                        LocationTile(
                          distance: vm.distanceKm,
                          address: r.address,
                          onTap: () {
                            final distanceLabel = vm.distanceKm == null
                                ? 'Distance unavailable'
                                : '${vm.distanceKm!.toStringAsFixed(1)} Km';

                            context.push(
                              AppRouter.restaurantLocation,
                              extra: {
                                'restaurantName': r.name,
                                'distanceLabel': distanceLabel,
                                'address': r.address,
                                'openingHours':
                                    r.openingHours ?? 'Opening hours unavailable',
                                'latitude': r.latitude ?? 0.0,
                                'longitude': r.longitude ?? 0.0,
                              },
                            );
                          },
                        ),
                        Review(
                          reviews: vm.reviews,
                          onOpenReviews: () {
                            context.push(
                              AppRouter.review,
                              extra: {
                                'restaurantId': r.uid,
                                'restaurantName': r.name,
                              },
                            );
                          },
                          onAddReview: () async {
                            final posted = await context.push<bool>(
                              AppRouter.addReview,
                              extra: {
                                'restaurantName': r.name,
                                'restaurantId': r.uid,
                              },
                            );

                            if (posted == true && context.mounted) {
                              vm.fetchAll();
                            }
                          },
                        ),
                        Offer(offerCount: vm.promotions.length),
                        MenuTile(menus: vm.menus),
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
