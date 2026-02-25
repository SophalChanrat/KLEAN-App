/**
 * Seeder API Route
 * Seeds Firestore with sample restaurant data
 * Call POST /seed to seed data, POST /seed/clear to clear data
 */

const express = require("express");
const { db } = require("../utils/firestore");

const router = express.Router();

// Sample Restaurant Data
const restaurants = [
  {
    id: "sushi-world",
    data: {
      name: "Sushi World",
      address: "123 Riverside Street, Phnom Penh",
      phone: "+855 12 345 678",
      description: "Authentic Japanese sushi and sashimi restaurant with fresh daily catches",
      ambience: "Modern, Elegant, Romantic",
      priceTier: "High",
      cuisine: "Japanese",
    },
    menu: [
      { item_name: "Salmon Sashimi", price: 12.99, category: "Sashimi" },
      { item_name: "Tuna Nigiri Set", price: 15.99, category: "Nigiri" },
      { item_name: "Dragon Roll", price: 18.99, category: "Special Rolls" },
      { item_name: "Miso Soup", price: 4.99, category: "Soup" },
      { item_name: "Edamame", price: 5.99, category: "Appetizer" },
      { item_name: "Green Tea Ice Cream", price: 6.99, category: "Dessert" },
    ],
    promotions: [
      {
        title: "20% Off All Sushi Sets",
        description: "Get 20% off on all sushi sets every weekend!",
        start_date: new Date("2026-02-01"),
        end_date: new Date("2026-03-31"),
        status: "active",
      },
      {
        title: "Free Miso Soup",
        description: "Free miso soup with any order above $30",
        start_date: new Date("2026-02-15"),
        end_date: new Date("2026-02-28"),
        status: "active",
      },
    ],
    opening_hours: [
      { dayOfWeek: "Monday", open_time: "11:00", close_time: "22:00" },
      { dayOfWeek: "Tuesday", open_time: "11:00", close_time: "22:00" },
      { dayOfWeek: "Wednesday", open_time: "11:00", close_time: "22:00" },
      { dayOfWeek: "Thursday", open_time: "11:00", close_time: "22:00" },
      { dayOfWeek: "Friday", open_time: "11:00", close_time: "23:00" },
      { dayOfWeek: "Saturday", open_time: "10:00", close_time: "23:00" },
      { dayOfWeek: "Sunday", open_time: "10:00", close_time: "21:00" },
    ],
    reviews: [
      { rating: 5, comment: "Best sushi in town! Fresh and delicious.", author: "John D." },
      { rating: 4, comment: "Great ambience and friendly staff.", author: "Sarah M." },
      { rating: 5, comment: "The dragon roll is amazing!", author: "Mike L." },
    ],
  },
  {
    id: "pizza-paradise",
    data: {
      name: "Pizza Paradise",
      address: "456 Central Avenue, Phnom Penh",
      phone: "+855 23 456 789",
      description: "Italian pizzeria with wood-fired oven and homemade pasta",
      ambience: "Casual, Family-friendly, Cozy",
      priceTier: "Mid",
      cuisine: "Italian",
    },
    menu: [
      { item_name: "Margherita Pizza", price: 10.99, category: "Pizza" },
      { item_name: "Pepperoni Pizza", price: 12.99, category: "Pizza" },
      { item_name: "Four Cheese Pizza", price: 14.99, category: "Pizza" },
      { item_name: "Spaghetti Carbonara", price: 11.99, category: "Pasta" },
      { item_name: "Caesar Salad", price: 7.99, category: "Salad" },
      { item_name: "Tiramisu", price: 6.99, category: "Dessert" },
    ],
    promotions: [
      {
        title: "Buy 1 Get 1 Free Pizza",
        description: "Every Tuesday, buy any large pizza and get another one free!",
        start_date: new Date("2026-02-01"),
        end_date: new Date("2026-04-30"),
        status: "active",
      },
    ],
    opening_hours: [
      { dayOfWeek: "Monday", open_time: "10:00", close_time: "22:00" },
      { dayOfWeek: "Tuesday", open_time: "10:00", close_time: "22:00" },
      { dayOfWeek: "Wednesday", open_time: "10:00", close_time: "22:00" },
      { dayOfWeek: "Thursday", open_time: "10:00", close_time: "22:00" },
      { dayOfWeek: "Friday", open_time: "10:00", close_time: "23:00" },
      { dayOfWeek: "Saturday", open_time: "09:00", close_time: "23:00" },
      { dayOfWeek: "Sunday", open_time: "09:00", close_time: "21:00" },
    ],
    reviews: [
      { rating: 5, comment: "Authentic Italian pizza! Love it!", author: "Anna K." },
      { rating: 4, comment: "Great for family dinners.", author: "David W." },
      { rating: 4, comment: "The carbonara is to die for!", author: "Emma S." },
    ],
  },
  {
    id: "khmer-kitchen",
    data: {
      name: "Khmer Kitchen",
      address: "789 Traditional Lane, Phnom Penh",
      phone: "+855 34 567 890",
      description: "Traditional Cambodian cuisine with a modern twist",
      ambience: "Traditional, Cultural, Relaxed",
      priceTier: "Budget",
      cuisine: "Cambodian",
    },
    menu: [
      { item_name: "Fish Amok", price: 8.99, category: "Main Course" },
      { item_name: "Lok Lak Beef", price: 9.99, category: "Main Course" },
      { item_name: "Khmer Curry", price: 7.99, category: "Main Course" },
      { item_name: "Spring Rolls", price: 4.99, category: "Appetizer" },
      { item_name: "Mango Sticky Rice", price: 5.99, category: "Dessert" },
      { item_name: "Iced Coffee", price: 2.99, category: "Beverage" },
    ],
    promotions: [
      {
        title: "Lunch Special - 15% Off",
        description: "15% off all main courses from 11am to 2pm",
        start_date: new Date("2026-01-01"),
        end_date: new Date("2026-12-31"),
        status: "active",
      },
    ],
    opening_hours: [
      { dayOfWeek: "Monday", open_time: "07:00", close_time: "21:00" },
      { dayOfWeek: "Tuesday", open_time: "07:00", close_time: "21:00" },
      { dayOfWeek: "Wednesday", open_time: "07:00", close_time: "21:00" },
      { dayOfWeek: "Thursday", open_time: "07:00", close_time: "21:00" },
      { dayOfWeek: "Friday", open_time: "07:00", close_time: "22:00" },
      { dayOfWeek: "Saturday", open_time: "08:00", close_time: "22:00" },
      { dayOfWeek: "Sunday", open_time: "08:00", close_time: "20:00" },
    ],
    reviews: [
      { rating: 5, comment: "Best Fish Amok I've ever had!", author: "Tom H." },
      { rating: 5, comment: "Authentic Khmer flavors at great prices.", author: "Lisa P." },
      { rating: 4, comment: "Friendly service and delicious food.", author: "Chris R." },
    ],
  },
  {
    id: "burger-house",
    data: {
      name: "Burger House",
      address: "321 Fast Food Street, Phnom Penh",
      phone: "+855 45 678 901",
      description: "Gourmet burgers and craft beers in a fun atmosphere",
      ambience: "Casual, Fun, Lively",
      priceTier: "Mid",
      cuisine: "American",
    },
    menu: [
      { item_name: "Classic Cheeseburger", price: 9.99, category: "Burgers" },
      { item_name: "Bacon BBQ Burger", price: 12.99, category: "Burgers" },
      { item_name: "Veggie Burger", price: 10.99, category: "Burgers" },
      { item_name: "Loaded Fries", price: 6.99, category: "Sides" },
      { item_name: "Onion Rings", price: 5.99, category: "Sides" },
      { item_name: "Milkshake", price: 5.99, category: "Beverage" },
    ],
    promotions: [
      {
        title: "Happy Hour - 50% Off Drinks",
        description: "50% off all drinks from 5pm to 7pm daily",
        start_date: new Date("2026-02-01"),
        end_date: new Date("2026-06-30"),
        status: "active",
      },
    ],
    opening_hours: [
      { dayOfWeek: "Monday", open_time: "11:00", close_time: "23:00" },
      { dayOfWeek: "Tuesday", open_time: "11:00", close_time: "23:00" },
      { dayOfWeek: "Wednesday", open_time: "11:00", close_time: "23:00" },
      { dayOfWeek: "Thursday", open_time: "11:00", close_time: "23:00" },
      { dayOfWeek: "Friday", open_time: "11:00", close_time: "00:00" },
      { dayOfWeek: "Saturday", open_time: "10:00", close_time: "00:00" },
      { dayOfWeek: "Sunday", open_time: "10:00", close_time: "22:00" },
    ],
    reviews: [
      { rating: 4, comment: "Juicy burgers and cold beers!", author: "Jake M." },
      { rating: 5, comment: "The bacon BBQ burger is incredible!", author: "Nicole T." },
      { rating: 4, comment: "Great place to hang out with friends.", author: "Ryan B." },
    ],
  },
  {
    id: "thai-spice",
    data: {
      name: "Thai Spice",
      address: "567 Spicy Road, Phnom Penh",
      phone: "+855 56 789 012",
      description: "Authentic Thai cuisine with bold flavors and fresh ingredients",
      ambience: "Vibrant, Colorful, Exotic",
      priceTier: "Mid",
      cuisine: "Thai",
    },
    menu: [
      { item_name: "Pad Thai", price: 9.99, category: "Noodles" },
      { item_name: "Green Curry", price: 10.99, category: "Curry" },
      { item_name: "Tom Yum Soup", price: 7.99, category: "Soup" },
      { item_name: "Mango Salad", price: 6.99, category: "Salad" },
      { item_name: "Thai Fried Rice", price: 8.99, category: "Rice" },
      { item_name: "Coconut Ice Cream", price: 4.99, category: "Dessert" },
    ],
    promotions: [
      {
        title: "Free Appetizer",
        description: "Free appetizer with orders over $25",
        start_date: new Date("2026-02-10"),
        end_date: new Date("2026-03-10"),
        status: "active",
      },
    ],
    opening_hours: [
      { dayOfWeek: "Monday", open_time: "11:00", close_time: "21:30" },
      { dayOfWeek: "Tuesday", open_time: "11:00", close_time: "21:30" },
      { dayOfWeek: "Wednesday", open_time: "11:00", close_time: "21:30" },
      { dayOfWeek: "Thursday", open_time: "11:00", close_time: "21:30" },
      { dayOfWeek: "Friday", open_time: "11:00", close_time: "22:30" },
      { dayOfWeek: "Saturday", open_time: "10:30", close_time: "22:30" },
      { dayOfWeek: "Sunday", open_time: "10:30", close_time: "21:00" },
    ],
    reviews: [
      { rating: 5, comment: "The Pad Thai is perfectly balanced!", author: "Amy C." },
      { rating: 4, comment: "Spicy and delicious green curry.", author: "Kevin L." },
      { rating: 5, comment: "Feels like eating in Bangkok!", author: "Sophie W." },
    ],
  },
];

/**
 * POST /seed
 * Seed all restaurant data
 */
router.post("/", async (req, res) => {
  try {
    const results = [];

    for (const restaurant of restaurants) {
      // Create restaurant document
      const restaurantRef = db.collection("restaurants").doc(restaurant.id);
      await restaurantRef.set(restaurant.data);

      // Add menu items
      for (const menuItem of restaurant.menu) {
        await restaurantRef.collection("menu").add(menuItem);
      }

      // Add promotions
      for (const promo of restaurant.promotions) {
        await restaurantRef.collection("promotions").add(promo);
      }

      // Add opening hours
      for (const hours of restaurant.opening_hours) {
        await restaurantRef.collection("opening_hours").add(hours);
      }

      // Add reviews
      for (const review of restaurant.reviews) {
        await restaurantRef.collection("reviews").add({
          ...review,
          createdAt: new Date(),
        });
      }

      results.push({
        name: restaurant.data.name,
        menu: restaurant.menu.length,
        promotions: restaurant.promotions.length,
        reviews: restaurant.reviews.length,
      });
    }

    res.status(200).json({
      success: true,
      message: "Data seeded successfully",
      restaurants: results,
      summary: {
        totalRestaurants: restaurants.length,
        totalMenuItems: restaurants.reduce((sum, r) => sum + r.menu.length, 0),
        totalPromotions: restaurants.reduce((sum, r) => sum + r.promotions.length, 0),
        totalReviews: restaurants.reduce((sum, r) => sum + r.reviews.length, 0),
      },
    });
  } catch (error) {
    console.error("Error seeding data:", error);
    res.status(500).json({
      success: false,
      error: "Failed to seed data",
      details: error.message,
    });
  }
});

/**
 * DELETE /seed
 * Clear all restaurant data
 */
router.delete("/", async (req, res) => {
  try {
    const restaurantsSnapshot = await db.collection("restaurants").get();
    let deletedCount = 0;

    for (const doc of restaurantsSnapshot.docs) {
      // Delete subcollections
      const subcollections = ["menu", "promotions", "opening_hours", "reviews"];
      for (const subcol of subcollections) {
        const subSnapshot = await doc.ref.collection(subcol).get();
        for (const subDoc of subSnapshot.docs) {
          await subDoc.ref.delete();
        }
      }
      // Delete restaurant document
      await doc.ref.delete();
      deletedCount++;
    }

    res.status(200).json({
      success: true,
      message: "Data cleared successfully",
      deletedRestaurants: deletedCount,
    });
  } catch (error) {
    console.error("Error clearing data:", error);
    res.status(500).json({
      success: false,
      error: "Failed to clear data",
      details: error.message,
    });
  }
});

/**
 * GET /seed/status
 * Check current data status
 */
router.get("/status", async (req, res) => {
  try {
    const restaurantsSnapshot = await db.collection("restaurants").get();
    const restaurantsList = [];

    for (const doc of restaurantsSnapshot.docs) {
      const menuSnapshot = await doc.ref.collection("menu").get();
      const promoSnapshot = await doc.ref.collection("promotions").get();
      const reviewSnapshot = await doc.ref.collection("reviews").get();

      restaurantsList.push({
        id: doc.id,
        name: doc.data().name,
        menuItems: menuSnapshot.size,
        promotions: promoSnapshot.size,
        reviews: reviewSnapshot.size,
      });
    }

    res.status(200).json({
      success: true,
      totalRestaurants: restaurantsSnapshot.size,
      restaurants: restaurantsList,
    });
  } catch (error) {
    console.error("Error checking status:", error);
    res.status(500).json({
      success: false,
      error: "Failed to check status",
      details: error.message,
    });
  }
});

module.exports = router;
