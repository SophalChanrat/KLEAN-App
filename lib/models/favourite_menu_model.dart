/// A menu item as it is stored under `users/{uid}/favorites`. The favourites
/// document is a denormalised copy, not a reference to `menus/`, so it carries
/// everything the card needs to render offline.
class FavouriteMenu {
  final String? favoriteId;
  final String name;
  final String shortDescription;
  final double rating;
  final String discountedPrice;
  final String? originalPrice;
  final String imageUrl;

  /// ARGB, the form Firestore holds. The UI turns it back into a `Color`;
  /// keeping it an int is what stops `dart:ui` reaching the model layer.
  final int? colorValue;

  final String? restaurantId;
  final String? menuId;
  final double price;

  const FavouriteMenu({
    this.favoriteId,
    required this.name,
    this.shortDescription = '',
    this.rating = 0,
    this.discountedPrice = '0',
    this.originalPrice,
    required this.imageUrl,
    this.colorValue,
    this.restaurantId,
    this.menuId,
    required this.price,
  });

  factory FavouriteMenu.fromMap(
    Map<String, dynamic> map, {
    String? favoriteId,
  }) {
    return FavouriteMenu(
      favoriteId: favoriteId ?? _parseString(map['favorite_id']),
      name: (map['name'] ?? 'Menu').toString(),
      shortDescription: (map['short_description'] ?? '').toString(),
      rating: _parseDouble(map['rating']) ?? 0,
      discountedPrice: (map['discounted_price'] ?? '0').toString(),
      originalPrice: _parseString(map['original_price']),
      imageUrl: (map['image_url'] ?? 'assets/images/restaurant_test.png')
          .toString(),
      colorValue: _parseInt(map['color']),
      restaurantId: _parseString(map['restaurant_id']),
      menuId: _parseString(map['menu_id']),
      price:
          _parseDouble(map['price']) ??
          _parseDouble(map['discounted_price']) ??
          0,
    );
  }

  /// Built from a screen rather than from Firestore. `price` is optional
  /// because the menu list has only a formatted `discountedPrice` to hand —
  /// the write path coalesced the two, and that has to keep happening here or
  /// the stored price silently changes.
  factory FavouriteMenu.fromScreen({
    required String name,
    required String shortDescription,
    required double rating,
    required String discountedPrice,
    String? originalPrice,
    required String imageUrl,
    int? colorValue,
    String? restaurantId,
    String? menuId,
    double? price,
  }) {
    return FavouriteMenu(
      name: name,
      shortDescription: shortDescription,
      rating: rating,
      discountedPrice: discountedPrice,
      originalPrice: originalPrice,
      imageUrl: imageUrl,
      colorValue: colorValue,
      restaurantId: restaurantId,
      menuId: menuId,
      price: price ?? _parseDouble(discountedPrice) ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'restaurant_id': restaurantId ?? '',
      'menu_id': menuId ?? '',
      'name': name,
      'short_description': shortDescription,
      'rating': rating,
      'price': price,
      'discounted_price': discountedPrice,
      'original_price': originalPrice ?? '',
      'image_url': imageUrl,
      'color': colorValue,
    };
  }

  /// Identity across the two screens that can favourite the same dish. The
  /// name branch is not a tidy-up target: `menu_list_screen` and `food_screen`
  /// both supply `menuId` from different sources, and either can be null.
  String get key {
    final menu = (menuId ?? '').trim();
    final restaurant = (restaurantId ?? '').trim();
    if (menu.isNotEmpty && restaurant.isNotEmpty) {
      return 'menu:$restaurant:$menu';
    }

    final label = name.trim().toLowerCase();
    if (label.isEmpty) return '';
    return 'name:$restaurant:$label';
  }

  FavouriteMenu copyWith({String? favoriteId}) {
    return FavouriteMenu(
      favoriteId: favoriteId ?? this.favoriteId,
      name: name,
      shortDescription: shortDescription,
      rating: rating,
      discountedPrice: discountedPrice,
      originalPrice: originalPrice,
      imageUrl: imageUrl,
      colorValue: colorValue,
      restaurantId: restaurantId,
      menuId: menuId,
      price: price,
    );
  }

  static String? _parseString(dynamic value) {
    if (value == null) return null;
    final text = value.toString().trim();
    return text.isEmpty ? null : text;
  }

  static double? _parseDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '');
  }

  static int? _parseInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '');
  }
}
