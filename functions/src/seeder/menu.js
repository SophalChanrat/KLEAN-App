import constants from "../src/config/constants";
const { COLLECTIONS } = constants;

async function seedMenus(db, restaurantIds) {
  const menus = [
    {
      restaurantId: restaurantIds[0],
      name: "Italian Classics",
      visible: true,
      items: [
        {
          name: "Margherita Pizza",
          price: 10,
          type: "FOOD",
          tags: ["vegetarian"],
          availability: true,
          isSignature: true,
        },
        {
          name: "Spaghetti Carbonara",
          price: 12,
          type: "FOOD",
          tags: ["non-vegetarian"],
          availability: true,
        },
      ],
    },
    {
      restaurantId: restaurantIds[1],
      name: "Sushi Menu",
      visible: true,
      items: [
        {
          name: "Salmon Sushi Set",
          price: 18,
          type: "FOOD",
          tags: ["halal"],
          availability: true,
          isSignature: true,
        },
      ],
    },
  ];

  for (let m of menus) {
    await db.collection(COLLECTIONS.MENUS).add(m);
    console.log("✅ Inserted menu:", m.name);
  }
}

export default { seedMenus };