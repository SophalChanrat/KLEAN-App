import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:klean_app/core/config/api_config.dart';
import 'package:klean_app/core/errors/app_exception.dart';
import 'package:klean_app/core/logging/app_log.dart';
import 'package:klean_app/core/network/api_client.dart';
import 'package:klean_app/models/restaurant_model.dart';
import 'package:klean_app/models/user_preference_model.dart';

/// Service for restaurant recommendations and user preferences.
class RecommendationService {
  RecommendationService({ApiClient? client, FirebaseFirestore? firestore})
    : _client = client ?? ApiClient(),
      _firestore = firestore ?? FirebaseFirestore.instance;

  final ApiClient _client;
  final FirebaseFirestore _firestore;

  static const String _userPreferenceDocId = 'profile';
  static const String _embeddedPreferenceField = 'userPreference';

  bool _userPreferenceSubcollectionBlocked = false;
  bool _legacyUserPreferenceSubcollectionBlocked = false;

  /// Scores restaurants on-device against the user's saved preferences.
  ///
  /// The `/recommendations` backend endpoint is deliberately not called — it
  /// was bypassed before this migration and re-enabling it is a separate
  /// change that needs the backend verified first. The parameters this honours
  /// are the only ones it accepts; the previous signature also took minRating,
  /// cuisine, ambience and priceTier and silently discarded all four.
  Future<List<Map<String, dynamic>>> getRecommendations({
    required String userId,
    double? latitude,
    double? longitude,
    int limit = 10,
  }) => _getLocalRecommendations(userId, latitude, longitude, limit);

  Future<List<Map<String, dynamic>>> getNearbyRestaurants({
    required double latitude,
    required double longitude,
    double maxDistance = 5,
    int limit = 20,
  }) async {
    try {
      final data = await _client.getJson(
        ApiConfig.nearbyPath,
        queryParameters: {
          'lat': latitude,
          'lng': longitude,
          'maxDistance': maxDistance,
          'limit': limit,
        },
      );
      return _asRows(data['data']);
    } on AppException catch (e) {
      AppLog.d('nearby endpoint unavailable, scoring locally', e);
      return _getNearbyLocal(latitude, longitude, maxDistance, limit);
    }
  }

  Future<List<Map<String, dynamic>>> getTopRatedRestaurants({
    int limit = 10,
    double minRating = 4.0,
  }) async {
    try {
      final data = await _client.getJson(
        ApiConfig.topRatedPath,
        queryParameters: {'limit': limit, 'minRating': minRating},
      );
      return _asRows(data['data']);
    } on AppException catch (e) {
      AppLog.d('top-rated endpoint unavailable, scoring locally', e);
      return _getTopRatedLocal(limit, minRating);
    }
  }

  static List<Map<String, dynamic>> _asRows(Object? value) {
    if (value is! List) return const [];
    return value
        .whereType<Map<Object?, Object?>>()
        .map((row) => row.map((k, v) => MapEntry(k.toString(), v)))
        .toList();
  }

  // ============================================
  // User Preferences (Direct Firestore)
  // ============================================

  DocumentReference<Map<String, dynamic>> _userPreferenceDoc(String userId) {
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('user_preference')
        .doc(_userPreferenceDocId);
  }

  DocumentReference<Map<String, dynamic>> _legacyUserPreferenceDoc(
    String userId,
  ) {
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('user_preferences')
        .doc(_userPreferenceDocId);
  }

  DocumentReference<Map<String, dynamic>> _userDoc(String userId) {
    return _firestore.collection('users').doc(userId);
  }

  Map<String, dynamic> _normalizedPreferencePayload(UserPreference preference) {
    final payload = Map<String, dynamic>.from(preference.toMap());
    payload.removeWhere((_, value) => value == null);
    return payload;
  }

  Map<String, dynamic>? _asStringDynamicMap(dynamic value) {
    if (value is Map<String, dynamic>) {
      return value;
    }

    if (value is Map) {
      return value.map((key, item) => MapEntry(key.toString(), item));
    }

    return null;
  }

  bool _isPermissionDenied(Object error) {
    return error is FirebaseException && error.code == 'permission-denied';
  }

  Future<Map<String, dynamic>?> _readUserPreferenceData(String userId) async {
    try {
      final userDoc = await _userDoc(userId).get();
      final userData = userDoc.data();
      if (userData != null) {
        final embedded = _asStringDynamicMap(
          userData[_embeddedPreferenceField] ??
              userData['preferences'] ??
              userData['preference'],
        );
        if (embedded != null) {
          return embedded;
        }
      }
    } catch (e) {
      AppLog.d('embedded preference read failed, trying subcollections', e);
    }

    if (!_userPreferenceSubcollectionBlocked) {
      try {
        final doc = await _userPreferenceDoc(userId).get();
        final data = doc.data();
        if (doc.exists && data != null) {
          return data;
        }
      } catch (error) {
        if (_isPermissionDenied(error)) {
          _userPreferenceSubcollectionBlocked = true;
        }
      }
    }

    if (!_legacyUserPreferenceSubcollectionBlocked) {
      try {
        final legacyDoc = await _legacyUserPreferenceDoc(userId).get();
        final data = legacyDoc.data();
        if (legacyDoc.exists && data != null) {
          return data;
        }
      } catch (error) {
        if (_isPermissionDenied(error)) {
          _legacyUserPreferenceSubcollectionBlocked = true;
        }
      }
    }

    return null;
  }

  Future<void> _setUserPreferenceData(
    String userId,
    Map<String, dynamic> payload,
  ) async {
    Object? lastError;

    try {
      await _userDoc(userId).set({
        _embeddedPreferenceField: payload,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      return;
    } catch (error) {
      lastError = error;
    }

    if (!_userPreferenceSubcollectionBlocked) {
      try {
        await _userPreferenceDoc(userId).set(payload, SetOptions(merge: true));
        return;
      } catch (error) {
        lastError = error;
        if (_isPermissionDenied(error)) {
          _userPreferenceSubcollectionBlocked = true;
        }
      }
    }

    if (!_legacyUserPreferenceSubcollectionBlocked) {
      try {
        await _legacyUserPreferenceDoc(
          userId,
        ).set(payload, SetOptions(merge: true));
        return;
      } catch (error) {
        lastError = error;
        if (_isPermissionDenied(error)) {
          _legacyUserPreferenceSubcollectionBlocked = true;
        }
      }
    }

    throw Exception('Unable to persist user preferences: $lastError');
  }

  /// Get user preferences from Firestore.
  Future<UserPreference?> getUserPreference(String userId) async {
    try {
      final data = await _readUserPreferenceData(userId);
      if (data == null) return null;

      return UserPreference.fromMap(data, id: userId).copyWith(userId: userId);
    } catch (e) {
      AppLog.w('failed to read user preferences', e);
      return null;
    }
  }

  /// Save user preferences to Firestore.
  Future<void> saveUserPreference(UserPreference preference) async {
    try {
      final payload = _normalizedPreferencePayload(preference);
      await _setUserPreferenceData(preference.userId, payload);
    } catch (e) {
      AppLog.w('failed to save user preferences', e);
      rethrow;
    }
  }

  /// Update user's current location.
  Future<void> updateUserLocation(
    String userId, {
    required double latitude,
    required double longitude,
    String? address,
  }) async {
    try {
      await _setUserPreferenceData(userId, {
        'location': {
          'latitude': latitude,
          'longitude': longitude,
          'address': address,
        },
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      AppLog.w('failed to update user location', e);
      rethrow;
    }
  }

  /// Delete user preferences.
  Future<void> deleteUserPreference(String userId) async {
    Object? lastError;

    try {
      await _userDoc(userId).set({
        _embeddedPreferenceField: FieldValue.delete(),
        'preferences': FieldValue.delete(),
        'preference': FieldValue.delete(),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      return;
    } catch (error) {
      lastError = error;
    }

    if (!_userPreferenceSubcollectionBlocked) {
      try {
        await _userPreferenceDoc(userId).delete();
        return;
      } catch (error) {
        lastError = error;
        if (_isPermissionDenied(error)) {
          _userPreferenceSubcollectionBlocked = true;
        }
      }
    }

    if (!_legacyUserPreferenceSubcollectionBlocked) {
      try {
        await _legacyUserPreferenceDoc(userId).delete();
        return;
      } catch (error) {
        lastError = error;
        if (_isPermissionDenied(error)) {
          _legacyUserPreferenceSubcollectionBlocked = true;
        }
      }
    }

    AppLog.w('failed to delete user preferences', lastError);
    throw Exception('Unable to delete user preferences: $lastError');
  }

  // ============================================
  // Local fallback methods (Direct Firestore)
  // ============================================

  Future<List<Map<String, dynamic>>> _getLocalRecommendations(
    String userId,
    double? latitude,
    double? longitude,
    int limit,
  ) async {
    final preference = await getUserPreference(userId);
    final snapshot = await _firestore.collection('restaurants').get();

    final scored = <Map<String, dynamic>>[];

    for (final doc in snapshot.docs) {
      final baseMap = <String, dynamic>{
        ...doc.data(),
        'id': doc.id,
        'uid': doc.id,
      };
      final restaurant = Restaurant.fromMap(baseMap);

      double score = 0;

      final rating = restaurant.avgRating ?? 0.0;
      score += (rating / 5.0) * 0.2; // Reduced rating baseline weight

      if (preference != null) {
        final cuisines = preference.preferredCuisines
            .map((value) => value.toLowerCase().trim())
            .where((value) => value.isNotEmpty)
            .toSet();

        final restaurantCuisine = (restaurant.cuisineType ?? '')
            .toLowerCase()
            .trim();
        if (restaurantCuisine.isNotEmpty &&
            cuisines.contains(restaurantCuisine)) {
          score += 2.0; // Strong preference match
        } else if (restaurantCuisine.isNotEmpty &&
            cuisines.any(
              (c) =>
                  restaurantCuisine.contains(c) ||
                  c.contains(restaurantCuisine),
            )) {
          score += 1.5; // Partial cuisine match
        }

        final ambienceNeedles = preference.preferredAmbience
            .map((value) => value.toLowerCase().trim())
            .where((value) => value.isNotEmpty)
            .toList(growable: false);
        final restaurantAmbience = restaurant.ambience.toLowerCase();
        if (ambienceNeedles.any(
          (needle) => restaurantAmbience.contains(needle),
        )) {
          score += 1.5; // Strong preference match
        }

        if (latitude != null && longitude != null) {
          final distance = restaurant.distanceTo(latitude, longitude);
          if (distance != null) {
            final maxDistance = preference.maxDistance > 0
                ? preference.maxDistance
                : 10.0;
            final proximity = (1 - (distance / maxDistance)).clamp(0.0, 1.0);
            score += proximity * 0.5;
          }
        }
      }

      // Breaks ties without reordering genuinely different scores. Seeded on
      // the doc id so a given user sees a stable order, not a reshuffle on
      // every rebuild — DateTime.now().millisecond, used before, was constant
      // within a loop iteration and so added nothing.
      score += (doc.id.hashCode.abs() % 100) / 10000.0;

      scored.add({...baseMap, 'score': score});
    }

    scored.sort(
      (a, b) =>
          ((b['score'] as num?) ?? 0).compareTo(((a['score'] as num?) ?? 0)),
    );

    if (limit <= 0 || scored.length <= limit) {
      return scored;
    }
    return scored.take(limit).toList(growable: false);
  }

  Future<List<Map<String, dynamic>>> _getNearbyLocal(
    double latitude,
    double longitude,
    double maxDistance,
    int limit,
  ) async {
    final snapshot = await _firestore.collection('restaurants').get();
    final nearby = <Map<String, dynamic>>[];

    for (final doc in snapshot.docs) {
      final baseMap = <String, dynamic>{
        ...doc.data(),
        'id': doc.id,
        'uid': doc.id,
      };
      final restaurant = Restaurant.fromMap(baseMap);
      final distance = restaurant.distanceTo(latitude, longitude);
      if (distance == null || distance > maxDistance) {
        continue;
      }

      nearby.add({
        ...baseMap,
        'distance': double.parse(distance.toStringAsFixed(2)),
      });
    }

    nearby.sort(
      (a, b) => ((a['distance'] as num?) ?? 0).compareTo(
        ((b['distance'] as num?) ?? 0),
      ),
    );

    if (limit <= 0 || nearby.length <= limit) {
      return nearby;
    }
    return nearby.take(limit).toList(growable: false);
  }

  Future<List<Map<String, dynamic>>> _getTopRatedLocal(
    int limit,
    double minRating,
  ) async {
    final snapshot = await _firestore.collection('restaurants').get();
    final topRated = <Map<String, dynamic>>[];

    for (final doc in snapshot.docs) {
      final baseMap = <String, dynamic>{
        ...doc.data(),
        'id': doc.id,
        'uid': doc.id,
      };
      final restaurant = Restaurant.fromMap(baseMap);
      final rating = restaurant.avgRating ?? 0.0;
      if (rating < minRating) {
        continue;
      }

      topRated.add({...baseMap, 'avgRating': rating});
    }

    topRated.sort(
      (a, b) => ((b['avgRating'] as num?) ?? 0).compareTo(
        ((a['avgRating'] as num?) ?? 0),
      ),
    );

    if (limit <= 0 || topRated.length <= limit) {
      return topRated;
    }
    return topRated.take(limit).toList(growable: false);
  }
}
