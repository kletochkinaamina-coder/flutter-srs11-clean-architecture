import 'package:fpdart/fpdart.dart';

import '../error/failures.dart';

/// Общий вид UseCase: одно бизнес-действие, вызывается как функция `useCase(params)`.
/// Возвращает Either: Left — ошибка (Failure), Right — результат.
abstract class UseCase<Result, Params> {
  Future<Either<Failure, Result>> call(Params params);
}

/// Для UseCase без параметров
class NoParams {
  const NoParams();
}
