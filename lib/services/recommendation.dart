import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:http/http.dart' as http;
import 'package:klean_app/models/restaurant.dart';
import 'package:klean_app/models/user_preference.dart';

/// Service for restaurant recommendations and user preferences
class RecommendationService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static const String _userPreferenceDocId = 'profile';

  // Update this with your Firebase Functions URL
  static const String _baseUrl =
      'https://us-central1-klean-ba62e.cloudfunctions.net/api';

  /// Get personalized recommendations from backend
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
    final queryParams = <String, String>{
      'userId': userId,
      'limit': limit.toString(),
    };

    if (latitude != null && longitude != null) {
      queryParams['lat'] = latitude.toString();
      queryParams['lng'] = longitude.toString();
    }
    if (minRating != null) queryParams['minRating'] = minRating.toString();
    if (cuisine != null) queryParams['cuisine'] = cuisine;
    if (ambience != null) queryParams['ambience'] = ambience;
    if (priceTier != null) queryParams['priceTier'] = priceTier;

    final uri = Uri.parse(
      '$_baseUrl/recommendations',
    ).replace(queryParameters: queryParams);

    try {
      final response = await http.get(uri);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return List<Map<String, dynamic>>.from(data['data'] ?? []);
      } else {
        throw Exception('Failed to get recommendations: ${response.body}');
      }
    } catch (e) {
      // Fallback to local recommendations if API fails
      return await _getLocalRecommendations(userId, latitude, longitude, limit);
    }
  }

  /// Get nearby restaurants from backend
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
      '$_baseUrl/recommendations/nearby',
    ).replace(queryParameters: queryParams);

    try {
      final response = await http.get(uri);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return List<Map<String, dynamic>>.from(data['data'] ?? []);
      } else {
        throw Exception('Failed to get nearby restaurants: ${response.body}');
      }
    } catch (e) {
      // Fallback to local query
      return await _getNearbyLocal(latitude, longitude, maxDistance, limit);
    }
  }

  /// Get top-rated restaurants
  Future<List<Map<String, dynamic>>> getTopRatedRestaurants({
    int limit = 10,
    double minRating = 4.0,
  }) async {
    final queryParams = {
      'limit': limit.toString(),
      'minRating': minRating.toString(),
    };

    final uri = Uri.parse(
      '$_baseUrl/recommendations/top-rated',
    ).replace(queryParameters: queryParams);

    try {
      final response = await http.get(uri);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return List<Map<String, dynamic>>.from(data['data'] ?? []);
      } else {
        throw Exception(
          'Failed to get top-rated restaurants: ${response.body}',
        );
      }
    } catch (e) {
      // Fallback to local query
      return await _getTopRatedLocal(limit, minRating);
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

  /// Get user preferences from Firestore
  Future<UserPreference?> getUserPreference(String userId) async {
    try {
      final doc = await _userPreferenceDoc(userId).get();

      if (!doc.exists) return null;

      return UserPreference.fromFirestore(doc);
    } catch (e) {
      print('Error getting user preferences: $e');
      return null;
    }
  }

  /// Save user preferences to Firestore
  Future<void> saveUserPreference(UserPreference preference) async {
    try {
      await _userPreferenceDoc(
        preference.userId,
      ).set(preference.toMap(), SetOptions(merge: true));
    } catch (e) {
      print('Error saving user preferences: $e');
      rethrow;
    }
  }

  /// Update user's current location
  Future<void> updateUserLocation(
    String userId, {
    required double latitude,
    required double longitude,
    String? address,
  }) async {
    try {
      await _userPreferenceDoc(userId).set({
        'location': {
          'latitude': latitude,
          'longitude': longitude,
          'address': address,
        },
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (e) {
      print('Error updating user location: $e');
      rethrow;
    }
  }

  /// Delete user preferences
  Future<void> deleteUserPreference(String userId) async {
    try {
      await _userPreferenceDoc(userId).delete();
    } catch (e) {
      print('Error deleting user preferences: $e');
      rethrow;
    }
  }

  // ============================================
  // Local Fallback Methods (Direct Firestore)
  // ============================================

  Future<List<Map<String, dynamic>>> _getLocalRecommendations(
    String userId,
    double? latitude,
    double? longitude,
    int limit,
  ) async {
    // Get user preferences
    final preference = await getUserPreference(userId);

    // Get all restaurants
    final snapshot = await _firestore.collection('restaurants').get();

    final restaurants = snapshot.docs.map((doc) {
      final data = doc.data();
      data['id'] = doc.id;

      // Calculate score
      double score = 0;

      // Rating score (0-1)
      final rating = (data['avgRating'] as num?)?.toDouble() ?? 0;
      score += (rating / 5) * 0.3;

      // Preference matching
      if (preference != null) {
        // Cuisine match
        if (preference.preferredCuisines.contains(data['cuisineType'])) {
          score += 0.25;
        }
        // Ambience match
        if (preference.preferredAmbience.contains(data['ambience'])) {
          score += 0.2;
        }
        // Budget match
        if (preference.budgetTier == data['priceTier']) {
          score += 0.15;
        }
      }

      // Distance score
      if (latitude != null &&
          longitude != null &&
          data['latitude'] != null &&
          data['longitude'] != null) {
        final restaurant = Restaurant.fromMap(data);
        final distance = restaurant.distanceTo(latitude, longitude);
        if (distance != null && distance <= (preference?.maxDistance ?? 10)) {
          score += (1 - (distance / (preference?.maxDistance ?? 10))) * 0.1;
          data['distanceKm'] = (distance * 10).round() / 10;
        }
      }

      data['recommendationScore'] = (score * 100).round() / 100;
      return data;
    }).toList();

    // Sort by score
    restaurants.sort(
      (a, b) => (b['recommendationScore'] as double).compareTo(
        a['recommendationScore'] as double,
      ),
    );

    return restaurants.take(limit).toList();
  }

  Future<List<Map<String, dynamic>>> _getNearbyLocal(
    double latitude,
    double longitude,
    double maxDistance,
    int limit,
  ) async {
    final snapshot = await _firestore.collection('restaurants').get();

    final restaurantsWithDistance = <Map<String, dynamic>>[];

    for (final doc in snapshot.docs) {
      final data = doc.data();
      data['id'] = doc.id;

      if (data['latitude'] != null && data['longitude'] != null) {
        final restaurant = Restaurant.fromMap(data);
        final distance = restaurant.distanceTo(latitude, longitude);

        if (distance != null && distance <= maxDistance) {
          data['distanceKm'] = (distance * 10).round() / 10;
          restaurantsWithDistance.add(data);
        }
      }
    }

    // Sort by distance
    restaurantsWithDistance.sort(
      (a, b) =>
          (a['distanceKm'] as double).compareTo(b['distanceKm'] as double),
    );

    return restaurantsWithDistance.take(limit).toList();
  }

  Future<List<Map<String, dynamic>>> _getTopRatedLocal(
    int limit,
    double minRating,
  ) async {
    final snapshot = await _firestore
        .collection('restaurants')
        .where('avgRating', isGreaterThanOrEqualTo: minRating)
        .orderBy('avgRating', descending: true)
        .limit(limit)
        .get();

    return snapshot.docs.map((doc) {
      final data = doc.data();
      data['id'] = doc.id;
      return data;
    }).toList();
  }
}
