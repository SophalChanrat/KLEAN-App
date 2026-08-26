import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:klean_app/firebase_options.dart';
import 'package:klean_app/router/router.dart';
import 'package:klean_app/ui/theme/theme.dart';
import 'package:klean_app/ui/screens/restaurant_list/viewmodels/restaurant_list_viewmodel.dart';
import 'package:klean_app/ui/screens/favourite/viewmodel/favourite_viewmodel.dart';
import 'package:provider/provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 👇 LOAD ENV HERE
  await dotenv.load(fileName: ".env");

  // 👇 THEN initialize Firebase with options
  // Guard against duplicate-app: the google-services plugin auto-initializes
  // Firebase natively before Dart runs, so we catch and ignore that case.
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } on FirebaseException catch (e) {
    if (e.code != 'duplicate-app') rethrow;
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => RestaurantListViewModel()),
        ChangeNotifierProvider(create: (_) => FavouriteViewModel()),
      ],
      child: MaterialApp.router(
        theme: kleanTheme,
        routerConfig: router,
        debugShowCheckedModeBanner: false,
      ),
    ),
  );
}
