/**
 * Restaurant Recommendation Service
 * 
 * Provides personalized restaurant recommendations based on:
 * - User's current location (distance calculation using Haversine formula)
 * - User preferences (cuisine, ambience, budget, features)
 * - Restaurant ratings
 */

const { db } = require("../utils/firestore");
const Restaurant = require("../models/Restaurant");
const { getUserPreference } = require("../db/userPreference.query");

// Scoring weights for recommendation algorithm
const WEIGHTS = {
  distance: 0.25,      // 25% - proximity importance
  cuisine: 0.20,       // 20% - cuisine match
  ambience: 0.15,      // 15% - ambience match
  budget: 0.15,        // 15% - budget match
  rating: 0.15,        // 15% - restaurant rating
  features: 0.10,      // 10% - feature matches
};

/**
 * Calculate distance between two coordinates using Haversine formula
 * @param {number} lat1 - Latitude of point 1
 * @param {number} lon1 - Longitude of point 1
 * @param {number} lat2 - Latitude of point 2
 * @param {number} lon2 - Longitude of point 2
 * @returns {number} Distance in kilometers
 */
function calculateDistance(lat1, lon1, lat2, lon2) {
  const R = 6371; // Earth's radius in kilometers
  const dLat = toRadians(lat2 - lat1);
  const dLon = toRadians(lon2 - lon1);
  
  const a = 
    Math.sin(dLat / 2) * Math.sin(dLat / 2) +
    Math.cos(toRadians(lat1)) * Math.cos(toRadians(lat2)) *
    Math.sin(dLon / 2) * Math.sin(dLon / 2);
  
  const c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
  
  return R * c;
}

function toRadians(degrees) {
  return degrees * (Math.PI / 180);
}

/**
 * Calculate distance score (closer = higher score)
 * @param {number} distance - Distance in km
 * @param {number} maxDistance - User's max preferred distance
 * @returns {number} Score between 0 and 1
 */
function calculateDistanceScore(distance, maxDistance) {
  if (distance > maxDistance) {
    return 0;
  }
  // Linear decay: closer restaurants get higher scores
  return 1 - (distance / maxDistance);
}

/**
 * Calculate cuisine match score
 * @param {string} restaurantCuisine - Restaurant's cuisine type
 * @param {string[]} preferredCuisines - User's preferred cuisines
 * @returns {number} Score between 0 and 1
 */
function calculateCuisineScore(restaurantCuisine, preferredCuisines) {
  if (!preferredCuisines || preferredCuisines.length === 0) {
    return 0.5; // Neutral score if no preference
  }
  return preferredCuisines.includes(restaurantCuisine) ? 1 : 0;
}

/**
 * Calculate ambience match score
 * @param {string} restaurantAmbience - Restaurant's ambience
 * @param {string[]} preferredAmbience - User's preferred ambience types
 * @returns {number} Score between 0 and 1
 */
function calculateAmbienceScore(restaurantAmbience, preferredAmbience) {
  if (!preferredAmbience || preferredAmbience.length === 0) {
    return 0.5; // Neutral score if no preference
  }
  return preferredAmbience.includes(restaurantAmbience) ? 1 : 0;
}

/**
 * Calculate budget match score
 * @param {string} restaurantPriceTier - Restaurant's price tier
 * @param {string} userBudgetTier - User's budget preference
 * @returns {number} Score between 0 and 1
 */
function calculateBudgetScore(restaurantPriceTier, userBudgetTier) {
  const tiers = ["low", "medium", "high"];
  const restaurantIndex = tiers.indexOf(restaurantPriceTier);
  const userIndex = tiers.indexOf(userBudgetTier);
  
  if (restaurantIndex === -1 || userIndex === -1) {
    return 0.5; // Neutral score for invalid data
  }
  
  const diff = Math.abs(restaurantIndex - userIndex);
  // Exact match = 1, one tier off = 0.5, two tiers off = 0
  return 1 - (diff * 0.5);
}

/**
 * Calculate rating score (normalized to 0-1)
 * @param {number} rating - Restaurant's average rating (0-5)
 * @returns {number} Score between 0 and 1
 */
function calculateRatingScore(rating) {
  return rating / 5;
}

/**
 * Calculate feature match score
 * @param {string[]} restaurantFeatures - Restaurant's features
 * @param {string[]} preferredFeatures - User's preferred features
 * @returns {number} Score between 0 and 1
 */
function calculateFeatureScore(restaurantFeatures, preferredFeatures) {
  if (!preferredFeatures || preferredFeatures.length === 0) {
    return 0.5; // Neutral score if no preference
  }
  if (!restaurantFeatures || restaurantFeatures.length === 0) {
    return 0;
  }
  
  const matches = preferredFeatures.filter(f => restaurantFeatures.includes(f)).length;
  return matches / preferredFeatures.length;
}

/**
 * Calculate overall recommendation score
 * @param {Object} restaurant - Restaurant data
 * @param {Object} userPreference - User preference data
 * @param {Object} userLocation - Current user location { latitude, longitude }
 * @returns {Object} Restaurant with score and breakdown
 */
function calculateRecommendationScore(restaurant, userPreference, userLocation) {
  const scores = {
    distance: 0,
    cuisine: 0,
    ambience: 0,
    budget: 0,
    rating: 0,
    features: 0,
  };
  
  let distanceKm = null;
  
  // Distance score
  if (userLocation && restaurant.latitude && restaurant.longitude) {
    distanceKm = calculateDistance(
      userLocation.latitude,
      userLocation.longitude,
      restaurant.latitude,
      restaurant.longitude
    );
    scores.distance = calculateDistanceScore(distanceKm, userPreference?.maxDistance || 10);
  } else {
    scores.distance = 0.5; // Neutral if location not available
  }
  
  // Preference scores
  scores.cuisine = calculateCuisineScore(
    restaurant.cuisineType,
    userPreference?.preferredCuisines
  );
  
  scores.ambience = calculateAmbienceScore(
    restaurant.ambience,
    userPreference?.preferredAmbience
  );
  
  scores.budget = calculateBudgetScore(
    restaurant.priceTier,
    userPreference?.budgetTier
  );
  
  scores.rating = calculateRatingScore(restaurant.avgRating || 0);
  
  scores.features = calculateFeatureScore(
    restaurant.features,
    userPreference?.favoriteFeatures
  );
  
  // Calculate weighted total score
  const totalScore = 
    scores.distance * WEIGHTS.distance +
    scores.cuisine * WEIGHTS.cuisine +
    scores.ambience * WEIGHTS.ambience +
    scores.budget * WEIGHTS.budget +
    scores.rating * WEIGHTS.rating +
    scores.features * WEIGHTS.features;
  
  return {
    ...restaurant,
    recommendationScore: Math.round(totalScore * 100) / 100,
    scoreBreakdown: scores,
    distanceKm: distanceKm ? Math.round(distanceKm * 10) / 10 : null,
  };
}

/**
 * Get personalized restaurant recommendations
 * @param {string} userId - Firebase Auth UID
 * @param {Object} currentLocation - { latitude, longitude }
 * @param {Object} options - Additional options
 * @returns {Promise<Array>} Sorted list of recommended restaurants
 */
async function getRecommendations(userId, currentLocation, options = {}) {
  const {
    limit = 10,
    minRating = 0,
    cuisineFilter = null,
    ambienceFilter = null,
    priceTierFilter = null,
  } = options;
  
  // Get user preferences
  const userPreference = await getUserPreference(userId);
  
  // Build restaurant query
  let query = db.collection(Restaurant.COLLECTION_NAME);
  
  if (minRating > 0) {
    query = query.where("avgRating", ">=", minRating);
  }
  if (cuisineFilter) {
    query = query.where("cuisineType", "==", cuisineFilter);
  }
  if (ambienceFilter) {
    query = query.where("ambience", "==", ambienceFilter);
  }
  if (priceTierFilter) {
    query = query.where("priceTier", "==", priceTierFilter);
  }
  
  const snapshot = await query.get();
  
  // Calculate scores for all restaurants
  const scoredRestaurants = snapshot.docs.map(doc => {
    const restaurant = { id: doc.id, ...doc.data() };
    return calculateRecommendationScore(restaurant, userPreference, currentLocation);
  });
  
  // Filter by max distance if location is provided
  let filteredRestaurants = scoredRestaurants;
  if (currentLocation && userPreference?.maxDistance) {
    filteredRestaurants = scoredRestaurants.filter(
      r => r.distanceKm === null || r.distanceKm <= userPreference.maxDistance
    );
  }
  
  // Sort by recommendation score (descending)
  filteredRestaurants.sort((a, b) => b.recommendationScore - a.recommendationScore);
  
  // Return top N restaurants
  return filteredRestaurants.slice(0, limit);
}

/**
 * Get nearby restaurants sorted by distance
 * @param {Object} location - { latitude, longitude }
 * @param {number} maxDistanceKm - Maximum distance in kilometers
 * @param {number} limit - Maximum number of results
 * @returns {Promise<Array>} Sorted list of nearby restaurants
 */
async function getNearbyRestaurants(location, maxDistanceKm = 5, limit = 20) {
  const snapshot = await db.collection(Restaurant.COLLECTION_NAME).get();
  
  const restaurantsWithDistance = snapshot.docs
    .map(doc => {
      const restaurant = { id: doc.id, ...doc.data() };
      
      if (!restaurant.latitude || !restaurant.longitude) {
        return null;
      }
      
      const distance = calculateDistance(
        location.latitude,
        location.longitude,
        restaurant.latitude,
        restaurant.longitude
      );
      
      return {
        ...restaurant,
        distanceKm: Math.round(distance * 10) / 10,
      };
    })
    .filter(r => r !== null && r.distanceKm <= maxDistanceKm);
  
  // Sort by distance (ascending)
  restaurantsWithDistance.sort((a, b) => a.distanceKm - b.distanceKm);
  
  return restaurantsWithDistance.slice(0, limit);
}

/**
 * Get top-rated restaurants
 * @param {number} limit - Maximum number of results
 * @param {number} minRating - Minimum rating threshold
 * @returns {Promise<Array>} List of top-rated restaurants
 */
async function getTopRatedRestaurants(limit = 10, minRating = 4.0) {
  const snapshot = await db.collection(Restaurant.COLLECTION_NAME)
    .where("avgRating", ">=", minRating)
    .orderBy("avgRating", "desc")
    .limit(limit)
    .get();
  
  return snapshot.docs.map(doc => ({ id: doc.id, ...doc.data() }));
}

module.exports = {
  calculateDistance,
  calculateRecommendationScore,
  getRecommendations,
  getNearbyRestaurants,
  getTopRatedRestaurants,
  WEIGHTS,
};
