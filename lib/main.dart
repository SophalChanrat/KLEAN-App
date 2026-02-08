import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:klean_app/ui/screens/login_signup/login.dart';
import 'package:klean_app/ui/screens/login_signup/signup.dart';
import 'package:klean_app/ui/theme/theme.dart';
import 'package:klean_app/ui/widgets/actions/sign_in_with.dart';
import 'package:klean_app/ui/widgets/inputs/text_field.dart';
import 'firebase_options.dart';
import 'package:klean_app/ui/widgets/actions/button.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 👇 LOAD ENV HERE
  await dotenv.load(fileName: ".env");

  // 👇 THEN initialize Firebase
  await Firebase.initializeApp();

  runApp(MaterialApp(
    home: Scaffold(
      backgroundColor: Colors.white,
      body: Signup()
    ),
  ));
}