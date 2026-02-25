/**
 * OpeningHour Model Definition
 * 
 * Subcollection: restaurants/{restaurantId}/opening_hours/{hourId}
 * 
 * This model defines the structure of an opening hour document in Firestore.
 */

/**
 * @typedef {Object} OpeningHour
 * @property {string} dayOfWeek - Day of the week (e.g., "Monday")
 * @property {string} open_time - Opening time (e.g., "08:00")
 * @property {string} close_time - Closing time (e.g., "22:00")
 * @property {boolean} isClosed - Whether the restaurant is closed on this day
 */

/**
 * OpeningHour model with validation and factory methods
 */
class OpeningHour {
  static COLLECTION_NAME = "opening_hours";
  
  static DAYS_OF_WEEK = [
    "Monday", "Tuesday", "Wednesday", "Thursday", 
    "Friday", "Saturday", "Sunday"
  ];

  /**
   * Create a new OpeningHour object
   * @param {Object} data - Opening hour data
   */
  constructor(data) {
    this.dayOfWeek = data.dayOfWeek || "";
    this.open_time = data.open_time || "00:00";
    this.close_time = data.close_time || "00:00";
    this.isClosed = data.isClosed !== undefined ? data.isClosed : false;
  }

  /**
   * Validate opening hour data
   * @returns {boolean}
   */
  validate() {
    if (!OpeningHour.DAYS_OF_WEEK.includes(this.dayOfWeek)) {
      throw new Error(`Day of week must be one of: ${OpeningHour.DAYS_OF_WEEK.join(", ")}`);
    }
    if (!this.isValidTimeFormat(this.open_time)) {
      throw new Error("Open time must be in HH:MM format");
    }
    if (!this.isValidTimeFormat(this.close_time)) {
      throw new Error("Close time must be in HH:MM format");
    }
    if (typeof this.isClosed !== "boolean") {
      throw new Error("isClosed must be a boolean");
    }
    return true;
  }

  /**
   * Check if time string is in valid HH:MM format
   * @param {string} time - Time string
   * @returns {boolean}
   */
  isValidTimeFormat(time) {
    const timeRegex = /^([0-1]?[0-9]|2[0-3]):[0-5][0-9]$/;
    return timeRegex.test(time);
  }

  /**
   * Convert to Firestore document format
   * @returns {Object}
   */
  toFirestore() {
    return {
      dayOfWeek: this.dayOfWeek,
      open_time: this.open_time,
      close_time: this.close_time,
      isClosed: this.isClosed,
    };
  }

  /**
   * Create from Firestore document
   * @param {Object} doc - Firestore document snapshot
   * @returns {OpeningHour}
   */
  static fromFirestore(doc) {
    return new OpeningHour(doc.data());
  }
}

module.exports = OpeningHour;
