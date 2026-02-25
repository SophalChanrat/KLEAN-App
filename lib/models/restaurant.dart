import 'dart:math' as math;

class Restaurant {
	final int? restaurantId;
	final int? ownerId;
	final String name;
	final String address;
	final String? googleMapLink;
	final double? latitude;
	final double? longitude;
	final String phone;
	final String description;
	final String ambience;
	final String? cuisineType;
	final List<String> features;
	final String status;
	final double? avgRating;
	final int? priceTierId;
	final int? openHourId;

	static const List<String> featureOptions = [
		'wifi', 'parking', 'privateRoom', 'outdoor', 'liveMusic',
		'petFriendly', 'wheelchairAccessible', 'delivery', 'takeaway',
		'reservation', 'creditCard', 'airConditioning'
	];

	const Restaurant({
		this.restaurantId,
		this.ownerId,
		required this.name,
		required this.address,
		this.googleMapLink,
		this.latitude,
		this.longitude,
		required this.phone,
		required this.description,
		required this.ambience,
		this.cuisineType,
		this.features = const [],
		this.status = 'open',
		this.avgRating,
		this.priceTierId,
		this.openHourId,
	});

	factory Restaurant.fromMap(Map<String, dynamic> map) {
		return Restaurant(
			restaurantId: map['restaurant_id'] as int?,
			ownerId: map['owner_id'] as int?,
			name: (map['name'] ?? '').toString(),
			address: (map['address'] ?? '').toString(),
			googleMapLink: map['googleMapLink'] as String?,
			latitude: (map['latitude'] as num?)?.toDouble(),
			longitude: (map['longitude'] as num?)?.toDouble(),
			phone: (map['phone'] ?? '').toString(),
			description: (map['description'] ?? '').toString(),
			ambience: (map['ambitence'] ?? map['ambience'] ?? '').toString(),
			cuisineType: map['cuisineType'] as String?,
			features: List<String>.from(map['features'] ?? []),
			status: (map['status'] ?? 'open').toString(),
			avgRating: (map['avgRating'] as num?)?.toDouble(),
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
			'googleMapLink': googleMapLink,
			'latitude': latitude,
			'longitude': longitude,
			'phone': phone,
			'description': description,
			'ambience': ambience,
			'cuisineType': cuisineType,
			'features': features,
			'status': status,
			'avgRating': avgRating,
			'price_tier_id': priceTierId,
			'open_hour_id': openHourId,
		};
	}

	/// Calculate distance to a given location in kilometers using Haversine formula
	double? distanceTo(double lat, double lng) {
		if (latitude == null || longitude == null) return null;
		
		const double earthRadius = 6371; // km
		final double dLat = _toRadians(lat - latitude!);
		final double dLng = _toRadians(lng - longitude!);
		
		final double a = 
			math.sin(dLat / 2) * math.sin(dLat / 2) +
			math.cos(_toRadians(latitude!)) * math.cos(_toRadians(lat)) *
			math.sin(dLng / 2) * math.sin(dLng / 2);
		
		final double c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
		
		return earthRadius * c;
	}

	static double _toRadians(double degrees) => degrees * math.pi / 180;
}
