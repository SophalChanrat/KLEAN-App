import 'package:cloud_firestore/cloud_firestore.dart';

class Menu {
  final String? menuId;
  final String? restaurantId;
  final String itemName;
  final String description;
  final String? category;
  final String? imageUrl;
  final double price;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const Menu({
    this.menuId,
    this.restaurantId,
    required this.itemName,
    this.description = '',
    this.category,
    this.imageUrl,
    required this.price,
    this.createdAt,
    this.updatedAt,
  });

  factory Menu.fromMap(Map<String, dynamic> map) {
    return Menu(
      menuId: _parseString(map['menu_id'] ?? map['menuId']),
      restaurantId: _parseString(map['restaurant_id'] ?? map['restaurantId']),
      itemName: (map['item_name'] ?? map['itemName'] ?? map['name'] ?? '')
          .toString(),
      description: (map['description'] ?? '').toString(),
      category: _parseString(map['category']),
      imageUrl: _parseString(map['image'] ?? map['imageUrl']),
      price: _parseDouble(map['price']),
      createdAt: _parseDateTime(map['created_at'] ?? map['createdAt']),
      updatedAt: _parseDateTime(map['updated_at'] ?? map['updatedAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'menu_id': menuId,
      'restaurant_id': restaurantId,
      'item_name': itemName,
      'description': description,
      'category': category,
      'image': imageUrl,
      'price': price,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  static double _parseDouble(dynamic value) {
    if (value is num) {
      return value.toDouble();
    }
    return double.tryParse(value.toString()) ?? 0;
  }

  static String? _parseString(dynamic value) {
    if (value == null) return null;
    return value.toString();
  }

  static DateTime? _parseDateTime(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    if (value is Timestamp) return value.toDate();
    if (value is int) return DateTime.fromMillisecondsSinceEpoch(value);
    return DateTime.tryParse(value.toString());
  }
}
