import 'package:klean_app/data/repository/restuarant_repository.dart';

enum SearchResultType {
  restaurant,
  food,
}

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

  Future<List<SearchResultItem>> searchAll(String query, {int limit = 12}) async {
    final normalized = query.trim();
    if (normalized.isEmpty) return const [];

    final safeLimit = limit <= 0 ? 12 : limit;
    final restaurants = await _repository.searchRestaurantsByKeyword(
      normalized,
      limit: safeLimit,
    );
    final foods = await _repository.searchFoodsByKeyword(
      normalized,
      limit: safeLimit,
    );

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
}
