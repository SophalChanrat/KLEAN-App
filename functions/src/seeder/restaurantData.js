/**
 * Complete Restaurant Seed Data
 * 
 * Contains 10 restaurants in Phnom Penh with:
 * - 5-8 menu items each
 * - 1-3 promotions each
 * - Full opening hours (Mon-Sun)
 * - 3-5 reviews each
 * - 2+ media images each
 */

const restaurants = [
  // ============================================
  // Restaurant 1: Sushi World
  // ============================================
  {
    id: "sushi-world",
    data: {
      name: "Sushi World",
      address: "123 Riverside Street, BKK1, Phnom Penh, Cambodia",
      googleMapLink: "https://maps.google.com/?q=11.5749,104.9200",
      latitude: 11.5749,
      longitude: 104.9200,
      phone: "+85512345678",
      description: "Authentic Japanese sushi and sashimi restaurant with fresh daily catches from Tokyo fish markets. Elegant dining experience with master sushi chefs.",
      ambience: "romantic",
      priceTier: {
        title: "Fine Dining",
        dishMin: 14.99,
        dishMax: 18.99,
        drinkMin: 6.99,
        drinkMax: 12.99,
        description: "Premium Japanese dining with fresh imported ingredients",
      },
      cuisineType: "Japanese",
      features: ["wifi", "airConditioning", "reservation", "creditCard", "privateRoom"],
      status: "open",
      avgRating: 4.7,
      createdAt: new Date(),
    },
    menu: [
      { item_name: "Salmon Sashimi", description: "8 pieces of fresh Atlantic salmon sashimi", price: 14.99, category: "Sashimi", available: true },
      { item_name: "Tuna Nigiri Set", description: "6 pieces of premium bluefin tuna nigiri", price: 18.99, category: "Nigiri", available: true },
      { item_name: "Dragon Roll", description: "Eel, cucumber, avocado with eel sauce", price: 16.99, category: "Special Rolls", available: true },
      { item_name: "Rainbow Roll", description: "California roll topped with assorted sashimi", price: 15.99, category: "Special Rolls", available: true },
      { item_name: "Miso Soup", description: "Traditional Japanese miso soup with tofu and seaweed", price: 4.99, category: "Soup", available: true },
      { item_name: "Edamame", description: "Steamed soybeans with sea salt", price: 5.99, category: "Appetizer", available: true },
      { item_name: "Green Tea Ice Cream", description: "Creamy matcha ice cream", price: 6.99, category: "Dessert", available: true },
      { item_name: "Japanese Sake", description: "Premium cold sake (300ml)", price: 12.99, category: "Drink", available: true },
    ],
    promotions: [
      {
        title: "20% Off All Sushi Sets",
        description: "Get 20% off on all sushi sets every weekend! Valid for dine-in only.",
        start_date: new Date("2026-02-01"),
        end_date: new Date("2026-03-31"),
        status: "active",
      },
      {
        title: "Free Miso Soup",
        description: "Complimentary miso soup with any order above $30",
        start_date: new Date("2026-02-15"),
        end_date: new Date("2026-04-30"),
        status: "active",
      },
    ],
    opening_hours: [
      { dayOfWeek: "Monday", open_time: "11:00", close_time: "22:00", isClosed: false },
      { dayOfWeek: "Tuesday", open_time: "11:00", close_time: "22:00", isClosed: false },
      { dayOfWeek: "Wednesday", open_time: "11:00", close_time: "22:00", isClosed: false },
      { dayOfWeek: "Thursday", open_time: "11:00", close_time: "22:00", isClosed: false },
      { dayOfWeek: "Friday", open_time: "11:00", close_time: "23:00", isClosed: false },
      { dayOfWeek: "Saturday", open_time: "10:00", close_time: "23:00", isClosed: false },
      { dayOfWeek: "Sunday", open_time: "10:00", close_time: "21:00", isClosed: false },
    ],
    reviews: [
      { rating: 5, comment: "Best sushi in Phnom Penh! The fish is incredibly fresh and the presentation is beautiful.", createdAt: new Date("2026-01-15") },
      { rating: 5, comment: "Amazing dragon roll! The chef is truly skilled. Perfect for date night.", createdAt: new Date("2026-01-20") },
      { rating: 4, comment: "Great quality but a bit pricey. Worth it for special occasions.", createdAt: new Date("2026-02-01") },
      { rating: 5, comment: "Authentic Japanese experience. The sake selection is excellent.", createdAt: new Date("2026-02-10") },
    ],
    media: [
      { type: "image", url: "https://storage.googleapis.com/klean-app/restaurants/sushi-world/dining-area.jpg", caption: "Elegant dining area with traditional Japanese decor" },
      { type: "image", url: "https://storage.googleapis.com/klean-app/restaurants/sushi-world/sushi-platter.jpg", caption: "Fresh sushi platter prepared by our master chef" },
      { type: "image", url: "https://storage.googleapis.com/klean-app/restaurants/sushi-world/exterior.jpg", caption: "Restaurant exterior on Riverside" },
    ],
  },

  // ============================================
  // Restaurant 2: Pizza Paradise
  // ============================================
  {
    id: "pizza-paradise",
    data: {
      name: "Pizza Paradise",
      address: "456 Street 51, BKK1, Phnom Penh, Cambodia",
      googleMapLink: "https://maps.google.com/?q=11.5560,104.9220",
      latitude: 11.5560,
      longitude: 104.9220,
      phone: "+85523456789",
      description: "Authentic Italian pizzeria with wood-fired oven imported from Naples. Homemade pasta and fresh ingredients make every dish special.",
      ambience: "family",
      priceTier: {
        title: "Mid-Range",
        dishMin: 8.99,
        dishMax: 15.99,
        drinkMin: 3.99,
        drinkMax: 7.99,
        description: "Quality Italian dining at reasonable prices",
      },
      cuisineType: "Italian",
      features: ["wifi", "parking", "airConditioning", "delivery", "takeaway", "creditCard"],
      status: "open",
      avgRating: 4.5,
      createdAt: new Date(),
    },
    menu: [
      { item_name: "Margherita Pizza", description: "San Marzano tomatoes, fresh mozzarella, basil", price: 11.99, category: "Pizza", available: true },
      { item_name: "Pepperoni Pizza", description: "Classic pepperoni with mozzarella and tomato sauce", price: 13.99, category: "Pizza", available: true },
      { item_name: "Quattro Formaggi", description: "Four cheese pizza with mozzarella, gorgonzola, parmesan, fontina", price: 15.99, category: "Pizza", available: true },
      { item_name: "Spaghetti Carbonara", description: "Creamy pasta with pancetta, egg, and parmesan", price: 12.99, category: "Pasta", available: true },
      { item_name: "Lasagna", description: "Layered pasta with beef ragu and bechamel", price: 14.99, category: "Pasta", available: true },
      { item_name: "Caesar Salad", description: "Romaine lettuce, croutons, parmesan, caesar dressing", price: 8.99, category: "Salad", available: true },
      { item_name: "Tiramisu", description: "Classic Italian coffee-flavored dessert", price: 7.99, category: "Dessert", available: true },
    ],
    promotions: [
      {
        title: "Buy 1 Get 1 Free Pizza",
        description: "Every Tuesday, buy any large pizza and get another one free! Dine-in only.",
        start_date: new Date("2026-02-01"),
        end_date: new Date("2026-04-30"),
        status: "active",
      },
      {
        title: "Kids Eat Free Sunday",
        description: "Children under 12 eat free with adult meal purchase every Sunday",
        start_date: new Date("2026-02-01"),
        end_date: new Date("2026-12-31"),
        status: "active",
      },
      {
        title: "Happy Hour 30% Off",
        description: "30% off all drinks from 4pm to 6pm daily",
        start_date: new Date("2026-02-01"),
        end_date: new Date("2026-06-30"),
        status: "active",
      },
    ],
    opening_hours: [
      { dayOfWeek: "Monday", open_time: "10:00", close_time: "22:00", isClosed: false },
      { dayOfWeek: "Tuesday", open_time: "10:00", close_time: "22:00", isClosed: false },
      { dayOfWeek: "Wednesday", open_time: "10:00", close_time: "22:00", isClosed: false },
      { dayOfWeek: "Thursday", open_time: "10:00", close_time: "22:00", isClosed: false },
      { dayOfWeek: "Friday", open_time: "10:00", close_time: "23:00", isClosed: false },
      { dayOfWeek: "Saturday", open_time: "09:00", close_time: "23:00", isClosed: false },
      { dayOfWeek: "Sunday", open_time: "09:00", close_time: "21:00", isClosed: false },
    ],
    reviews: [
      { rating: 5, comment: "Best pizza in Cambodia! The wood-fired oven makes all the difference.", createdAt: new Date("2026-01-10") },
      { rating: 4, comment: "Great for family dinners. Kids love the pizza!", createdAt: new Date("2026-01-18") },
      { rating: 5, comment: "The carbonara is to die for! Authentic Italian taste.", createdAt: new Date("2026-01-25") },
      { rating: 4, comment: "Cozy atmosphere and friendly staff. Highly recommend.", createdAt: new Date("2026-02-05") },
      { rating: 4, comment: "Good value for money. Tuesday BOGO deal is amazing!", createdAt: new Date("2026-02-12") },
    ],
    media: [
      { type: "image", url: "https://storage.googleapis.com/klean-app/restaurants/pizza-paradise/wood-oven.jpg", caption: "Our authentic wood-fired pizza oven from Naples" },
      { type: "image", url: "https://storage.googleapis.com/klean-app/restaurants/pizza-paradise/margherita.jpg", caption: "Classic Margherita pizza fresh from the oven" },
    ],
  },

  // ============================================
  // Restaurant 3: Khmer Kitchen
  // ============================================
  {
    id: "khmer-kitchen",
    data: {
      name: "Khmer Kitchen",
      address: "789 Street 240, Toul Tom Poung, Phnom Penh, Cambodia",
      googleMapLink: "https://maps.google.com/?q=11.5500,104.9180",
      latitude: 11.5500,
      longitude: 104.9180,
      phone: "+85534567890",
      description: "Experience authentic Cambodian cuisine in a traditional setting. Family recipes passed down through generations, featuring the best of Khmer flavors.",
      ambience: "casual",
      priceTier: {
        title: "Budget",
        dishMin: 4.99,
        dishMax: 10.99,
        drinkMin: 2.99,
        drinkMax: 3.99,
        description: "Affordable authentic Cambodian food",
      },
      cuisineType: "Cambodian",
      features: ["wifi", "airConditioning", "takeaway", "delivery"],
      status: "open",
      avgRating: 4.6,
      createdAt: new Date(),
    },
    menu: [
      { item_name: "Fish Amok", description: "Traditional Khmer fish curry steamed in banana leaf", price: 8.99, category: "Main Course", available: true },
      { item_name: "Lok Lak Beef", description: "Stir-fried beef cubes with lettuce, tomato, and pepper sauce", price: 9.99, category: "Main Course", available: true },
      { item_name: "Khmer Red Curry", description: "Creamy coconut curry with chicken and vegetables", price: 7.99, category: "Main Course", available: true },
      { item_name: "Beef Saraman", description: "Slow-cooked beef in aromatic Khmer spices", price: 10.99, category: "Main Course", available: true },
      { item_name: "Fresh Spring Rolls", description: "Rice paper rolls with shrimp, herbs, and peanut sauce", price: 5.99, category: "Appetizer", available: true },
      { item_name: "Mango Sticky Rice", description: "Sweet coconut sticky rice with fresh mango", price: 4.99, category: "Dessert", available: true },
      { item_name: "Iced Coffee", description: "Strong Cambodian coffee with condensed milk", price: 2.99, category: "Beverage", available: true },
      { item_name: "Coconut Shake", description: "Fresh coconut blended with ice", price: 3.99, category: "Beverage", available: true },
    ],
    promotions: [
      {
        title: "Lunch Special - 15% Off",
        description: "15% off all main courses from 11am to 2pm weekdays",
        start_date: new Date("2026-01-01"),
        end_date: new Date("2026-12-31"),
        status: "active",
      },
    ],
    opening_hours: [
      { dayOfWeek: "Monday", open_time: "07:00", close_time: "21:00", isClosed: false },
      { dayOfWeek: "Tuesday", open_time: "07:00", close_time: "21:00", isClosed: false },
      { dayOfWeek: "Wednesday", open_time: "07:00", close_time: "21:00", isClosed: false },
      { dayOfWeek: "Thursday", open_time: "07:00", close_time: "21:00", isClosed: false },
      { dayOfWeek: "Friday", open_time: "07:00", close_time: "22:00", isClosed: false },
      { dayOfWeek: "Saturday", open_time: "08:00", close_time: "22:00", isClosed: false },
      { dayOfWeek: "Sunday", open_time: "08:00", close_time: "20:00", isClosed: false },
    ],
    reviews: [
      { rating: 5, comment: "Best Fish Amok in Phnom Penh! Authentic family recipe.", createdAt: new Date("2026-01-12") },
      { rating: 5, comment: "Amazing Khmer food at great prices. A must-visit!", createdAt: new Date("2026-01-22") },
      { rating: 4, comment: "Friendly service and delicious traditional food.", createdAt: new Date("2026-02-02") },
      { rating: 5, comment: "The Lok Lak is perfect! Exactly like my grandmother used to make.", createdAt: new Date("2026-02-08") },
    ],
    media: [
      { type: "image", url: "https://storage.googleapis.com/klean-app/restaurants/khmer-kitchen/fish-amok.jpg", caption: "Our signature Fish Amok in banana leaf" },
      { type: "image", url: "https://storage.googleapis.com/klean-app/restaurants/khmer-kitchen/interior.jpg", caption: "Traditional Khmer dining atmosphere" },
      { type: "image", url: "https://storage.googleapis.com/klean-app/restaurants/khmer-kitchen/lok-lak.jpg", caption: "Fresh Lok Lak Beef preparation" },
    ],
  },

  // ============================================
  // Restaurant 4: Burger House
  // ============================================
  {
    id: "burger-house",
    data: {
      name: "Burger House",
      address: "321 Street 308, BKK1, Phnom Penh, Cambodia",
      googleMapLink: "https://maps.google.com/?q=11.5620,104.9150",
      latitude: 11.5620,
      longitude: 104.9150,
      phone: "+85545678901",
      description: "Gourmet burgers made with 100% Angus beef, craft beers, and a fun sports bar atmosphere. Perfect for casual hangouts with friends.",
      ambience: "casual",
      priceTier: {
        title: "Mid-Range",
        dishMin: 10.99,
        dishMax: 13.99,
        drinkMin: 4.99,
        drinkMax: 5.99,
        description: "Gourmet burgers at casual prices",
      },
      cuisineType: "American",
      features: ["wifi", "parking", "delivery", "takeaway", "creditCard", "liveMusic"],
      status: "open",
      avgRating: 4.3,
      createdAt: new Date(),
    },
    menu: [
      { item_name: "Classic Cheeseburger", description: "Angus beef patty, cheddar cheese, lettuce, tomato, special sauce", price: 10.99, category: "Burgers", available: true },
      { item_name: "Bacon BBQ Burger", description: "Angus beef with crispy bacon, BBQ sauce, onion rings", price: 13.99, category: "Burgers", available: true },
      { item_name: "Mushroom Swiss Burger", description: "Sautéed mushrooms and melted Swiss cheese", price: 12.99, category: "Burgers", available: true },
      { item_name: "Veggie Burger", description: "Plant-based patty with all the classic toppings", price: 11.99, category: "Burgers", available: true },
      { item_name: "Loaded Fries", description: "Crispy fries topped with cheese, bacon, and sour cream", price: 7.99, category: "Sides", available: true },
      { item_name: "Onion Rings", description: "Beer-battered crispy onion rings", price: 5.99, category: "Sides", available: true },
      { item_name: "Chocolate Milkshake", description: "Thick creamy chocolate milkshake", price: 5.99, category: "Beverage", available: true },
    ],
    promotions: [
      {
        title: "Happy Hour - 50% Off Drinks",
        description: "50% off all craft beers and cocktails from 5pm to 7pm daily",
        start_date: new Date("2026-02-01"),
        end_date: new Date("2026-06-30"),
        status: "active",
      },
      {
        title: "Burger Combo Deal",
        description: "Any burger + fries + drink for only $14.99",
        start_date: new Date("2026-02-15"),
        end_date: new Date("2026-05-15"),
        status: "active",
      },
    ],
    opening_hours: [
      { dayOfWeek: "Monday", open_time: "11:00", close_time: "23:00", isClosed: false },
      { dayOfWeek: "Tuesday", open_time: "11:00", close_time: "23:00", isClosed: false },
      { dayOfWeek: "Wednesday", open_time: "11:00", close_time: "23:00", isClosed: false },
      { dayOfWeek: "Thursday", open_time: "11:00", close_time: "23:00", isClosed: false },
      { dayOfWeek: "Friday", open_time: "11:00", close_time: "00:00", isClosed: false },
      { dayOfWeek: "Saturday", open_time: "10:00", close_time: "00:00", isClosed: false },
      { dayOfWeek: "Sunday", open_time: "10:00", close_time: "22:00", isClosed: false },
    ],
    reviews: [
      { rating: 4, comment: "Juicy burgers and cold beers! Great spot for sports.", createdAt: new Date("2026-01-14") },
      { rating: 5, comment: "The bacon BBQ burger is incredible! Must try.", createdAt: new Date("2026-01-28") },
      { rating: 4, comment: "Great place to hang out with friends. Good vibes.", createdAt: new Date("2026-02-06") },
      { rating: 4, comment: "Solid burgers, generous portions. Will come back!", createdAt: new Date("2026-02-11") },
    ],
    media: [
      { type: "image", url: "https://storage.googleapis.com/klean-app/restaurants/burger-house/bacon-burger.jpg", caption: "Our famous Bacon BBQ Burger" },
      { type: "image", url: "https://storage.googleapis.com/klean-app/restaurants/burger-house/bar-area.jpg", caption: "Sports bar with multiple screens" },
    ],
  },

  // ============================================
  // Restaurant 5: Thai Spice
  // ============================================
  {
    id: "thai-spice",
    data: {
      name: "Thai Spice",
      address: "567 Street 63, BKK1, Phnom Penh, Cambodia",
      googleMapLink: "https://maps.google.com/?q=11.5580,104.9250",
      latitude: 11.5580,
      longitude: 104.9250,
      phone: "+85556789012",
      description: "Authentic Thai cuisine with bold flavors and fresh ingredients. From street food classics to royal Thai recipes, we bring Bangkok to Phnom Penh.",
      ambience: "casual",
      priceTier: {
        title: "Mid-Range",
        dishMin: 6.99,
        dishMax: 11.99,
        drinkMin: 3.99,
        drinkMax: 3.99,
        description: "Authentic Thai flavors at fair prices",
      },
      cuisineType: "Thai",
      features: ["wifi", "airConditioning", "delivery", "takeaway"],
      status: "open",
      avgRating: 4.4,
      createdAt: new Date(),
    },
    menu: [
      { item_name: "Pad Thai", description: "Stir-fried rice noodles with shrimp, tofu, peanuts", price: 9.99, category: "Noodles", available: true },
      { item_name: "Green Curry", description: "Creamy green curry with chicken and Thai basil", price: 10.99, category: "Curry", available: true },
      { item_name: "Tom Yum Soup", description: "Spicy and sour soup with shrimp and mushrooms", price: 8.99, category: "Soup", available: true },
      { item_name: "Massaman Curry", description: "Rich curry with beef, potatoes, and peanuts", price: 11.99, category: "Curry", available: true },
      { item_name: "Som Tam", description: "Spicy green papaya salad with dried shrimp", price: 6.99, category: "Salad", available: true },
      { item_name: "Mango Sticky Rice", description: "Sweet coconut rice with fresh mango", price: 5.99, category: "Dessert", available: true },
      { item_name: "Thai Iced Tea", description: "Sweet and creamy orange Thai tea", price: 3.99, category: "Beverage", available: true },
    ],
    promotions: [
      {
        title: "Free Appetizer",
        description: "Free appetizer of your choice with orders over $25",
        start_date: new Date("2026-02-10"),
        end_date: new Date("2026-04-10"),
        status: "active",
      },
    ],
    opening_hours: [
      { dayOfWeek: "Monday", open_time: "11:00", close_time: "21:30", isClosed: false },
      { dayOfWeek: "Tuesday", open_time: "11:00", close_time: "21:30", isClosed: false },
      { dayOfWeek: "Wednesday", open_time: "11:00", close_time: "21:30", isClosed: false },
      { dayOfWeek: "Thursday", open_time: "11:00", close_time: "21:30", isClosed: false },
      { dayOfWeek: "Friday", open_time: "11:00", close_time: "22:30", isClosed: false },
      { dayOfWeek: "Saturday", open_time: "10:30", close_time: "22:30", isClosed: false },
      { dayOfWeek: "Sunday", open_time: "10:30", close_time: "21:00", isClosed: false },
    ],
    reviews: [
      { rating: 5, comment: "The Pad Thai is perfectly balanced! Best I've had outside Thailand.", createdAt: new Date("2026-01-16") },
      { rating: 4, comment: "Spicy and delicious green curry. Authentic taste!", createdAt: new Date("2026-01-26") },
      { rating: 5, comment: "Feels like eating in Bangkok! Love the Som Tam.", createdAt: new Date("2026-02-04") },
    ],
    media: [
      { type: "image", url: "https://storage.googleapis.com/klean-app/restaurants/thai-spice/pad-thai.jpg", caption: "Classic Pad Thai with fresh shrimp" },
      { type: "image", url: "https://storage.googleapis.com/klean-app/restaurants/thai-spice/green-curry.jpg", caption: "Creamy Thai Green Curry" },
      { type: "image", url: "https://storage.googleapis.com/klean-app/restaurants/thai-spice/restaurant.jpg", caption: "Colorful Thai-inspired interior" },
    ],
  },

  // ============================================
  // Restaurant 6: Le Petit Paris
  // ============================================
  {
    id: "le-petit-paris",
    data: {
      name: "Le Petit Paris",
      address: "88 Sothearos Boulevard, Daun Penh, Phnom Penh, Cambodia",
      googleMapLink: "https://maps.google.com/?q=11.5650,104.9310",
      latitude: 11.5650,
      longitude: 104.9310,
      phone: "+85567890123",
      description: "Fine French dining with a view of the Royal Palace. Classic French cuisine prepared by our Paris-trained chef. Perfect for romantic evenings and special celebrations.",
      ambience: "romantic",
      priceTier: {
        title: "Premium",
        dishMin: 24.99,
        dishMax: 28.99,
        drinkMin: 8.99,
        drinkMax: 15.99,
        description: "Luxury French dining experience",
      },
      cuisineType: "French",
      features: ["wifi", "parking", "privateRoom", "reservation", "creditCard", "airConditioning", "wheelchairAccessible"],
      status: "open",
      avgRating: 4.8,
      createdAt: new Date(),
    },
    menu: [
      { item_name: "French Onion Soup", description: "Caramelized onion soup with gruyère toast", price: 9.99, category: "Soup", available: true },
      { item_name: "Escargot", description: "Burgundy snails in garlic herb butter", price: 14.99, category: "Appetizer", available: true },
      { item_name: "Coq au Vin", description: "Braised chicken in red wine with mushrooms", price: 24.99, category: "Main Course", available: true },
      { item_name: "Beef Bourguignon", description: "Slow-cooked beef stew in red wine", price: 26.99, category: "Main Course", available: true },
      { item_name: "Duck Confit", description: "Crispy duck leg with roasted potatoes", price: 28.99, category: "Main Course", available: true },
      { item_name: "Crème Brûlée", description: "Classic vanilla custard with caramelized sugar", price: 8.99, category: "Dessert", available: true },
      { item_name: "Tarte Tatin", description: "Caramelized apple tart with vanilla ice cream", price: 9.99, category: "Dessert", available: true },
      { item_name: "French Wine Selection", description: "Curated selection of French wines", price: 15.99, category: "Drink", available: true },
    ],
    promotions: [
      {
        title: "Valentine's Special Menu",
        description: "4-course romantic dinner for two at $89.99. Includes wine pairing.",
        start_date: new Date("2026-02-01"),
        end_date: new Date("2026-02-28"),
        status: "active",
      },
      {
        title: "Wine Wednesday",
        description: "50% off all bottles of French wine every Wednesday",
        start_date: new Date("2026-01-01"),
        end_date: new Date("2026-06-30"),
        status: "active",
      },
    ],
    opening_hours: [
      { dayOfWeek: "Monday", open_time: "11:30", close_time: "22:00", isClosed: false },
      { dayOfWeek: "Tuesday", open_time: "11:30", close_time: "22:00", isClosed: false },
      { dayOfWeek: "Wednesday", open_time: "11:30", close_time: "22:00", isClosed: false },
      { dayOfWeek: "Thursday", open_time: "11:30", close_time: "22:00", isClosed: false },
      { dayOfWeek: "Friday", open_time: "11:30", close_time: "23:00", isClosed: false },
      { dayOfWeek: "Saturday", open_time: "10:00", close_time: "23:00", isClosed: false },
      { dayOfWeek: "Sunday", open_time: "10:00", close_time: "21:00", isClosed: false },
    ],
    reviews: [
      { rating: 5, comment: "Exquisite French cuisine! The Coq au Vin melts in your mouth.", createdAt: new Date("2026-01-08") },
      { rating: 5, comment: "Perfect for our anniversary dinner. Romantic atmosphere and excellent service.", createdAt: new Date("2026-01-19") },
      { rating: 5, comment: "The view of the Royal Palace is stunning. Food is impeccable.", createdAt: new Date("2026-01-30") },
      { rating: 4, comment: "High-end dining at its best. Wine selection is impressive.", createdAt: new Date("2026-02-07") },
      { rating: 5, comment: "Crème Brûlée was perfect! Best French restaurant in Cambodia.", createdAt: new Date("2026-02-14") },
    ],
    media: [
      { type: "image", url: "https://storage.googleapis.com/klean-app/restaurants/le-petit-paris/palace-view.jpg", caption: "Stunning view of the Royal Palace from our terrace" },
      { type: "image", url: "https://storage.googleapis.com/klean-app/restaurants/le-petit-paris/coq-au-vin.jpg", caption: "Our signature Coq au Vin" },
      { type: "image", url: "https://storage.googleapis.com/klean-app/restaurants/le-petit-paris/interior.jpg", caption: "Elegant French-inspired dining room" },
    ],
  },

  // ============================================
  // Restaurant 7: Pho Vietnam
  // ============================================
  {
    id: "pho-vietnam",
    data: {
      name: "Pho Vietnam",
      address: "234 Street 110, BKK3, Phnom Penh, Cambodia",
      googleMapLink: "https://maps.google.com/?q=11.5450,104.9100",
      latitude: 11.5450,
      longitude: 104.9100,
      phone: "+85578901234",
      description: "Authentic Vietnamese cuisine specializing in pho and bánh mì. Our broth is simmered for 24 hours for the perfect flavor. Fast, fresh, and affordable.",
      ambience: "casual",
      priceTier: {
        title: "Budget",
        dishMin: 4.99,
        dishMax: 7.99,
        drinkMin: 2.99,
        drinkMax: 2.99,
        description: "Fast, fresh, and affordable Vietnamese food",
      },
      cuisineType: "Vietnamese",
      features: ["airConditioning", "takeaway", "delivery"],
      status: "open",
      avgRating: 4.5,
      createdAt: new Date(),
    },
    menu: [
      { item_name: "Pho Bo", description: "Traditional beef pho with rice noodles in 24-hour broth", price: 6.99, category: "Soup", available: true },
      { item_name: "Pho Ga", description: "Chicken pho with fresh herbs and bean sprouts", price: 5.99, category: "Soup", available: true },
      { item_name: "Bánh Mì Thịt", description: "Vietnamese baguette with grilled pork and pickled vegetables", price: 4.99, category: "Main Course", available: true },
      { item_name: "Bún Chả", description: "Grilled pork with rice noodles and herbs", price: 7.99, category: "Main Course", available: true },
      { item_name: "Gỏi Cuốn", description: "Fresh spring rolls with shrimp and pork", price: 5.99, category: "Appetizer", available: true },
      { item_name: "Vietnamese Iced Coffee", description: "Strong coffee with sweetened condensed milk", price: 2.99, category: "Beverage", available: true },
    ],
    promotions: [
      {
        title: "Breakfast Special",
        description: "Pho + Vietnamese coffee for only $7.99 before 10am",
        start_date: new Date("2026-01-01"),
        end_date: new Date("2026-12-31"),
        status: "active",
      },
    ],
    opening_hours: [
      { dayOfWeek: "Monday", open_time: "06:00", close_time: "21:00", isClosed: false },
      { dayOfWeek: "Tuesday", open_time: "06:00", close_time: "21:00", isClosed: false },
      { dayOfWeek: "Wednesday", open_time: "06:00", close_time: "21:00", isClosed: false },
      { dayOfWeek: "Thursday", open_time: "06:00", close_time: "21:00", isClosed: false },
      { dayOfWeek: "Friday", open_time: "06:00", close_time: "21:00", isClosed: false },
      { dayOfWeek: "Saturday", open_time: "07:00", close_time: "21:00", isClosed: false },
      { dayOfWeek: "Sunday", open_time: "07:00", close_time: "20:00", isClosed: false },
    ],
    reviews: [
      { rating: 5, comment: "Best pho in the city! The broth is so rich and flavorful.", createdAt: new Date("2026-01-11") },
      { rating: 5, comment: "Cheap and delicious. Perfect for a quick lunch.", createdAt: new Date("2026-01-24") },
      { rating: 4, comment: "Authentic Vietnamese taste. The bánh mì is amazing!", createdAt: new Date("2026-02-03") },
      { rating: 5, comment: "Opens early for breakfast pho. Love it!", createdAt: new Date("2026-02-09") },
    ],
    media: [
      { type: "image", url: "https://storage.googleapis.com/klean-app/restaurants/pho-vietnam/pho-bo.jpg", caption: "Steaming bowl of traditional Pho Bo" },
      { type: "image", url: "https://storage.googleapis.com/klean-app/restaurants/pho-vietnam/banh-mi.jpg", caption: "Crispy Bánh Mì sandwich" },
    ],
  },

  // ============================================
  // Restaurant 8: Seoul BBQ
  // ============================================
  {
    id: "seoul-bbq",
    data: {
      name: "Seoul BBQ",
      address: "456 Mao Tse Toung Boulevard, Chamkarmon, Phnom Penh, Cambodia",
      googleMapLink: "https://maps.google.com/?q=11.5520,104.9280",
      latitude: 11.5520,
      longitude: 104.9280,
      phone: "+85589012345",
      description: "Premium Korean BBQ experience with tableside grilling. Marinated meats, unlimited banchan, and authentic Korean atmosphere. K-pop music and soju included!",
      ambience: "family",
      priceTier: {
        title: "Mid-Range",
        dishMin: 9.99,
        dishMax: 22.99,
        drinkMin: 3.99,
        drinkMax: 8.99,
        description: "Premium Korean BBQ at fair prices",
      },
      cuisineType: "Korean",
      features: ["wifi", "parking", "airConditioning", "reservation", "creditCard"],
      status: "open",
      avgRating: 4.6,
      createdAt: new Date(),
    },
    menu: [
      { item_name: "Bulgogi Set", description: "Marinated beef sirloin for grilling (200g)", price: 16.99, category: "BBQ", available: true },
      { item_name: "Samgyeopsal Set", description: "Thick-cut pork belly for grilling (250g)", price: 14.99, category: "BBQ", available: true },
      { item_name: "Galbi Set", description: "Premium marinated beef short ribs (200g)", price: 22.99, category: "BBQ", available: true },
      { item_name: "Dakgalbi", description: "Spicy stir-fried chicken with vegetables", price: 13.99, category: "Main Course", available: true },
      { item_name: "Kimchi Jjigae", description: "Spicy kimchi stew with pork", price: 9.99, category: "Soup", available: true },
      { item_name: "Bibimbap", description: "Mixed rice bowl with vegetables and gochujang", price: 10.99, category: "Rice", available: true },
      { item_name: "Korean Fried Chicken", description: "Crispy fried chicken with sweet and spicy sauce", price: 14.99, category: "Appetizer", available: true },
      { item_name: "Soju", description: "Traditional Korean spirit (360ml)", price: 8.99, category: "Drink", available: true },
    ],
    promotions: [
      {
        title: "All-You-Can-Eat BBQ",
        description: "Unlimited BBQ for $29.99 per person. 2-hour limit.",
        start_date: new Date("2026-02-01"),
        end_date: new Date("2026-04-30"),
        status: "active",
      },
      {
        title: "Soju Happy Hour",
        description: "Buy 2 soju bottles get 1 free from 6pm to 8pm",
        start_date: new Date("2026-02-01"),
        end_date: new Date("2026-05-31"),
        status: "active",
      },
    ],
    opening_hours: [
      { dayOfWeek: "Monday", open_time: "11:30", close_time: "22:00", isClosed: false },
      { dayOfWeek: "Tuesday", open_time: "11:30", close_time: "22:00", isClosed: false },
      { dayOfWeek: "Wednesday", open_time: "11:30", close_time: "22:00", isClosed: false },
      { dayOfWeek: "Thursday", open_time: "11:30", close_time: "22:00", isClosed: false },
      { dayOfWeek: "Friday", open_time: "11:30", close_time: "23:00", isClosed: false },
      { dayOfWeek: "Saturday", open_time: "11:00", close_time: "23:00", isClosed: false },
      { dayOfWeek: "Sunday", open_time: "11:00", close_time: "22:00", isClosed: false },
    ],
    reviews: [
      { rating: 5, comment: "Amazing Korean BBQ! The meat quality is excellent.", createdAt: new Date("2026-01-13") },
      { rating: 5, comment: "Unlimited banchan and the all-you-can-eat deal is worth it!", createdAt: new Date("2026-01-21") },
      { rating: 4, comment: "Fun experience grilling at the table. Great for groups.", createdAt: new Date("2026-02-01") },
      { rating: 5, comment: "The Galbi is perfectly marinated. Best Korean food in PP!", createdAt: new Date("2026-02-10") },
      { rating: 4, comment: "Love the K-pop vibe and the friendly staff.", createdAt: new Date("2026-02-15") },
    ],
    media: [
      { type: "image", url: "https://storage.googleapis.com/klean-app/restaurants/seoul-bbq/grill.jpg", caption: "Tableside BBQ grilling experience" },
      { type: "image", url: "https://storage.googleapis.com/klean-app/restaurants/seoul-bbq/banchan.jpg", caption: "Complimentary banchan selection" },
      { type: "image", url: "https://storage.googleapis.com/klean-app/restaurants/seoul-bbq/interior.jpg", caption: "Modern Korean-style interior" },
    ],
  },

  // ============================================
  // Restaurant 9: India Gate
  // ============================================
  {
    id: "india-gate",
    data: {
      name: "India Gate",
      address: "123 Street 278, BKK2, Phnom Penh, Cambodia",
      googleMapLink: "https://maps.google.com/?q=11.5480,104.9160",
      latitude: 11.5480,
      longitude: 104.9160,
      phone: "+85590123456",
      description: "Authentic North Indian cuisine with tandoori specialties and rich curries. Our chef brings 20 years of experience from Delhi. Vegetarian-friendly options available.",
      ambience: "family",
      priceTier: {
        title: "Mid-Range",
        dishMin: 10.99,
        dishMax: 14.99,
        drinkMin: 3.99,
        drinkMax: 4.99,
        description: "Authentic Indian flavors at reasonable prices",
      },
      cuisineType: "Indian",
      features: ["wifi", "airConditioning", "delivery", "takeaway", "creditCard", "reservation"],
      status: "open",
      avgRating: 4.4,
      createdAt: new Date(),
    },
    menu: [
      { item_name: "Butter Chicken", description: "Tender chicken in creamy tomato-based curry", price: 12.99, category: "Main Course", available: true },
      { item_name: "Lamb Biryani", description: "Fragrant basmati rice with spiced lamb", price: 14.99, category: "Rice", available: true },
      { item_name: "Palak Paneer", description: "Cottage cheese in creamy spinach sauce", price: 10.99, category: "Main Course", available: true },
      { item_name: "Tandoori Chicken", description: "Yogurt-marinated chicken cooked in tandoor", price: 13.99, category: "Main Course", available: true },
      { item_name: "Garlic Naan", description: "Fresh-baked bread with garlic and butter", price: 3.99, category: "Appetizer", available: true },
      { item_name: "Samosa", description: "Crispy pastry filled with spiced potatoes", price: 4.99, category: "Appetizer", available: true },
      { item_name: "Mango Lassi", description: "Refreshing yogurt drink with mango", price: 3.99, category: "Beverage", available: true },
      { item_name: "Gulab Jamun", description: "Deep-fried milk dumplings in rose syrup", price: 4.99, category: "Dessert", available: true },
    ],
    promotions: [
      {
        title: "Vegetarian Thali Special",
        description: "Complete vegetarian thali with 5 dishes for only $12.99",
        start_date: new Date("2026-02-01"),
        end_date: new Date("2026-04-30"),
        status: "active",
      },
      {
        title: "Free Naan",
        description: "Free garlic naan with any curry order over $15",
        start_date: new Date("2026-02-15"),
        end_date: new Date("2026-03-31"),
        status: "active",
      },
    ],
    opening_hours: [
      { dayOfWeek: "Monday", open_time: "11:00", close_time: "21:30", isClosed: false },
      { dayOfWeek: "Tuesday", open_time: "11:00", close_time: "21:30", isClosed: false },
      { dayOfWeek: "Wednesday", open_time: "11:00", close_time: "21:30", isClosed: false },
      { dayOfWeek: "Thursday", open_time: "11:00", close_time: "21:30", isClosed: false },
      { dayOfWeek: "Friday", open_time: "11:00", close_time: "22:00", isClosed: false },
      { dayOfWeek: "Saturday", open_time: "11:00", close_time: "22:00", isClosed: false },
      { dayOfWeek: "Sunday", open_time: "11:00", close_time: "21:00", isClosed: false },
    ],
    reviews: [
      { rating: 5, comment: "Best Indian food in Phnom Penh! The butter chicken is incredible.", createdAt: new Date("2026-01-09") },
      { rating: 4, comment: "Authentic flavors and generous portions. Great value.", createdAt: new Date("2026-01-17") },
      { rating: 5, comment: "The tandoori chicken is perfectly spiced and juicy!", createdAt: new Date("2026-01-29") },
      { rating: 4, comment: "Excellent vegetarian options. Palak paneer is my favorite.", createdAt: new Date("2026-02-08") },
    ],
    media: [
      { type: "image", url: "https://storage.googleapis.com/klean-app/restaurants/india-gate/butter-chicken.jpg", caption: "Our famous Butter Chicken with naan" },
      { type: "image", url: "https://storage.googleapis.com/klean-app/restaurants/india-gate/tandoor.jpg", caption: "Traditional tandoor oven cooking" },
    ],
  },

  // ============================================
  // Restaurant 10: Ocean Seafood
  // ============================================
  {
    id: "ocean-seafood",
    data: {
      name: "Ocean Seafood",
      address: "789 Sisowath Quay, Daun Penh, Phnom Penh, Cambodia",
      googleMapLink: "https://maps.google.com/?q=11.5780,104.9320",
      latitude: 11.5780,
      longitude: 104.9320,
      phone: "+85501234567",
      description: "Fresh seafood restaurant on the riverside with daily catches. Choose your seafood from our live tanks and we'll cook it your style. Stunning river views.",
      ambience: "casual",
      priceTier: {
        title: "Fine Dining",
        dishMin: 18.99,
        dishMax: 79.99,
        drinkMin: 8.99,
        drinkMax: 12.99,
        description: "Premium seafood dining with fresh catches",
      },
      cuisineType: "Seafood",
      features: ["wifi", "parking", "outdoor", "reservation", "creditCard", "airConditioning", "wheelchairAccessible"],
      status: "open",
      avgRating: 4.5,
      createdAt: new Date(),
    },
    menu: [
      { item_name: "Grilled Lobster", description: "Fresh whole lobster grilled with garlic butter", price: 39.99, category: "Main Course", available: true },
      { item_name: "Steamed Crab", description: "Live mud crab steamed with ginger and scallions", price: 34.99, category: "Main Course", available: true },
      { item_name: "Garlic Butter Prawns", description: "Jumbo prawns sautéed in garlic butter", price: 24.99, category: "Main Course", available: true },
      { item_name: "Grilled Fish", description: "Whole fish of the day with herbs and lemon", price: 19.99, category: "Main Course", available: true },
      { item_name: "Seafood Platter", description: "Mixed platter with lobster, crab, prawns, and fish", price: 79.99, category: "Main Course", available: true },
      { item_name: "Oysters", description: "Fresh oysters with lemon and mignonette (6 pcs)", price: 18.99, category: "Appetizer", available: true },
      { item_name: "Clam Chowder", description: "Creamy New England style clam chowder", price: 8.99, category: "Soup", available: true },
      { item_name: "White Wine", description: "Chilled white wine selection", price: 12.99, category: "Drink", available: true },
    ],
    promotions: [
      {
        title: "Sunset Seafood Special",
        description: "20% off all seafood platters ordered between 5pm and 7pm",
        start_date: new Date("2026-02-01"),
        end_date: new Date("2026-05-31"),
        status: "active",
      },
      {
        title: "Oyster Happy Hour",
        description: "$1 oysters every Thursday from 5pm to 8pm",
        start_date: new Date("2026-02-01"),
        end_date: new Date("2026-04-30"),
        status: "active",
      },
      {
        title: "Weekend Lobster Deal",
        description: "Grilled lobster + 2 sides + wine for $49.99 on weekends",
        start_date: new Date("2026-02-15"),
        end_date: new Date("2026-03-31"),
        status: "active",
      },
    ],
    opening_hours: [
      { dayOfWeek: "Monday", open_time: "11:00", close_time: "22:00", isClosed: false },
      { dayOfWeek: "Tuesday", open_time: "11:00", close_time: "22:00", isClosed: false },
      { dayOfWeek: "Wednesday", open_time: "11:00", close_time: "22:00", isClosed: false },
      { dayOfWeek: "Thursday", open_time: "11:00", close_time: "22:00", isClosed: false },
      { dayOfWeek: "Friday", open_time: "11:00", close_time: "23:00", isClosed: false },
      { dayOfWeek: "Saturday", open_time: "10:00", close_time: "23:00", isClosed: false },
      { dayOfWeek: "Sunday", open_time: "10:00", close_time: "22:00", isClosed: false },
    ],
    reviews: [
      { rating: 5, comment: "Freshest seafood in town! The lobster was amazing.", createdAt: new Date("2026-01-07") },
      { rating: 5, comment: "Beautiful riverside location. Perfect for sunset dinner.", createdAt: new Date("2026-01-15") },
      { rating: 4, comment: "A bit pricey but the quality is worth it. Great crab!", createdAt: new Date("2026-01-27") },
      { rating: 5, comment: "The seafood platter is incredible. Enough for 4 people!", createdAt: new Date("2026-02-06") },
      { rating: 4, comment: "Love picking from the live tanks. So fresh!", createdAt: new Date("2026-02-13") },
    ],
    media: [
      { type: "image", url: "https://storage.googleapis.com/klean-app/restaurants/ocean-seafood/riverside.jpg", caption: "Stunning riverside dining view" },
      { type: "image", url: "https://storage.googleapis.com/klean-app/restaurants/ocean-seafood/lobster.jpg", caption: "Fresh grilled lobster" },
      { type: "image", url: "https://storage.googleapis.com/klean-app/restaurants/ocean-seafood/live-tanks.jpg", caption: "Choose your seafood from our live tanks" },
    ],
  },
];

module.exports = restaurants;
