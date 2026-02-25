/**
 * Media Model Definition
 * 
 * Subcollection: restaurants/{restaurantId}/media/{mediaId}
 * 
 * This model defines the structure of a media document in Firestore.
 */

/**
 * @typedef {Object} Media
 * @property {string} type - Media type: "image" | "video"
 * @property {string} url - URL to the media file
 * @property {string} caption - Caption/description for the media
 */

/**
 * Media model with validation and factory methods
 */
class Media {
  static COLLECTION_NAME = "media";
  
  static MEDIA_TYPES = ["image", "video"];

  /**
   * Create a new Media object
   * @param {Object} data - Media data
   */
  constructor(data) {
    this.type = data.type || "image";
    this.url = data.url || "";
    this.caption = data.caption || "";
  }

  /**
   * Validate media data
   * @returns {boolean}
   */
  validate() {
    if (!Media.MEDIA_TYPES.includes(this.type)) {
      throw new Error(`Media type must be one of: ${Media.MEDIA_TYPES.join(", ")}`);
    }
    if (!this.url || typeof this.url !== "string") {
      throw new Error("Media URL is required");
    }
    if (!this.isValidUrl(this.url)) {
      throw new Error("Media URL must be a valid URL");
    }
    return true;
  }

  /**
   * Check if URL is valid
   * @param {string} url - URL string
   * @returns {boolean}
   */
  isValidUrl(url) {
    try {
      new URL(url);
      return true;
    } catch {
      return false;
    }
  }

  /**
   * Convert to Firestore document format
   * @returns {Object}
   */
  toFirestore() {
    return {
      type: this.type,
      url: this.url,
      caption: this.caption,
    };
  }

  /**
   * Create from Firestore document
   * @param {Object} doc - Firestore document snapshot
   * @returns {Media}
   */
  static fromFirestore(doc) {
    return new Media(doc.data());
  }
}

module.exports = Media;
