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

  // Bootstrap runs before the error handlers can exist -- Crashlytics is not
  // usable until Firebase.initializeApp has completed. So it gets its own
  // guard: a failure here used to surface as a blank screen with nothing
  // logged anywhere, which is the hardest possible thing to diagnose from a
  // user report.
  try {
    await _bootstrap();
  } catch (error, stack) {
    runApp(BootstrapErrorApp(error: error, stack: stack));
    return;
  }

  runApp(const KleanApp());
}

Future<void> _bootstrap() async {
  // Fails when .env is missing; it is a declared asset in pubspec.yaml, so a
  // clone without it cannot start. See .env.example.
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

/// Shown when bootstrap fails, in place of the app.
///
/// Nothing here may touch Firebase or dotenv -- one of them is why we are
/// here. The cause is shown only in debug; a user gets a plain message.
class BootstrapErrorApp extends StatelessWidget {
  const BootstrapErrorApp({super.key, required this.error, this.stack});

  final Object error;
  final StackTrace? stack;

  @override
  Widget build(BuildContext context) {
    var inDebug = false;
    assert(() {
      inDebug = true;
      return true;
    }());

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.warning_amber_rounded, size: 56),
                  const SizedBox(height: 16),
                  const Text(
                    'KLEAN could not start',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Please reinstall the app or try again later.',
                    textAlign: TextAlign.center,
                  ),
                  if (inDebug) ...[
                    const SizedBox(height: 24),
                    SingleChildScrollView(
                      child: Text(
                        '$error\n\n$stack',
                        style: const TextStyle(fontSize: 11),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
