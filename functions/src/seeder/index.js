const db = firestore();

import { seedRestaurants } from "./seed.restaurants";
import { seedMenus } from "./seed.menus";
import { seedPromotions } from "./seed.promotions";

async function runSeed() {
  console.log("🚀 Starting Firestore seeding...");

  // 1. Insert restaurants
  await seedRestaurants(db);

  // 2. Get inserted restaurant IDs
  const snapshot = await db.collection("restaurants").get();
  const restaurantIds = snapshot.docs.map((doc) => doc.id);

  // 3. Insert menus
  await seedMenus(db, restaurantIds);

  // 4. Insert promotions
  await seedPromotions(db, restaurantIds);

  console.log("🎉 Firestore seeding complete!");
}

runSeed();