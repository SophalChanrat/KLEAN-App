import 'package:flutter/material.dart';
import 'package:klean_app/core/logging/app_log.dart';
import 'package:klean_app/data/repository/restaurant_repository.dart';
import 'package:klean_app/models/promotion_model.dart';
import 'package:klean_app/models/special_offer_model.dart';

class HomeSpecialOffersViewModel extends ChangeNotifier {
  final RestaurantRepository _repository;

  HomeSpecialOffersViewModel({RestaurantRepository? repository})
    : _repository = repository ?? RestaurantRepository() {
    fetchLatestOffers();
  }

  List<SpecialOffer> _offers = [];
  bool _isLoading = true;
  String? _errorMessage;

  List<SpecialOffer> get offers => _offers;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchLatestOffers() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final promotions = await _repository.getLatestPromotions();
      final restaurantPromotions = promotions
          .where((promotion) => _isRestaurantPromotion(promotion.scope))
          .take(3)
          .toList();
      _offers = _mapPromotionsToOffers(restaurantPromotions);
    } catch (e) {
      AppLog.w('fetchLatestOffers failed', e);
      _errorMessage = 'Unable to load special offers.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  List<SpecialOffer> _mapPromotionsToOffers(List<Promotion> promotions) {
    return promotions.asMap().entries.map((entry) {
      final index = entry.key;
      final promotion = entry.value;

      final safeTitle = promotion.title.trim().isEmpty
          ? 'Special Offer'
          : promotion.title.trim();

      final safeDescription = promotion.description.trim().isEmpty
          ? 'Limited offer available now.'
          : promotion.description.trim();

      final discountBadge = _discountBadge(promotion);
      final normalizedType = (promotion.scope ?? '')
          .trim()
          .toLowerCase()
          .replaceAll('-', '_')
          .replaceAll(' ', '_');
      final normalizedOfferType = (promotion.benefitType ?? '')
          .trim()
          .toLowerCase()
          .replaceAll('-', '_')
          .replaceAll(' ', '_');
      final isNonDiscountOffer = normalizedOfferType == 'non_discount';
      final offerDetails = (promotion.benefitText ?? '').trim();
      final isMenuDiscount =
          normalizedType == 'menu_item' ||
          normalizedType == 'menuitem' ||
          normalizedType == 'menu_discount' ||
          normalizedType == 'menudiscount';
      final isRestaurantDiscount =
          normalizedType == 'overall' ||
          normalizedType == 'restaurant' ||
          normalizedType == 'restaurant_discount' ||
          normalizedType == 'restaurantdiscount';

      final priceBadge = (isNonDiscountOffer && offerDetails.isNotEmpty)
          ? offerDetails
          : ((isMenuDiscount || isRestaurantDiscount) && discountBadge != null)
          ? discountBadge
          : 'Offer';

      return SpecialOffer(
        title: safeTitle,
        subtitle: 'Limited time promotion',
        price: priceBadge,
        details: safeDescription,
        imageUrl: promotion.restaurantImageUrl,
        paletteIndex: index,
        restaurantId: promotion.restaurantId,
        menuItemId: promotion.menuItemId,
      );
    }).toList();
  }

  bool _isRestaurantPromotion(String? type) {
    final normalized = (type ?? '')
        .trim()
        .toLowerCase()
        .replaceAll('-', '_')
        .replaceAll(' ', '_');

    return normalized == 'overall' ||
        normalized == 'restaurant' ||
        normalized == 'restaurant_discount' ||
        normalized == 'restaurantdiscount';
  }

  String? _discountBadge(Promotion promotion) {
    final value = promotion.benefitValue;
    if (value != null && value > 0) {
      return "${value.toStringAsFixed(value % 1 == 0 ? 0 : 1)}%";
    }
    return null;
  }
}
