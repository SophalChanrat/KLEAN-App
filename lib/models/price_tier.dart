class PriceTier {
  final int? priceTierId;
  final int? restaurantId;
  final String title;
  final double dishMin;
  final double dishMax;
  final double drinkMin;
  final double drinkMax;
  final String? description;

  const PriceTier({
    this.priceTierId,
    this.restaurantId,
    required this.title,
    required this.dishMin,
    required this.dishMax,
    required this.drinkMin,
    required this.drinkMax,
    this.description,
  });

  factory PriceTier.fromMap(Map<String, dynamic> map) {
    return PriceTier(
      priceTierId: map['price_tier_id'] as int?,
      restaurantId: map['restaurant_id'] as int?,
      title: (map['title'] ?? '').toString(),
      dishMin: _parseDouble(map['dish_min']),
      dishMax: _parseDouble(map['dish_max']),
      drinkMin: _parseDouble(map['drink_min']),
      drinkMax: _parseDouble(map['drink_max']),
      description: map['description']?.toString(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'price_tier_id': priceTierId,
      'restaurant_id': restaurantId,
      'title': title,
      'dish_min': dishMin,
      'dish_max': dishMax,
      'drink_min': drinkMin,
      'drink_max': drinkMax,
      'description': description,
    };
  }

  static double _parseDouble(dynamic value) {
    if (value is num) {
      return value.toDouble();
    }
    return double.tryParse(value.toString()) ?? 0;
  }
}
