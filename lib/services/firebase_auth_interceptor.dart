import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:klean_app/core/logging/app_log.dart';

class FirebaseAuthInterceptor extends QueuedInterceptor {
  FirebaseAuthInterceptor({
    required FirebaseAuth firebaseAuth,
    required Dio dio,
  }) : _firebaseAuth = firebaseAuth,
       _dio = dio;

  final FirebaseAuth _firebaseAuth;
  final Dio _dio;

  Future<String?> _getToken({bool forceRefresh = false}) async {
    final user = _firebaseAuth.currentUser;

    if (user == null) {
      return null;
    }

    return user.getIdToken(forceRefresh);
  }

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    try {
      final token = await _getToken();

      if (token != null) {
        options.headers['Authorization'] = 'Bearer $token';
      }

      handler.next(options);
    } catch (e) {
      handler.reject(DioException(requestOptions: options, error: e));
    }
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (err.response?.statusCode != 401) {
      return handler.next(err);
    }

    final request = err.requestOptions;

    // Don't retry the same request more than once.
    if (request.extra['auth_retry'] == true) {
      return handler.next(err);
    }

    try {
      final newToken = await _getToken(forceRefresh: true);

      if (newToken == null) {
        return handler.next(err);
      }

      request.extra['auth_retry'] = true;

      request.headers['Authorization'] = 'Bearer $newToken';

      final response = await _dio.fetch(request);

      handler.resolve(response);
    } catch (e) {
      AppLog.d('token refresh after 401 failed', e);
      handler.next(err);
    }
  }
}
