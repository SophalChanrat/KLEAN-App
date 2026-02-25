/**
 * Firestore Models Index
 * 
 * Export all model definitions for easy importing.
 * 
 * Usage:
 *   const { Restaurant, MenuItem, Promotion, Review, OpeningHour, Media, UserPreference, PriceTier } = require('./models');
 */

const Restaurant = require("./Restaurant");
const MenuItem = require("./MenuItem");
const Promotion = require("./Promotion");
const Review = require("./Review");
const OpeningHour = require("./OpeningHour");
const Media = require("./Media");
const UserPreference = require("./UserPreference");
const PriceTier = require("./PriceTier");

module.exports = {
  Restaurant,
  MenuItem,
  Promotion,
  Review,
  OpeningHour,
  Media,
  UserPreference,
  PriceTier,
};
