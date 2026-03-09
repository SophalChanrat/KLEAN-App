import 'dart:math' as math;

class Restaurant {
	final String? uid;          // Firestore owner uid / doc reference
	final int? restaurantId;
	final int? ownerId;
	final String name;
	final String address;
	final String? coverImageUrl;
	final String? googleMapLink;
	final double? latitude;
	final double? longitude;
	final String phone;
	final String? contactInfo;
	final String description;
	final String ambience;
	final String? cuisineType;   // mapped from Firestore "category"
	final String? affordability;
	final String? spending;
	final String? avgSetPrice;
	final bool offersFixedSets;
	final List<String> targetCustomers;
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
		this.uid,
		this.restaurantId,
		this.ownerId,
		required this.name,
		required this.address,
		this.coverImageUrl,
		this.googleMapLink,
		this.latitude,
		this.longitude,
		required this.phone,
		this.contactInfo,
		this.description = '',
		this.ambience = '',
		this.cuisineType,
		this.affordability,
		this.spending,
		this.avgSetPrice,
		this.offersFixedSets = false,
		this.targetCustomers = const [],
		this.features = const [],
		this.status = 'open',
		this.avgRating,
		this.priceTierId,
		this.openHourId,
	});

	factory Restaurant.fromMap(Map<String, dynamic> map) {
		return Restaurant(
			uid: map['uid'] as String?,
			restaurantId: map['restaurant_id'] as int?,
			ownerId: map['owner_id'] as int?,
			// Firestore uses "restaurantName"; fallback to "name" for older docs
			name: (map['restaurantName'] ?? map['name'] ?? '').toString(),
			address: (map['address'] ?? '').toString(),
			coverImageUrl: map['coverImageUrl'] as String?,
			googleMapLink: map['googleMapLink'] as String?,
			latitude: (map['latitude'] as num?)?.toDouble(),
			longitude: (map['longitude'] as num?)?.toDouble(),
			phone: (map['phone'] ?? '').toString(),
			contactInfo: map['contactInfo'] as String?,
			description: (map['description'] ?? '').toString(),
			ambience: (map['ambitence'] ?? map['ambience'] ?? '').toString(),
			// Firestore uses "category"; fallback to "cuisineType" for older docs
			cuisineType: (map['category'] ?? map['cuisineType']) as String?,
			affordability: map['affordability'] as String?,
			spending: map['spending'] as String?,
			avgSetPrice: map['avgSetPrice'] as String?,
			offersFixedSets: (map['offersFixedSets'] as bool?) ?? false,
			targetCustomers: List<String>.from(map['targetCustomers'] ?? []),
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
