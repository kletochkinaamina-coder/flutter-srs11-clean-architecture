import 'package:fpdart/fpdart.dart';

import '../../../core/error/failures.dart';
import '../../../core/usecase/usecase.dart';
import '../entities/author.dart';
import '../repositories/post_repository.dart';

/// Список авторов (для фильтра и формы)
class GetAuthorsUseCase implements UseCase<List<Author>, NoParams> {
  final PostRepository repository;

  GetAuthorsUseCase(this.repository);

  @override
  Future<Either<Failure, List<Author>>> call(NoParams params) => repository.getAuthors();
}
