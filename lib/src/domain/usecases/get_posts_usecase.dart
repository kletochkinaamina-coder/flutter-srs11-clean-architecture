import 'package:fpdart/fpdart.dart';

import '../../../core/error/failures.dart';
import '../../../core/usecase/usecase.dart';
import '../entities/post.dart';
import '../entities/posts_query.dart';
import '../repositories/post_repository.dart';

class GetPostsParams {
  final PostsQuery query;
  final int page;

  const GetPostsParams(this.query, {this.page = 1});
}

/// Загрузить страницу постов с сервера
class GetPostsUseCase implements UseCase<List<Post>, GetPostsParams> {
  final PostRepository repository;

  GetPostsUseCase(this.repository);

  @override
  Future<Either<Failure, List<Post>>> call(GetPostsParams params) {
    // Номер страницы меньше 1 — это ошибка вызова, а не сервера
    if (params.page < 1) {
      return Future.value(const Left(ValidationFailure('Номер страницы должен быть больше 0.')));
    }
    return repository.getPosts(params.query, page: params.page);
  }
}
