import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:klean_app/ui/screens/login_signup/start_screen.dart';
import 'package:klean_app/ui/theme/theme.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 👇 LOAD ENV HERE
  await dotenv.load(fileName: ".env");

  // 👇 THEN initialize Firebase
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(MaterialApp(
    theme: kleanTheme,
    home: Scaffold(
      body: StartScreen(
        title: 'Discover Restaurants Nearby',
        description: 'Discover food spots based on your location instantly.',
      )
    ),
  ));
}