/**
 * Chatbot Service - Main Orchestrator
 * Coordinates the AI pipeline: Greeting → Intent Detection → DB Query → Response Generation
 */

const { handleGreeting } = require("../rules/greeting");
const { detectIntent } = require("../intents/intentDetector");
const { generateResponse, generateUnknownResponse } = require("../generators/responseGenerator");

// Database query modules
const { searchRestaurants, getRestaurantsForRecommendation } = require("../db/restaurant.query");
const { getMenuByRestaurantName } = require("../db/menu.query");
const { getPromotionsByRestaurantName, getAllActivePromotions } = require("../db/promotion.query");
const { getOpeningHoursByRestaurantName } = require("../db/openingHour.query");
const { getReviewsByRestaurantName, getTopRatedRestaurants } = require("../db/review.query");

/**
 * Process user message through the AI pipeline
 * @param {string} message - User's message
 * @returns {Promise<Object>} - Response object with reply
 */
const processMessage = async (message) => {
  const startTime = Date.now();

  try {
    // Validate input
    if (!message || typeof message !== "string" || message.trim().length === 0) {
      return {
        reply: "Please send me a message and I'll help you find restaurants! 🍽️",
        metadata: {
          processingTime: Date.now() - startTime,
          pipeline: "validation_error",
        },
      };
    }

    const trimmedMessage = message.trim();

    // Step 0: Check for greetings (Rule-Based)
    const greetingResult = handleGreeting(trimmedMessage);
    if (greetingResult) {
      console.log("Greeting detected, returning instant response");
      return {
        reply: greetingResult.reply,
        metadata: {
          processingTime: Date.now() - startTime,
          pipeline: "greeting",
          intent: "GREETING",
        },
      };
    }

    // Step 1: Intent Detection (DeepSeek Call #1)
    console.log("Detecting intent for message:", trimmedMessage.substring(0, 50));
    const intentResult = await detectIntent(trimmedMessage);
    console.log("Intent detected:", intentResult);

    // Step 2: Handle UNKNOWN intent
    if (intentResult.intent === "UNKNOWN") {
      const unknownResponse = await generateUnknownResponse(trimmedMessage);
      return {
        reply: unknownResponse,
        metadata: {
          processingTime: Date.now() - startTime,
          pipeline: "unknown_intent",
          intent: intentResult.intent,
          confidence: intentResult.confidence,
        },
      };
    }

    // Step 3: Query Firestore based on intent
    console.log("Querying database for intent:", intentResult.intent);
    const dbData = await queryDatabase(intentResult);
    console.log("Database query completed");

    // Step 4: Generate Response (DeepSeek Call #2)
    console.log("Generating response...");
    const reply = await generateResponse(trimmedMessage, intentResult, dbData);

    return {
      reply,
      metadata: {
        processingTime: Date.now() - startTime,
        pipeline: "full",
        intent: intentResult.intent,
        entities: intentResult.entities,
        confidence: intentResult.confidence,
        dataFound: hasData(dbData),
      },
    };
  } catch (error) {
    console.error("Error processing message:", error);

    return {
      reply: "I'm sorry, I encountered an error processing your request. Please try again! 🙏",
      metadata: {
        processingTime: Date.now() - startTime,
        pipeline: "error",
        error: error.message,
      },
    };
  }
};

/**
 * Query Firestore database based on detected intent
 * @param {Object} intentResult - Intent detection result
 * @returns {Promise<Object>} - Database query results
 */
const queryDatabase = async (intentResult) => {
  const { intent, entities } = intentResult;

  switch (intent) {
    case "SEARCH_RESTAURANT": {
      const restaurants = await searchRestaurants({
        keyword: entities.keyword,
        location: entities.location,
        limit: 10,
      });
      return { restaurants, count: restaurants.length };
    }

    case "GET_MENU": {
      const restaurantName = entities.restaurant_name || entities.restaurant;
      if (!restaurantName) {
        // Return all restaurants so user can choose
        const { searchRestaurants: search } = require("../db/restaurant.query");
        const restaurants = await search({ limit: 5 });
        return {
          menu: [],
          needsRestaurantName: true,
          availableRestaurants: restaurants,
          message: "Please specify which restaurant's menu you'd like to see.",
        };
      }
      const menuResult = await getMenuByRestaurantName(restaurantName);
      return menuResult;
    }

    case "GET_PROMOTIONS": {
      const restaurantName = entities.restaurant_name || entities.restaurant;
      if (restaurantName) {
        const promoResult = await getPromotionsByRestaurantName(restaurantName);
        return promoResult;
      }
      // Get all active promotions
      const promotions = await getAllActivePromotions(10);
      return { promotions, count: promotions.length };
    }

    case "GET_OPENING_HOURS": {
      const restaurantName = entities.restaurant_name || entities.restaurant;
      if (!restaurantName) {
        const { getAllRestaurants } = require("../db/restaurant.query");
        const restaurants = await getAllRestaurants(5);
        return {
          openingHours: [],
          needsRestaurantName: true,
          availableRestaurants: restaurants,
          message: "Please specify which restaurant's hours you'd like to know.",
        };
      }
      const hoursResult = await getOpeningHoursByRestaurantName(
        restaurantName,
        entities.day
      );
      return hoursResult;
    }

    case "GET_REVIEWS": {
      const restaurantName = entities.restaurant_name || entities.restaurant;
      if (!restaurantName) {
        // Return top-rated restaurants
        const topRated = await getTopRatedRestaurants(5);
        return {
          reviews: [],
          needsRestaurantName: true,
          topRatedRestaurants: topRated,
          message: "Here are some top-rated restaurants. Which one would you like reviews for?",
        };
      }
      const reviewResult = await getReviewsByRestaurantName(restaurantName);
      return reviewResult;
    }

    case "GET_RECOMMENDATION": {
      const recommendations = await getRestaurantsForRecommendation({
        cuisine: entities.cuisine,
        ambience: entities.ambience,
        priceTier: entities.price_tier || entities.priceTier,
        limit: 5,
      });

      // If no specific criteria matched, get top-rated
      if (recommendations.length === 0) {
        const topRated = await getTopRatedRestaurants(5);
        return {
          recommendations: topRated,
          count: topRated.length,
          basedOn: "top_rated",
        };
      }

      return {
        recommendations,
        count: recommendations.length,
        basedOn: "criteria",
        criteria: entities,
      };
    }

    default:
      return { message: "No specific data query for this intent." };
  }
};

/**
 * Check if database result has data
 * @param {Object} dbData - Database query result
 * @returns {boolean} - True if data exists
 */
const hasData = (dbData) => {
  if (!dbData) return false;

  const dataFields = [
    "restaurants",
    "menu",
    "promotions",
    "openingHours",
    "reviews",
    "recommendations",
  ];

  for (const field of dataFields) {
    if (dbData[field] && Array.isArray(dbData[field]) && dbData[field].length > 0) {
      return true;
    }
  }

  return false;
};

module.exports = {
  processMessage,
  queryDatabase,
};
