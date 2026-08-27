import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Resolves backend endpoints from .env, falling back to the deployed
/// Cloud Functions API.
///
/// Replaces the `_normalizePath` / `_expandEnvTemplate` pair that was
/// duplicated verbatim in chatbot.dart and recommendation.dart.
abstract final class ApiConfig {
  static const String _defaultBaseUrl =
      'https://us-central1-klean-ba62e.cloudfunctions.net/api';

  static String get baseUrl {
    final fromEnv = _env('API_BASE_URL');
    if (fromEnv.isNotEmpty) return fromEnv;

    final direct = _env('CHAT_DIRECT_URL');
    return direct.isNotEmpty ? direct : _defaultBaseUrl;
  }

  static String get chatPath => _resolve('CHAT_ENDPOINT', '/chat');
  static String get chatHealthPath =>
      _resolve('CHAT_HEALTH_ENDPOINT', '/chat/health');
  static String get nearbyPath =>
      _resolve('RECOMMENDATIONS_NEARBY_ENDPOINT', '/recommendations/nearby');
  static String get topRatedPath => _resolve(
    'RECOMMENDATIONS_TOP_RATED_ENDPOINT',
    '/recommendations/top-rated',
  );

  /// Returns an absolute URL when the override is set, otherwise a path
  /// relative to [baseUrl] — Dio accepts either.
  static String _resolve(String envKey, String defaultPath) {
    final override = _env(envKey);
    return override.isEmpty ? defaultPath : override;
  }

  /// `${API_BASE_URL}` inside an override is expanded, so .env can compose.
  static String _env(String key) {
    final raw = dotenv.env[key]?.trim() ?? '';
    if (raw.isEmpty) return '';
    return raw
        .replaceAll(
          r'${API_BASE_URL}',
          dotenv.env['API_BASE_URL']?.trim() ?? '',
        )
        .trim();
  }
}
