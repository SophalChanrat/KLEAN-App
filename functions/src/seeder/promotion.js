import constants from "../src/config/constants";
const { COLLECTIONS } = constants;

async function seedPromotions(db, restaurantIds) {
  const promotions = [
    {
      restaurant: restaurantIds[0],
      title: "Student Discount",
      description: "10% off for students!",
      discountPercent: 10,
      startDate: "2026-01-01",
      endDate: "2026-12-31",
      status: "active",
    },
    {
      restaurant: restaurantIds[2],
      title: "Burger Combo Deal",
      description: "Buy 1 get 1 free!",
      discountPercent: 50,
      startDate: "2026-02-01",
      endDate: "2026-03-01",
      status: "active",
    },
  ];

  for (let p of promotions) {
    await db.collection(COLLECTIONS.PROMOTIONS).add(p);
    console.log("✅ Inserted promo:", p.title);
  }
}

export default { seedPromotions };