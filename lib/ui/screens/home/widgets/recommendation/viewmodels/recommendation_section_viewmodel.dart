import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:klean_app/models/restaurant.dart';
import 'package:klean_app/services/location_service.dart';
import 'package:klean_app/services/recommendation.dart';

class RecommendationSectionViewModel extends ChangeNotifier {
  final RecommendationService _recommendationService;
  final LocationService _locationService;

  List<Restaurant> _restaurants = [];
  bool _isLoading = true;
  String? _errorMessage;

  List<Restaurant> get restaurants => _restaurants;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  RecommendationSectionViewModel({
    RecommendationService? recommendationService,
    LocationService? locationService,
  })  : _recommendationService = recommendationService ?? RecommendationService(),
        _locationService = locationService ?? LocationService() {
    loadRecommendations();
  }

  Future<void> loadRecommendations() async {
    _isLoading = true;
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
      final items = await _recommendationService.getRecommendations(
        userId: user.uid,
        latitude: coordinate.latitude,
        longitude: coordinate.longitude,
        limit: 10,
      );

      _restaurants = items.map((item) => Restaurant.fromMap(item)).toList();
      _isLoading = false;
      notifyListeners();
    } catch (_) {
      _errorMessage = 'Unable to load recommendations';
      _isLoading = false;
      notifyListeners();
    }
  }

  double ratingFor(Restaurant restaurant) => restaurant.avgRating ?? 0.0;
}
