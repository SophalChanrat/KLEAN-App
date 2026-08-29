import 'dart:async';
import 'package:flutter/material.dart';
import 'package:klean_app/data/repository/restaurant_repository.dart';
import 'package:klean_app/models/restaurant_model.dart';
import 'package:klean_app/services/location_service.dart';

class RestaurantListViewModel extends ChangeNotifier {
  final RestaurantRepository _repository = RestaurantRepository();
  final LocationService _locationService = LocationService();

  List<Restaurant> _restaurants = [];
  bool _isLoading = false;
  String? _errorMessage;
  final Map<String, double> _distanceByUid = {};
  final Map<String, double> _ratingByUid = {};
  int _ratingLoadVersion = 0;

  List<Restaurant> get restaurants => _restaurants;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  double distanceFor(String? uid) =>
      uid == null ? 0.0 : (_distanceByUid[uid] ?? 0.0);

  double ratingFor(Restaurant restaurant) {
    final fallback = restaurant.avgRating ?? 0.0;
    for (final id in _ratingCandidateIds(restaurant)) {
      final resolved = _ratingByUid[id];
      if (resolved != null) {
        return _sanitizeRating(resolved);
      }
    }

    return _sanitizeRating(fallback);
  }

  Future<void> fetchRestaurantsByCategory(String category) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final loaded = await _repository.getRestaurantsByCategory(category);
      await _applyRestaurants(loaded, sortByDistance: true);
    } catch (e) {
      _errorMessage = 'Failed to load restaurants. Please try again.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> useProvidedRestaurants(List<Restaurant> restaurants) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _applyRestaurants(restaurants, sortByDistance: false);
    } catch (e) {
      _errorMessage = 'Failed to load restaurants. Please try again.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _applyRestaurants(
    List<Restaurant> restaurants, {
    bool sortByDistance = true,
  }) async {
    ++_ratingLoadVersion;
    _restaurants = List<Restaurant>.from(restaurants);
    _distanceByUid.clear();
    _ratingByUid.clear();

    await _updateDistances();
    unawaited(_refreshRatingsInBackground());

    if (sortByDistance) {
      _restaurants.sort((a, b) {
        final da = distanceFor(a.uid);
        final db = distanceFor(b.uid);
        return da.compareTo(db);
      });
    }
  }

  Future<void> _updateDistances() async {
    _distanceByUid.clear();

    final coordinate = await _locationService.getCurrentCoordinate();
    if (coordinate == null) return;

    for (final restaurant in _restaurants) {
      final uid = restaurant.uid;
      if (uid == null || uid.isEmpty) continue;

      final distance = restaurant.distanceTo(
        coordinate.latitude,
        coordinate.longitude,
      );

      if (distance != null) {
        _distanceByUid[uid] = distance;
      }
    }
  }

  Future<void> _refreshRatingsInBackground() async {
    final currentVersion = ++_ratingLoadVersion;
    final restaurantsSnapshot = List<Restaurant>.from(_restaurants);

    for (final restaurant in restaurantsSnapshot) {
      if (currentVersion != _ratingLoadVersion) return;

      final ids = _ratingCandidateIds(restaurant);
      if (ids.isEmpty) continue;

      for (final lookupId in ids) {
        if (currentVersion != _ratingLoadVersion) return;

        // Skip if we already successfully loaded it this session
        if (_ratingByUid.containsKey(lookupId)) break;

        try {
          final reviews = await _repository.getReviewsByRestaurant(lookupId);
          if (currentVersion != _ratingLoadVersion) return;
          if (reviews.isEmpty) continue;

          final total = reviews.fold<double>(
            0.0,
            (sum, review) => sum + review.rating.toDouble(),
          );
          final average = total / reviews.length;
          if (!average.isFinite || average < 0) continue;

          for (final id in ids) {
            _ratingByUid[id] = average;
          }
          // Incrementally update UI as each rating lands
          notifyListeners();
          break;
        } catch (e, st) {
          debugPrint('List rating fetch failed for $lookupId: $e\n$st');
        }
      }
    }
  }

  List<String> _ratingCandidateIds(Restaurant restaurant) {
    final ids = <String>{};

    final uid = restaurant.uid?.trim();
    if (uid != null && uid.isNotEmpty) {
      ids.add(uid);
    }

    final restaurantId = restaurant.restaurantId?.toString().trim();
    if (restaurantId != null && restaurantId.isNotEmpty) {
      ids.add(restaurantId);
    }

    final ownerId = restaurant.ownerId?.toString().trim();
    if (ownerId != null && ownerId.isNotEmpty) {
      ids.add(ownerId);
    }

    return ids.toList(growable: false);
  }

  double _sanitizeRating(double value) {
    if (!value.isFinite || value < 0) return 0.0;
    return value;
  }
}
