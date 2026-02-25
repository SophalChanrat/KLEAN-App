/**
 * DeepSeek API Client Wrapper
 * Handles all communications with DeepSeek API
 */

const axios = require("axios");
const functions = require("firebase-functions");

const DEEPSEEK_API_URL = "https://api.deepseek.com/chat/completions";
const DEEPSEEK_MODEL = process.env.DEEPSEEK_MODEL || "deepseek-chat";

/**
 * Get DeepSeek API Key from environment
 * Supports both Firebase config and .env file
 */
const getApiKey = () => {
  // Try Firebase functions config first
  try {
    const config = functions.config();
    if (config.deepseek && config.deepseek.key) {
      return config.deepseek.key;
    }
  } catch (error) {
    // Firebase config not available (local development)
  }
  
  // Fall back to environment variable
  return process.env.DEEPSEEK_API_KEY;
};

/**
 * Call DeepSeek API with messages
 * @param {Array} messages - Array of message objects with role and content
 * @param {Object} options - Additional options (temperature, max_tokens, etc.)
 * @returns {Promise<string>} - The assistant's response content
 */
const callDeepSeek = async (messages, options = {}) => {
  const apiKey = getApiKey();
  
  if (!apiKey) {
    throw new Error("DeepSeek API key is not configured");
  }

  const defaultOptions = {
    temperature: 0.7,
    max_tokens: 1024,
  };

  const requestBody = {
    model: DEEPSEEK_MODEL,
    messages,
    ...defaultOptions,
    ...options,
  };

  try {
    const response = await axios.post(DEEPSEEK_API_URL, requestBody, {
      headers: {
        "Content-Type": "application/json",
        Authorization: `Bearer ${apiKey}`,
      },
      timeout: 30000, // 30 second timeout
    });

    return response.data.choices[0].message.content;
  } catch (error) {
    if (error.response) {
      throw new Error(`DeepSeek API error: ${error.response.status} - ${JSON.stringify(error.response.data)}`);
    }
    throw new Error(`DeepSeek API request failed: ${error.message}`);
  }
};

/**
 * Call DeepSeek API expecting JSON response
 * @param {Array} messages - Array of message objects
 * @returns {Promise<Object>} - Parsed JSON response
 */
const callDeepSeekJSON = async (messages) => {
  const response = await callDeepSeek(messages, {
    temperature: 0.3, // Lower temperature for more consistent JSON output
  });

  // Extract JSON from response (handle potential markdown code blocks)
  let jsonStr = response.trim();
  
  // Remove markdown code blocks if present
  if (jsonStr.startsWith("```json")) {
    jsonStr = jsonStr.slice(7);
  } else if (jsonStr.startsWith("```")) {
    jsonStr = jsonStr.slice(3);
  }
  if (jsonStr.endsWith("```")) {
    jsonStr = jsonStr.slice(0, -3);
  }
  jsonStr = jsonStr.trim();

  try {
    return JSON.parse(jsonStr);
  } catch (parseError) {
    console.error("Failed to parse DeepSeek JSON response:", response);
    throw new Error("Failed to parse intent detection response as JSON");
  }
};

module.exports = {
  callDeepSeek,
  callDeepSeekJSON,
  getApiKey,
};
