import 'package:equatable/equatable.dart';

/// Failure — ошибка, которую понимает бизнес-логика и интерфейс.
/// В отличие от исключений Data Layer, в message всегда понятный пользователю текст.
sealed class Failure extends Equatable {
  final String message;

  const Failure(this.message);

  @override
  List<Object?> get props => [runtimeType, message];
}

/// Нет интернета
class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'Нет подключения к интернету.']);
}

/// Сервер слишком долго отвечает
class TimeoutFailure extends Failure {
  const TimeoutFailure([super.message = 'Сервер долго не отвечает. Попробуйте ещё раз.']);
}

/// HTTP 5xx
class ServerFailure extends Failure {
  final int? statusCode;

  const ServerFailure([super.message = 'Ошибка сервера. Попробуйте позже.', this.statusCode]);
}

/// HTTP 401
class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure([super.message = 'Нужна авторизация. Войдите заново.']);
}

/// HTTP 400 или неверные данные формы
class ValidationFailure extends Failure {
  const ValidationFailure([super.message = 'Проверьте введённые данные.']);
}

/// HTTP 404
class NotFoundFailure extends Failure {
  const NotFoundFailure([super.message = 'Данные не найдены.']);
}

/// Сервер прислал JSON не того формата
class ParseFailure extends Failure {
  const ParseFailure([super.message = 'Сервер вернул данные в неожиданном формате.']);
}

/// Нет сохранённых данных или они повреждены
class CacheFailure extends Failure {
  const CacheFailure([super.message = 'Нет сохранённых данных.']);
}

/// Всё остальное
class UnknownFailure extends Failure {
  const UnknownFailure([super.message = 'Что-то пошло не так.']);
}
