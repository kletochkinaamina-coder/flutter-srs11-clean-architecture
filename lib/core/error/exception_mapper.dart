import 'package:flutter/foundation.dart';

import 'exceptions.dart';
import 'failures.dart';

/// Центральное место, где любая ошибка превращается в Failure.
/// Технические подробности пишутся в лог, пользователю — только понятный текст.
Failure mapExceptionToFailure(Object error) {
  debugPrint('[ERROR] ${error.runtimeType}: $error');

  return switch (error) {
    NetworkException() => const NetworkFailure(),
    RequestTimeoutException() => const TimeoutFailure(),
    ServerException(statusCode: 400) => const ValidationFailure('Неверный запрос (400).'),
    ServerException(statusCode: 401) => const UnauthorizedFailure(),
    ServerException(statusCode: 404) => const NotFoundFailure(),
    ServerException(:final statusCode) when statusCode >= 500 =>
      ServerFailure('Ошибка сервера ($statusCode). Попробуйте позже.', statusCode),
    ServerException(:final statusCode) => ServerFailure('Ошибка запроса ($statusCode).', statusCode),
    ParseException() => const ParseFailure(),
    CacheException() => const CacheFailure(),
    _ => const UnknownFailure(),
  };
}
