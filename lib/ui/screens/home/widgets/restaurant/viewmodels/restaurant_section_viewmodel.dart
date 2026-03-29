import 'package:flutter/material.dart';
import 'package:klean_app/data/repository/restuarant_repository.dart';
import 'package:klean_app/models/restaurant.dart';
import 'package:klean_app/services/location_service.dart';
import 'package:klean_app/services/recommendation.dart';

class RestaurantSectionViewModel extends ChangeNotifier {
  final RestaurantRepository _repository;
  final LocationService _locationService;
  final RecommendationService _recommendationService;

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
    RecommendationService? recommendationService,
  }) : _repository = repository ?? RestaurantRepository(),
       _locationService = locationService ?? LocationService(),
       _recommendationService =
           recommendationService ?? RecommendationService() {
    _init();
  }

  Future<void> _init() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _currentCoordinate = await _locationService.getCurrentCoordinate();

      if (_currentCoordinate == null) {
        _errorMessage = 'Location is required to show nearby restaurants';
        _isLoading = false;
        notifyListeners();
        return;
      }

      final nearby = await _recommendationService.getNearbyRestaurants(
        latitude: _currentCoordinate!.latitude,
        longitude: _currentCoordinate!.longitude,
        limit: 20,
      );

      _restaurants = nearby.map((item) {
        final uid = (item['uid'] ?? item['id'])?.toString();
        return Restaurant.fromMap({...item, 'uid': uid});
      }).toList();

      for (var i = 0; i < nearby.length && i < _restaurants.length; i++) {
        final uid = _restaurants[i].uid;
        final distance = (nearby[i]['distanceKm'] as num?)?.toDouble();
        if (uid != null && uid.isNotEmpty && distance != null) {
          _distanceByUid[uid] = distance;
        }
      }

      _refreshDistancesAndSort();
      _isLoading = false;
      notifyListeners();
      _refreshRatingsInBackground();
    } catch (_) {
      _errorMessage = 'Unable to load nearby restaurants';
      _isLoading = false;
      notifyListeners();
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
    if (_currentCoordinate != null) {
      for (final restaurant in _restaurants) {
        final uid = restaurant.uid;
        if (uid == null || uid.isEmpty) continue;

        final calculatedDistance = restaurant.distanceTo(
          _currentCoordinate!.latitude,
          _currentCoordinate!.longitude,
        );

        if (calculatedDistance != null) {
          _distanceByUid.putIfAbsent(uid, () => calculatedDistance);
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
}
