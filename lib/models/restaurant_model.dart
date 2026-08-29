import 'dart:math' as math;

import 'package:cloud_firestore/cloud_firestore.dart';

class Restaurant {
  /// The Firestore document ID. Not a stored field — the document knows it,
  /// which is why [fromFirestore] is the only read path that can be trusted
  /// to set it. Empty only when a Restaurant was built from a loose map.
  final String id;

  /// The owner's auth UID: the `uid` field `firestore.rules:13` compares
  /// against `request.auth.uid`. Only [fromFirestore] can populate it — the
  /// repository used to overwrite the stored value with the document ID on
  /// every read, which is what made one field mean two things (H-1).
  final String? ownerUid;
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
  final String? cuisineType; // mapped from Firestore "category"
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
  final String? openingHours;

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

  const Restaurant({
    this.id = '',
    this.ownerUid,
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
    this.openingHours,
  });

  /// A row from the recommendation endpoints, which may nest the restaurant
  /// under `restaurant` — the only thing these rows need beyond [fromMap],
  /// which already resolves the id from all eleven keys they use. Outer keys
  /// win, matching what the two call sites this replaced both did.
  factory Restaurant.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? const <String, dynamic>{};
    return Restaurant.fromMap(
      data,
      id: doc.id,
      ownerUid: _asString(data['uid']),
    );
  }

  factory Restaurant.fromRow(Map<String, dynamic> row) {
    final nested = row['restaurant'];
    if (nested is! Map) return Restaurant.fromMap(row);

    return Restaurant.fromMap({
      ...nested.map((key, value) => MapEntry(key.toString(), value)),
      ...row,
    });
  }

  /// [id] and [ownerUid] come from the document, not the data, so a caller
  /// that has the snapshot should use [fromFirestore]. Without one, the id is
  /// guessed from the eleven keys the app has written over its life —
  /// migration-gated, see `scripts/migrate_restaurant_schema.js`.
  // TODO(item 18): collapse idKeys to `id` once that script has run.
  factory Restaurant.fromMap(
    Map<String, dynamic> map, {
    String? id,
    String? ownerUid,
  }) {
    final ambienceValues = _asStringList(map['ambience'] ?? map['ambitence']);
    final featureValues = _asStringList(map['features'] ?? map['amenities']);

    return Restaurant(
      id: id ?? _resolveLegacyId(map) ?? '',
      ownerUid: ownerUid,
      restaurantId: _asInt(map['restaurant_id'] ?? map['restaurantId']),
      ownerId: _asInt(map['owner_id'] ?? map['ownerId']),
      // Firestore uses "restaurantName"; fallback to "name" for older docs
      name:
          (map['restaurantName'] ?? map['restaurant_name'] ?? map['name'] ?? '')
              .toString(),
      address: (map['address'] ?? map['location'] ?? '').toString(),
      coverImageUrl: _asString(
        map['coverImageUrl'] ?? map['imageUrl'] ?? map['image_url'],
      ),
      googleMapLink: _asString(map['googleMapLink']),
      latitude: _asDouble(map['latitude']),
      longitude: _asDouble(map['longitude']),
      phone: (map['phone'] ?? '').toString(),
      contactInfo: _asString(map['contactInfo'] ?? map['email']),
      description: (map['description'] ?? '').toString(),
      ambience: ambienceValues.join(', '),
      // Firestore uses "category"; fallback to "cuisineType" for older docs
      cuisineType: _asString(map['category'] ?? map['cuisineType']),
      affordability: _asString(map['affordability']),
      spending: _asString(map['spending']),
      avgSetPrice: _asString(map['avgSetPrice']),
      offersFixedSets: _asBool(map['offersFixedSets']),
      targetCustomers: _asStringList(
        map['targetCustomers'] ?? map['dinerTypes'],
      ),
      features: featureValues,
      status: (map['status'] ?? 'open').toString(),
      avgRating: _asDouble(
        map['avgRating'] ??
            map['avg_rating'] ??
            map['averageRating'] ??
            map['average_rating'] ??
            map['rating'],
      ),
      priceTierId: _asInt(map['price_tier_id'] ?? map['priceTierId']),
      openHourId: _asInt(map['open_hour_id'] ?? map['openHourId']),
      openingHours: _asString(map['openingHours'] ?? map['opening_hours']),
    );
  }

  /// The canonical key for every field, and the target
  /// `scripts/migrate_restaurant_schema.js` normalises documents onto. It used
  /// to disagree with [fromMap] — writing `name` and `cuisineType` where the
  /// reader preferred `restaurantName` and `category` — which is the half of
  /// H-1 that made the pair non-round-trippable. Nothing in the app writes a
  /// restaurant yet, so there was nothing to arbitrate between them.
  Map<String, dynamic> toMap() {
    return {
      'uid': ownerUid,
      'restaurant_id': restaurantId,
      'owner_id': ownerId,
      'restaurantName': name,
      'address': address,
      'coverImageUrl': coverImageUrl,
      'googleMapLink': googleMapLink,
      'latitude': latitude,
      'longitude': longitude,
      'phone': phone,
      'contactInfo': contactInfo,
      'description': description,
      'ambience': ambience,
      'category': cuisineType,
      'affordability': affordability,
      'spending': spending,
      'avgSetPrice': avgSetPrice,
      'offersFixedSets': offersFixedSets,
      'targetCustomers': targetCustomers,
      'features': features,
      'status': status,
      'avgRating': avgRating,
      'price_tier_id': priceTierId,
      'open_hour_id': openHourId,
      'openingHours': openingHours,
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
        math.cos(_toRadians(latitude!)) *
            math.cos(_toRadians(lat)) *
            math.sin(dLng / 2) *
            math.sin(dLng / 2);

    final double c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));

    return earthRadius * c;
  }

  static double _toRadians(double degrees) => degrees * math.pi / 180;

  /// In priority order — every key the app has used for a document ID.
  ///
  /// `uid` is deliberately absent. The repository used to inject the document
  /// ID there on read, which is what made it ambiguous; now that it does not,
  /// the only `uid` in stored data is the owner's, and reading it as an ID is
  /// the H-1 bug itself. It is also what `toMap` writes, so leaving it in
  /// would make every toMap-then-fromMap set `id` to the owner's auth UID.
  static const List<String> idKeys = [
    'id',
    '_id',
    'doc_id',
    'docId',
    'document_id',
    'documentId',
    'restaurant_id',
    'restaurantId',
    'restaurant_uid',
    'restaurantUid',
  ];

  static String? _resolveLegacyId(Map<String, dynamic> map) {
    for (final key in idKeys) {
      final value = _asString(map[key])?.trim();
      if (value != null && value.isNotEmpty) return value;
    }
    return null;
  }

  static String? _asString(dynamic value) {
    if (value == null) return null;
    return value.toString();
  }

  static int? _asInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }

  static double? _asDouble(dynamic value) {
    if (value == null) return null;
    if (value is double) return value;
    if (value is num) return value.toDouble();
    if (value is String) {
      final trimmed = value.trim();
      if (trimmed.isEmpty) return null;

      final direct = double.tryParse(trimmed);
      if (direct != null) return direct;

      final normalized = trimmed.replaceAll(',', '.');
      final extracted = RegExp(r'-?\d+(\.\d+)?').firstMatch(normalized);
      if (extracted != null) {
        return double.tryParse(extracted.group(0)!);
      }
    }
    return null;
  }

  static bool _asBool(dynamic value) {
    if (value is bool) return value;
    if (value is String) return value.toLowerCase() == 'true';
    return false;
  }

  static List<String> _asStringList(dynamic value) {
    if (value is List) {
      return value.map((item) => item.toString()).toList();
    }
    if (value is String && value.trim().isNotEmpty) {
      return [value.trim()];
    }
    return const [];
  }
}
