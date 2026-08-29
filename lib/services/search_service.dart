import 'package:klean_app/data/repository/restaurant_repository.dart';
import 'package:klean_app/core/logging/app_log.dart';
import 'package:klean_app/models/restaurant_model.dart';

enum SearchResultType { restaurant, food }

class SearchResultItem {
  final SearchResultType type;
  final String title;
  final String subtitle;
  final String? imageUrl;
  final String? restaurantId;
  final String? menuId;

  const SearchResultItem({
    required this.type,
    required this.title,
    required this.subtitle,
    this.imageUrl,
    this.restaurantId,
    this.menuId,
  });
}

class SearchService {
  final RestaurantRepository _repository;

  SearchService({RestaurantRepository? repository})
    : _repository = repository ?? RestaurantRepository();

  Future<List<SearchResultItem>> searchAll(
    String query, {
    int limit = 12,
    double? maxBudget,
  }) async {
    final normalized = query.trim();
    if (normalized.isEmpty) return const [];

    final safeLimit = limit <= 0 ? 12 : limit;
    final budget = (maxBudget != null && maxBudget.isFinite && maxBudget >= 0)
        ? maxBudget
        : null;
    final fetchLimit = budget == null
        ? safeLimit
        : (safeLimit * 5).clamp(30, 120).toInt();

    var restaurants = await _repository.searchRestaurantsByKeyword(
      normalized,
      limit: fetchLimit,
    );
    var foods = await _repository.searchFoodsByKeyword(
      normalized,
      limit: fetchLimit,
    );

    if (budget != null) {
      foods = foods.where((menu) => menu.price <= budget).toList();
      restaurants = await _filterRestaurantsByBudget(restaurants, budget);
    }

    final results = <SearchResultItem>[
      ...restaurants.map(
        (restaurant) => SearchResultItem(
          type: SearchResultType.restaurant,
          title: restaurant.name,
          subtitle: (restaurant.cuisineType ?? '').trim().isNotEmpty
              ? restaurant.cuisineType!
              : 'Restaurant',
          imageUrl: restaurant.coverImageUrl,
          restaurantId: restaurant.uid,
        ),
      ),
      ...foods.map(
        (menu) => SearchResultItem(
          type: SearchResultType.food,
          title: menu.itemName,
          subtitle: (menu.category ?? '').trim().isNotEmpty
              ? menu.category!
              : 'Food',
          imageUrl: menu.imageUrl,
          restaurantId: menu.restaurantId,
          menuId: menu.menuId,
        ),
      ),
    ];

    if (results.length <= safeLimit) return results;
    return results.take(safeLimit).toList();
  }

  Future<List<Restaurant>> _filterRestaurantsByBudget(
    List<Restaurant> restaurants,
    double budget,
  ) async {
    final filtered = <Restaurant>[];

    for (final restaurant in restaurants) {
      final textualPrice =
          _parseBudgetFromText(restaurant.avgSetPrice) ??
          _parseBudgetFromText(restaurant.spending);

      final isTextualBudgetMatch =
          textualPrice != null && textualPrice <= budget;
      if (isTextualBudgetMatch) {
        filtered.add(restaurant);
        continue;
      }

      final restaurantId = (restaurant.uid ?? '').trim();
      if (restaurantId.isEmpty) continue;

      try {
        final menus = await _repository.getMenuByRestaurant(restaurantId);
        if (menus.isEmpty) continue;

        final cheapest = menus
            .map((menu) => menu.price)
            .reduce((a, b) => a < b ? a : b);

        if (cheapest <= budget) {
          filtered.add(restaurant);
        }
      } catch (e) {
        AppLog.d('search source failed, skipping', e);
        // Skip unreadable restaurant menu collections.
      }
    }

    return filtered;
  }

  double? _parseBudgetFromText(String? raw) {
    final input = raw?.trim();
    if (input == null || input.isEmpty) return null;

    final matches = RegExp(r'\d+(?:\.\d+)?').allMatches(input);
    if (matches.isEmpty) return null;

    final values = matches
        .map((m) => double.tryParse(m.group(0)!))
        .whereType<double>()
        .toList();
    if (values.isEmpty) return null;

    return values.reduce((a, b) => a < b ? a : b);
  }
}
