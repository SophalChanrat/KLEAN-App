/**
 * Review Model Definition
 * 
 * Subcollection: restaurants/{restaurantId}/reviews/{reviewId}
 * 
 * This model defines the structure of a review document in Firestore.
 */

/**
 * @typedef {Object} Review
 * @property {number} rating - Rating from 1 to 5
 * @property {string} comment - Review comment
 * @property {Date} createdAt - Creation timestamp
 */

/**
 * Review model with validation and factory methods
 */
class Review {
  static COLLECTION_NAME = "reviews";
  
  static MIN_RATING = 1;
  static MAX_RATING = 5;

  /**
   * Create a new Review object
   * @param {Object} data - Review data
   */
  constructor(data) {
    this.rating = data.rating || 0;
    this.comment = data.comment || "";
    this.createdAt = data.createdAt || new Date();
  }

  /**
   * Validate review data
   * @returns {boolean}
   */
  validate() {
    if (typeof this.rating !== "number" || 
        this.rating < Review.MIN_RATING || 
        this.rating > Review.MAX_RATING) {
      throw new Error(`Rating must be between ${Review.MIN_RATING} and ${Review.MAX_RATING}`);
    }
    if (!this.comment || typeof this.comment !== "string") {
      throw new Error("Review comment is required");
    }
    return true;
  }

  /**
   * Convert to Firestore document format
   * @returns {Object}
   */
  toFirestore() {
    return {
      rating: this.rating,
      comment: this.comment,
      createdAt: this.createdAt,
    };
  }

  /**
   * Create from Firestore document
   * @param {Object} doc - Firestore document snapshot
   * @returns {Review}
   */
  static fromFirestore(doc) {
    const data = doc.data();
    return new Review({
      ...data,
      createdAt: data.createdAt?.toDate() || new Date(),
    });
  }
}

module.exports = Review;
