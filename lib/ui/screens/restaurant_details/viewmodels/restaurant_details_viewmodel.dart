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

  double? discountedPriceForMenu(Menu menu) {
    final activeDiscounts = _promotions.where((promotion) {
      final type = _normalizeType(promotion.promotionType ?? '');
      if (type != 'menu_discount' && type != 'menudiscount') {
        return false;
      }

      if (!_isPromotionActive(promotion)) {
        return false;
      }

      final targetMenuId = (promotion.menuItemId ?? '').trim();
      if (targetMenuId.isEmpty) {
        return true;
      }

      final currentMenuId = (menu.menuId ?? '').trim();
      return currentMenuId.isNotEmpty && currentMenuId == targetMenuId;
    }).toList();

    if (activeDiscounts.isEmpty) {
      return null;
    }

    final bestDiscount = activeDiscounts
        .map((promotion) => promotion.discountPercentage ?? 0)
        .fold<double>(0, (maxValue, value) => value > maxValue ? value : maxValue);

    if (bestDiscount <= 0) {
      return null;
    }

    final discounted = menu.price * (1 - (bestDiscount / 100));
    if (discounted < 0) return 0;
    return double.parse(discounted.toStringAsFixed(2));
  }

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

  bool _isPromotionActive(Promotion promotion) {
    if (promotion.status != PromotionStatus.active) return false;

    final now = DateTime.now();
    final start = promotion.startDate;
    final end = promotion.endDate;

    if (start != null && now.isBefore(start)) return false;
    if (end != null && now.isAfter(end)) return false;
    return true;
  }

  String _normalizeType(String value) {
    return value.trim().toLowerCase().replaceAll('-', '_').replaceAll(' ', '_');
  }
}
