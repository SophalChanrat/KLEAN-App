/**
 * Response Generator Module
 * Generates natural language responses using DeepSeek
 */

const { callDeepSeek } = require("../utils/deepseekClient");
const { buildResponsePrompt, buildUnknownIntentPrompt } = require("./systemPrompt");

/**
 * Generate response for user query
 * @param {string} userMessage - Original user message
 * @param {Object} intentResult - Intent detection result
 * @param {Object} dbData - Data fetched from Firestore
 * @returns {Promise<string>} - Generated response
 */
const generateResponse = async (userMessage, intentResult, dbData) => {
  try {
    const messages = buildResponsePrompt(userMessage, intentResult, dbData);
    const response = await callDeepSeek(messages, {
      temperature: 0.8, // Slightly higher for more natural responses
      max_tokens: 512,
    });

    return response.trim();
  } catch (error) {
    console.error("Error generating response:", error.message);
    return generateFallbackResponse(intentResult.intent, dbData);
  }
};

/**
 * Generate response for unknown intent
 * @param {string} userMessage - Original user message
 * @returns {Promise<string>} - Generated response
 */
const generateUnknownResponse = async (userMessage) => {
  try {
    const messages = buildUnknownIntentPrompt(userMessage);
    const response = await callDeepSeek(messages, {
      temperature: 0.7,
      max_tokens: 300,
    });

    return response.trim();
  } catch (error) {
    console.error("Error generating unknown response:", error.message);
    return getDefaultUnknownResponse();
  }
};

/**
 * Generate fallback response without AI
 * @param {string} intent - Detected intent
 * @param {Object} dbData - Database data
 * @returns {string} - Fallback response
 */
const generateFallbackResponse = (intent, dbData) => {
  switch (intent) {
    case "SEARCH_RESTAURANT":
      if (dbData.restaurants && dbData.restaurants.length > 0) {
        const names = dbData.restaurants.map((r) => r.name).join(", ");
        return `I found these restaurants: ${names}. Would you like more details about any of them?`;
      }
      return "I couldn't find any restaurants matching your search. Try different keywords!";

    case "GET_MENU":
      if (dbData.menu && dbData.menu.length > 0) {
        return `Here's the menu! I found ${dbData.menu.length} items. Ask me about specific dishes if you'd like more details.`;
      }
      return "I couldn't find the menu for this restaurant. Would you like to try another one?";

    case "GET_PROMOTIONS":
      if (dbData.promotions && dbData.promotions.length > 0) {
        return `Great news! I found ${dbData.promotions.length} active promotions. Would you like details?`;
      }
      return "No active promotions at the moment, but check back soon!";

    case "GET_OPENING_HOURS":
      if (dbData.openingHours && dbData.openingHours.length > 0) {
        return "I found the opening hours. Let me know if you need specific days!";
      }
      return "I couldn't find opening hours for this restaurant.";

    case "GET_REVIEWS":
      if (dbData.reviews && dbData.reviews.length > 0) {
        return `I found ${dbData.reviews.length} reviews. Would you like me to summarize them?`;
      }
      return "No reviews found for this restaurant yet.";

    case "GET_RECOMMENDATION":
      if (dbData.recommendations && dbData.recommendations.length > 0) {
        return `I have some great recommendations for you! Found ${dbData.recommendations.length} matching restaurants.`;
      }
      return "I couldn't find restaurants matching those criteria. Try adjusting your preferences!";

    default:
      return getDefaultUnknownResponse();
  }
};

/**
 * Get default unknown response
 * @returns {string} - Default response
 */
const getDefaultUnknownResponse = () => {
  return `I'm not sure I understood that correctly. 🤔

I can help you with:
• 🔍 Finding restaurants (e.g., "Find sushi places in Phnom Penh")
• 📋 Viewing menus (e.g., "Show me the menu at [restaurant]")
• 💰 Checking promotions (e.g., "Any deals today?")
• ⏰ Opening hours (e.g., "When does [restaurant] open?")
• ⭐ Reading reviews (e.g., "Reviews for [restaurant]")
• 🌟 Getting recommendations (e.g., "Recommend a romantic restaurant")

What would you like to know?`;
};

module.exports = {
  generateResponse,
  generateUnknownResponse,
  generateFallbackResponse,
  getDefaultUnknownResponse,
};
