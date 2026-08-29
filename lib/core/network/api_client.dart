import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:klean_app/core/config/api_config.dart';
import 'package:klean_app/core/errors/app_exception.dart';
import 'package:klean_app/core/logging/app_log.dart';
import 'package:klean_app/services/firebase_auth_interceptor.dart';

/// Single HTTP entry point. Every request carries a timeout and a Firebase ID
/// token, and every failure arrives as an [AppException].
class ApiClient {
  ApiClient({Dio? dio, FirebaseAuth? firebaseAuth})
    : _dio = dio ?? _buildDio(firebaseAuth ?? FirebaseAuth.instance);

  final Dio _dio;

  static const Duration defaultTimeout = Duration(seconds: 20);

  static Dio _buildDio(FirebaseAuth auth) {
    final dio = Dio(
      BaseOptions(
        baseUrl: ApiConfig.baseUrl,
        connectTimeout: defaultTimeout,
        receiveTimeout: defaultTimeout,
        sendTimeout: defaultTimeout,
        // We map status codes ourselves rather than letting Dio throw, so the
        // mapping lives in one place.
        validateStatus: (_) => true,
      ),
    );
    dio.interceptors.add(FirebaseAuthInterceptor(firebaseAuth: auth, dio: dio));
    return dio;
  }

  Future<Map<String, dynamic>> getJson(
    String path, {
    Map<String, dynamic>? queryParameters,
    Duration? timeout,
  }) => _send(
    () => _dio.get<dynamic>(
      path,
      queryParameters: queryParameters,
      options: _options(timeout),
    ),
    path,
  );

  Future<Map<String, dynamic>> postJson(
    String path, {
    Object? body,
    Duration? timeout,
  }) => _send(
    () => _dio.post<dynamic>(path, data: body, options: _options(timeout)),
    path,
  );

  /// True only on a 2xx. Never throws — callers use this to decide whether to
  /// offer a degraded experience, not to report an error.
  Future<bool> ping(String path, {Duration? timeout}) async {
    try {
      final response = await _dio.get<dynamic>(
        path,
        options: _options(timeout),
      );
      return _isSuccess(response.statusCode);
    } catch (e) {
      AppLog.d('ping failed: $path', e);
      return false;
    }
  }

  Options? _options(Duration? timeout) => timeout == null
      ? null
      : Options(receiveTimeout: timeout, sendTimeout: timeout);

  static bool _isSuccess(int? status) =>
      status != null && status >= 200 && status < 300;

  Future<Map<String, dynamic>> _send(
    Future<Response<dynamic>> Function() request,
    String path,
  ) async {
    final Response<dynamic> response;
    try {
      response = await request();
    } on DioException catch (e, s) {
      final failure = _mapDioException(e);
      AppLog.w('$path failed: ${failure.message}', e, s);
      throw failure;
    }

    if (!_isSuccess(response.statusCode)) {
      final failure = _mapStatus(response.statusCode, response.data);
      AppLog.w('$path returned ${response.statusCode}', failure);
      throw failure;
    }

    final data = response.data;
    if (data is Map<String, dynamic>) return data;
    if (data is Map) return data.map((k, v) => MapEntry(k.toString(), v));

    AppLog.w('$path returned ${data.runtimeType}, expected an object');
    throw const ParseException();
  }

  static AppException _mapDioException(DioException e) => switch (e.type) {
    DioExceptionType.connectionTimeout ||
    DioExceptionType.sendTimeout ||
    DioExceptionType.receiveTimeout => const TimeoutFailure(),
    DioExceptionType.connectionError => const OfflineException(),
    DioExceptionType.badResponse => _mapStatus(
      e.response?.statusCode,
      e.response?.data,
    ),
    _ => const ServerException(),
  };

  static AppException _mapStatus(int? status, Object? body) {
    // Backends here put a human-readable reason in `message`; prefer it over
    // our generic copy when present.
    final serverMessage = body is Map ? body['message']?.toString() : null;
    final hasMessage = serverMessage != null && serverMessage.trim().isNotEmpty;

    return switch (status) {
      401 || 403 => const UnauthorizedException(),
      404 =>
        hasMessage
            ? NotFoundException(serverMessage)
            : const NotFoundException(),
      final int s when s >= 400 && s < 500 =>
        hasMessage
            ? BadRequestException(serverMessage)
            : const BadRequestException(),
      _ => const ServerException(),
    };
  }
}
