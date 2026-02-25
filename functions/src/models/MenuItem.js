/**
 * MenuItem Model Definition
 * 
 * Subcollection: restaurants/{restaurantId}/menu/{menuItemId}
 * 
 * This model defines the structure of a menu item document in Firestore.
 */

/**
 * @typedef {Object} MenuItem
 * @property {string} item_name - Name of the menu item
 * @property {string} description - Item description
 * @property {number} price - Price in USD
 * @property {string} category - Category (e.g., "Sushi", "Drink", "Dessert")
 * @property {boolean} available - Whether the item is currently available
 */

/**
 * MenuItem model with validation and factory methods
 */
class MenuItem {
  static COLLECTION_NAME = "menu";
  
  static CATEGORIES = [
    "Appetizer", "Main Course", "Sushi", "Sashimi", "Nigiri", "Special Rolls",
    "Pizza", "Pasta", "Salad", "Soup", "Noodles", "Curry", "Rice",
    "Burgers", "Sides", "Dessert", "Beverage", "Drink", "Other"
  ];

  /**
   * Create a new MenuItem object
   * @param {Object} data - Menu item data
   */
  constructor(data) {
    this.item_name = data.item_name || "";
    this.description = data.description || "";
    this.price = data.price || 0;
    this.category = data.category || "Other";
    this.available = data.available !== undefined ? data.available : true;
  }

  /**
   * Validate menu item data
   * @returns {boolean}
   */
  validate() {
    if (!this.item_name || typeof this.item_name !== "string") {
      throw new Error("Menu item name is required");
    }
    if (typeof this.price !== "number" || this.price < 0) {
      throw new Error("Price must be a positive number");
    }
    if (typeof this.available !== "boolean") {
      throw new Error("Available must be a boolean");
    }
    return true;
  }

  /**
   * Convert to Firestore document format
   * @returns {Object}
   */
  toFirestore() {
    return {
      item_name: this.item_name,
      description: this.description,
      price: this.price,
      category: this.category,
      available: this.available,
    };
  }

  /**
   * Create from Firestore document
   * @param {Object} doc - Firestore document snapshot
   * @returns {MenuItem}
   */
  static fromFirestore(doc) {
    return new MenuItem(doc.data());
  }
}

module.exports = MenuItem;
