/**
 * Promotion Query Module
 * Handles Firestore queries for promotions subcollection
 */

const { db } = require("../utils/firestore");
const { getRestaurantByName, getAllRestaurants } = require("./restaurant.query");

/**
 * Get promotions for a restaurant by restaurant ID
 * @param {string} restaurantId - Restaurant document ID
 * @param {boolean} activeOnly - Only return active promotions
 * @returns {Promise<Array>} - Array of promotions
 */
const getPromotionsByRestaurantId = async (restaurantId, activeOnly = true) => {
  try {
    let query = db
      .collection("restaurants")
      .doc(restaurantId)
      .collection("promotions");

    if (activeOnly) {
      query = query.where("status", "==", "active");
    }

    const snapshot = await query.get();

    if (snapshot.empty) {
      return [];
    }

    const now = new Date();

    return snapshot.docs
      .map((doc) => ({
        id: doc.id,
        ...doc.data(),
      }))
      .filter((promo) => {
        // Additional date validation
        if (activeOnly && promo.end_date) {
          const endDate = promo.end_date.toDate
            ? promo.end_date.toDate()
            : new Date(promo.end_date);
          return endDate >= now;
        }
        return true;
      });
  } catch (error) {
    console.error("Error getting promotions by restaurant ID:", error);
    throw error;
  }
};

/**
 * Get promotions for a restaurant by restaurant name
 * @param {string} restaurantName - Restaurant name
 * @returns {Promise<Object>} - Object with restaurant info and promotions
 */
const getPromotionsByRestaurantName = async (restaurantName) => {
  try {
    const restaurant = await getRestaurantByName(restaurantName);

    if (!restaurant) {
      return {
        found: false,
        restaurant: null,
        promotions: [],
        message: `Could not find restaurant matching "${restaurantName}"`,
      };
    }

    const promotions = await getPromotionsByRestaurantId(restaurant.id);

    return {
      found: true,
      restaurant: {
        id: restaurant.id,
        name: restaurant.name,
      },
      promotions,
    };
  } catch (error) {
    console.error("Error getting promotions by restaurant name:", error);
    throw error;
  }
};

/**
 * Get all active promotions across all restaurants
 * @param {number} limit - Maximum results
 * @returns {Promise<Array>} - Array of promotions with restaurant info
 */
const getAllActivePromotions = async (limit = 20) => {
  try {
    const restaurants = await getAllRestaurants(50);
    const allPromotions = [];

    for (const restaurant of restaurants) {
      const promotions = await getPromotionsByRestaurantId(restaurant.id, true);

      for (const promo of promotions) {
        allPromotions.push({
          ...promo,
          restaurant: {
            id: restaurant.id,
            name: restaurant.name,
            address: restaurant.address,
          },
        });
      }

      if (allPromotions.length >= limit) break;
    }

    return allPromotions.slice(0, limit);
  } catch (error) {
    console.error("Error getting all active promotions:", error);
    throw error;
  }
};

module.exports = {
  getPromotionsByRestaurantId,
  getPromotionsByRestaurantName,
  getAllActivePromotions,
};
