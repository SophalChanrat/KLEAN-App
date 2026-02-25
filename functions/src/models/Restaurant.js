/**
 * Restaurant Model Definition
 * 
 * Collection: restaurants/{restaurantId}
 * 
 * This model defines the structure of a restaurant document in Firestore.
 */

const PriceTier = require("./PriceTier");

/**
 * @typedef {Object} Restaurant
 * @property {string} name - Restaurant name
 * @property {string} address - Full address
 * @property {string} googleMapLink - Google Maps link
 * @property {number} latitude - Latitude coordinate
 * @property {number} longitude - Longitude coordinate
 * @property {string} phone - Contact phone number
 * @property {string} description - Restaurant description
 * @property {string} ambience - Ambience type: "romantic" | "family" | "casual"
 * @property {PriceTier} priceTier - Price tier object with dish/drink min/max
 * @property {string} cuisineType - Type of cuisine (e.g., "Japanese", "Italian")
 * @property {string[]} features - Available features (wifi, parking, etc.)
 * @property {string} status - Status: "open" | "closed_temp" | "closed_perm"
 * @property {number} avgRating - Average rating (0-5)
 * @property {Date} createdAt - Creation timestamp
 */

/**
 * Restaurant model with validation and factory methods
 */
class Restaurant {
  static COLLECTION_NAME = "restaurants";
  
  static AMBIENCE_TYPES = ["romantic", "family", "casual"];
  static STATUS_TYPES = ["open", "closed_temp", "closed_perm"];
  static FEATURES = [
    "wifi", "parking", "privateRoom", "outdoor", "liveMusic",
    "petFriendly", "wheelchairAccessible", "delivery", "takeaway",
    "reservation", "creditCard", "airConditioning"
  ];

  /**
   * Create a new Restaurant object
   * @param {Object} data - Restaurant data
   * @returns {Restaurant}
   */
  constructor(data) {
    this.name = data.name || "";
    this.address = data.address || "";
    this.googleMapLink = data.googleMapLink || "";
    this.latitude = data.latitude || null;
    this.longitude = data.longitude || null;
    this.phone = data.phone || "";
    this.description = data.description || "";
    this.ambience = data.ambience || "casual";
    
    // Handle priceTier as object or create from preset
    if (data.priceTier instanceof PriceTier) {
      this.priceTier = data.priceTier;
    } else if (typeof data.priceTier === "object" && data.priceTier !== null) {
      this.priceTier = new PriceTier(data.priceTier);
    } else {
      // Default to mid-range
      this.priceTier = PriceTier.midRange();
    }
    
    this.cuisineType = data.cuisineType || "";
    this.features = data.features || [];
    this.status = data.status || "open";
    this.avgRating = data.avgRating || 0;
    this.createdAt = data.createdAt || new Date();
  }

  /**
   * Validate restaurant data
   * @returns {boolean}
   */
  validate() {
    if (!this.name || typeof this.name !== "string") {
      throw new Error("Restaurant name is required");
    }
    if (!this.address || typeof this.address !== "string") {
      throw new Error("Restaurant address is required");
    }
    if (!Restaurant.AMBIENCE_TYPES.includes(this.ambience)) {
      throw new Error(`Ambience must be one of: ${Restaurant.AMBIENCE_TYPES.join(", ")}`);
    }
    if (this.priceTier) {
      this.priceTier.validate();
    }
    if (typeof this.avgRating !== "number" || this.avgRating < 0 || this.avgRating > 5) {
      throw new Error("Average rating must be a number between 0 and 5");
    }
    return true;
  }

  /**
   * Convert to Firestore document format
   * @returns {Object}
   */
  toFirestore() {
    return {
      name: this.name,
      address: this.address,
      googleMapLink: this.googleMapLink,
      latitude: this.latitude,
      longitude: this.longitude,
      phone: this.phone,
      description: this.description,
      ambience: this.ambience,
      priceTier: this.priceTier.toFirestore(),
      cuisineType: this.cuisineType,
      features: this.features,
      status: this.status,
      avgRating: this.avgRating,
      createdAt: this.createdAt,
    };
  }

  /**
   * Create from Firestore document
   * @param {Object} doc - Firestore document snapshot
   * @returns {Restaurant}
   */
  static fromFirestore(doc) {
    const data = doc.data();
    return new Restaurant({
      ...data,
      priceTier: data.priceTier ? PriceTier.fromFirestore(data.priceTier) : null,
      createdAt: data.createdAt?.toDate() || new Date(),
    });
  }
}

module.exports = Restaurant;
