import 'dart:developer' as developer;

import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

enum LogLevel { debug, info, warn, error }

/// Levelled logging facade. Debug and info are dropped in release; warn and
/// error go to Crashlytics as non-fatal and fatal respectively.
abstract final class AppLog {
  /// Swappable so tests can assert on output without Firebase.
  @visibleForTesting
  static LogSink sink = const _DefaultSink();

  /// Expected-but-noteworthy: a schema fallback firing, a probe missing.
  static void d(String message, [Object? error, StackTrace? stack]) =>
      sink.write(LogLevel.debug, message, error, stack);

  static void i(String message, [Object? error, StackTrace? stack]) =>
      sink.write(LogLevel.info, message, error, stack);

  /// Recovered failure the app handled but someone should see.
  static void w(String message, [Object? error, StackTrace? stack]) =>
      sink.write(LogLevel.warn, message, error, stack);

  /// Unrecovered failure.
  static void e(String message, [Object? error, StackTrace? stack]) =>
      sink.write(LogLevel.error, message, error, stack);
}

abstract interface class LogSink {
  void write(LogLevel level, String message, Object? error, StackTrace? stack);
}

class _DefaultSink implements LogSink {
  const _DefaultSink();

  @override
  void write(LogLevel level, String message, Object? error, StackTrace? stack) {
    if (kDebugMode) {
      developer.log(
        message,
        name: 'klean.${level.name}',
        error: error,
        stackTrace: stack,
        level: switch (level) {
          LogLevel.debug => 500,
          LogLevel.info => 800,
          LogLevel.warn => 900,
          LogLevel.error => 1000,
        },
      );
      return;
    }

    if (level == LogLevel.debug || level == LogLevel.info) return;

    FirebaseCrashlytics.instance.recordError(
      error ?? message,
      stack,
      reason: message,
      fatal: level == LogLevel.error,
    );
  }
}

/// Captures log calls in tests.
@visibleForTesting
class RecordingLogSink implements LogSink {
  final List<({LogLevel level, String message, Object? error})> entries = [];

  @override
  void write(
    LogLevel level,
    String message,
    Object? error,
    StackTrace? stack,
  ) => entries.add((level: level, message: message, error: error));
}
