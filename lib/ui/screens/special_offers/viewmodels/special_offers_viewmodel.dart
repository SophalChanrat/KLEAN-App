import 'package:flutter/material.dart';
import 'package:klean_app/core/logging/app_log.dart';
import 'package:klean_app/data/repository/restuarant_repository.dart';
import 'package:klean_app/models/promotion.dart';
import 'package:klean_app/models/restaurant.dart';
import 'package:klean_app/services/location_service.dart';

class SpecialOfferListItem {
  final String restaurantId;
  final String? menuItemId;
  final String name;
  final double rating;
  final double distance;
  final String priceRange;
  final String imageUrl;
  final Color badgeColor;
  final String discount;
  final String promotionType;

  const SpecialOfferListItem({
    required this.restaurantId,
    this.menuItemId,
    required this.name,
    required this.rating,
    required this.distance,
    required this.priceRange,
    required this.imageUrl,
    required this.badgeColor,
    required this.discount,
    required this.promotionType,
  });
}

class SpecialOfferTab {
  final String label;
  final String filterType;
  final String? discountFilter;

  const SpecialOfferTab({
    required this.label,
    required this.filterType,
    this.discountFilter,
  });
}

class SpecialOffersViewModel extends ChangeNotifier {
  final RestaurantRepository _repository;
  final LocationService _locationService;
  final String? _restaurantId;

  SpecialOffersViewModel({
    RestaurantRepository? repository,
    LocationService? locationService,
    String? restaurantId,
  }) : _repository = repository ?? RestaurantRepository(),
       _locationService = locationService ?? LocationService(),
       _restaurantId = restaurantId?.trim() {
    fetchOffers();
  }

  List<SpecialOfferListItem> _allOffers = [];
  List<Object> _tabs = const [SpecialOfferTab(label: 'All', filterType: 'all')];
  bool _isLoading = true;
  String? _errorMessage;

  List<SpecialOfferListItem> get allOffers => _allOffers;
  List<Object> get tabs => _tabs;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchOffers() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final coordinate = await _locationService.getCurrentCoordinate();
      final restaurants = await _repository.getRestaurants();
      final promotions = await _repository.getLatestPromotions();

      final restaurantById = <String, Restaurant>{
        for (final r in restaurants)
          if (r.uid != null && r.uid!.isNotEmpty) r.uid!: r,
      };

      final filterRestaurantId = (_restaurantId ?? '').trim();

      final validPromotions = promotions.where((promotion) {
        final restaurantId = (promotion.restaurantId ?? '').trim();
        if (restaurantId.isEmpty || !_isValidPromotion(promotion)) {
          return false;
        }

        if (filterRestaurantId.isNotEmpty &&
            restaurantId != filterRestaurantId) {
          return false;
        }

        return true;
      }).toList();

      final deduplicatedPromotions = _deduplicatePromotions(validPromotions);

      final ratingByRestaurantId = await _buildRatingMap(
        deduplicatedPromotions,
        restaurantById,
      );

      final palette = <Color>[
        const Color(0xFFFF4848),
        const Color(0xFF00CBE5),
        const Color(0xFFFF9533),
      ];

      _allOffers = deduplicatedPromotions.asMap().entries.map((entry) {
        final index = entry.key;
        final promotion = entry.value;
        final restaurant = restaurantById[promotion.restaurantId];

        final distance = (coordinate != null && restaurant != null)
            ? (restaurant.distanceTo(
                    coordinate.latitude,
                    coordinate.longitude,
                  ) ??
                  0.0)
            : 0.0;

        final promotionType = (promotion.scope ?? '').trim();
        final normalizedType = _normalizeType(promotionType);
        final normalizedOfferType = _normalizeType(promotion.benefitType ?? '');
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
        final discountBadge = _discountBadge(promotion);

        return SpecialOfferListItem(
          restaurantId: promotion.restaurantId ?? '',
          menuItemId: promotion.menuItemId,
          name: restaurant?.name.isNotEmpty == true
              ? restaurant!.name
              : (promotion.title.trim().isEmpty
                    ? 'Special Offer'
                    : promotion.title.trim()),
          rating: ratingByRestaurantId[promotion.restaurantId ?? ''] ?? 0.0,
          distance: distance,
          priceRange:
              restaurant?.affordability ?? restaurant?.avgSetPrice ?? 'N/A',
          imageUrl: (restaurant?.coverImageUrl?.trim().isNotEmpty ?? false)
              ? restaurant!.coverImageUrl!
              : 'assets/images/restaurant_test.png',
          badgeColor: palette[index % palette.length],
          discount: (isNonDiscountOffer && offerDetails.isNotEmpty)
              ? offerDetails
              : ((isMenuDiscount || isRestaurantDiscount) &&
                    discountBadge != null)
              ? discountBadge
              : 'Offer',
          promotionType: promotionType,
        );
      }).toList();

      final typeSet =
          _allOffers
              .map((offer) => _normalizeType(offer.promotionType))
              .where((type) => type.isNotEmpty)
              .toSet()
              .toList()
            ..sort((a, b) => a.compareTo(b));

      final dynamicTabs = <SpecialOfferTab>[];
      for (final type in typeSet) {
        if (type == 'menu_item' || type == 'menuitem') {
          final discountTabs =
              _allOffers
                  .where(
                    (offer) =>
                        _normalizeType(offer.promotionType) == type &&
                        offer.discount != 'Offer',
                  )
                  .map((offer) => offer.discount)
                  .toSet()
                  .toList()
                ..sort((a, b) {
                  final aNum = double.tryParse(a.replaceAll('%', '')) ?? 0;
                  final bNum = double.tryParse(b.replaceAll('%', '')) ?? 0;
                  return aNum.compareTo(bNum);
                });

          if (discountTabs.isEmpty) {
            dynamicTabs.add(
              SpecialOfferTab(label: 'Discount', filterType: type),
            );
          } else {
            for (final discountLabel in discountTabs) {
              dynamicTabs.add(
                SpecialOfferTab(
                  label: discountLabel,
                  filterType: type,
                  discountFilter: discountLabel,
                ),
              );
            }
          }
          continue;
        }

        dynamicTabs.add(
          SpecialOfferTab(label: type.replaceAll('_', ' '), filterType: type),
        );
      }

      _tabs = [
        const SpecialOfferTab(label: 'All', filterType: 'all'),
        ...dynamicTabs,
      ];
    } catch (e) {
      AppLog.w('fetchOffers failed', e);
      _errorMessage = 'Unable to load special offers.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Map<String, double>> _buildRatingMap(
    List<Promotion> promotions,
    Map<String, Restaurant> restaurantById,
  ) async {
    final Map<String, double> ratingByRestaurantId = {};
    final uniqueRestaurantIds = promotions
        .map((promotion) => (promotion.restaurantId ?? '').trim())
        .where((id) => id.isNotEmpty)
        .toSet();

    for (final restaurantId in uniqueRestaurantIds) {
      final fallback = _sanitizeRating(
        restaurantById[restaurantId]?.avgRating ?? 0.0,
      );
      var resolved = fallback;

      if (fallback <= 0) {
        try {
          final reviews = await _repository.getReviewsByRestaurant(
            restaurantId,
          );
          if (reviews.isNotEmpty) {
            final total = reviews.fold<int>(
              0,
              (sum, review) => sum + review.rating,
            );
            resolved = _sanitizeRating(total / reviews.length);
          }
        } catch (e) {
          AppLog.w('fetchOffers failed', e);
          // Keep fallback if review read fails.
        }
      }

      ratingByRestaurantId[restaurantId] = resolved;
    }

    return ratingByRestaurantId;
  }

  double _sanitizeRating(double value) {
    if (!value.isFinite || value < 0) return 0.0;
    return value;
  }

  bool _isValidPromotion(Promotion promotion) {
    if (promotion.status != PromotionStatus.active) return false;

    final now = DateTime.now();
    final start = promotion.startDate;
    final end = promotion.endDate;

    if (start != null && now.isBefore(start)) return false;
    if (end != null && now.isAfter(end)) return false;
    return true;
  }

  List<SpecialOfferListItem> offersForTab(Object tab) {
    final filterType = _tabFilterType(tab);
    if (filterType == 'all') return _allOffers;

    final selectedDiscount = _tabDiscountFilter(tab);
    return _allOffers.where((offer) {
      final isTypeMatch = _normalizeType(offer.promotionType) == filterType;
      if (!isTypeMatch) return false;

      if (selectedDiscount == null || selectedDiscount.isEmpty) {
        return true;
      }

      return offer.discount == selectedDiscount;
    }).toList();
  }

  String tabLabel(Object tab) {
    if (tab is SpecialOfferTab) return tab.label;
    if (tab is String) return tab;
    return 'All';
  }

  String _tabFilterType(Object tab) {
    if (tab is SpecialOfferTab) return tab.filterType;
    if (tab is String) {
      final normalized = _normalizeType(tab);
      return normalized.isEmpty ? 'all' : normalized;
    }
    return 'all';
  }

  String? _tabDiscountFilter(Object tab) {
    if (tab is SpecialOfferTab) return tab.discountFilter;
    return null;
  }

  String _normalizeType(String type) {
    return type.trim().toLowerCase().replaceAll('-', '_').replaceAll(' ', '_');
  }

  List<Promotion> _deduplicatePromotions(List<Promotion> promotions) {
    final seen = <String>{};
    final result = <Promotion>[];

    for (final promotion in promotions) {
      final normalizedType = _normalizeType(promotion.scope ?? '');
      final isMenuDiscount =
          normalizedType == 'menu_item' ||
          normalizedType == 'menuitem' ||
          normalizedType == 'menu_discount' ||
          normalizedType == 'menudiscount';

      if (!isMenuDiscount) {
        result.add(promotion);
        continue;
      }

      final restaurantId = (promotion.restaurantId ?? '').trim();
      final discountKey = _discountKey(promotion);
      final key = '$restaurantId|$discountKey';

      if (seen.add(key)) {
        result.add(promotion);
      }
    }

    return result;
  }

  String? _discountBadge(Promotion promotion) {
    final value = promotion.benefitValue;
    if (value != null && value > 0) {
      return "${value.toStringAsFixed(value % 1 == 0 ? 0 : 1)}%";
    }

    return null;
  }

  String _discountKey(Promotion promotion) {
    final value = promotion.benefitValue;
    if (value != null && value > 0) {
      return 'v:${value.toStringAsFixed(value % 1 == 0 ? 0 : 2)}';
    }

    return 'none';
  }
}
