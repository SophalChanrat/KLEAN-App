import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:klean_app/app.dart';
import 'package:klean_app/firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await dotenv.load(fileName: '.env');

  // Guard against duplicate-app: the google-services plugin auto-initializes
  // Firebase natively before Dart runs, so we catch and ignore that case.
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } on FirebaseException catch (e) {
    if (e.code != 'duplicate-app') rethrow;
  }

  await _installErrorHandlers();

  runApp(const KleanApp());
}

/// Routes uncaught errors to Crashlytics.
///
/// Without these, a crash in release left no trace anywhere: there is no
/// logging backend, and the codebase still has a large number of `catch (_)`
/// sites that discard failures silently. Two separate hooks are needed --
/// FlutterError.onError covers errors thrown inside the framework's build,
/// layout and paint phases; PlatformDispatcher.onError covers everything
/// else, including uncaught async errors that never reach the framework.
Future<void> _installErrorHandlers() async {
  // Collecting from debug runs would bury real user crashes under whatever a
  // developer happens to be breaking locally.
  await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(
    !kDebugMode,
  );

  final flutterOnError = FlutterError.onError;
  FlutterError.onError = (details) {
    FirebaseCrashlytics.instance.recordFlutterFatalError(details);
    // Keep the default handler so the red screen and console output still
    // appear in debug.
    flutterOnError?.call(details);
  };

  PlatformDispatcher.instance.onError = (error, stack) {
    FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
    return true; // handled; do not terminate the isolate
  };
}
