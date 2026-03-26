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
  List<Review> _latestReviews = [];
  double? _distanceKm;
  bool _isLoading = false;
  String? _errorMessage;

  Restaurant? get restaurant => _restaurant;
  List<Menu> get menus => _menus;
  List<Promotion> get promotions => _promotions;
  List<Review> get reviews => _latestReviews;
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
      final type = _normalizeType(promotion.scope ?? '');
      final offerType = _normalizeType(promotion.benefitType ?? '');
      final isDiscountOffer = offerType != 'non_discount';
      final isRestaurantPromotion =
          type == 'overall' ||
          type == 'restaurant' ||
          type == 'restaurant_discount' ||
          type == 'restaurantdiscount';
      final isMenuPromotion =
          type == 'menu_item' ||
          type == 'menuitem' ||
          type == 'menu_discount' || type == 'menudiscount';

      if (!isRestaurantPromotion && !isMenuPromotion) {
        return false;
      }

      if (!isDiscountOffer) {
        return false;
      }

      if (!_isPromotionActive(promotion)) {
        return false;
      }

      if (isRestaurantPromotion) {
        return true;
      }

      final targetMenuId = (promotion.menuItemId ?? '').trim();
      if (targetMenuId.isEmpty) {
        return false;
      }

      final currentMenuId = (menu.menuId ?? '').trim();
      return currentMenuId.isNotEmpty && currentMenuId == targetMenuId;
    }).toList();

    if (activeDiscounts.isEmpty) {
      return null;
    }

    double? bestPrice;
    for (final promotion in activeDiscounts) {
      final normalizedBenefitType = _normalizeType(promotion.benefitType ?? '');
      final value = promotion.benefitValue ?? promotion.discountValue;

      final candidates = <double>[];
      if (value != null && value > 0) {
        final isFixedAmountType =
            normalizedBenefitType == 'amount' ||
            normalizedBenefitType == 'fixed' ||
            normalizedBenefitType == 'flat';

        if (isFixedAmountType) {
          candidates.add(menu.price - value);
        } else {
          candidates.add(menu.price * (1 - (value / 100)));
        }
      }

      if (candidates.isEmpty) {
        continue;
      }

      final candidatePrice = candidates.reduce((a, b) => a < b ? a : b);
      final clamped = candidatePrice < 0 ? 0.0 : candidatePrice;

      if (bestPrice == null || clamped < bestPrice) {
        bestPrice = clamped;
      }
    }

    if (bestPrice == null || bestPrice >= menu.price) {
      return null;
    }

    return double.parse(bestPrice.toStringAsFixed(2));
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
        _latestReviews = [];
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
        _latestReviews = _pickLatestReviews(_reviews);
      } catch (_) {
        _reviews = [];
        _latestReviews = [];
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

  List<Review> _pickLatestReviews(List<Review> reviews, {int max = 3}) {
    if (reviews.isEmpty) return const [];

    final sorted = [...reviews]..sort((a, b) {
      final aDate = a.createdAt;
      final bDate = b.createdAt;

      if (aDate == null && bDate == null) return 0;
      if (aDate == null) return 1;
      if (bDate == null) return -1;
      return bDate.compareTo(aDate);
    });

    if (sorted.length <= max) return sorted;
    return sorted.take(max).toList();
  }
}
