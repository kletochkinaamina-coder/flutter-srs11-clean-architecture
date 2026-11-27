import 'package:fpdart/fpdart.dart';
import 'package:srs11_app/core/error/failures.dart';
import 'package:srs11_app/src/domain/entities/author.dart';
import 'package:srs11_app/src/domain/entities/comment.dart';
import 'package:srs11_app/src/domain/entities/post.dart';
import 'package:srs11_app/src/domain/entities/posts_query.dart';
import 'package:srs11_app/src/domain/repositories/post_repository.dart';

List<Post> makePosts(int from, int count, {int authorId = 1}) => [
      for (var i = from; i < from + count; i++) Post(id: i, authorId: authorId, title: 'Post $i', body: 'Body $i'),
    ];

/// Поддельный репозиторий для тестов Domain и Presentation — без сети.
class FakePostRepository implements PostRepository {
  final calls = <String>[];

  /// Что вернёт getPosts (можно подменить в тесте)
  Future<Either<Failure, List<Post>>> Function(PostsQuery query, int page) onGetPosts =
      (q, page) async => Right(page == 1 ? makePosts(1, 10, authorId: q.authorId ?? 1) : const []);

  CachedPosts? cache;
  Failure? failure; // если задано — остальные методы возвращают эту ошибку
  final List<Post> local = [];

  @override
  Future<Either<Failure, List<Post>>> getPosts(PostsQuery query, {required int page}) {
    calls.add('getPosts page=$page author=${query.authorId}');
    return onGetPosts(query, page);
  }

  @override
  Future<Either<Failure, CachedPosts>> getCachedPosts(PostsQuery query) async =>
      cache == null ? const Left(CacheFailure()) : Right(cache!);

  @override
  Future<Either<Failure, Post>> getPost(int id) async {
    calls.add('getPost $id');
    return failure != null ? Left(failure!) : Right(Post(id: id, authorId: 1, title: 'Fresh $id', body: 'b'));
  }

  @override
  Future<Either<Failure, List<Comment>>> getComments(int postId) async {
    calls.add('getComments $postId');
    return Right([Comment(id: 1, title: 'Nice', authorEmail: 'a@b.c', text: 'text')]);
  }

  @override
  Future<Either<Failure, List<Author>>> getAuthors() async =>
      const Right([Author(id: 1, name: 'Leanne Graham', username: 'Bret')]);

  @override
  Future<Either<Failure, Author>> getAuthor(int id) async =>
      failure != null ? Left(failure!) : Right(Author(id: id, name: 'Author $id', username: 'u$id'));

  @override
  Future<Either<Failure, List<Post>>> getAuthorPosts(int authorId) async => Right(makePosts(1, 3, authorId: authorId));

  @override
  Future<Either<Failure, Post>> createPost(NewPost post) async {
    calls.add('createPost');
    final created = Post(id: 101, authorId: post.authorId!, title: post.title, body: post.body, isLocal: true);
    local.insert(0, created);
    return Right(created);
  }

  @override
  Future<Either<Failure, List<Post>>> getLocalPosts() async => Right(List.of(local));
}
