/**
 * PriceTier Model Definition
 * 
 * Embedded in: restaurants/{restaurantId}
 * 
 * This model defines the price tier structure for a restaurant.
 */

/**
 * @typedef {Object} PriceTier
 * @property {string} title - Price tier title: "Budget" | "Mid-Range" | "Fine Dining" | "Premium"
 * @property {number} dishMin - Minimum dish price
 * @property {number} dishMax - Maximum dish price
 * @property {number} drinkMin - Minimum drink price
 * @property {number} drinkMax - Maximum drink price
 * @property {string} description - Description of price tier
 */

/**
 * PriceTier model with validation and factory methods
 */
class PriceTier {
  static TITLES = ["Budget", "Mid-Range", "Fine Dining", "Premium"];

  /**
   * Create a new PriceTier object
   * @param {Object} data - PriceTier data
   */
  constructor(data) {
    this.title = data.title || "Mid-Range";
    this.dishMin = data.dishMin ?? 0;
    this.dishMax = data.dishMax ?? 0;
    this.drinkMin = data.drinkMin ?? 0;
    this.drinkMax = data.drinkMax ?? 0;
    this.description = data.description || "";
  }

  /**
   * Validate price tier data
   * @returns {boolean}
   */
  validate() {
    if (!PriceTier.TITLES.includes(this.title)) {
      throw new Error(`Price tier title must be one of: ${PriceTier.TITLES.join(", ")}`);
    }
    if (typeof this.dishMin !== "number" || this.dishMin < 0) {
      throw new Error("dishMin must be a non-negative number");
    }
    if (typeof this.dishMax !== "number" || this.dishMax < 0) {
      throw new Error("dishMax must be a non-negative number");
    }
    if (this.dishMin > this.dishMax) {
      throw new Error("dishMin cannot be greater than dishMax");
    }
    if (typeof this.drinkMin !== "number" || this.drinkMin < 0) {
      throw new Error("drinkMin must be a non-negative number");
    }
    if (typeof this.drinkMax !== "number" || this.drinkMax < 0) {
      throw new Error("drinkMax must be a non-negative number");
    }
    if (this.drinkMin > this.drinkMax) {
      throw new Error("drinkMin cannot be greater than drinkMax");
    }
    return true;
  }

  /**
   * Convert to Firestore document format
   * @returns {Object}
   */
  toFirestore() {
    return {
      title: this.title,
      dish_min: this.dishMin,
      dish_max: this.dishMax,
      drink_min: this.drinkMin,
      drink_max: this.drinkMax,
      description: this.description,
    };
  }

  /**
   * Create PriceTier from Firestore document
   * @param {Object} doc - Firestore document data
   * @returns {PriceTier}
   */
  static fromFirestore(doc) {
    return new PriceTier({
      title: doc.title,
      dishMin: doc.dish_min,
      dishMax: doc.dish_max,
      drinkMin: doc.drink_min,
      drinkMax: doc.drink_max,
      description: doc.description,
    });
  }

  /**
   * Create preset price tiers
   */
  static budget(description = "Affordable meals for everyday dining") {
    return new PriceTier({
      title: "Budget",
      dishMin: 2,
      dishMax: 8,
      drinkMin: 1,
      drinkMax: 3,
      description,
    });
  }

  static midRange(description = "Quality dining at reasonable prices") {
    return new PriceTier({
      title: "Mid-Range",
      dishMin: 8,
      dishMax: 18,
      drinkMin: 3,
      drinkMax: 8,
      description,
    });
  }

  static fineDining(description = "Premium dining experience") {
    return new PriceTier({
      title: "Fine Dining",
      dishMin: 18,
      dishMax: 45,
      drinkMin: 8,
      drinkMax: 20,
      description,
    });
  }

  static premium(description = "Luxury dining with exceptional quality") {
    return new PriceTier({
      title: "Premium",
      dishMin: 45,
      dishMax: 150,
      drinkMin: 15,
      drinkMax: 50,
      description,
    });
  }
}

module.exports = PriceTier;
