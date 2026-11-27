import 'package:flutter_test/flutter_test.dart';
import 'package:srs11_app/core/error/failures.dart';
import 'package:srs11_app/src/domain/entities/post.dart';
import 'package:srs11_app/src/domain/entities/posts_query.dart';
import 'package:srs11_app/src/domain/usecases/create_post_usecase.dart';
import 'package:srs11_app/src/domain/usecases/filter_posts_usecase.dart';
import 'package:srs11_app/src/domain/usecases/get_author_profile_usecase.dart';
import 'package:srs11_app/src/domain/usecases/get_post_details_usecase.dart';
import 'package:srs11_app/src/domain/usecases/get_posts_usecase.dart';

import '../helpers/fake_post_repository.dart';

/// Domain Layer тестируется без Flutter UI, без сети и без Dio
void main() {
  late FakePostRepository repo;

  setUp(() => repo = FakePostRepository());

  group('CreatePostUseCase', () {
    test('неверные данные: Left(ValidationFailure), запрос не отправляется', () async {
      final result = await CreatePostUseCase(repo)(const NewPost(title: 'abc', body: 'long enough body', authorId: 1));

      expect(result.getLeft().toNullable(), const ValidationFailure('Минимум 5 символов'));
      expect(repo.calls, isEmpty);
    });

    test('без автора — ValidationFailure', () async {
      final result = await CreatePostUseCase(repo)(const NewPost(title: 'Hello', body: 'long enough body', authorId: null));
      expect(result.getLeft().toNullable(), const ValidationFailure('Выберите автора'));
    });

    test('правильные данные: пробелы обрезаются, пост создаётся', () async {
      final result = await CreatePostUseCase(repo)(const NewPost(title: '  Hello  ', body: 'long enough body', authorId: 2));

      final post = result.getRight().toNullable()!;
      expect(post.title, 'Hello');
      expect(post.isLocal, true);
      expect(repo.calls, ['createPost']);
    });

    test('правила полей: границы длины', () {
      expect(CreatePostUseCase.validateTitle('abcde'), isNull);
      expect(CreatePostUseCase.validateTitle('a' * 101), 'Максимум 100 символов');
      expect(CreatePostUseCase.validateBody('   123456789  '), 'Минимум 10 символов');
      expect(CreatePostUseCase.validateBody('a' * 1001), 'Максимум 1000 символов');
    });
  });

  test('GetPostsUseCase: номер страницы < 1 — ValidationFailure без запроса', () async {
    final result = await GetPostsUseCase(repo)(const GetPostsParams(PostsQuery(), page: 0));
    expect(result.isLeft(), true);
    expect(repo.calls, isEmpty);
  });

  group('GetPostDetailsUseCase', () {
    const post = Post(id: 5, authorId: 1, title: 'Old', body: 'b');

    test('возвращает свежий пост и комментарии', () async {
      final details = (await GetPostDetailsUseCase(repo)(post)).getRight().toNullable()!;
      expect(details.post.title, 'Fresh 5');
      expect(details.comments.single.title, 'Nice');
    });

    test('локальный пост — без запросов к серверу', () async {
      const local = Post(id: 101, authorId: 1, title: 'Mine', body: 'b', isLocal: true);
      final details = (await GetPostDetailsUseCase(repo)(local)).getRight().toNullable()!;
      expect(details.post, local);
      expect(repo.calls, isEmpty);
    });

    test('ошибка сервера передаётся как Failure', () async {
      repo.failure = const ServerFailure();
      final result = await GetPostDetailsUseCase(repo)(post);
      expect(result.getLeft().toNullable(), isA<ServerFailure>());
    });
  });

  test('GetAuthorProfileUseCase: автор + его посты', () async {
    final profile = (await GetAuthorProfileUseCase(repo)(3)).getRight().toNullable()!;
    expect(profile.author.name, 'Author 3');
    expect(profile.posts.every((p) => p.authorId == 3), true);
  });

  test('FilterPostsUseCase: поиск без учёта регистра + автор', () {
    const posts = [
      Post(id: 1, authorId: 1, title: 'Flutter is great', body: ''),
      Post(id: 2, authorId: 2, title: 'Dart tips', body: ''),
      Post(id: 3, authorId: 1, title: 'Learning FLUTTER', body: ''),
    ];
    final filter = FilterPostsUseCase();

    expect(filter(const FilterPostsParams(posts, query: 'flutter')).map((p) => p.id), [1, 3]);
    expect(filter(const FilterPostsParams(posts, authorId: 2)).map((p) => p.id), [2]);
    expect(filter(const FilterPostsParams(posts, query: 'kotlin')), isEmpty);
  });
}
