/**
 * UserPreference Model Definition
 * 
 * Collection: user_preferences/{userId}
 * 
 * This model defines the structure of user preferences for restaurant recommendations.
 */

/**
 * @typedef {Object} UserPreference
 * @property {string} userId - Firebase Auth UID
 * @property {string[]} preferredCuisines - Preferred cuisine types
 * @property {string[]} preferredAmbience - Preferred ambience types
 * @property {string} budgetTier - Budget tier: "low" | "medium" | "high"
 * @property {string[]} dietaryRestrictions - Dietary restrictions
 * @property {string[]} favoriteFeatures - Preferred features
 * @property {number} maxDistance - Maximum distance in km
 * @property {Object} location - User's saved location
 * @property {Date} createdAt - Creation timestamp
 * @property {Date} updatedAt - Last update timestamp
 */

class UserPreference {
  static COLLECTION_NAME = "user_preferences";
  
  static BUDGET_TIERS = ["low", "medium", "high"];
  static AMBIENCE_TYPES = ["romantic", "family", "casual"];
  static CUISINE_TYPES = [
    "Japanese", "Italian", "Cambodian", "American", "Thai", 
    "Chinese", "Vietnamese", "Korean", "Indian", "French",
    "Mediterranean", "Mexican", "Seafood", "BBQ", "Vegetarian"
  ];
  static DIETARY_RESTRICTIONS = [
    "vegetarian", "vegan", "halal", "kosher", "gluten-free", 
    "dairy-free", "nut-free", "seafood-free"
  ];
  static FEATURES = [
    "wifi", "parking", "privateRoom", "outdoor", "liveMusic",
    "petFriendly", "wheelchairAccessible", "delivery", "takeaway",
    "reservation", "creditCard", "airConditioning"
  ];

  /**
   * Create a new UserPreference object
   * @param {Object} data - User preference data
   */
  constructor(data) {
    this.userId = data.userId || "";
    this.preferredCuisines = data.preferredCuisines || [];
    this.preferredAmbience = data.preferredAmbience || [];
    this.budgetTier = data.budgetTier || "medium";
    this.dietaryRestrictions = data.dietaryRestrictions || [];
    this.favoriteFeatures = data.favoriteFeatures || [];
    this.maxDistance = data.maxDistance || 10; // Default 10km
    this.location = data.location || null; // { latitude, longitude, address }
    this.createdAt = data.createdAt || new Date();
    this.updatedAt = data.updatedAt || new Date();
  }

  /**
   * Validate user preference data
   * @returns {boolean}
   */
  validate() {
    if (!this.userId || typeof this.userId !== "string") {
      throw new Error("User ID is required");
    }
    if (!UserPreference.BUDGET_TIERS.includes(this.budgetTier)) {
      throw new Error(`Budget tier must be one of: ${UserPreference.BUDGET_TIERS.join(", ")}`);
    }
    if (typeof this.maxDistance !== "number" || this.maxDistance < 0) {
      throw new Error("Max distance must be a positive number");
    }
    // Validate arrays contain valid values
    for (const ambience of this.preferredAmbience) {
      if (!UserPreference.AMBIENCE_TYPES.includes(ambience)) {
        throw new Error(`Invalid ambience type: ${ambience}`);
      }
    }
    return true;
  }

  /**
   * Convert to Firestore document format
   * @returns {Object}
   */
  toFirestore() {
    return {
      userId: this.userId,
      preferredCuisines: this.preferredCuisines,
      preferredAmbience: this.preferredAmbience,
      budgetTier: this.budgetTier,
      dietaryRestrictions: this.dietaryRestrictions,
      favoriteFeatures: this.favoriteFeatures,
      maxDistance: this.maxDistance,
      location: this.location,
      createdAt: this.createdAt,
      updatedAt: this.updatedAt,
    };
  }

  /**
   * Create from Firestore document
   * @param {Object} doc - Firestore document snapshot
   * @returns {UserPreference}
   */
  static fromFirestore(doc) {
    const data = doc.data();
    return new UserPreference({
      ...data,
      createdAt: data.createdAt?.toDate() || new Date(),
      updatedAt: data.updatedAt?.toDate() || new Date(),
    });
  }
}

module.exports = UserPreference;
