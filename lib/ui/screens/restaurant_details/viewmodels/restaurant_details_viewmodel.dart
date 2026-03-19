import 'package:flutter/material.dart';
import 'package:klean_app/data/repository/restuarant_repository.dart';
import 'package:klean_app/models/menu.dart';
import 'package:klean_app/models/promotion.dart';
import 'package:klean_app/models/restaurant.dart';
import 'package:klean_app/models/review.dart';
import 'package:klean_app/services/location_service.dart';

class RestaurantDetailsViewModel extends ChangeNotifier {
  final RestaurantRepository _repository = RestaurantRepository();
  final LocationService _locationService = LocationService();
  final String restaurantId;

  Restaurant? _restaurant;
  List<Menu> _menus = [];
  List<Promotion> _promotions = [];
  List<Review> _reviews = [];
  double? _distanceKm;
  bool _isLoading = false;
  String? _errorMessage;

  Restaurant? get restaurant => _restaurant;
  List<Menu> get menus => _menus;
  List<Promotion> get promotions => _promotions;
  List<Review> get reviews => _reviews;
  double get displayRating {
    if (_reviews.isNotEmpty) {
      final total = _reviews.fold<int>(0, (sum, r) => sum + r.rating);
      return total / _reviews.length;
    }
    return _restaurant?.avgRating ?? 0.0;
  }
  double? get distanceKm => _distanceKm;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  RestaurantDetailsViewModel(this.restaurantId) {
    fetchAll();
  }

  Future<void> fetchAll() async {
    _isLoading = true;
    _errorMessage = null;
    _distanceKm = null;
    notifyListeners();

    try {
      _restaurant = await _repository.getRestaurantById(restaurantId);
      if (_restaurant == null) {
        _errorMessage = 'Restaurant not found.';
        _menus = [];
        _promotions = [];
        _reviews = [];
        return;
      }

      try {
        _menus = await _repository.getMenuByRestaurant(restaurantId);
      } catch (_) {
        _menus = [];
      }

      try {
        _promotions = await _repository.getPromotionsByRestaurant(restaurantId);
      } catch (_) {
        _promotions = [];
      }

      try {
        _reviews = await _repository.getReviewsByRestaurant(restaurantId);
      } catch (_) {
        _reviews = [];
      }
    } catch (e) {
      _errorMessage = 'Failed to load restaurant details. Please try again.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }

    _loadDistanceInBackground();
  }

  Future<void> _loadDistanceInBackground() async {
    if (_restaurant == null) return;

    try {
      final coordinate = await _locationService.getCurrentCoordinate();

      _distanceKm = coordinate == null
          ? null
          : _restaurant!.distanceTo(coordinate.latitude, coordinate.longitude);

      notifyListeners();
    } catch (_) {
      // Distance remains unavailable if location is slow or denied.
    }
  }
}
