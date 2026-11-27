import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/usecase/usecase.dart';
import '../../domain/entities/post.dart';
import '../../domain/entities/posts_query.dart';
import '../../domain/usecases/filter_posts_usecase.dart';
import '../../domain/usecases/get_authors_usecase.dart';
import '../../domain/usecases/get_cached_posts_usecase.dart';
import '../../domain/usecases/get_local_posts_usecase.dart';
import '../../domain/usecases/get_posts_usecase.dart';
import '../../../constants/api_constants.dart';
import 'posts_state.dart';

/// Логика экрана списка. Знает только UseCase'ы — ни Dio, ни SharedPreferences.
class PostsCubit extends Cubit<PostsState> {
  PostsCubit({
    required this.getPosts,
    required this.getCachedPosts,
    required this.getAuthors,
    required this.getLocalPosts,
    required this.filterPosts,
  }) : super(const PostsInitial());

  final GetPostsUseCase getPosts;
  final GetCachedPostsUseCase getCachedPosts;
  final GetAuthorsUseCase getAuthors;
  final GetLocalPostsUseCase getLocalPosts;
  final FilterPostsUseCase filterPosts;

  // Данные, из которых собирается состояние
  List<Post> _serverPosts = [];
  List<Post> _localPosts = [];
  int _page = 0; // последняя загруженная страница (0 — сервер ещё не ответил)
  bool _hasMore = true;
  bool _isLoadingMore = false;
  String? _loadMoreError;
  DateTime? _cachedAt;
  String? _refreshError;

  // Номер актуального запроса: ответы устаревших запросов игнорируются
  int _requestId = 0;

  PostsFilters get _filters => state.filters;

  /// Старт экрана: авторы + первая страница
  Future<void> start() async {
    if (state is! PostsInitial) return; // уже загружено — повторный запрос не нужен
    await Future.wait([loadAuthors(), loadFirstPage()]);
  }

  Future<void> loadAuthors() async {
    final result = await getAuthors(const NoParams());
    // Авторы не критичны: без них список всё равно работает
    result.fold((_) {}, (authors) => _emitWith(_filters.copyWith(authors: authors)));
  }

  /// Первая страница: сначала кэш, затем сервер. Также pull-to-refresh и смена фильтра.
  Future<void> loadFirstPage() async {
    final requestId = ++_requestId;
    final query = _filters.query;

    _localPosts = (await getLocalPosts(const NoParams())).getOrElse((_) => []);
    final cached = (await getCachedPosts(query)).toNullable();
    if (requestId != _requestId) return;

    _serverPosts = cached?.posts ?? [];
    _cachedAt = cached?.savedAt;
    _page = 0;
    _hasMore = true;
    _isLoadingMore = false;
    _loadMoreError = null;
    _refreshError = null;
    _serverPosts.isEmpty ? emit(PostsLoading(_filters)) : _emitLoaded();

    final result = await getPosts(GetPostsParams(query, page: 1));
    if (requestId != _requestId) return;

    result.fold(
      (failure) {
        if (_serverPosts.isEmpty && _localPosts.isEmpty) {
          emit(PostsError(_filters, failure.message));
        } else {
          _refreshError = failure.message; // кэш остаётся на экране
          _emitLoaded();
        }
      },
      (posts) {
        _serverPosts = posts;
        _page = 1;
        _hasMore = posts.length == ApiConstants.pageSize;
        _cachedAt = null;
        if (posts.isEmpty && _localPosts.isEmpty) {
          emit(PostsEmpty(_filters));
        } else {
          _emitLoaded();
        }
      },
    );
  }

  /// Следующая страница при прокрутке
  Future<void> loadNextPage() async {
    // Защита от повторной загрузки одной и той же страницы
    if (_isLoadingMore || !_hasMore || _page == 0) return;

    final requestId = _requestId;
    _isLoadingMore = true;
    _loadMoreError = null;
    _emitLoaded();

    final result = await getPosts(GetPostsParams(_filters.query, page: _page + 1));
    if (requestId != _requestId) return;

    _isLoadingMore = false;
    result.fold(
      (failure) => _loadMoreError = failure.message,
      (posts) {
        _serverPosts = [..._serverPosts, ...posts];
        _page++;
        _hasMore = posts.length == ApiConstants.pageSize;
      },
    );
    _emitLoaded();
  }

  // ---------- Фильтры ----------

  void selectAuthor(int? authorId) {
    if (authorId == _filters.query.authorId) return;
    _emitWith(_filters.copyWith(query: _filters.query.copyWith(authorId: () => authorId)));
    loadFirstPage(); // страницы сбрасываются
  }

  void toggleSort() {
    _emitWith(_filters.copyWith(query: _filters.query.copyWith(ascending: !_filters.query.ascending)));
    loadFirstPage();
  }

  /// Поиск — локально, по загруженным постам, без запроса к серверу
  void search(String text) => _emitWith(_filters.copyWith(search: text));

  void resetFilters() {
    final needReload = _filters.query != const PostsQuery();
    _emitWith(_filters.copyWith(query: const PostsQuery(), search: ''));
    if (needReload) loadFirstPage();
  }

  /// Пост создан на экране «Новый пост»
  Future<void> refreshLocalPosts() async {
    _localPosts = (await getLocalPosts(const NoParams())).getOrElse((_) => _localPosts);
    _emitLoaded();
  }

  // ---------- Сборка состояния ----------

  void _emitLoaded([PostsFilters? filters]) {
    final f = filters ?? _filters;
    final all = [
      ...filterPosts(FilterPostsParams(_localPosts, authorId: f.query.authorId)),
      ..._serverPosts,
    ];
    emit(PostsLoaded(
      f,
      visible: filterPosts(FilterPostsParams(all, query: f.search)),
      loadedCount: all.length,
      hasMore: _hasMore,
      isLoadingMore: _isLoadingMore,
      loadMoreError: _loadMoreError,
      cachedAt: _cachedAt,
      refreshError: _refreshError,
    ));
  }

  /// Обновить фильтры, сохранив тип текущего состояния
  void _emitWith(PostsFilters f) {
    switch (state) {
      case PostsInitial():
        emit(PostsInitial(f));
      case PostsLoading():
        emit(PostsLoading(f));
      case PostsLoaded():
        _emitLoaded(f);
      case PostsEmpty():
        emit(PostsEmpty(f));
      case PostsError(:final message):
        emit(PostsError(f, message));
    }
  }
}
