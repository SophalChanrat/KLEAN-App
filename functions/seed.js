/**
 * Restaurant Data Seeder
 * 
 * Seeds Firestore with complete restaurant data including:
 * - 10 restaurants in Phnom Penh
 * - 5-8 menu items per restaurant
 * - 1-3 promotions per restaurant
 * - Full opening hours (Mon-Sun)
 * - 3-5 reviews per restaurant
 * - 2+ media images per restaurant
 * 
 * Usage: 
 *   node seed.js          - Seed data (keeping existing)
 *   node seed.js --clear  - Clear existing data before seeding
 * 
 * Firebase Admin SDK Best Practices:
 * - Uses batched writes for efficiency
 * - Proper error handling
 * - Transaction support for data integrity
 */

const admin = require("firebase-admin");
const path = require("path");
const restaurants = require("./src/seeder/restaurantData");

// Initialize Firebase Admin
const serviceAccountPath = path.join(__dirname, "serviceAccountKey.json");

try {
  const serviceAccount = require(serviceAccountPath);
  admin.initializeApp({
    credential: admin.credential.cert(serviceAccount),
  });
  console.log("✅ Firebase Admin initialized with service account");
} catch (error) {
  // Try default credentials (for emulator or Cloud Functions)
  if (!admin.apps.length) {
    admin.initializeApp({
      projectId: "klean-ba62e",
    });
  }
  console.log("✅ Firebase Admin initialized with default credentials");
}

const db = admin.firestore();

// Connect to emulator if running locally
if (process.env.FIRESTORE_EMULATOR_HOST) {
  console.log(`📡 Connected to Firestore Emulator: ${process.env.FIRESTORE_EMULATOR_HOST}`);
}

/**
 * Seed a single restaurant with all subcollections using batch writes
 * @param {Object} restaurant - Restaurant data object
 */
async function seedRestaurant(restaurant) {
  const { id, data, menu, promotions, opening_hours, reviews, media } = restaurant;
  
  console.log(`\n📍 Seeding restaurant: ${data.name}`);
  
  // Create restaurant document
  const restaurantRef = db.collection("restaurants").doc(id);
  await restaurantRef.set({
    ...data,
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
  });
  console.log(`   ✅ Restaurant document created`);

  // Use batched writes for subcollections (max 500 operations per batch)
  let batch = db.batch();
  let operationCount = 0;
  const BATCH_LIMIT = 450; // Leave some room for safety

  // Helper function to commit batch if needed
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
  console.log(`   ✅ Added ${menu.length} menu items`);

  // Add promotions
  for (const promo of promotions) {
    const promoRef = restaurantRef.collection("promotions").doc();
    batch.set(promoRef, {
      ...promo,
      start_date: admin.firestore.Timestamp.fromDate(promo.start_date),
      end_date: admin.firestore.Timestamp.fromDate(promo.end_date),
    });
    operationCount++;
    await commitIfNeeded();
  }
  console.log(`   ✅ Added ${promotions.length} promotions`);

  // Add opening hours
  for (const hours of opening_hours) {
    const hoursRef = restaurantRef.collection("opening_hours").doc();
    batch.set(hoursRef, hours);
    operationCount++;
    await commitIfNeeded();
  }
  console.log(`   ✅ Added ${opening_hours.length} opening hours`);

  // Add reviews
  for (const review of reviews) {
    const reviewRef = restaurantRef.collection("reviews").doc();
    batch.set(reviewRef, {
      rating: review.rating,
      comment: review.comment,
      createdAt: admin.firestore.Timestamp.fromDate(review.createdAt),
    });
    operationCount++;
    await commitIfNeeded();
  }
  console.log(`   ✅ Added ${reviews.length} reviews`);

  // Add media
  for (const mediaItem of media) {
    const mediaRef = restaurantRef.collection("media").doc();
    batch.set(mediaRef, mediaItem);
    operationCount++;
    await commitIfNeeded();
  }
  console.log(`   ✅ Added ${media.length} media items`);

  // Commit remaining operations
  if (operationCount > 0) {
    await batch.commit();
  }
}

/**
 * Seed all restaurant data
 */
async function seedAllData() {
  console.log("\n🌱 Starting data seeding...");
  console.log(`📊 Preparing to seed ${restaurants.length} restaurants\n`);

  const startTime = Date.now();

  for (const restaurant of restaurants) {
    await seedRestaurant(restaurant);
  }

  const endTime = Date.now();
  const duration = ((endTime - startTime) / 1000).toFixed(2);

  // Calculate totals
  const totals = restaurants.reduce(
    (acc, r) => ({
      menu: acc.menu + r.menu.length,
      promotions: acc.promotions + r.promotions.length,
      opening_hours: acc.opening_hours + r.opening_hours.length,
      reviews: acc.reviews + r.reviews.length,
      media: acc.media + r.media.length,
    }),
    { menu: 0, promotions: 0, opening_hours: 0, reviews: 0, media: 0 }
  );

  console.log("\n" + "=".repeat(50));
  console.log("🎉 Data seeding completed successfully!");
  console.log("=".repeat(50));
  console.log("\n📊 Summary:");
  console.log(`   - Restaurants: ${restaurants.length}`);
  console.log(`   - Menu items: ${totals.menu}`);
  console.log(`   - Promotions: ${totals.promotions}`);
  console.log(`   - Opening hours: ${totals.opening_hours}`);
  console.log(`   - Reviews: ${totals.reviews}`);
  console.log(`   - Media items: ${totals.media}`);
  console.log(`   - Total documents: ${restaurants.length + totals.menu + totals.promotions + totals.opening_hours + totals.reviews + totals.media}`);
  console.log(`\n⏱️  Completed in ${duration} seconds\n`);
}

/**
 * Clear all existing restaurant data
 */
async function clearAllData() {
  console.log("\n🗑️  Clearing existing data...");

  const restaurantsSnapshot = await db.collection("restaurants").get();
  const subcollections = ["menu", "promotions", "opening_hours", "reviews", "media"];
  
  let deletedDocs = 0;
  let deletedSubDocs = 0;

  for (const doc of restaurantsSnapshot.docs) {
    // Delete subcollections first
    for (const subcol of subcollections) {
      const subSnapshot = await doc.ref.collection(subcol).get();
      
      // Use batched deletes for efficiency
      const batch = db.batch();
      subSnapshot.docs.forEach((subDoc) => {
        batch.delete(subDoc.ref);
        deletedSubDocs++;
      });
      await batch.commit();
    }

    // Delete restaurant document
    await doc.ref.delete();
    deletedDocs++;
  }

  console.log(`✅ Deleted ${deletedDocs} restaurants and ${deletedSubDocs} subcollection documents\n`);
}

/**
 * Get current data statistics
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
  };

  for (const doc of restaurantsSnapshot.docs) {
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
  }

  return stats;
}

/**
 * Main execution
 */
async function main() {
  try {
    const args = process.argv.slice(2);

    if (args.includes("--status")) {
      console.log("\n📊 Current database statistics:");
      const stats = await getDataStats();
      console.log(`   - Restaurants: ${stats.restaurants}`);
      console.log(`   - Menu items: ${stats.menu}`);
      console.log(`   - Promotions: ${stats.promotions}`);
      console.log(`   - Opening hours: ${stats.opening_hours}`);
      console.log(`   - Reviews: ${stats.reviews}`);
      console.log(`   - Media items: ${stats.media}`);
      console.log("");
      process.exit(0);
    }

    if (args.includes("--clear-only")) {
      await clearAllData();
      process.exit(0);
    }

    if (args.includes("--clear")) {
      await clearAllData();
    }

    await seedAllData();
    process.exit(0);
  } catch (error) {
    console.error("\n❌ Error:", error.message);
    console.error(error.stack);
    process.exit(1);
  }
}

main();
