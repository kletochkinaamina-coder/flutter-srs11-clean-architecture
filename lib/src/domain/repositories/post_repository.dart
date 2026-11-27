import 'package:fpdart/fpdart.dart';

import '../../../core/error/failures.dart';
import '../entities/author.dart';
import '../entities/comment.dart';
import '../entities/post.dart';
import '../entities/posts_query.dart';

/// Абстрактный репозиторий: ЧТО умеет делать приложение с постами.
/// КАК — решает реализация в Data Layer (PostRepositoryImpl).
abstract interface class PostRepository {
  /// Страница постов с сервера (страница 1 обновляет кэш)
  Future<Either<Failure, List<Post>>> getPosts(PostsQuery query, {required int page});

  /// Сохранённые посты для этого фильтра (CacheFailure — если их нет)
  Future<Either<Failure, CachedPosts>> getCachedPosts(PostsQuery query);

  Future<Either<Failure, Post>> getPost(int id);

  Future<Either<Failure, List<Comment>>> getComments(int postId);

  Future<Either<Failure, List<Author>>> getAuthors();

  Future<Either<Failure, Author>> getAuthor(int id);

  Future<Either<Failure, List<Post>>> getAuthorPosts(int authorId);

  /// Отправить новый пост. Сервер не хранит его — он сохраняется локально.
  Future<Either<Failure, Post>> createPost(NewPost post);

  Future<Either<Failure, List<Post>>> getLocalPosts();
}
