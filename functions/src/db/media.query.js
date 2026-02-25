/**
 * Media Query Module
 * 
 * Queries the media subcollection for restaurant media assets.
 * Path: restaurants/{restaurantId}/media/{mediaId}
 */

const { db } = require("../utils/firestore");

/**
 * Get all media for a specific restaurant
 * @param {string} restaurantId - The restaurant document ID
 * @returns {Promise<Array>} Array of media items
 */
async function getMediaByRestaurantId(restaurantId) {
  try {
    const mediaSnapshot = await db
      .collection("restaurants")
      .doc(restaurantId)
      .collection("media")
      .get();

    if (mediaSnapshot.empty) {
      return [];
    }

    return mediaSnapshot.docs.map((doc) => ({
      id: doc.id,
      ...doc.data(),
    }));
  } catch (error) {
    console.error(`Error fetching media for restaurant ${restaurantId}:`, error);
    return [];
  }
}

/**
 * Get media by type for a specific restaurant
 * @param {string} restaurantId - The restaurant document ID
 * @param {string} type - Media type: "image" or "video"
 * @returns {Promise<Array>} Array of media items of specified type
 */
async function getMediaByType(restaurantId, type) {
  try {
    const mediaSnapshot = await db
      .collection("restaurants")
      .doc(restaurantId)
      .collection("media")
      .where("type", "==", type)
      .get();

    if (mediaSnapshot.empty) {
      return [];
    }

    return mediaSnapshot.docs.map((doc) => ({
      id: doc.id,
      ...doc.data(),
    }));
  } catch (error) {
    console.error(`Error fetching ${type} media for restaurant ${restaurantId}:`, error);
    return [];
  }
}

/**
 * Get images for a specific restaurant
 * @param {string} restaurantId - The restaurant document ID
 * @returns {Promise<Array>} Array of image media items
 */
async function getRestaurantImages(restaurantId) {
  return getMediaByType(restaurantId, "image");
}

/**
 * Get videos for a specific restaurant
 * @param {string} restaurantId - The restaurant document ID
 * @returns {Promise<Array>} Array of video media items
 */
async function getRestaurantVideos(restaurantId) {
  return getMediaByType(restaurantId, "video");
}

/**
 * Get media for multiple restaurants
 * @param {Array<string>} restaurantIds - Array of restaurant document IDs
 * @returns {Promise<Object>} Object with restaurantId as key and media array as value
 */
async function getMediaForRestaurants(restaurantIds) {
  const results = {};

  await Promise.all(
    restaurantIds.map(async (restaurantId) => {
      results[restaurantId] = await getMediaByRestaurantId(restaurantId);
    })
  );

  return results;
}

/**
 * Search for restaurants with media matching a caption
 * @param {string} searchTerm - Search term to match against captions
 * @returns {Promise<Array>} Array of restaurants with matching media
 */
async function searchMediaByCaption(searchTerm) {
  try {
    const searchTermLower = searchTerm.toLowerCase();
    const restaurantsSnapshot = await db.collection("restaurants").get();
    const results = [];

    for (const restaurantDoc of restaurantsSnapshot.docs) {
      const mediaSnapshot = await restaurantDoc.ref.collection("media").get();
      
      const matchingMedia = mediaSnapshot.docs.filter((doc) => {
        const caption = doc.data().caption || "";
        return caption.toLowerCase().includes(searchTermLower);
      });

      if (matchingMedia.length > 0) {
        results.push({
          restaurant: {
            id: restaurantDoc.id,
            ...restaurantDoc.data(),
          },
          media: matchingMedia.map((doc) => ({
            id: doc.id,
            ...doc.data(),
          })),
        });
      }
    }

    return results;
  } catch (error) {
    console.error("Error searching media by caption:", error);
    return [];
  }
}

module.exports = {
  getMediaByRestaurantId,
  getMediaByType,
  getRestaurantImages,
  getRestaurantVideos,
  getMediaForRestaurants,
  searchMediaByCaption,
};
