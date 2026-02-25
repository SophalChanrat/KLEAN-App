/**
 * Restaurant Model Definition
 * 
 * Collection: restaurants/{restaurantId}
 * 
 * This model defines the structure of a restaurant document in Firestore.
 */

/**
 * @typedef {Object} Restaurant
 * @property {string} name - Restaurant name
 * @property {string} address - Full address
 * @property {string} phone - Contact phone number
 * @property {string} description - Restaurant description
 * @property {string} ambience - Ambience type: "romantic" | "family" | "casual"
 * @property {string} priceTier - Price tier: "low" | "medium" | "high"
 * @property {string} cuisineType - Type of cuisine (e.g., "Japanese", "Italian")
 * @property {number} avgRating - Average rating (0-5)
 * @property {Date} createdAt - Creation timestamp
 */

/**
 * Restaurant model with validation and factory methods
 */
class Restaurant {
  static COLLECTION_NAME = "restaurants";
  
  static AMBIENCE_TYPES = ["romantic", "family", "casual"];
  static PRICE_TIERS = ["low", "medium", "high"];

  /**
   * Create a new Restaurant object
   * @param {Object} data - Restaurant data
   * @returns {Restaurant}
   */
  constructor(data) {
    this.name = data.name || "";
    this.address = data.address || "";
    this.phone = data.phone || "";
    this.description = data.description || "";
    this.ambience = data.ambience || "casual";
    this.priceTier = data.priceTier || "medium";
    this.cuisineType = data.cuisineType || "";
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
    if (!Restaurant.PRICE_TIERS.includes(this.priceTier)) {
      throw new Error(`Price tier must be one of: ${Restaurant.PRICE_TIERS.join(", ")}`);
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
      phone: this.phone,
      description: this.description,
      ambience: this.ambience,
      priceTier: this.priceTier,
      cuisineType: this.cuisineType,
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
      createdAt: data.createdAt?.toDate() || new Date(),
    });
  }
}

module.exports = Restaurant;
