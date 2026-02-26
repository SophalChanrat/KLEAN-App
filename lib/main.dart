import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:klean_app/firebase_options.dart';
import 'package:klean_app/ui/screens/on_board/start_screen.dart';
import 'package:klean_app/ui/screens/restaurant_location/restaurant_location_screen.dart';
import 'package:klean_app/ui/theme/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 👇 LOAD ENV HERE
  await dotenv.load(fileName: ".env");

  // 👇 THEN initialize Firebase with options
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(
    MaterialApp(
      theme: kleanTheme,
      home: Scaffold(
        backgroundColor: Colors.white,
        body: RestaurantLocationScreen(),
      ),
    ),
  );
}
