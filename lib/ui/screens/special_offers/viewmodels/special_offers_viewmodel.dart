import 'package:flutter/material.dart';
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

  const SpecialOfferTab({
    required this.label,
    required this.filterType,
  });
}

class SpecialOffersViewModel extends ChangeNotifier {
  final RestaurantRepository _repository;
  final LocationService _locationService;

  SpecialOffersViewModel({
    RestaurantRepository? repository,
    LocationService? locationService,
  })  : _repository = repository ?? RestaurantRepository(),
        _locationService = locationService ?? LocationService() {
    fetchOffers();
  }

  List<SpecialOfferListItem> _allOffers = [];
  List<Object> _tabs = const [
    SpecialOfferTab(label: 'All', filterType: 'all'),
  ];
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

      final validPromotions = promotions.where((promotion) {
        final restaurantId = (promotion.restaurantId ?? '').trim();
        return restaurantId.isNotEmpty && _isValidPromotion(promotion);
      }).toList();

      final ratingByRestaurantId = await _buildRatingMap(validPromotions, restaurantById);

      final palette = <Color>[
        const Color(0xFFFF4848),
        const Color(0xFF00CBE5),
        const Color(0xFFFF9533),
      ];

      _allOffers = validPromotions.asMap().entries.map((entry) {
        final index = entry.key;
        final promotion = entry.value;
        final restaurant = restaurantById[promotion.restaurantId];

        final distance = (coordinate != null && restaurant != null)
            ? (restaurant.distanceTo(coordinate.latitude, coordinate.longitude) ?? 0.0)
            : 0.0;

        final promotionType = (promotion.promotionType ?? '').trim();
        final normalizedType = _normalizeType(promotionType);
        final isMenuDiscount =
          normalizedType == 'menu_discount' || normalizedType == 'menudiscount';
        final discount = promotion.discountPercentage;

        return SpecialOfferListItem(
          restaurantId: promotion.restaurantId ?? '',
          menuItemId: promotion.menuItemId,
          name: restaurant?.name.isNotEmpty == true
              ? restaurant!.name
              : (promotion.title.trim().isEmpty ? 'Special Offer' : promotion.title.trim()),
          rating: ratingByRestaurantId[promotion.restaurantId ?? ''] ?? 0.0,
          distance: distance,
          priceRange: restaurant?.affordability ?? restaurant?.avgSetPrice ?? 'N/A',
          imageUrl: (restaurant?.coverImageUrl?.trim().isNotEmpty ?? false)
              ? restaurant!.coverImageUrl!
              : 'assets/images/restaurant_test.png',
          badgeColor: palette[index % palette.length],
            discount: (isMenuDiscount && discount != null)
              ? '${discount.toStringAsFixed(discount % 1 == 0 ? 0 : 1)}%'
              : 'Offer',
          promotionType: promotionType,
        );
      }).toList();

      final typeSet = _allOffers
          .map((offer) => _normalizeType(offer.promotionType))
          .where((type) => type.isNotEmpty)
          .toSet()
          .toList()
        ..sort((a, b) => a.compareTo(b));

      final dynamicTabs = <SpecialOfferTab>[];
      for (final type in typeSet) {
        if (type == 'menu_discount' || type == 'menudiscount') {
          final sampleDiscount = _allOffers
              .firstWhere(
                (offer) => _normalizeType(offer.promotionType) == type,
                orElse: () => const SpecialOfferListItem(
                  restaurantId: '',
                  menuItemId: null,
                  name: '',
                  rating: 0,
                  distance: 0,
                  priceRange: '',
                  imageUrl: '',
                  badgeColor: Colors.transparent,
                  discount: 'Offer',
                  promotionType: '',
                ),
              )
              .discount;

          dynamicTabs.add(
            SpecialOfferTab(
              label: sampleDiscount == 'Offer' ? 'Discount' : sampleDiscount,
              filterType: type,
            ),
          );
          continue;
        }

        dynamicTabs.add(
          SpecialOfferTab(
            label: type.replaceAll('_', ' '),
            filterType: type,
          ),
        );
      }

      _tabs = [const SpecialOfferTab(label: 'All', filterType: 'all'), ...dynamicTabs];
    } catch (_) {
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
      final fallback = _sanitizeRating(restaurantById[restaurantId]?.avgRating ?? 0.0);
      var resolved = fallback;

      if (fallback <= 0) {
        try {
          final reviews = await _repository.getReviewsByRestaurant(restaurantId);
          if (reviews.isNotEmpty) {
            final total = reviews.fold<int>(0, (sum, review) => sum + review.rating);
            resolved = _sanitizeRating(total / reviews.length);
          }
        } catch (_) {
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

    final selected = filterType;
    return _allOffers.where((offer) {
      return _normalizeType(offer.promotionType) == selected;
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

  String _normalizeType(String type) {
    return type.trim().toLowerCase().replaceAll('-', '_').replaceAll(' ', '_');
  }
}