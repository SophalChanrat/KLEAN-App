import 'package:klean_app/models/restaurant_model.dart';

/// A restaurant plus the distance whoever produced it measured. The nearby
/// endpoint returns its own distance; the local fallback computes one. Before
/// this type they disagreed on the key — the endpoint wrote `distanceKm`, the
/// fallback wrote `distance`, and only the first was ever read.
class NearbyRestaurant {
  final Restaurant restaurant;
  final double? distanceKm;

  const NearbyRestaurant({required this.restaurant, this.distanceKm});
}
