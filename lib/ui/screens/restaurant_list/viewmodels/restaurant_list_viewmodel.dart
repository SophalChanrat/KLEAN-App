import 'package:flutter/material.dart';
import 'package:klean_app/data/repository/restuarant_repository.dart';
import 'package:klean_app/models/restaurant.dart';
import 'package:klean_app/services/location_service.dart';

class RestaurantListViewModel extends ChangeNotifier {
  final RestaurantRepository _repository = RestaurantRepository();
  final LocationService _locationService = LocationService();

  List<Restaurant> _restaurants = [];
  bool _isLoading = false;
  String? _errorMessage;
  final Set<String> _favouriteUids = {};
  final Map<String, double> _distanceByUid = {};
  final Map<String, double> _ratingByUid = {};
  int _ratingLoadVersion = 0;

  List<Restaurant> get restaurants => _restaurants;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  double distanceFor(String? uid) => uid == null ? 0.0 : (_distanceByUid[uid] ?? 0.0);
  double ratingFor(Restaurant restaurant) {
    final uid = restaurant.uid;
    final raw = uid == null || uid.isEmpty
        ? (restaurant.avgRating ?? 0.0)
        : (_ratingByUid[uid] ?? (restaurant.avgRating ?? 0.0));

    if (!raw.isFinite || raw < 0) return 0.0;
    return raw;
  }

  bool isFavourite(String? uid) => uid != null && _favouriteUids.contains(uid);

  void toggleFavourite(String? uid) {
    if (uid == null) return;
    if (_favouriteUids.contains(uid)) {
      _favouriteUids.remove(uid);
    } else {
      _favouriteUids.add(uid);
    }
    notifyListeners();
  }

  Future<void> fetchRestaurantsByCategory(String category) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _restaurants = await _repository.getRestaurantsByCategory(category);
      await _updateDistances();
      _refreshRatingsInBackground();

      _restaurants.sort((a, b) {
        final da = distanceFor(a.uid);
        final db = distanceFor(b.uid);
        return da.compareTo(db);
      });
    } catch (e) {
      _errorMessage = 'Failed to load restaurants. Please try again.';
    } finally {
      _isLoading = false;
      notifyListeners();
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
    final Map<String, double> fetchedRatings = {};

    for (final restaurant in _restaurants) {
      final uid = restaurant.uid;
      if (uid == null || uid.isEmpty) continue;

      try {
        final reviews = await _repository.getReviewsByRestaurant(uid);
        if (reviews.isEmpty) continue;

        final total = reviews.fold<int>(0, (sum, review) => sum + review.rating);
        fetchedRatings[uid] = total / reviews.length;
      } catch (_) {
        // Keep fallback rating from restaurant document if review fetch fails.
      }
    }

    if (currentVersion != _ratingLoadVersion) return;

    _ratingByUid
      ..clear()
      ..addAll(fetchedRatings);
    notifyListeners();
  }
}
