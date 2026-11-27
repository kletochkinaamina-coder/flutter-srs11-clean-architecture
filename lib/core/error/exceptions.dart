/// Исключения Data Layer. Их бросают DataSource,
/// а Repository превращает их в Failure (см. exception_mapper.dart).
sealed class DataException implements Exception {
  const DataException();
}

/// Нет соединения с сервером
class NetworkException extends DataException {
  const NetworkException();
}

/// Истекло время ожидания
class RequestTimeoutException extends DataException {
  const RequestTimeoutException();
}

/// Сервер ответил кодом ошибки (400, 401, 404, 500 ...)
class ServerException extends DataException {
  final int statusCode;

  const ServerException(this.statusCode);
}

/// Не удалось разобрать JSON
class ParseException extends DataException {
  final Object? cause;

  const ParseException([this.cause]);
}

/// Ошибка локального хранилища
class CacheException extends DataException {
  const CacheException();
}
