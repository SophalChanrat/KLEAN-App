import 'package:go_router/go_router.dart';
import 'package:klean_app/models/restaurant.dart';
import 'package:klean_app/router/app_router.dart';
import 'package:klean_app/ui/screens/add_review/add_review_screen.dart';
import 'package:klean_app/ui/screens/chatbot/chatbot_screen.dart';
import 'package:klean_app/ui/screens/explore/explore_screen.dart';
import 'package:klean_app/ui/screens/favourite/favourite_screen.dart';
import 'package:klean_app/ui/screens/food/food_screen.dart';
import 'package:klean_app/ui/screens/home/home_screen.dart';
import 'package:klean_app/ui/screens/login_signup/email_verification.dart';
import 'package:klean_app/ui/screens/login_signup/login.dart';
import 'package:klean_app/ui/screens/login_signup/signup.dart';
import 'package:klean_app/ui/screens/menu/menu_list_screen.dart';
import 'package:klean_app/ui/screens/on_board/start_screen.dart';
import 'package:klean_app/ui/screens/profile/profile_screen.dart';
import 'package:klean_app/ui/screens/restaurant_details/restaurant_details_screen.dart';
import 'package:klean_app/ui/screens/restaurant_list/restaurant_list_screen.dart';
import 'package:klean_app/ui/screens/restaurant_location/restaurant_location_screen.dart';
import 'package:klean_app/ui/screens/restaurant_location/restaurant_map_screen.dart';
import 'package:klean_app/ui/screens/review/review_screen.dart';
import 'package:klean_app/ui/screens/special_offers/special_offers_screen.dart';
import 'package:klean_app/ui/screens/user_preferences/user_preferences_intro_screen.dart';

import '../ui/screens/splashScreen/splash_screen.dart';

final GoRouter router = GoRouter(
  initialLocation: AppRouter.start,
  routes: [
    GoRoute(
      path: AppRouter.start,
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      path: AppRouter.onboarding,
      builder: (context, state) => const StartScreen(),
    ),
    GoRoute(path: AppRouter.login, builder: (context, state) => const Login()),
    GoRoute(
      path: AppRouter.signup,
      builder: (context, state) => const Signup(),
    ),
    GoRoute(
      path: AppRouter.home,
      builder: (context, state) => const HomeScreen(),
    ),
    GoRoute(
      path: AppRouter.explore,
      builder: (context, state) => const ExploreScreen(),
    ),
    GoRoute(
      path: AppRouter.food,
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>?;
        return FoodScreen(
          title: extra?['title']?.toString() ?? 'Food Item',
          description:
              extra?['description']?.toString() ?? 'No description available.',
          imageUrl:
              extra?['imageUrl']?.toString() ??
              'assets/images/restaurant_test.png',
          price: (extra?['price'] is num)
              ? (extra!['price'] as num).toDouble()
              : double.tryParse(extra?['price']?.toString() ?? '') ?? 0,
          initialFoodRating: (extra?['foodRating'] is num)
              ? (extra!['foodRating'] as num).toDouble()
              : double.tryParse(extra?['foodRating']?.toString() ?? '') ?? 0,
          cookTime: extra?['cookTime']?.toString() ?? '10 - 20 mins',
          restaurantId: extra?['restaurantId']?.toString(),
          menuId: extra?['menuId']?.toString(),
        );
      },
    ),
    GoRoute(
      path: AppRouter.menu,
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>?;
        return MenuListScreen(
          restaurantId: extra?['restaurantId']?.toString(),
          restaurantName: extra?['restaurantName']?.toString(),
          promotedMenuItemId: extra?['menuItemId']?.toString(),
        );
      },
    ),
    GoRoute(
      path: AppRouter.profile,
      builder: (context, state) => const ProfileScreen(),
    ),
    GoRoute(
      path: AppRouter.addReview,
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>?;
        return AddReviewScreen(
          restaurantId: extra?['restaurantId']?.toString(),
          menuId: extra?['menuId']?.toString(),
          restaurantName: extra?['restaurantName'] ?? 'Restaurant',
        );
      },
    ),
    GoRoute(
      path: AppRouter.chatbot,
      builder: (context, state) => const ChatbotScreen(),
    ),
    GoRoute(
      path: AppRouter.favourite,
      builder: (context, state) => const FavouriteScreen(),
    ),
    GoRoute(
      path: AppRouter.review,
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>?;
        return ReviewScreen(
          restaurantId: extra?['restaurantId'] ?? '',
          restaurantName: extra?['restaurantName'] ?? 'Restaurant',
        );
      },
    ),
    GoRoute(
      path: AppRouter.restaurantList,
      builder: (context, state) {
        final extra = state.extra;

        if (extra is Map) {
          final payload = Map<String, dynamic>.from(extra);
          final title = payload['title']?.toString() ?? 'Restaurants';
          final rawRestaurants = payload['restaurants'];

          final List<Restaurant> restaurants =
              rawRestaurants is List<Restaurant>
              ? rawRestaurants
              : rawRestaurants is List
              ? rawRestaurants
                    .whereType<Map>()
                    .map(
                      (map) =>
                          Restaurant.fromMap(Map<String, dynamic>.from(map)),
                    )
                    .toList()
              : const [];

          return RestaurantListScreen(
            title: title,
            initialRestaurants: restaurants,
          );
        }

        final category = extra as String? ?? 'BBQ';
        return RestaurantListScreen(title: category, category: category);
      },
    ),
    GoRoute(
      path: '${AppRouter.restaurantDetails}/:id',
      builder: (context, state) {
        final id = state.pathParameters['id']!;
        return RestaurantDetailsScreen(restaurantId: id);
      },
    ),
    GoRoute(
      path: AppRouter.specialOffers,
      builder: (context, state) {
        final extra = state.extra;
        String? restaurantId;

        if (extra is String) {
          restaurantId = extra;
        } else if (extra is Map<String, dynamic>) {
          restaurantId = extra['restaurantId']?.toString();
        }

        return SpecialOffersScreen(restaurantId: restaurantId);
      },
    ),
    GoRoute(
      path: AppRouter.restaurantLocation,
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>?;
        return RestaurantLocationScreen(
          restaurantName: extra?['restaurantName'] ?? 'Restaurant',
          distanceLabel: extra?['distanceLabel'] ?? '0 Km',
          address: extra?['address'] ?? '',
          openingHours: extra?['openingHours'] ?? '',
          latitude: extra?['latitude'] ?? 0.0,
          longitude: extra?['longitude'] ?? 0.0,
        );
      },
    ),
    GoRoute(
      path: AppRouter.restaurantMap,
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>;
        return RestaurantMapScreen(
          restaurantName: extra['restaurantName'],
          latitude: extra['latitude'],
          longitude: extra['longitude'],
        );
      },
    ),
    GoRoute(
      path: AppRouter.emailVerification,
      builder: (context, state) {
        final email = state.extra as String;
        return EmailVerificationScreen(email: email);
      },
    ),
    GoRoute(
      path: AppRouter.userPreferences,
      builder: (context, state) {
        final returnToPrevious = state.extra as bool? ?? false;
        return UserPreferencesIntroScreen(returnToPrevious: returnToPrevious);
      },
    ),
  ],
);


