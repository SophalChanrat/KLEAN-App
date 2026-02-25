/**
 * Restaurant Query Module
 * Handles Firestore queries for restaurants collection
 */

const { db } = require("../utils/firestore");

const COLLECTION_NAME = "restaurants";

/**
 * Search restaurants by keyword and/or location
 * @param {Object} params - Search parameters
 * @param {string} params.keyword - Search keyword (cuisine, name)
 * @param {string} params.location - Location filter
 * @param {number} params.limit - Maximum results to return
 * @returns {Promise<Array>} - Array of restaurant documents
 */
const searchRestaurants = async ({ keyword, location, limit = 10 }) => {
  try {
    let query = db.collection(COLLECTION_NAME);

    // Get all restaurants and filter in memory for flexible search
    const snapshot = await query.limit(50).get();

    if (snapshot.empty) {
      return [];
    }

    let restaurants = snapshot.docs.map((doc) => ({
      id: doc.id,
      ...doc.data(),
    }));

    // Filter by keyword (search in name, description, ambience, cuisineType)
    if (keyword) {
      const keywordLower = keyword.toLowerCase();
      restaurants = restaurants.filter((r) => {
        const searchFields = [
          r.name,
          r.description,
          r.ambience,
          r.cuisineType,
        ].filter(Boolean);
        return searchFields.some((field) =>
          field.toLowerCase().includes(keywordLower)
        );
      });
    }

    // Filter by location
    if (location) {
      const locationLower = location.toLowerCase();
      restaurants = restaurants.filter((r) => {
        return r.address && r.address.toLowerCase().includes(locationLower);
      });
    }

    return restaurants.slice(0, limit);
  } catch (error) {
    console.error("Error searching restaurants:", error);
    throw error;
  }
};

/**
 * Get restaurant by name (fuzzy match)
 * @param {string} name - Restaurant name to search
 * @returns {Promise<Object|null>} - Restaurant document or null
 */
const getRestaurantByName = async (name) => {
  try {
    const snapshot = await db.collection(COLLECTION_NAME).get();

    if (snapshot.empty) {
      return null;
    }

    const nameLower = name.toLowerCase();
    const restaurant = snapshot.docs.find((doc) => {
      const data = doc.data();
      return data.name && data.name.toLowerCase().includes(nameLower);
    });

    if (restaurant) {
      return { id: restaurant.id, ...restaurant.data() };
    }

    return null;
  } catch (error) {
    console.error("Error getting restaurant by name:", error);
    throw error;
  }
};

/**
 * Get restaurant by ID
 * @param {string} restaurantId - Restaurant document ID
 * @returns {Promise<Object|null>} - Restaurant document or null
 */
const getRestaurantById = async (restaurantId) => {
  try {
    const doc = await db.collection(COLLECTION_NAME).doc(restaurantId).get();

    if (!doc.exists) {
      return null;
    }

    return { id: doc.id, ...doc.data() };
  } catch (error) {
    console.error("Error getting restaurant by ID:", error);
    throw error;
  }
};

/**
 * Get all restaurants
 * @param {number} limit - Maximum results
 * @returns {Promise<Array>} - Array of restaurants
 */
const getAllRestaurants = async (limit = 20) => {
  try {
    const snapshot = await db.collection(COLLECTION_NAME).limit(limit).get();

    return snapshot.docs.map((doc) => ({
      id: doc.id,
      ...doc.data(),
    }));
  } catch (error) {
    console.error("Error getting all restaurants:", error);
    throw error;
  }
};

/**
 * Get restaurants for recommendation based on criteria
 * @param {Object} criteria - Recommendation criteria
 * @returns {Promise<Array>} - Array of recommended restaurants
 */
const getRestaurantsForRecommendation = async ({ cuisine, ambience, priceTier, limit = 5 }) => {
  try {
    const snapshot = await db.collection(COLLECTION_NAME).get();

    if (snapshot.empty) {
      return [];
    }

    let restaurants = snapshot.docs.map((doc) => ({
      id: doc.id,
      ...doc.data(),
    }));

    // Filter by ambience
    if (ambience) {
      const ambienceLower = ambience.toLowerCase();
      restaurants = restaurants.filter((r) =>
        r.ambience && r.ambience.toLowerCase().includes(ambienceLower)
      );
    }

    // Filter by price tier
    if (priceTier) {
      const priceTierLower = priceTier.toLowerCase();
      restaurants = restaurants.filter((r) =>
        r.priceTier && r.priceTier.toLowerCase().includes(priceTierLower)
      );
    }

    // Filter by cuisine
    if (cuisine) {
      const cuisineLower = cuisine.toLowerCase();
      restaurants = restaurants.filter((r) => {
        const searchFields = [r.name, r.description, r.cuisineType].filter(Boolean);
        return searchFields.some((field) =>
          field.toLowerCase().includes(cuisineLower)
        );
      });
    }

    return restaurants.slice(0, limit);
  } catch (error) {
    console.error("Error getting recommendations:", error);
    throw error;
  }
};

module.exports = {
  searchRestaurants,
  getRestaurantByName,
  getRestaurantById,
  getAllRestaurants,
  getRestaurantsForRecommendation,
};
