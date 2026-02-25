/**
 * Opening Hours Query Module
 * Handles Firestore queries for opening_hours subcollection
 */

const { db } = require("../utils/firestore");
const { getRestaurantByName } = require("./restaurant.query");

// Days of week mapping
const DAYS_OF_WEEK = [
  "sunday",
  "monday",
  "tuesday",
  "wednesday",
  "thursday",
  "friday",
  "saturday",
];

/**
 * Get opening hours for a restaurant by restaurant ID
 * @param {string} restaurantId - Restaurant document ID
 * @returns {Promise<Array>} - Array of opening hours
 */
const getOpeningHoursByRestaurantId = async (restaurantId) => {
  try {
    const hoursRef = db
      .collection("restaurants")
      .doc(restaurantId)
      .collection("opening_hours");

    const snapshot = await hoursRef.get();

    if (snapshot.empty) {
      return [];
    }

    const hours = snapshot.docs.map((doc) => ({
      id: doc.id,
      ...doc.data(),
    }));

    // Sort by day of week
    return hours.sort((a, b) => {
      const dayA = DAYS_OF_WEEK.indexOf(a.dayOfWeek?.toLowerCase() || "");
      const dayB = DAYS_OF_WEEK.indexOf(b.dayOfWeek?.toLowerCase() || "");
      return dayA - dayB;
    });
  } catch (error) {
    console.error("Error getting opening hours by restaurant ID:", error);
    throw error;
  }
};

/**
 * Get opening hours for a restaurant by restaurant name
 * @param {string} restaurantName - Restaurant name
 * @param {string} day - Optional specific day to filter
 * @returns {Promise<Object>} - Object with restaurant info and opening hours
 */
const getOpeningHoursByRestaurantName = async (restaurantName, day = null) => {
  try {
    const restaurant = await getRestaurantByName(restaurantName);

    if (!restaurant) {
      return {
        found: false,
        restaurant: null,
        openingHours: [],
        message: `Could not find restaurant matching "${restaurantName}"`,
      };
    }

    let openingHours = await getOpeningHoursByRestaurantId(restaurant.id);

    // Filter by specific day if provided
    if (day) {
      const dayLower = day.toLowerCase();
      openingHours = openingHours.filter(
        (h) => h.dayOfWeek && h.dayOfWeek.toLowerCase() === dayLower
      );
    }

    return {
      found: true,
      restaurant: {
        id: restaurant.id,
        name: restaurant.name,
        address: restaurant.address,
      },
      openingHours,
    };
  } catch (error) {
    console.error("Error getting opening hours by restaurant name:", error);
    throw error;
  }
};

/**
 * Check if a restaurant is currently open
 * @param {string} restaurantId - Restaurant document ID
 * @returns {Promise<Object>} - Object with open status and current hours
 */
const isRestaurantOpen = async (restaurantId) => {
  try {
    const now = new Date();
    const currentDay = DAYS_OF_WEEK[now.getDay()];
    const currentTime = now.toTimeString().slice(0, 5); // HH:MM format

    const allHours = await getOpeningHoursByRestaurantId(restaurantId);
    const todayHours = allHours.find(
      (h) => h.dayOfWeek && h.dayOfWeek.toLowerCase() === currentDay
    );

    if (!todayHours) {
      return {
        isOpen: false,
        message: "No opening hours found for today",
        currentDay,
      };
    }

    const isOpen =
      currentTime >= todayHours.open_time &&
      currentTime <= todayHours.close_time;

    return {
      isOpen,
      currentDay,
      openTime: todayHours.open_time,
      closeTime: todayHours.close_time,
      message: isOpen
        ? `Open until ${todayHours.close_time}`
        : `Closed. Opens at ${todayHours.open_time}`,
    };
  } catch (error) {
    console.error("Error checking if restaurant is open:", error);
    throw error;
  }
};

module.exports = {
  getOpeningHoursByRestaurantId,
  getOpeningHoursByRestaurantName,
  isRestaurantOpen,
  DAYS_OF_WEEK,
};
