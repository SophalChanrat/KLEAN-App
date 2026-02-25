/**
 * Seeder API Route
 * 
 * Seeds Firestore with complete restaurant data including:
 * - 10 restaurants in Phnom Penh
 * - 5-8 menu items per restaurant
 * - 1-3 promotions per restaurant
 * - Full opening hours (Mon-Sun)
 * - 3-5 reviews per restaurant
 * - 2+ media images per restaurant
 * 
 * Endpoints:
 *   POST /seed         - Seed all data (clears existing first)
 *   DELETE /seed       - Clear all data
 *   GET /seed/status   - Get current data statistics
 */

const express = require("express");
const { db } = require("../utils/firestore");
const restaurants = require("../seeder/restaurantData");

const router = express.Router();

/**
 * Seed a single restaurant with all subcollections
 */
async function seedRestaurant(restaurant) {
  const { id, data, menu, promotions, opening_hours, reviews, media } = restaurant;

  // Create restaurant document with timestamp
  const restaurantRef = db.collection("restaurants").doc(id);
  await restaurantRef.set({
    ...data,
    createdAt: new Date(),
  });

  // Use batched writes for efficiency
  let batch = db.batch();
  let operationCount = 0;
  const BATCH_LIMIT = 450;

  const commitIfNeeded = async () => {
    if (operationCount >= BATCH_LIMIT) {
      await batch.commit();
      batch = db.batch();
      operationCount = 0;
    }
  };

  // Add menu items
  for (const menuItem of menu) {
    const menuRef = restaurantRef.collection("menu").doc();
    batch.set(menuRef, menuItem);
    operationCount++;
    await commitIfNeeded();
  }

  // Add promotions with timestamps
  for (const promo of promotions) {
    const promoRef = restaurantRef.collection("promotions").doc();
    batch.set(promoRef, {
      ...promo,
      start_date: new Date(promo.start_date),
      end_date: new Date(promo.end_date),
    });
    operationCount++;
    await commitIfNeeded();
  }

  // Add opening hours
  for (const hours of opening_hours) {
    const hoursRef = restaurantRef.collection("opening_hours").doc();
    batch.set(hoursRef, hours);
    operationCount++;
    await commitIfNeeded();
  }

  // Add reviews with timestamps
  for (const review of reviews) {
    const reviewRef = restaurantRef.collection("reviews").doc();
    batch.set(reviewRef, {
      rating: review.rating,
      comment: review.comment,
      createdAt: new Date(review.createdAt),
    });
    operationCount++;
    await commitIfNeeded();
  }

  // Add media
  for (const mediaItem of media) {
    const mediaRef = restaurantRef.collection("media").doc();
    batch.set(mediaRef, mediaItem);
    operationCount++;
    await commitIfNeeded();
  }

  // Commit remaining operations
  if (operationCount > 0) {
    await batch.commit();
  }

  return {
    name: data.name,
    menu: menu.length,
    promotions: promotions.length,
    opening_hours: opening_hours.length,
    reviews: reviews.length,
    media: media.length,
  };
}

/**
 * Clear all existing restaurant data
 */
async function clearAllData() {
  const restaurantsSnapshot = await db.collection("restaurants").get();
  const subcollections = ["menu", "promotions", "opening_hours", "reviews", "media"];

  let deletedRestaurants = 0;
  let deletedSubDocs = 0;

  for (const doc of restaurantsSnapshot.docs) {
    // Delete all subcollections
    for (const subcol of subcollections) {
      const subSnapshot = await doc.ref.collection(subcol).get();
      const batch = db.batch();
      subSnapshot.docs.forEach((subDoc) => {
        batch.delete(subDoc.ref);
        deletedSubDocs++;
      });
      await batch.commit();
    }

    // Delete restaurant document
    await doc.ref.delete();
    deletedRestaurants++;
  }

  return { deletedRestaurants, deletedSubDocs };
}

/**
 * Get current database statistics
 */
async function getDataStats() {
  const restaurantsSnapshot = await db.collection("restaurants").get();

  const stats = {
    restaurants: restaurantsSnapshot.size,
    menu: 0,
    promotions: 0,
    opening_hours: 0,
    reviews: 0,
    media: 0,
    restaurantDetails: [],
  };

  for (const doc of restaurantsSnapshot.docs) {
    const data = doc.data();
    const menuSnapshot = await doc.ref.collection("menu").get();
    const promoSnapshot = await doc.ref.collection("promotions").get();
    const hoursSnapshot = await doc.ref.collection("opening_hours").get();
    const reviewsSnapshot = await doc.ref.collection("reviews").get();
    const mediaSnapshot = await doc.ref.collection("media").get();

    stats.menu += menuSnapshot.size;
    stats.promotions += promoSnapshot.size;
    stats.opening_hours += hoursSnapshot.size;
    stats.reviews += reviewsSnapshot.size;
    stats.media += mediaSnapshot.size;

    stats.restaurantDetails.push({
      id: doc.id,
      name: data.name,
      cuisineType: data.cuisineType,
      menu: menuSnapshot.size,
      promotions: promoSnapshot.size,
      reviews: reviewsSnapshot.size,
      media: mediaSnapshot.size,
    });
  }

  stats.totalDocuments =
    stats.restaurants +
    stats.menu +
    stats.promotions +
    stats.opening_hours +
    stats.reviews +
    stats.media;

  return stats;
}

/**
 * POST /seed - Seed all restaurant data
 */
router.post("/", async (req, res) => {
  try {
    console.log("🌱 Starting data seeding...");

    // Clear existing data first
    const clearResult = await clearAllData();
    console.log(`🗑️  Cleared ${clearResult.deletedRestaurants} restaurants`);

    // Seed all restaurants
    const results = [];
    for (const restaurant of restaurants) {
      const result = await seedRestaurant(restaurant);
      results.push(result);
      console.log(`✅ Seeded: ${result.name}`);
    }

    // Calculate totals
    const totals = results.reduce(
      (acc, r) => ({
        menu: acc.menu + r.menu,
        promotions: acc.promotions + r.promotions,
        opening_hours: acc.opening_hours + r.opening_hours,
        reviews: acc.reviews + r.reviews,
        media: acc.media + r.media,
      }),
      { menu: 0, promotions: 0, opening_hours: 0, reviews: 0, media: 0 }
    );

    const response = {
      success: true,
      message: "Data seeded successfully",
      summary: {
        restaurants: restaurants.length,
        menuItems: totals.menu,
        promotions: totals.promotions,
        openingHours: totals.opening_hours,
        reviews: totals.reviews,
        mediaItems: totals.media,
        totalDocuments:
          restaurants.length +
          totals.menu +
          totals.promotions +
          totals.opening_hours +
          totals.reviews +
          totals.media,
      },
      restaurants: results,
    };

    console.log("🎉 Data seeding completed!");
    res.status(200).json(response);
  } catch (error) {
    console.error("❌ Error seeding data:", error);
    res.status(500).json({
      success: false,
      error: error.message,
    });
  }
});

/**
 * DELETE /seed - Clear all restaurant data
 */
router.delete("/", async (req, res) => {
  try {
    console.log("🗑️  Clearing all data...");

    const result = await clearAllData();

    res.status(200).json({
      success: true,
      message: "All data cleared successfully",
      deletedRestaurants: result.deletedRestaurants,
      deletedSubcollectionDocs: result.deletedSubDocs,
    });
  } catch (error) {
    console.error("❌ Error clearing data:", error);
    res.status(500).json({
      success: false,
      error: error.message,
    });
  }
});

/**
 * GET /seed/status - Get current database statistics
 */
router.get("/status", async (req, res) => {
  try {
    const stats = await getDataStats();

    res.status(200).json({
      success: true,
      data: stats,
    });
  } catch (error) {
    console.error("❌ Error getting stats:", error);
    res.status(500).json({
      success: false,
      error: error.message,
    });
  }
});

module.exports = router;
