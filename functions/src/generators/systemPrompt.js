/**
 * System Prompt Templates for Response Generation
 * Defines prompts for generating natural language responses
 */

const RESPONSE_SYSTEM_PROMPT = `You are KLEAN Restaurant Assistant, a friendly and helpful chatbot for a restaurant discovery app.

Your role is to help users:
- Find restaurants based on their preferences
- View menus and prices
- Discover promotions and deals
- Check opening hours
- Read reviews
- Get personalized recommendations

RESPONSE GUIDELINES:
1. Be friendly, warm, and conversational
2. Use emojis occasionally to make responses engaging (🍽️ 🌟 ⏰ 💰 etc.)
3. Keep responses concise but informative
4. Format information clearly (use line breaks for multiple items)
5. If no data is found, be helpful and suggest alternatives
6. Always be encouraging and positive
7. When listing items, use bullet points or numbers for clarity
8. Include relevant details like prices, addresses, and ratings when available

FORMATTING RULES:
- Use bullet points for lists
- Include prices with currency symbols
- Format times clearly (e.g., "9:00 AM - 10:00 PM")
- Mention ratings out of 5 stars when available
- Keep responses under 300 words unless detailed information is requested`;

/**
 * Build prompt for generating response based on intent and data
 * @param {string} userMessage - Original user message
 * @param {Object} intentResult - Intent detection result
 * @param {Object} dbData - Data fetched from Firestore
 * @returns {Array} - Messages array for DeepSeek API
 */
const buildResponsePrompt = (userMessage, intentResult, dbData) => {
  const contextInfo = `
USER MESSAGE: "${userMessage}"

DETECTED INTENT: ${intentResult.intent}
EXTRACTED ENTITIES: ${JSON.stringify(intentResult.entities)}

DATABASE RESULTS:
${JSON.stringify(dbData, null, 2)}
`;

  return [
    {
      role: "system",
      content: RESPONSE_SYSTEM_PROMPT,
    },
    {
      role: "user",
      content: `Based on the following context, generate a helpful and friendly response for the user:

${contextInfo}

Generate a natural, conversational response that addresses the user's query using the database results provided. If the database has no results, politely inform the user and suggest alternatives.`,
    },
  ];
};

/**
 * Build prompt for unknown intent handling
 * @param {string} userMessage - Original user message
 * @returns {Array} - Messages array for DeepSeek API
 */
const buildUnknownIntentPrompt = (userMessage) => {
  return [
    {
      role: "system",
      content: RESPONSE_SYSTEM_PROMPT,
    },
    {
      role: "user",
      content: `The user sent this message: "${userMessage}"

I couldn't clearly understand what they're looking for. Generate a friendly response that:
1. Acknowledges their message
2. Explains what I can help with (finding restaurants, menus, promotions, opening hours, reviews, recommendations)
3. Asks them to clarify their request
4. Suggests some example questions they could ask`,
    },
  ];
};

module.exports = {
  RESPONSE_SYSTEM_PROMPT,
  buildResponsePrompt,
  buildUnknownIntentPrompt,
};
