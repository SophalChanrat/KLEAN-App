import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:klean_app/core/logging/app_log.dart';
import 'package:flutter/material.dart';
import 'package:klean_app/data/repository/restaurant_repository.dart';
import 'package:klean_app/models/menu_model.dart';
import 'package:klean_app/models/promotion_model.dart';
import 'package:klean_app/models/restaurant_model.dart';
import 'package:klean_app/models/review_model.dart';
import 'package:klean_app/services/location_service.dart';

class RestaurantDetailsViewModel extends ChangeNotifier {
  final RestaurantRepository _repository = RestaurantRepository();
  final LocationService _locationService = LocationService();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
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
      final total = _reviews.fold<int>(0, (acc, r) => acc + r.rating);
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
          type == 'menu_discount' ||
          type == 'menudiscount';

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
      } catch (e) {
        AppLog.d('fetchAll failed', e);
        _menus = [];
      }

      try {
        _promotions = await _repository.getPromotionsByRestaurant(restaurantId);
      } catch (e) {
        AppLog.d('fetchAll failed', e);
        _promotions = [];
      }

      try {
        final fetchedReviews = await _repository.getReviewsByRestaurant(
          restaurantId,
        );
        _reviews = await _hydrateReviewerAvatars(fetchedReviews);
        _latestReviews = _pickLatestReviews(_reviews);
      } catch (e) {
        AppLog.d('fetchAll failed', e);
        _reviews = [];
        _latestReviews = [];
      }
    } catch (e) {
      _errorMessage = 'Failed to load restaurant details. Please try again.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }

    unawaited(_loadDistanceInBackground());
  }

  Future<void> _loadDistanceInBackground() async {
    if (_restaurant == null) return;

    try {
      final coordinate = await _locationService.getCurrentCoordinate();

      _distanceKm = coordinate == null
          ? null
          : _restaurant!.distanceTo(coordinate.latitude, coordinate.longitude);

      notifyListeners();
    } catch (e) {
      AppLog.d('_loadDistanceInBackground failed', e);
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

    final sorted = [...reviews]
      ..sort((a, b) {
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

  Future<List<Review>> _hydrateReviewerAvatars(List<Review> reviews) async {
    final missingAvatarUserIds = reviews
        .where((review) {
          final hasAvatar = review.userAvatarUrl?.trim().isNotEmpty ?? false;
          final userId = review.userId?.trim();
          return !hasAvatar && userId != null && userId.isNotEmpty;
        })
        .map((review) => review.userId!.trim())
        .toSet();

    if (missingAvatarUserIds.isEmpty) {
      return reviews;
    }

    final avatarByUserId = <String, String>{};

    for (final userId in missingAvatarUserIds) {
      try {
        final userDoc = await _firestore.collection('users').doc(userId).get();
        final data = userDoc.data();
        if (data == null) {
          continue;
        }

        final avatar = _firstNonEmptyString([
          data['avatar_url']?.toString(),
          data['avatarUrl']?.toString(),
          data['profile_image']?.toString(),
          data['profileImage']?.toString(),
          data['photo_url']?.toString(),
          data['photoUrl']?.toString(),
          data['image_url']?.toString(),
          data['image']?.toString(),
        ]);

        if (avatar != null) {
          avatarByUserId[userId] = avatar;
        }
      } catch (e) {
        AppLog.d('promotion parse failed, skipping', e);
        // Keep review loading resilient when profile lookups fail.
      }
    }

    if (avatarByUserId.isEmpty) {
      return reviews;
    }

    return reviews.map((review) {
      final hasAvatar = review.userAvatarUrl?.trim().isNotEmpty ?? false;
      if (hasAvatar) {
        return review;
      }

      final userId = review.userId?.trim();
      if (userId == null || userId.isEmpty) {
        return review;
      }

      final resolvedAvatar = avatarByUserId[userId];
      if (resolvedAvatar == null || resolvedAvatar.isEmpty) {
        return review;
      }

      return Review(
        reviewId: review.reviewId,
        restaurantId: review.restaurantId,
        userId: review.userId,
        userName: review.userName,
        userAvatarUrl: resolvedAvatar,
        rating: review.rating,
        comment: review.comment,
        createdAt: review.createdAt,
      );
    }).toList();
  }

  String? _firstNonEmptyString(List<String?> values) {
    for (final value in values) {
      final trimmed = value?.trim();
      if (trimmed != null && trimmed.isNotEmpty) {
        return trimmed;
      }
    }
    return null;
  }
}
