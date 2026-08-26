import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:klean_app/models/restaurant.dart';
import 'package:klean_app/models/user_preference.dart';

/// Service for restaurant recommendations and user preferences.
class RecommendationService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static const String _userPreferenceDocId = 'profile';
  static const String _embeddedPreferenceField = 'userPreference';

  bool _userPreferenceSubcollectionBlocked = false;
  bool _legacyUserPreferenceSubcollectionBlocked = false;

  static const String _defaultBaseUrl =
      'https://us-central1-klean-ba62e.cloudfunctions.net/api';

  static String _normalizePath(String base, String suffix) {
    final normalizedBase = base.endsWith('/')
        ? base.substring(0, base.length - 1)
        : base;
    final normalizedSuffix = suffix.startsWith('/') ? suffix : '/$suffix';
    return '$normalizedBase$normalizedSuffix';
  }

  static String _expandEnvTemplate(String? value) {
    if (value == null) return '';
    final apiBase = (dotenv.env['API_BASE_URL'] ?? '').trim();
    return value.replaceAll(r'${API_BASE_URL}', apiBase);
  }

  static String get _apiBaseUrl {
    final envBase = (dotenv.env['API_BASE_URL'] ?? '').trim();
    if (envBase.isNotEmpty) return envBase;
    return _defaultBaseUrl;
  }

  static String get _recommendationsEndpoint {
    final explicit = _expandEnvTemplate(
      dotenv.env['RECOMMENDATIONS_ENDPOINT'],
    ).trim();
    if (explicit.isNotEmpty) return explicit;
    return _normalizePath(_apiBaseUrl, '/recommendations');
  }

  static String get _recommendationsNearbyEndpoint {
    final explicit = _expandEnvTemplate(
      dotenv.env['RECOMMENDATIONS_NEARBY_ENDPOINT'],
    ).trim();
    if (explicit.isNotEmpty) return explicit;
    return _normalizePath(_apiBaseUrl, '/recommendations/nearby');
  }

  static String get _recommendationsTopRatedEndpoint {
    final explicit = _expandEnvTemplate(
      dotenv.env['RECOMMENDATIONS_TOP_RATED_ENDPOINT'],
    ).trim();
    if (explicit.isNotEmpty) return explicit;
    return _normalizePath(_apiBaseUrl, '/recommendations/top-rated');
  }

  /// Get personalized recommendations from backend.
  Future<List<Map<String, dynamic>>> getRecommendations({
    required String userId,
    double? latitude,
    double? longitude,
    int limit = 10,
    double? minRating,
    String? cuisine,
    String? ambience,
    String? priceTier,
  }) async {
    // Force local matching to bypass backend endpoint issues
    return _getLocalRecommendations(userId, latitude, longitude, limit);
  }

  /// Get nearby restaurants from backend.
  Future<List<Map<String, dynamic>>> getNearbyRestaurants({
    required double latitude,
    required double longitude,
    double maxDistance = 5,
    int limit = 20,
  }) async {
    final queryParams = {
      'lat': latitude.toString(),
      'lng': longitude.toString(),
      'maxDistance': maxDistance.toString(),
      'limit': limit.toString(),
    };

    final uri = Uri.parse(
      _recommendationsNearbyEndpoint,
    ).replace(queryParameters: queryParams);

    try {
      final response = await http.get(uri);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return List<Map<String, dynamic>>.from(data['data'] ?? []);
      }

      throw Exception('Failed to get nearby restaurants: ${response.body}');
    } catch (_) {
      return _getNearbyLocal(latitude, longitude, maxDistance, limit);
    }
  }

  /// Get top-rated restaurants from backend.
  Future<List<Map<String, dynamic>>> getTopRatedRestaurants({
    int limit = 10,
    double minRating = 4.0,
  }) async {
    final queryParams = {
      'limit': limit.toString(),
      'minRating': minRating.toString(),
    };

    final uri = Uri.parse(
      _recommendationsTopRatedEndpoint,
    ).replace(queryParameters: queryParams);

    try {
      final response = await http.get(uri);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return List<Map<String, dynamic>>.from(data['data'] ?? []);
      }

      throw Exception('Failed to get top-rated restaurants: ${response.body}');
    } catch (_) {
      return _getTopRatedLocal(limit, minRating);
    }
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
    } catch (_) {
      // Continue to compatibility fallback paths.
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
      print('Error getting user preferences: $e');
      return null;
    }
  }

  /// Save user preferences to Firestore.
  Future<void> saveUserPreference(UserPreference preference) async {
    try {
      final payload = _normalizedPreferencePayload(preference);
      await _setUserPreferenceData(preference.userId, payload);
    } catch (e) {
      print('Error saving user preferences: $e');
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
      print('Error updating user location: $e');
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

    print('Error deleting user preferences: $lastError');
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

      // Slightly randomize to avoid identical tie-breaks every time
      score += (DateTime.now().millisecond % 100) / 1000.0;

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
