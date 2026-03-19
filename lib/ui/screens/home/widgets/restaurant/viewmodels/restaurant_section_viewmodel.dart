import 'dart:async';

import 'package:flutter/material.dart';
import 'package:klean_app/data/repository/restuarant_repository.dart';
import 'package:klean_app/models/restaurant.dart';
import 'package:klean_app/services/location_service.dart';

class RestaurantSectionViewModel extends ChangeNotifier {
  final RestaurantRepository _repository;
  final LocationService _locationService;

  StreamSubscription<List<Restaurant>>? _subscription;
  List<Restaurant> _restaurants = [];
  final Map<String, double> _distanceByUid = {};
  final Map<String, double> _ratingByUid = {};
  bool _isLoading = true;
  String? _errorMessage;
  UserCoordinate? _currentCoordinate;
  int _ratingLoadVersion = 0;

  List<Restaurant> get restaurants => _restaurants;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  RestaurantSectionViewModel({
    RestaurantRepository? repository,
    LocationService? locationService,
  })  : _repository = repository ?? RestaurantRepository(),
        _locationService = locationService ?? LocationService() {
    _init();
  }

  Future<void> _init() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    // Start restaurant stream immediately so UI can render even if location is slow.
    _subscription = _repository.streamRestaurants().listen(
      (items) {
        _restaurants = List<Restaurant>.from(items);
        _refreshDistancesAndSort();
        _isLoading = false;
        notifyListeners();
        _refreshRatingsInBackground();
      },
      onError: (_) {
        _errorMessage = 'Unable to load restaurants';
        _isLoading = false;
        notifyListeners();
      },
    );

    // Fetch location in background and apply distance sorting when available.
    try {
      _currentCoordinate = await _locationService.getCurrentCoordinate();

      if (_currentCoordinate != null) {
        _refreshDistancesAndSort();
        notifyListeners();
      }
    } catch (_) {
      // Keep showing restaurant data without distance if location is unavailable.
    }
  }

  double? distanceFor(Restaurant restaurant) {
    final uid = restaurant.uid;
    if (uid == null || uid.isEmpty) return null;
    return _distanceByUid[uid];
  }

  double ratingFor(Restaurant restaurant) {
    final uid = restaurant.uid;
    if (uid == null || uid.isEmpty) return restaurant.avgRating ?? 0.0;

    final reviewBased = _ratingByUid[uid];
    if (reviewBased != null) return reviewBased;
    return restaurant.avgRating ?? 0.0;
  }

  void _refreshDistancesAndSort() {
    _distanceByUid.clear();

    if (_currentCoordinate != null) {
      for (final restaurant in _restaurants) {
        final uid = restaurant.uid;
        if (uid == null || uid.isEmpty) continue;

        final distance = restaurant.distanceTo(
          _currentCoordinate!.latitude,
          _currentCoordinate!.longitude,
        );

        if (distance != null) {
          _distanceByUid[uid] = distance;
        }
      }

      _restaurants.sort((a, b) {
        final da = distanceFor(a) ?? double.infinity;
        final db = distanceFor(b) ?? double.infinity;
        return da.compareTo(db);
      });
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
        if (reviews.isEmpty) {
          continue;
        }

        final total = reviews.fold<int>(0, (sum, r) => sum + r.rating);
        fetchedRatings[uid] = total / reviews.length;
      } catch (_) {
        // Keep fallback rating when reviews fail to load.
      }
    }

    if (currentVersion != _ratingLoadVersion) return;

    _ratingByUid
      ..clear()
      ..addAll(fetchedRatings);
    notifyListeners();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
