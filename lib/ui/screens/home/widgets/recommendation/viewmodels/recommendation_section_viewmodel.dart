import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:klean_app/data/repository/restuarant_repository.dart';
import 'package:klean_app/models/restaurant.dart';
import 'package:klean_app/services/location_service.dart';
import 'package:klean_app/services/recommendation.dart';

class RecommendationSectionViewModel extends ChangeNotifier {
  final RecommendationService _recommendationService;
  final LocationService _locationService;
  final RestaurantRepository _repository;

  List<Restaurant> _restaurants = [];
  final Map<String, double> _ratingByUid = {};
  bool _isLoading = true;
  bool _isRefreshingRatings = false;
  String? _errorMessage;
  int _ratingLoadVersion = 0;

  List<Restaurant> get restaurants => _restaurants;
  bool get isLoading => _isLoading;
  bool get isRefreshingRatings => _isRefreshingRatings;
  String? get errorMessage => _errorMessage;

  RecommendationSectionViewModel({
    RecommendationService? recommendationService,
    LocationService? locationService,
    RestaurantRepository? repository,
  }) : _recommendationService =
           recommendationService ?? RecommendationService(),
       _locationService = locationService ?? LocationService(),
       _repository = repository ?? RestaurantRepository() {
    loadRecommendations();
  }

  Future<void> loadRecommendations() async {
    ++_ratingLoadVersion;
    _isLoading = true;
    _isRefreshingRatings = false;
    _errorMessage = null;
    notifyListeners();

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      _errorMessage = 'Please log in to see recommendations';
      _isLoading = false;
      notifyListeners();
      return;
    }

    final coordinate = await _locationService.getCurrentCoordinate();
    if (coordinate == null) {
      _errorMessage = 'Location is required for recommendations';
      _isLoading = false;
      notifyListeners();
      return;
    }

    try {
      final pref = await _recommendationService.getUserPreference(user.uid);
      final cuisines = pref?.preferredCuisines.isNotEmpty == true 
          ? pref!.preferredCuisines.join(',') 
          : null;
      final ambiences = pref?.preferredAmbience.isNotEmpty == true 
          ? pref!.preferredAmbience.join(',') 
          : null;
      final priceTier = pref?.budgetTier;

      final items = await _recommendationService.getRecommendations(
        userId: user.uid,
        latitude: coordinate.latitude,
        longitude: coordinate.longitude,
        limit: 50,
        cuisine: cuisines,
        ambience: ambiences,
        priceTier: priceTier,
      );

      _restaurants = items
          .map((item) => Restaurant.fromMap(_normalizeRecommendationItem(item)))
          .toList();
      _isLoading = false;
      notifyListeners();
      _refreshRatingsInBackground();
    } catch (e, st) {
      debugPrint('Failed to load recommendations: $e\n$st');
      _errorMessage = 'Unable to load recommendations';
      _isLoading = false;
      notifyListeners();
    }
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

  Future<void> _refreshRatingsInBackground() async {
    final currentVersion = ++_ratingLoadVersion;
    _isRefreshingRatings = true;
    notifyListeners();

    final restaurantsSnapshot = List<Restaurant>.from(_restaurants);

    try {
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
            debugPrint('Rating fetch failed for $lookupId: $e\n$st');
          }
        }
      }
    } finally {
      if (currentVersion == _ratingLoadVersion) {
        _isRefreshingRatings = false;
        notifyListeners();
      }
    }
  }

  Map<String, dynamic> _normalizeRecommendationItem(Map<String, dynamic> item) {
    final nestedRestaurant = item['restaurant'];
    final nested =
        nestedRestaurant is Map
        ? Map<String, dynamic>.from(nestedRestaurant)
        : const <String, dynamic>{};

    final normalized = <String, dynamic>{...nested, ...item};
    final resolvedUid = _firstNonEmptyString([
      normalized['id'],
      normalized['_id'],
      normalized['doc_id'],
      normalized['docId'],
      normalized['document_id'],
      normalized['documentId'],
      normalized['restaurant_id'],
      normalized['restaurantId'],
      normalized['restaurant_uid'],
      normalized['restaurantUid'],
      normalized['uid'],
    ]);

    if (resolvedUid != null) {
      normalized['uid'] = resolvedUid;
    }

    return normalized;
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

  String? _firstNonEmptyString(List<dynamic> values) {
    for (final value in values) {
      final text = value?.toString().trim();
      if (text != null && text.isNotEmpty) {
        return text;
      }
    }

    return null;
  }

  double _sanitizeRating(double value) {
    if (!value.isFinite || value < 0) return 0.0;
    return value;
  }
}
