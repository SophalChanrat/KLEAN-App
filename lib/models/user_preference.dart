import 'package:cloud_firestore/cloud_firestore.dart';

class UserLocation {
  final double latitude;
  final double longitude;
  final String? address;

  const UserLocation({
    required this.latitude,
    required this.longitude,
    this.address,
  });

  factory UserLocation.fromMap(Map<String, dynamic> map) {
    return UserLocation(
      latitude: (map['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (map['longitude'] as num?)?.toDouble() ?? 0.0,
      address: map['address'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {'latitude': latitude, 'longitude': longitude, 'address': address};
  }
}

class UserPreference {
  final String? id;
  final String userId;
  final List<String> preferredCuisines;
  final List<String> preferredAmbience;
  final String budgetTier;
  final List<String> dietaryRestrictions;
  final List<String> favoriteFeatures;
  final double maxDistance;
  final UserLocation? location;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  static const List<String> budgetTiers = ['low', 'medium', 'high'];
  static const List<String> ambienceTypes = ['romantic', 'family', 'casual'];
  static const List<String> cuisineTypes = [
    'Japanese',
    'Italian',
    'Cambodian',
    'American',
    'Buffet',
    'Chinese',
    'Vietnamese',
    'Korean',
    'Indian',
    'French',
    'Mediterranean',
    'Mexican',
    'Seafood',
    'BBQ',
    'Vegetarian',
  ];
  static const List<String> dietaryRestrictionOptions = [
    'vegetarian',
    'vegan',
    'halal',
    'kosher',
    'gluten-free',
    'dairy-free',
    'nut-free',
    'seafood-free',
  ];
  static const List<String> featureOptions = [
    'wifi',
    'parking',
    'privateRoom',
    'outdoor',
    'liveMusic',
    'petFriendly',
    'wheelchairAccessible',
    'delivery',
    'takeaway',
    'reservation',
    'creditCard',
    'airConditioning',
  ];

  const UserPreference({
    this.id,
    required this.userId,
    this.preferredCuisines = const [],
    this.preferredAmbience = const [],
    this.budgetTier = 'medium',
    this.dietaryRestrictions = const [],
    this.favoriteFeatures = const [],
    this.maxDistance = 10.0,
    this.location,
    this.createdAt,
    this.updatedAt,
  });

  factory UserPreference.fromMap(Map<String, dynamic> map, {String? id}) {
    return UserPreference(
      id: id,
      userId: map['userId'] as String? ?? '',
      preferredCuisines: List<String>.from(
        map['preferredCuisines'] as Iterable? ?? const [],
      ),
      preferredAmbience: List<String>.from(
        map['preferredAmbience'] as Iterable? ?? const [],
      ),
      budgetTier: map['budgetTier'] as String? ?? 'medium',
      dietaryRestrictions: List<String>.from(
        map['dietaryRestrictions'] as Iterable? ?? const [],
      ),
      favoriteFeatures: List<String>.from(
        map['favoriteFeatures'] as Iterable? ?? const [],
      ),
      maxDistance: (map['maxDistance'] as num?)?.toDouble() ?? 10.0,
      location: map['location'] != null
          ? UserLocation.fromMap(map['location'] as Map<String, dynamic>)
          : null,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate(),
    );
  }

  factory UserPreference.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>?;
    if (data == null) {
      return UserPreference(userId: doc.id);
    }
    return UserPreference.fromMap(data, id: doc.id);
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'preferredCuisines': preferredCuisines,
      'preferredAmbience': preferredAmbience,
      'budgetTier': budgetTier,
      'dietaryRestrictions': dietaryRestrictions,
      'favoriteFeatures': favoriteFeatures,
      'maxDistance': maxDistance,
      'location': location?.toMap(),
      'createdAt': createdAt != null
          ? Timestamp.fromDate(createdAt!)
          : FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  UserPreference copyWith({
    String? id,
    String? userId,
    List<String>? preferredCuisines,
    List<String>? preferredAmbience,
    String? budgetTier,
    List<String>? dietaryRestrictions,
    List<String>? favoriteFeatures,
    double? maxDistance,
    UserLocation? location,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserPreference(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      preferredCuisines: preferredCuisines ?? this.preferredCuisines,
      preferredAmbience: preferredAmbience ?? this.preferredAmbience,
      budgetTier: budgetTier ?? this.budgetTier,
      dietaryRestrictions: dietaryRestrictions ?? this.dietaryRestrictions,
      favoriteFeatures: favoriteFeatures ?? this.favoriteFeatures,
      maxDistance: maxDistance ?? this.maxDistance,
      location: location ?? this.location,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
