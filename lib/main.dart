import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:klean_app/firebase_options.dart';
import 'package:klean_app/ui/screens/explore/explore_screen.dart';
import 'package:klean_app/ui/screens/food/food_screen.dart';
import 'package:klean_app/ui/screens/login_signup/login.dart';
import 'package:klean_app/ui/screens/menu/menu_list_screen.dart';
import 'package:klean_app/ui/screens/restaurant_list/restaurant_list_screen.dart';
import 'package:klean_app/ui/screens/special_offers/special_offers_screen.dart';
import 'package:klean_app/ui/theme/theme.dart';
import 'package:klean_app/ui/screens/restaurant_list/viewmodels/restaurant_list_viewmodel.dart';
import 'package:provider/provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 👇 LOAD ENV HERE
  await dotenv.load(fileName: ".env");

  // 👇 THEN initialize Firebase with options
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => RestaurantListViewModel()),
      ],
      child: MaterialApp(
        theme: kleanTheme,
        home: Scaffold(
          backgroundColor: Colors.white,
          body: Login(),
        ),
      ),
    ),
  );
}
