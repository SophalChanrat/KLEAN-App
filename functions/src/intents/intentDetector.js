/**
 * Intent Detector Module
 * Detects user intent using DeepSeek API
 */

const { callDeepSeekJSON } = require("../utils/deepseekClient");
const { buildIntentPrompt } = require("./intentPrompt");

// Valid intents
const VALID_INTENTS = [
  "SEARCH_RESTAURANT",
  "GET_MENU",
  "GET_PROMOTIONS",
  "GET_OPENING_HOURS",
  "GET_REVIEWS",
  "GET_RECOMMENDATION",
  "UNKNOWN",
];

/**
 * Detect intent from user message
 * @param {string} userMessage - The user's message
 * @returns {Promise<Object>} - Intent detection result
 */
const detectIntent = async (userMessage) => {
  try {
    const messages = buildIntentPrompt(userMessage);
    const result = await callDeepSeekJSON(messages);

    // Validate the intent
    if (!result.intent || !VALID_INTENTS.includes(result.intent)) {
      console.warn(`Invalid intent detected: ${result.intent}, defaulting to UNKNOWN`);
      return {
        intent: "UNKNOWN",
        entities: {},
        confidence: 0.5,
      };
    }

    return {
      intent: result.intent,
      entities: result.entities || {},
      confidence: result.confidence || 0.8,
    };
  } catch (error) {
    console.error("Intent detection failed:", error.message);
    // Return UNKNOWN intent on error
    return {
      intent: "UNKNOWN",
      entities: {},
      confidence: 0,
      error: error.message,
    };
  }
};

module.exports = {
  detectIntent,
  VALID_INTENTS,
};
