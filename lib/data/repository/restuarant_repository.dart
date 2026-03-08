import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:klean_app/models/menu.dart';
import 'package:klean_app/models/restaurant.dart';
import 'package:klean_app/models/review.dart';

class RestaurantRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ── Restaurants ──────────────────────────────────────────────────────────

  /// Fetch all restaurants.
  Future<List<Restaurant>> getRestaurants() async {
    final snapshot = await _firestore.collection('restaurants').get();
    return snapshot.docs
        .map((doc) => Restaurant.fromMap({...doc.data(), 'uid': doc.id}))
        .toList();
  }

  /// Fetch a single restaurant by its Firestore document ID.
  Future<Restaurant?> getRestaurantById(String id) async {
    final doc = await _firestore.collection('restaurants').doc(id).get();
    if (!doc.exists) return null;
    return Restaurant.fromMap({...doc.data()!, 'uid': doc.id});
  }

  /// Stream of all restaurants (real-time updates).
  Stream<List<Restaurant>> streamRestaurants() {
    return _firestore.collection('restaurants').snapshots().map(
          (snapshot) => snapshot.docs
              .map((doc) =>
                  Restaurant.fromMap({...doc.data(), 'uid': doc.id}))
              .toList(),
        );
  }
  Future<List<Restaurant>> getRestaurantsByCategory(String category) async {
    final snapshot = await _firestore
        .collection('restaurants')
        .where('category', isEqualTo: category)
        .get();
    return snapshot.docs
        .map((doc) => Restaurant.fromMap({...doc.data(), 'uid': doc.id}))
        .toList();
  }

  // ── Menus ─────────────────────────────────────────────────────────────────

  /// Fetch all menu items for a given restaurant.
  Future<List<Menu>> getMenuByRestaurant(String restaurantId) async {
    final snapshot = await _firestore
        .collection('restaurants')
        .doc(restaurantId)
        .collection('menus')
        .get();
    return snapshot.docs
        .map((doc) => Menu.fromMap({...doc.data(), 'menu_id': doc.id}))
        .toList();
  }

  /// Stream menu items for a given restaurant (real-time updates).
  Stream<List<Menu>> streamMenuByRestaurant(String restaurantId) {
    return _firestore
        .collection('restaurants')
        .doc(restaurantId)
        .collection('menus')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Menu.fromMap({...doc.data(), 'menu_id': doc.id}))
            .toList());
  }

  // ── Reviews ───────────────────────────────────────────────────────────────

  /// Fetch all reviews for a given restaurant.
  Future<List<Review>> getReviewsByRestaurant(String restaurantId) async {
    final snapshot = await _firestore
        .collection('restaurants')
        .doc(restaurantId)
        .collection('reviews')
        .orderBy('rating', descending: true)
        .get();
    return snapshot.docs
        .map((doc) => Review.fromMap({...doc.data(), 'review_id': doc.id}))
        .toList();
  }

  /// Stream reviews for a given restaurant (real-time updates).
  Stream<List<Review>> streamReviewsByRestaurant(String restaurantId) {
    return _firestore
        .collection('restaurants')
        .doc(restaurantId)
        .collection('reviews')
        .orderBy('rating', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) =>
                Review.fromMap({...doc.data(), 'review_id': doc.id}))
            .toList());
  }
}
