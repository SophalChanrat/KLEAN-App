/**
 * KLEAN Restaurant Assistant Chatbot
 * Firebase Cloud Functions Backend
 *
 * AI Pipeline:
 * Step 0: Rule-based greeting check
 * Step 1: Intent detection (DeepSeek API)
 * Step 2: Firestore database query
 * Step 3: Response generation (DeepSeek API)
 * Step 4: Return response to frontend
 */

require("dotenv").config();
const { setGlobalOptions } = require("firebase-functions");
const { onRequest } = require("firebase-functions/https");
const logger = require("firebase-functions/logger");
const express = require("express");
const cors = require("cors");

// Import routes
const chatRoutes = require("./src/api/chat.routes");
const seedRoutes = require("./src/api/seed.routes");
const recommendationRoutes = require("./src/api/recommendation.routes");

// Set global options for all functions
setGlobalOptions({ maxInstances: 10 });

// Create Express app
const app = express();

// Middleware
app.use(cors({ origin: true }));
app.use(express.json());

// Request logging middleware
app.use((req, res, next) => {
  logger.info(`${req.method} ${req.path}`, {
    body: req.method === "POST" ? { message: req.body?.message?.substring(0, 50) } : undefined,
  });
  next();
});

// Routes
app.use("/chat", chatRoutes);
app.use("/seed", seedRoutes);
app.use("/recommendations", recommendationRoutes);

// Root endpoint
app.get("/", (req, res) => {
  res.json({
    name: "KLEAN Restaurant Assistant API",
    version: "1.0.0",
    endpoints: {
      chat: "POST /chat - Send message to chatbot",
      health: "GET /chat/health - Health check",
      seed: "POST /seed - Seed database with sample data",
      seedStatus: "GET /seed/status - Check seeded data",
      seedClear: "DELETE /seed - Clear all data",
      recommendations: "GET /recommendations - Get personalized recommendations",
      nearby: "GET /recommendations/nearby - Get nearby restaurants",
      topRated: "GET /recommendations/top-rated - Get top-rated restaurants",
      preferences: "GET/POST /recommendations/preferences - Manage user preferences",
    },
  });
});

// 404 handler
app.use((req, res) => {
  res.status(404).json({
    error: "Not Found",
    message: `Endpoint ${req.method} ${req.path} not found`,
  });
});

// Error handler
app.use((err, req, res, next) => {
  logger.error("Unhandled error:", err);
  res.status(500).json({
    error: "Internal Server Error",
    message: "An unexpected error occurred",
  });
});

// Export the Express app as a Firebase Cloud Function
exports.api = onRequest({ cors: true }, app);

// Also export individual chat endpoint for direct access
exports.chat = onRequest({ cors: true }, async (request, response) => {
  // Only allow POST requests
  if (request.method !== "POST") {
    response.status(405).json({ error: "Method not allowed. Use POST." });
    return;
  }

  try {
    const { processMessage } = require("./src/services/chatbot.service");
    const { message } = request.body;

    if (!message) {
      response.status(400).json({ error: "Message is required" });
      return;
    }

    logger.info("Chat request received", { message: message.substring(0, 50) });

    const result = await processMessage(message);

    response.status(200).json({ reply: result.reply });
  } catch (error) {
    logger.error("Chat error:", error);
    response.status(500).json({
      error: "Internal server error",
      message: "Failed to process message",
    });
  }
});
