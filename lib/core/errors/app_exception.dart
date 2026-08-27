/// Failures the UI can act on, translated from transport/backend specifics by
/// the data layer so ViewModels never inspect a DioException or a status code.
sealed class AppException implements Exception {
  const AppException(this.message);

  /// Safe to show a user as-is.
  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

class OfflineException extends AppException {
  const OfflineException() : super('No internet connection. Please try again.');
}

class TimeoutFailure extends AppException {
  const TimeoutFailure() : super('That took too long. Please try again.');
}

class UnauthorizedException extends AppException {
  const UnauthorizedException() : super('Please sign in again to continue.');
}

class NotFoundException extends AppException {
  const NotFoundException([super.message = 'We could not find that.']);
}

/// 4xx other than 401/404 — the request was wrong, retrying will not help.
class BadRequestException extends AppException {
  const BadRequestException([
    super.message = 'Something was wrong with that request.',
  ]);
}

/// 5xx, or anything unrecognised.
class ServerException extends AppException {
  const ServerException([
    super.message = 'Something went wrong on our side. Please try again.',
  ]);
}

class ParseException extends AppException {
  const ParseException([super.message = 'We received an unexpected response.']);
}
