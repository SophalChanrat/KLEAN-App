import 'package:flutter/material.dart';
import 'package:klean_app/data/repository/restuarant_repository.dart';
import 'package:klean_app/models/promotion.dart';
import 'package:klean_app/ui/screens/home/widgets/special_offer/special_offer_card.dart';

class SpecialOffersViewModel extends ChangeNotifier {
  final RestaurantRepository _repository;

  SpecialOffersViewModel({RestaurantRepository? repository})
      : _repository = repository ?? RestaurantRepository() {
    fetchLatestOffers();
  }

  List<SpecialOfferItem> _offers = [];
  bool _isLoading = true;
  String? _errorMessage;

  List<SpecialOfferItem> get offers => _offers;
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
    } catch (_) {
      _errorMessage = 'Unable to load special offers.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  List<SpecialOfferItem> _mapPromotionsToOffers(List<Promotion> promotions) {
    final gradients = <List<Color>>[
      const [Color(0xFFFFD89B), Color(0xFFFF9A3C)],
      const [Color(0xFFFFE7C6), Color(0xFFFFB04C)],
      const [Color(0xFFFFD5C2), Color(0xFFFF7B54)],
    ];

    final badgeColors = <Color>[
      const Color(0xFFF57C00),
      const Color(0xFFF39C12),
      const Color(0xFFF05A28),
    ];

    final imageTints = <Color>[
      const Color(0xFFFFC78A),
      const Color(0xFFFFD8A4),
      const Color(0xFFFFB59D),
    ];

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

      return SpecialOfferItem(
        title: safeTitle,
        subtitle: 'Limited time promotion',
        price: priceBadge,
        details: safeDescription,
        imageUrl: promotion.restaurantImageUrl,
        gradient: gradients[index % gradients.length],
        badgeColor: badgeColors[index % badgeColors.length],
        imageTint: imageTints[index % imageTints.length],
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