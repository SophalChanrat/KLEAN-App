class Restaurant {
	final int? restaurantId;
	final int? ownerId;
	final String name;
	final String address;
	final String phone;
	final String description;
	final String ambience;
	final int? priceTierId;
	final int? openHourId;

	const Restaurant({
		this.restaurantId,
		this.ownerId,
		required this.name,
		required this.address,
		required this.phone,
		required this.description,
		required this.ambience,
		this.priceTierId,
		this.openHourId,
	});

	factory Restaurant.fromMap(Map<String, dynamic> map) {
		return Restaurant(
			restaurantId: map['restaurant_id'] as int?,
			ownerId: map['owner_id'] as int?,
			name: (map['name'] ?? '').toString(),
			address: (map['address'] ?? '').toString(),
			phone: (map['phone'] ?? '').toString(),
			description: (map['description'] ?? '').toString(),
			ambience: (map['ambitence'] ?? map['ambience'] ?? '').toString(),
			priceTierId: map['price_tier_id'] as int?,
			openHourId: map['open_hour_id'] as int?,
		);
	}

	Map<String, dynamic> toMap() {
		return {
			'restaurant_id': restaurantId,
			'owner_id': ownerId,
			'name': name,
			'address': address,
			'phone': phone,
			'description': description,
			'ambitence': ambience,
			'price_tier_id': priceTierId,
			'open_hour_id': openHourId,
		};
	}
}
