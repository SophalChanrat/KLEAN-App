/**
 * Recommendation API Routes
 * 
 * Endpoints for restaurant recommendations and user preferences
 */

const express = require("express");
const router = express.Router();
const {
  getRecommendations,
  getNearbyRestaurants,
  getTopRatedRestaurants,
} = require("../services/recommendation.service");
const {
  upsertUserPreference,
  getUserPreference,
  deleteUserPreference,
  updateUserLocation,
} = require("../db/userPreference.query");

/**
 * GET /api/recommendations
 * Get personalized restaurant recommendations
 * 
 * Query params:
 * - userId: Firebase Auth UID (required)
 * - lat: Current latitude (optional)
 * - lng: Current longitude (optional)
 * - limit: Max results (default: 10)
 * - minRating: Minimum rating filter (optional)
 * - cuisine: Cuisine filter (optional)
 * - ambience: Ambience filter (optional)
 * - priceTier: Price tier filter (optional)
 */
router.get("/", async (req, res) => {
  try {
    const {
      userId,
      lat,
      lng,
      limit = 10,
      minRating,
      cuisine,
      ambience,
      priceTier,
    } = req.query;

    if (!userId) {
      return res.status(400).json({ error: "userId is required" });
    }

    const currentLocation = lat && lng
      ? { latitude: parseFloat(lat), longitude: parseFloat(lng) }
      : null;

    const options = {
      limit: parseInt(limit),
      minRating: minRating ? parseFloat(minRating) : 0,
      cuisineFilter: cuisine || null,
      ambienceFilter: ambience || null,
      priceTierFilter: priceTier || null,
    };

    const recommendations = await getRecommendations(userId, currentLocation, options);

    res.json({
      success: true,
      count: recommendations.length,
      data: recommendations,
    });
  } catch (error) {
    console.error("Error getting recommendations:", error);
    res.status(500).json({ error: error.message });
  }
});

/**
 * GET /api/recommendations/nearby
 * Get nearby restaurants based on location
 * 
 * Query params:
 * - lat: Latitude (required)
 * - lng: Longitude (required)
 * - maxDistance: Max distance in km (default: 5)
 * - limit: Max results (default: 20)
 */
router.get("/nearby", async (req, res) => {
  try {
    const { lat, lng, maxDistance = 5, limit = 20 } = req.query;

    if (!lat || !lng) {
      return res.status(400).json({ error: "lat and lng are required" });
    }

    const location = {
      latitude: parseFloat(lat),
      longitude: parseFloat(lng),
    };

    const restaurants = await getNearbyRestaurants(
      location,
      parseFloat(maxDistance),
      parseInt(limit)
    );

    res.json({
      success: true,
      count: restaurants.length,
      data: restaurants,
    });
  } catch (error) {
    console.error("Error getting nearby restaurants:", error);
    res.status(500).json({ error: error.message });
  }
});

/**
 * GET /api/recommendations/top-rated
 * Get top-rated restaurants
 * 
 * Query params:
 * - limit: Max results (default: 10)
 * - minRating: Minimum rating (default: 4.0)
 */
router.get("/top-rated", async (req, res) => {
  try {
    const { limit = 10, minRating = 4.0 } = req.query;

    const restaurants = await getTopRatedRestaurants(
      parseInt(limit),
      parseFloat(minRating)
    );

    res.json({
      success: true,
      count: restaurants.length,
      data: restaurants,
    });
  } catch (error) {
    console.error("Error getting top-rated restaurants:", error);
    res.status(500).json({ error: error.message });
  }
});

/**
 * GET /api/recommendations/preferences/:userId
 * Get user preferences
 */
router.get("/preferences/:userId", async (req, res) => {
  try {
    const { userId } = req.params;

    const preferences = await getUserPreference(userId);

    if (!preferences) {
      return res.status(404).json({ error: "User preferences not found" });
    }

    res.json({
      success: true,
      data: preferences,
    });
  } catch (error) {
    console.error("Error getting user preferences:", error);
    res.status(500).json({ error: error.message });
  }
});

/**
 * POST /api/recommendations/preferences
 * Create or update user preferences
 * 
 * Body:
 * - userId: Firebase Auth UID (required)
 * - preferredCuisines: Array of cuisine types
 * - preferredAmbience: Array of ambience types
 * - budgetTier: "low" | "medium" | "high"
 * - dietaryRestrictions: Array of restrictions
 * - favoriteFeatures: Array of features
 * - maxDistance: Number (km)
 * - location: { latitude, longitude, address }
 */
router.post("/preferences", async (req, res) => {
  try {
    const { userId, ...preferenceData } = req.body;

    if (!userId) {
      return res.status(400).json({ error: "userId is required" });
    }

    const preferences = await upsertUserPreference(userId, preferenceData);

    res.json({
      success: true,
      message: "Preferences saved successfully",
      data: preferences,
    });
  } catch (error) {
    console.error("Error saving user preferences:", error);
    res.status(500).json({ error: error.message });
  }
});

/**
 * PATCH /api/recommendations/preferences/:userId/location
 * Update user's current location
 * 
 * Body:
 * - latitude: Number (required)
 * - longitude: Number (required)
 * - address: String (optional)
 */
router.patch("/preferences/:userId/location", async (req, res) => {
  try {
    const { userId } = req.params;
    const { latitude, longitude, address } = req.body;

    if (!latitude || !longitude) {
      return res.status(400).json({ error: "latitude and longitude are required" });
    }

    const location = { latitude, longitude, address };
    const preferences = await updateUserLocation(userId, location);

    res.json({
      success: true,
      message: "Location updated successfully",
      data: preferences,
    });
  } catch (error) {
    console.error("Error updating location:", error);
    res.status(500).json({ error: error.message });
  }
});

/**
 * DELETE /api/recommendations/preferences/:userId
 * Delete user preferences
 */
router.delete("/preferences/:userId", async (req, res) => {
  try {
    const { userId } = req.params;

    await deleteUserPreference(userId);

    res.json({
      success: true,
      message: "Preferences deleted successfully",
    });
  } catch (error) {
    console.error("Error deleting user preferences:", error);
    res.status(500).json({ error: error.message });
  }
});

module.exports = router;
