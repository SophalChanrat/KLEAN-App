/**
 * Rule-Based Greeting Handler
 * Handles greeting messages without calling AI API
 */

// Greeting patterns (case-insensitive)
const GREETING_PATTERNS = [
  /^hi$/i,
  /^hello$/i,
  /^hey$/i,
  /^good\s*morning$/i,
  /^good\s*afternoon$/i,
  /^good\s*evening$/i,
  /^good\s*night$/i,
  /^greetings$/i,
  /^howdy$/i,
  /^what'?s\s*up$/i,
  /^sup$/i,
  /^yo$/i,
  /^hola$/i,
  /^hi\s+there$/i,
  /^hello\s+there$/i,
  /^hey\s+there$/i,
];

// Greeting responses (randomly selected)
const GREETING_RESPONSES = [
  "Hello! 👋 Welcome to KLEAN Restaurant Assistant! How can I help you today? You can ask me about restaurants, menus, promotions, or get recommendations!",
  "Hi there! 🍽️ I'm your KLEAN Restaurant Assistant. What are you looking for today? I can help you find restaurants, check menus, or discover great promotions!",
  "Hey! 😊 Welcome! I'm here to help you explore restaurants, find delicious food, and discover amazing deals. What would you like to know?",
  "Good to see you! 🌟 I'm your friendly restaurant assistant. Ask me about restaurants, menus, opening hours, or let me recommend something for you!",
  "Hello! 👋 Ready to discover great food? I can help you search restaurants, view menus, check promotions, and more. What's on your mind?",
];

/**
 * Check if a message is a greeting
 * @param {string} message - User message
 * @returns {boolean} - True if message is a greeting
 */
const isGreeting = (message) => {
  const trimmedMessage = message.trim();
  return GREETING_PATTERNS.some((pattern) => pattern.test(trimmedMessage));
};

/**
 * Get a random greeting response
 * @returns {string} - Greeting response
 */
const getGreetingResponse = () => {
  const randomIndex = Math.floor(Math.random() * GREETING_RESPONSES.length);
  return GREETING_RESPONSES[randomIndex];
};

/**
 * Handle greeting if message matches
 * @param {string} message - User message
 * @returns {Object|null} - Greeting response object or null if not a greeting
 */
const handleGreeting = (message) => {
  if (isGreeting(message)) {
    return {
      isGreeting: true,
      reply: getGreetingResponse(),
    };
  }
  return null;
};

module.exports = {
  isGreeting,
  getGreetingResponse,
  handleGreeting,
};
