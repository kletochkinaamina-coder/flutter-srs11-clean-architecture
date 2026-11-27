import 'package:fpdart/fpdart.dart';

import '../../../constants/api_constants.dart';
import '../../../core/error/exception_mapper.dart';
import '../../../core/error/failures.dart';
import '../../../models/create_post_request.dart';
import '../../domain/entities/author.dart';
import '../../domain/entities/comment.dart';
import '../../domain/entities/post.dart';
import '../../domain/entities/posts_query.dart';
import '../../domain/repositories/post_repository.dart';
import '../datasources/post_local_data_source.dart';
import '../datasources/post_remote_data_source.dart';
import '../mapper/post_mapper.dart';

/// Реализация репозитория: решает, откуда брать данные (сервер / кэш),
/// превращает Model в Entity, а исключения — в Failure.
class PostRepositoryImpl implements PostRepository {
  final PostRemoteDataSource remote;
  final PostLocalDataSource local;

  PostRepositoryImpl(this.remote, this.local);

  // Авторы почти не меняются — запрашиваем их один раз за запуск
  List<Author>? _authorsInMemory;

  static String _cacheKey(PostsQuery q) => '${q.authorId ?? 'all'}_${q.ascending ? 'asc' : 'desc'}';

  @override
  Future<Either<Failure, List<Post>>> getPosts(PostsQuery query, {required int page}) => _guard(() async {
        final models = await remote.getPosts(
          page: page,
          limit: ApiConstants.pageSize,
          userId: query.authorId,
          ascending: query.ascending,
        );
        // Кэш обновляется только после успешного ответа.
        // При ошибке старый кэш остаётся нетронутым.
        final key = _cacheKey(query);
        final previous = page == 1 ? const <Never>[] : (_readCacheSafely(key)?.posts ?? const []);
        await local.savePosts(key, [...previous, ...models]);
        return models.map((m) => m.toEntity()).toList();
      });

  @override
  Future<Either<Failure, CachedPosts>> getCachedPosts(PostsQuery query) => _guard(() async {
        final cached = local.readPosts(_cacheKey(query));
        if (cached == null || cached.posts.isEmpty) throw const _NoCache();
        return CachedPosts(cached.posts.map((m) => m.toEntity()).toList(), cached.savedAt);
      });

  @override
  Future<Either<Failure, Post>> getPost(int id) => _guard(() async => (await remote.getPost(id)).toEntity());

  @override
  Future<Either<Failure, List<Comment>>> getComments(int postId) =>
      _guard(() async => (await remote.getComments(postId)).map((c) => c.toEntity()).toList());

  @override
  Future<Either<Failure, List<Author>>> getAuthors() async {
    if (_authorsInMemory != null) return Right(_authorsInMemory!);
    try {
      final models = await remote.getUsers();
      await local.saveUsers(models);
      return Right(_authorsInMemory = models.map((u) => u.toEntity()).toList());
    } catch (e) {
      // Нет сети — берём авторов из кэша, если есть
      try {
        final cached = local.readUsers();
        if (cached.isNotEmpty) return Right(cached.map((u) => u.toEntity()).toList());
      } catch (_) {}
      return Left(mapExceptionToFailure(e));
    }
  }

  @override
  Future<Either<Failure, Author>> getAuthor(int id) => _guard(() async => (await remote.getUser(id)).toEntity());

  @override
  Future<Either<Failure, List<Post>>> getAuthorPosts(int authorId) =>
      _guard(() async => (await remote.getPostsByUser(authorId)).map((m) => m.toEntity()).toList());

  @override
  Future<Either<Failure, Post>> createPost(NewPost post) => _guard(() async {
        final created = await remote.createPost(
          CreatePostRequest(title: post.title, body: post.body, userId: post.authorId!),
        );
        // JSONPlaceholder отвечает id=101, но ничего не сохраняет — храним у себя
        final entity = created.toEntity();
        final saved = Post(
          id: entity.id,
          authorId: entity.authorId,
          title: entity.title,
          body: entity.body,
          isLocal: true,
        );
        await local.saveLocalPosts([saved.toModel(), ...local.readLocalPosts()]);
        return saved;
      });

  @override
  Future<Either<Failure, List<Post>>> getLocalPosts() =>
      _guard(() async => local.readLocalPosts().map((m) => m.toEntity()).toList());

  CachedPostModels? _readCacheSafely(String key) {
    try {
      return local.readPosts(key);
    } catch (_) {
      return null;
    }
  }

  /// Выполнить действие; любое исключение -> Left(Failure)
  Future<Either<Failure, T>> _guard<T>(Future<T> Function() action) async {
    try {
      return Right(await action());
    } on _NoCache {
      return const Left(CacheFailure());
    } catch (e) {
      return Left(mapExceptionToFailure(e));
    }
  }
}

class _NoCache implements Exception {
  const _NoCache();
}
