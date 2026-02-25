class Menu {
  final int? menuId;
  final int? restaurantId;
  final String itemName;
  final double price;

  const Menu({
    this.menuId,
    this.restaurantId,
    required this.itemName,
    required this.price,
  });

  factory Menu.fromMap(Map<String, dynamic> map) {
    return Menu(
      menuId: map['menu_id'] as int?,
      restaurantId: map['restaurant_id'] as int?,
      itemName: (map['item_name'] ?? '').toString(),
      price: _parseDouble(map['price']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'menu_id': menuId,
      'restaurant_id': restaurantId,
      'item_name': itemName,
      'price': price,
    };
  }

  static double _parseDouble(dynamic value) {
    if (value is num) {
      return value.toDouble();
    }
    return double.tryParse(value.toString()) ?? 0;
  }
}
