import 'dart:async';
import 'package:flutter/material.dart';
import 'package:klean_app/core/logging/app_log.dart';
import 'package:klean_app/data/repository/restaurant_repository.dart';
import 'package:klean_app/models/restaurant_model.dart';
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
    load();
  }

  Future<void> load() async {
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
        limit: 50,
      );

      _restaurants = nearby.map((item) {
        final uid =
            (item['id'] ??
                    item['_id'] ??
                    item['doc_id'] ??
                    item['docId'] ??
                    item['document_id'] ??
                    item['documentId'] ??
                    item['uid'])
                ?.toString();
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
      unawaited(_refreshRatingsInBackground());
    } catch (e) {
      AppLog.w('_init failed', e);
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
    final fallback = restaurant.avgRating ?? 0.0;
    for (final id in _ratingCandidateIds(restaurant)) {
      final resolved = _ratingByUid[id];
      if (resolved != null) {
        return _sanitizeRating(resolved);
      }
    }

    return _sanitizeRating(fallback);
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
    final restaurantsSnapshot = List<Restaurant>.from(_restaurants);

    for (final restaurant in restaurantsSnapshot) {
      if (currentVersion != _ratingLoadVersion) return;

      final ids = _ratingCandidateIds(restaurant);
      if (ids.isEmpty) continue;

      for (final lookupId in ids) {
        if (currentVersion != _ratingLoadVersion) return;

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
          notifyListeners();
          break;
        } catch (e, st) {
          debugPrint('Nearby rating fetch failed for $lookupId: $e\n$st');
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
