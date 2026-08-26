class AppRouter {
  AppRouter._();

  /// Splash. Decides where to send the user once Firebase has restored any
  /// persisted session -- see SplashScreen._resolveDestination.
  static const String start = '/';

  /// Onboarding carousel, shown when nobody is signed in.
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String signup = '/signup';
  static const String home = '/home';
  static const String explore = '/explore';
  static const String food = '/food';
  static const String menu = '/menu';
  static const String profile = '/profile';
  static const String addReview = '/add-review';
  static const String chatbot = '/chatbot';
  static const String review = '/review';
  static const String restaurantList = '/restaurant-list';
  static const String restaurantDetails = '/restaurant-details';
  static const String specialOffers = '/special-offers';
  static const String favourite = '/favourite';
  static const String restaurantLocation = '/restaurant-location';
  static const String restaurantMap = '/restaurant-map';
  static const String emailVerification = '/email-verification';
  static const String userPreferences = '/user-preferences';

  static String restaurantDetailsById(String id) => '$restaurantDetails/$id';

  static String routeForBottomTab(int index) {
    switch (index) {
      case 0:
        return home;
      case 1:
        return explore;
      case 2:
        return chatbot;
      case 3:
        return favourite;
      case 4:
      default:
        return profile;
    }
  }
}
