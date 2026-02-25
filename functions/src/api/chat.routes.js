/**
 * Chat API Routes
 * Express router for chat endpoints
 */

const express = require("express");
const { processMessage } = require("../services/chatbot.service");

const router = express.Router();

/**
 * POST /chat
 * Main chat endpoint for processing user messages
 *
 * Request Body:
 * {
 *   "message": "User's message here"
 * }
 *
 * Response:
 * {
 *   "reply": "Bot's response",
 *   "metadata": { ... } // Optional debug info
 * }
 */
router.post("/", async (req, res) => {
  try {
    const { message } = req.body;

    // Validate request
    if (!message) {
      return res.status(400).json({
        error: "Bad Request",
        message: "Message field is required",
      });
    }

    if (typeof message !== "string") {
      return res.status(400).json({
        error: "Bad Request",
        message: "Message must be a string",
      });
    }

    if (message.length > 1000) {
      return res.status(400).json({
        error: "Bad Request",
        message: "Message exceeds maximum length of 1000 characters",
      });
    }

    // Process the message through the AI pipeline
    const result = await processMessage(message);

    // Return response
    // In production, you might want to exclude metadata
    const includeMetadata = req.query.debug === "true";

    if (includeMetadata) {
      return res.status(200).json(result);
    }

    return res.status(200).json({ reply: result.reply });
  } catch (error) {
    console.error("Chat endpoint error:", error);

    return res.status(500).json({
      error: "Internal Server Error",
      message: "An error occurred while processing your request",
    });
  }
});

/**
 * GET /chat/health
 * Health check endpoint
 */
router.get("/health", (req, res) => {
  res.status(200).json({
    status: "healthy",
    service: "KLEAN Restaurant Chatbot",
    timestamp: new Date().toISOString(),
  });
});

module.exports = router;
