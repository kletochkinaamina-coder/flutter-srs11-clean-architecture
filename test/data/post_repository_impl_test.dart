import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:srs11_app/core/error/failures.dart';
import 'package:srs11_app/core/rest_client/post_api.dart';
import 'package:srs11_app/src/data/datasources/post_local_data_source.dart';
import 'package:srs11_app/src/data/datasources/post_remote_data_source.dart';
import 'package:srs11_app/src/data/repositories/favorites_repository_impl.dart';
import 'package:srs11_app/src/data/repositories/post_repository_impl.dart';
import 'package:srs11_app/src/domain/entities/post.dart';
import 'package:srs11_app/src/domain/entities/posts_query.dart';

/// Data Layer: настоящие DataSource + Retrofit, вместо интернета — mock-адаптер Dio
void main() {
  late DioAdapter adapter;
  late PostRepositoryImpl repository;
  late PostLocalDataSource local;

  const page1 = {'_page': 1, '_limit': 10, '_sort': 'id', '_order': 'asc'};
  Map<String, dynamic> postJson(int id) => {'userId': 1, 'id': id, 'title': 'Post $id', 'body': 'Body $id'};

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final dio = Dio(BaseOptions(baseUrl: 'https://test.local'));
    adapter = DioAdapter(dio: dio);
    local = PostLocalDataSourceImpl(await SharedPreferences.getInstance());
    repository = PostRepositoryImpl(PostRemoteDataSourceImpl(PostApi(dio)), local);
  });

  Future<Failure?> failureFor(int status) async {
    adapter.onGet('/posts/1', (s) => s.reply(status, {}));
    return (await repository.getPost(1)).getLeft().toNullable();
  }

  test('успех: Model превращается в Entity и сохраняется в кэш', () async {
    adapter.onGet('/posts', (s) => s.reply(200, [postJson(1), postJson(2)]), queryParameters: page1);

    final posts = (await repository.getPosts(const PostsQuery(), page: 1)).getRight().toNullable()!;

    expect(posts, isA<List<Post>>());
    expect(posts.first.authorId, 1); // поле userId из JSON стало authorId
    final cached = (await repository.getCachedPosts(const PostsQuery())).getRight().toNullable()!;
    expect(cached.posts.length, 2);
  });

  group('HTTP-ошибки -> своя иерархия Failure', () {
    test('400 -> ValidationFailure', () async => expect(await failureFor(400), isA<ValidationFailure>()));
    test('401 -> UnauthorizedFailure', () async => expect(await failureFor(401), isA<UnauthorizedFailure>()));
    test('404 -> NotFoundFailure', () async => expect(await failureFor(404), isA<NotFoundFailure>()));
    test('500 -> ServerFailure', () async {
      final f = await failureFor(500);
      expect(f, isA<ServerFailure>());
      expect((f as ServerFailure).statusCode, 500);
    });
  });

  test('нет интернета -> NetworkFailure, кэш не удаляется', () async {
    adapter.onGet('/posts', (s) => s.reply(200, [postJson(1)]), queryParameters: page1);
    await repository.getPosts(const PostsQuery(), page: 1);

    adapter.onGet(
      '/posts',
      (s) => s.throws(0, DioException.connectionError(requestOptions: RequestOptions(), reason: 'offline')),
      queryParameters: page1,
    );
    final result = await repository.getPosts(const PostsQuery(), page: 1);

    expect(result.getLeft().toNullable(), isA<NetworkFailure>());
    expect((await repository.getCachedPosts(const PostsQuery())).isRight(), true);
  });

  test('таймаут -> TimeoutFailure', () async {
    adapter.onGet(
      '/posts/1',
      (s) => s.throws(0, DioException.receiveTimeout(timeout: const Duration(seconds: 1), requestOptions: RequestOptions())),
    );
    expect((await repository.getPost(1)).getLeft().toNullable(), isA<TimeoutFailure>());
  });

  test('неверный JSON -> ParseFailure, а не падение', () async {
    adapter.onGet('/posts/1', (s) => s.reply(200, {'id': 'не число'}));
    expect((await repository.getPost(1)).getLeft().toNullable(), isA<ParseFailure>());
  });

  test('пользователь видит понятный текст, а не техническую ошибку', () async {
    final f = await failureFor(503);
    expect(f!.message, 'Ошибка сервера (503). Попробуйте позже.');
    expect(f.message, isNot(contains('DioException')));
  });

  test('кэша нет -> CacheFailure', () async {
    expect((await repository.getCachedPosts(const PostsQuery())).getLeft().toNullable(), isA<CacheFailure>());
  });

  test('POST: созданный пост сохраняется локально с пометкой isLocal', () async {
    adapter.onPost('/posts', (s) => s.reply(201, {'id': 101, 'userId': 2, 'title': 'New post', 'body': 'Some text here'}),
        data: {'title': 'New post', 'body': 'Some text here', 'userId': 2});

    final post = (await repository.createPost(const NewPost(title: 'New post', body: 'Some text here', authorId: 2)))
        .getRight()
        .toNullable()!;

    expect(post.isLocal, true);
    expect((await repository.getLocalPosts()).getRight().toNullable(), [post]);
  });

  test('НОВАЯ ФУНКЦИЯ: избранное добавляется, сохраняется и убирается', () async {
    final favorites = FavoritesRepositoryImpl(local);
    const post = Post(id: 7, authorId: 1, title: 'Fav', body: 'b');

    expect((await favorites.toggleFavorite(post)).getRight().toNullable(), [post]);
    expect((await favorites.getFavorites()).getRight().toNullable(), [post]); // прочиталось из хранилища
    expect((await favorites.toggleFavorite(post)).getRight().toNullable(), isEmpty);
  });
}
