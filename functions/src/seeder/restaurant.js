import constants from "../src/config/constants";
const { COLLECTIONS } = constants;

async function seedRestaurants(db) {
  const restaurants = [
    {
      name: "Klean Italian Bistro",
      cuisine: "Italian",
      category: "Casual Dining",
      priceTier: "MID_RANGE",
      status: "OPEN",
      address: "Street 271, Phnom Penh",
      phone: "+855 12 345 678",
      ambience: ["cozy", "romantic"],
      hasPrivateRooms: true,
    },
    {
      name: "Sushi World",
      cuisine: "Japanese",
      category: "Fine Dining",
      priceTier: "PREMIUM",
      status: "OPEN",
      address: "BKK1, Phnom Penh",
      phone: "+855 98 222 333",
      ambience: ["luxury", "quiet"],
      hasPrivateRooms: false,
    },
    {
      name: "Burger Hub",
      cuisine: "American",
      category: "Fast Food",
      priceTier: "BUDGET",
      status: "OPEN",
      address: "Russian Market",
      phone: "+855 77 999 111",
      ambience: ["family", "casual"],
      hasPrivateRooms: false,
    },
  ];

  for (let r of restaurants) {
    await db.collection(COLLECTIONS.RESTAURANTS).add(r);
    console.log("✅ Inserted restaurant:", r.name);
  }
}

export default { seedRestaurants };