/**
 * Review Query Module
 * Handles Firestore queries for reviews subcollection
 */

const { db } = require("../utils/firestore");
const { getRestaurantByName } = require("./restaurant.query");

/**
 * Get reviews for a restaurant by restaurant ID
 * @param {string} restaurantId - Restaurant document ID
 * @param {number} limit - Maximum reviews to return
 * @returns {Promise<Array>} - Array of reviews
 */
const getReviewsByRestaurantId = async (restaurantId, limit = 10) => {
  try {
    const reviewsRef = db
      .collection("restaurants")
      .doc(restaurantId)
      .collection("reviews");

    // Try to order by rating or timestamp if available
    let snapshot;
    try {
      snapshot = await reviewsRef
        .orderBy("rating", "desc")
        .limit(limit)
        .get();
    } catch {
      // If ordering fails, get without ordering
      snapshot = await reviewsRef.limit(limit).get();
    }

    if (snapshot.empty) {
      return [];
    }

    return snapshot.docs.map((doc) => ({
      id: doc.id,
      ...doc.data(),
    }));
  } catch (error) {
    console.error("Error getting reviews by restaurant ID:", error);
    throw error;
  }
};

/**
 * Get reviews for a restaurant by restaurant name
 * @param {string} restaurantName - Restaurant name
 * @param {number} limit - Maximum reviews to return
 * @returns {Promise<Object>} - Object with restaurant info and reviews
 */
const getReviewsByRestaurantName = async (restaurantName, limit = 10) => {
  try {
    const restaurant = await getRestaurantByName(restaurantName);

    if (!restaurant) {
      return {
        found: false,
        restaurant: null,
        reviews: [],
        averageRating: null,
        message: `Could not find restaurant matching "${restaurantName}"`,
      };
    }

    const reviews = await getReviewsByRestaurantId(restaurant.id, limit);

    // Calculate average rating
    let averageRating = null;
    if (reviews.length > 0) {
      const totalRating = reviews.reduce((sum, r) => sum + (r.rating || 0), 0);
      averageRating = (totalRating / reviews.length).toFixed(1);
    }

    return {
      found: true,
      restaurant: {
        id: restaurant.id,
        name: restaurant.name,
        address: restaurant.address,
      },
      reviews,
      averageRating,
      totalReviews: reviews.length,
    };
  } catch (error) {
    console.error("Error getting reviews by restaurant name:", error);
    throw error;
  }
};

/**
 * Get top-rated restaurants based on reviews
 * @param {number} limit - Maximum restaurants to return
 * @returns {Promise<Array>} - Array of restaurants with average ratings
 */
const getTopRatedRestaurants = async (limit = 5) => {
  try {
    const restaurantsSnapshot = await db.collection("restaurants").get();
    const restaurantsWithRatings = [];

    for (const restaurantDoc of restaurantsSnapshot.docs) {
      const reviews = await getReviewsByRestaurantId(restaurantDoc.id, 50);

      if (reviews.length > 0) {
        const totalRating = reviews.reduce((sum, r) => sum + (r.rating || 0), 0);
        const averageRating = totalRating / reviews.length;

        restaurantsWithRatings.push({
          id: restaurantDoc.id,
          ...restaurantDoc.data(),
          averageRating: parseFloat(averageRating.toFixed(1)),
          reviewCount: reviews.length,
        });
      }
    }

    // Sort by average rating (descending)
    restaurantsWithRatings.sort((a, b) => b.averageRating - a.averageRating);

    return restaurantsWithRatings.slice(0, limit);
  } catch (error) {
    console.error("Error getting top-rated restaurants:", error);
    throw error;
  }
};

module.exports = {
  getReviewsByRestaurantId,
  getReviewsByRestaurantName,
  getTopRatedRestaurants,
};
