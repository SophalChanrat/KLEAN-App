/**
 * Menu Query Module
 * Handles Firestore queries for menu subcollection
 */

const { db } = require("../utils/firestore");
const { getRestaurantByName } = require("./restaurant.query");

/**
 * Get menu items for a restaurant by restaurant ID
 * @param {string} restaurantId - Restaurant document ID
 * @returns {Promise<Array>} - Array of menu items
 */
const getMenuByRestaurantId = async (restaurantId) => {
  try {
    const menuRef = db
      .collection("restaurants")
      .doc(restaurantId)
      .collection("menu");

    const snapshot = await menuRef.get();

    if (snapshot.empty) {
      return [];
    }

    return snapshot.docs.map((doc) => ({
      id: doc.id,
      ...doc.data(),
    }));
  } catch (error) {
    console.error("Error getting menu by restaurant ID:", error);
    throw error;
  }
};

/**
 * Get menu items for a restaurant by restaurant name
 * @param {string} restaurantName - Restaurant name
 * @returns {Promise<Object>} - Object with restaurant info and menu items
 */
const getMenuByRestaurantName = async (restaurantName) => {
  try {
    // First, find the restaurant
    const restaurant = await getRestaurantByName(restaurantName);

    if (!restaurant) {
      return {
        found: false,
        restaurant: null,
        menu: [],
        message: `Could not find restaurant matching "${restaurantName}"`,
      };
    }

    // Get menu items
    const menu = await getMenuByRestaurantId(restaurant.id);

    return {
      found: true,
      restaurant: {
        id: restaurant.id,
        name: restaurant.name,
        address: restaurant.address,
      },
      menu,
    };
  } catch (error) {
    console.error("Error getting menu by restaurant name:", error);
    throw error;
  }
};

/**
 * Search menu items across all restaurants
 * @param {string} itemName - Menu item name to search
 * @param {number} limit - Maximum results
 * @returns {Promise<Array>} - Array of menu items with restaurant info
 */
const searchMenuItems = async (itemName, limit = 10) => {
  try {
    // This requires searching across all restaurants
    const restaurantsSnapshot = await db.collection("restaurants").get();

    const results = [];
    const itemNameLower = itemName.toLowerCase();

    for (const restaurantDoc of restaurantsSnapshot.docs) {
      const menuSnapshot = await restaurantDoc.ref.collection("menu").get();

      for (const menuDoc of menuSnapshot.docs) {
        const menuData = menuDoc.data();
        if (
          menuData.item_name &&
          menuData.item_name.toLowerCase().includes(itemNameLower)
        ) {
          results.push({
            menuId: menuDoc.id,
            ...menuData,
            restaurant: {
              id: restaurantDoc.id,
              name: restaurantDoc.data().name,
            },
          });
        }

        if (results.length >= limit) break;
      }

      if (results.length >= limit) break;
    }

    return results;
  } catch (error) {
    console.error("Error searching menu items:", error);
    throw error;
  }
};

module.exports = {
  getMenuByRestaurantId,
  getMenuByRestaurantName,
  searchMenuItems,
};
