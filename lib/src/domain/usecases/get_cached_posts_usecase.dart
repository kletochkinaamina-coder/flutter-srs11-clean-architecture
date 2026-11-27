import 'package:fpdart/fpdart.dart';

import '../../../core/error/failures.dart';
import '../../../core/usecase/usecase.dart';
import '../entities/posts_query.dart';
import '../repositories/post_repository.dart';

/// Взять сохранённые посты (показываются, пока идёт запрос или нет сети)
class GetCachedPostsUseCase implements UseCase<CachedPosts, PostsQuery> {
  final PostRepository repository;

  GetCachedPostsUseCase(this.repository);

  @override
  Future<Either<Failure, CachedPosts>> call(PostsQuery query) => repository.getCachedPosts(query);
}
