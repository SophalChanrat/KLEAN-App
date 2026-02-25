/**
 * Promotion Model Definition
 * 
 * Subcollection: restaurants/{restaurantId}/promotions/{promotionId}
 * 
 * This model defines the structure of a promotion document in Firestore.
 */

/**
 * @typedef {Object} Promotion
 * @property {string} title - Promotion title
 * @property {string} description - Promotion description
 * @property {Date} start_date - Start date of promotion
 * @property {Date} end_date - End date of promotion
 * @property {string} status - Status: "active" | "expired"
 */

/**
 * Promotion model with validation and factory methods
 */
class Promotion {
  static COLLECTION_NAME = "promotions";
  
  static STATUS_TYPES = ["active", "expired"];

  /**
   * Create a new Promotion object
   * @param {Object} data - Promotion data
   */
  constructor(data) {
    this.title = data.title || "";
    this.description = data.description || "";
    this.start_date = data.start_date || new Date();
    this.end_date = data.end_date || new Date();
    this.status = data.status || "active";
  }

  /**
   * Validate promotion data
   * @returns {boolean}
   */
  validate() {
    if (!this.title || typeof this.title !== "string") {
      throw new Error("Promotion title is required");
    }
    if (!this.description || typeof this.description !== "string") {
      throw new Error("Promotion description is required");
    }
    if (!(this.start_date instanceof Date)) {
      throw new Error("Start date must be a valid Date");
    }
    if (!(this.end_date instanceof Date)) {
      throw new Error("End date must be a valid Date");
    }
    if (this.end_date < this.start_date) {
      throw new Error("End date must be after start date");
    }
    if (!Promotion.STATUS_TYPES.includes(this.status)) {
      throw new Error(`Status must be one of: ${Promotion.STATUS_TYPES.join(", ")}`);
    }
    return true;
  }

  /**
   * Check if promotion is currently active
   * @returns {boolean}
   */
  isActive() {
    const now = new Date();
    return this.status === "active" && 
           now >= this.start_date && 
           now <= this.end_date;
  }

  /**
   * Convert to Firestore document format
   * @returns {Object}
   */
  toFirestore() {
    return {
      title: this.title,
      description: this.description,
      start_date: this.start_date,
      end_date: this.end_date,
      status: this.status,
    };
  }

  /**
   * Create from Firestore document
   * @param {Object} doc - Firestore document snapshot
   * @returns {Promotion}
   */
  static fromFirestore(doc) {
    const data = doc.data();
    return new Promotion({
      ...data,
      start_date: data.start_date?.toDate() || new Date(),
      end_date: data.end_date?.toDate() || new Date(),
    });
  }
}

module.exports = Promotion;
