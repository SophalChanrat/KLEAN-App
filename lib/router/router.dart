import 'package:go_router/go_router.dart';
import 'package:klean_app/core/auth/auth_status.dart';
import 'package:klean_app/data/repository/auth_repository.dart';
import 'package:klean_app/models/restaurant_model.dart';
import 'package:klean_app/router/app_router.dart';
import 'package:klean_app/router/route_guard.dart';
import 'package:klean_app/ui/screens/add_review/add_review_screen.dart';
import 'package:klean_app/ui/screens/chatbot/chatbot_screen.dart';
import 'package:klean_app/ui/screens/error/route_error_screen.dart';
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
import 'package:klean_app/ui/screens/splash_screen/splash_screen.dart';
import 'package:klean_app/ui/screens/user_preferences/user_preferences_intro_screen.dart';
import 'package:klean_app/ui/widgets/display/klean_shell.dart';

/// Builds the app router.
///
/// A factory rather than a top-level final so the guard matrix is testable
/// without Firebase, and so hot restart and tests do not share one instance.
GoRouter createRouter({
  required AuthStatusNotifier authStatus,
  AuthRepository? authRepository,
}) {
  final auth = authRepository ?? AuthRepository();

  return GoRouter(
    initialLocation: AppRouter.start,
    refreshListenable: authStatus,
    redirect: (context, state) =>
        routeGuard(status: authStatus.value, location: state.matchedLocation),
    errorBuilder: (context, state) => RouteErrorScreen(
      location: state.uri.toString(),
      detail: 'no such page',
    ),
    routes: [
      GoRoute(
        path: AppRouter.start,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRouter.onboarding,
        builder: (context, state) => const StartScreen(),
      ),
      GoRoute(
        path: AppRouter.login,
        builder: (context, state) => const Login(),
      ),
      GoRoute(
        path: AppRouter.signup,
        builder: (context, state) => const Signup(),
      ),
      GoRoute(
        path: AppRouter.emailVerification,
        // Read from the session rather than `extra`: the user is signed in
        // (that is why they are here), and a central redirect cannot attach
        // extra, so requiring it would dead-end them.
        builder: (context, state) =>
            EmailVerificationScreen(email: auth.currentUser?.email ?? ''),
      ),

      // Bottom tabs. Each branch keeps its own navigator, so switching tabs
      // preserves scroll position, in-flight loads and the chat transcript.
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            KleanShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRouter.home,
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRouter.explore,
                builder: (context, state) => const ExploreScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRouter.chatbot,
                builder: (context, state) => const ChatbotScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRouter.favourite,
                builder: (context, state) => const FavouriteScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRouter.profile,
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),

      GoRoute(
        path: AppRouter.food,
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          return FoodScreen(
            title: extra?['title']?.toString() ?? 'Food Item',
            description:
                extra?['description']?.toString() ??
                'No description available.',
            imageUrl:
                extra?['imageUrl']?.toString() ??
                'assets/images/restaurant_test.png',
            price: _asDouble(extra?['price']) ?? 0,
            initialFoodRating: _asDouble(extra?['foodRating']) ?? 0,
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
        path: AppRouter.addReview,
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          return AddReviewScreen(
            restaurantId: extra?['restaurantId']?.toString(),
            menuId: extra?['menuId']?.toString(),
            restaurantName:
                extra?['restaurantName']?.toString() ?? 'Restaurant',
          );
        },
      ),
      GoRoute(
        path: AppRouter.review,
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          return ReviewScreen(
            restaurantId: extra?['restaurantId']?.toString() ?? '',
            restaurantName:
                extra?['restaurantName']?.toString() ?? 'Restaurant',
          );
        },
      ),
      GoRoute(
        path: AppRouter.restaurantList,
        builder: (context, state) {
          final extra = state.extra;

          if (extra is Map) {
            final payload = Map<String, dynamic>.from(extra);
            final rawRestaurants = payload['restaurants'];

            final List<Restaurant> restaurants =
                rawRestaurants is List<Restaurant>
                ? rawRestaurants
                : rawRestaurants is List
                ? rawRestaurants
                      .whereType<Map<Object?, Object?>>()
                      .map(
                        (map) =>
                            Restaurant.fromMap(Map<String, dynamic>.from(map)),
                      )
                      .toList()
                : const [];

            return RestaurantListScreen(
              title: payload['title']?.toString() ?? 'Restaurants',
              initialRestaurants: restaurants,
            );
          }

          final category = extra as String? ?? 'BBQ';
          return RestaurantListScreen(title: category, category: category);
        },
      ),
      GoRoute(
        path: '${AppRouter.restaurantDetails}/:id',
        builder: (context, state) =>
            RestaurantDetailsScreen(restaurantId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: AppRouter.specialOffers,
        builder: (context, state) {
          final extra = state.extra;
          return SpecialOffersScreen(
            restaurantId: switch (extra) {
              final String id => id,
              final Map<Object?, Object?> m => m['restaurantId']?.toString(),
              _ => null,
            },
          );
        },
      ),
      GoRoute(
        path: AppRouter.restaurantLocation,
        builder: (context, state) {
          final extra = state.extra is Map ? state.extra! as Map : const {};
          return RestaurantLocationScreen(
            restaurantName: extra['restaurantName']?.toString() ?? 'Restaurant',
            distanceLabel: extra['distanceLabel']?.toString() ?? '0 Km',
            address: extra['address']?.toString() ?? '',
            openingHours: extra['openingHours']?.toString() ?? '',
            latitude: _asDouble(extra['latitude']) ?? 0.0,
            longitude: _asDouble(extra['longitude']) ?? 0.0,
          );
        },
      ),
      GoRoute(
        path: AppRouter.restaurantMap,
        builder: (context, state) {
          final extra = state.extra;
          if (extra is! Map) {
            return RouteErrorScreen(
              location: state.uri.toString(),
              detail: 'missing map payload',
            );
          }

          final latitude = _asDouble(extra['latitude']);
          final longitude = _asDouble(extra['longitude']);
          if (latitude == null || longitude == null) {
            return RouteErrorScreen(
              location: state.uri.toString(),
              detail: 'missing coordinates',
            );
          }

          return RestaurantMapScreen(
            restaurantName: extra['restaurantName']?.toString() ?? 'Restaurant',
            latitude: latitude,
            longitude: longitude,
          );
        },
      ),
      GoRoute(
        path: AppRouter.userPreferences,
        builder: (context, state) => UserPreferencesIntroScreen(
          returnToPrevious: state.extra as bool? ?? false,
        ),
      ),
    ],
  );
}

/// Firestore returns whole numbers as int, so `as double` throws on a
/// perfectly valid coordinate.
double? _asDouble(Object? value) {
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value);
  return null;
}
