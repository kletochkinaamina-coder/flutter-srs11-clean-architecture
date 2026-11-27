import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:srs11_app/core/error/failures.dart';
import 'package:srs11_app/src/domain/entities/post.dart';
import 'package:srs11_app/src/domain/entities/posts_query.dart';
import 'package:srs11_app/src/domain/usecases/filter_posts_usecase.dart';
import 'package:srs11_app/src/domain/usecases/get_authors_usecase.dart';
import 'package:srs11_app/src/domain/usecases/get_cached_posts_usecase.dart';
import 'package:srs11_app/src/domain/usecases/get_local_posts_usecase.dart';
import 'package:srs11_app/src/domain/usecases/get_posts_usecase.dart';
import 'package:srs11_app/src/presentation/bloc/posts_cubit.dart';
import 'package:srs11_app/src/presentation/bloc/posts_state.dart';

import '../helpers/fake_post_repository.dart';

void main() {
  late FakePostRepository repo;
  late PostsCubit cubit;

  setUp(() {
    repo = FakePostRepository();
    cubit = PostsCubit(
      getPosts: GetPostsUseCase(repo),
      getCachedPosts: GetCachedPostsUseCase(repo),
      getAuthors: GetAuthorsUseCase(repo),
      getLocalPosts: GetLocalPostsUseCase(repo),
      filterPosts: FilterPostsUseCase(),
    );
  });

  tearDown(() => cubit.close());

  test('успех: Loading -> Loaded', () async {
    final states = <PostsState>[];
    final sub = cubit.stream.listen(states.add);
    await cubit.loadFirstPage();
    await Future<void>.delayed(Duration.zero); // дождаться доставки событий из stream
    await sub.cancel();

    expect(states.first, isA<PostsLoading>());
    expect((states.last as PostsLoaded).visible.length, 10);
  });

  test('пустой ответ -> PostsEmpty', () async {
    repo.onGetPosts = (_, _) async => const Right([]);
    await cubit.loadFirstPage();
    expect(cubit.state, isA<PostsEmpty>());
  });

  test('ошибка без кэша -> PostsError с понятным текстом', () async {
    repo.onGetPosts = (_, _) async => const Left(NetworkFailure());
    await cubit.loadFirstPage();
    expect(cubit.state, const PostsError(PostsFilters(), 'Нет подключения к интернету.'));
  });

  test('ошибка, но есть кэш -> показываем кэш и причину', () async {
    repo.cache = CachedPosts(makePosts(1, 5), DateTime(2026));
    repo.onGetPosts = (_, _) async => const Left(TimeoutFailure());
    await cubit.loadFirstPage();

    final state = cubit.state as PostsLoaded;
    expect(state.visible.length, 5);
    expect(state.fromCache, true);
    expect(state.refreshError, const TimeoutFailure().message);
  });

  test('повторная загрузка одной страницы не происходит', () async {
    await cubit.loadFirstPage();
    final page2 = Completer<Either<Failure, List<Post>>>();
    repo.onGetPosts = (_, _) => page2.future;

    final calls = [cubit.loadNextPage(), cubit.loadNextPage(), cubit.loadNextPage()];
    page2.complete(Right(makePosts(11, 10)));
    await Future.wait(calls);

    expect(repo.calls.where((c) => c.startsWith('getPosts page=2')).length, 1);
    expect((cubit.state as PostsLoaded).visible.length, 20);
  });

  test('смена автора сбрасывает страницы, старые посты не смешиваются', () async {
    await cubit.loadFirstPage();
    cubit.selectAuthor(3);
    await Future<void>.delayed(Duration.zero);

    final state = cubit.state as PostsLoaded;
    expect(state.filters.query.authorId, 3);
    expect(state.visible.every((p) => p.authorId == 3), true);
  });

  test('start() второй раз не делает новый запрос', () async {
    await cubit.start();
    await cubit.start();
    expect(repo.calls.where((c) => c.startsWith('getPosts')).length, 1);
  });
}
