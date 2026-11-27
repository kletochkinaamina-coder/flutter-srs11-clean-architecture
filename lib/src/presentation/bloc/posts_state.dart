import 'package:equatable/equatable.dart';

import '../../domain/entities/author.dart';
import '../../domain/entities/post.dart';
import '../../domain/entities/posts_query.dart';

/// Общие для всех состояний вещи: фильтры и список авторов
class PostsFilters extends Equatable {
  final PostsQuery query;
  final String search;
  final List<Author> authors;

  const PostsFilters({this.query = const PostsQuery(), this.search = '', this.authors = const []});

  PostsFilters copyWith({PostsQuery? query, String? search, List<Author>? authors}) => PostsFilters(
        query: query ?? this.query,
        search: search ?? this.search,
        authors: authors ?? this.authors,
      );

  String authorName(int id) {
    for (final a in authors) {
      if (a.id == id) return a.name;
    }
    return 'Автор #$id';
  }

  @override
  List<Object?> get props => [query, search, authors];
}

/// Состояния экрана списка постов
sealed class PostsState extends Equatable {
  final PostsFilters filters;

  const PostsState(this.filters);

  @override
  List<Object?> get props => [filters];
}

class PostsInitial extends PostsState {
  const PostsInitial([super.filters = const PostsFilters()]);
}

/// Первая загрузка, кэша нет — показываем индикатор
class PostsLoading extends PostsState {
  const PostsLoading(super.filters);
}

/// Есть что показать
class PostsLoaded extends PostsState {
  /// Посты после поиска и фильтра — то, что видно на экране
  final List<Post> visible;

  /// Сколько всего загружено (для подписи «ищем среди N»)
  final int loadedCount;

  // Пагинация
  final bool hasMore;
  final bool isLoadingMore;
  final String? loadMoreError;

  /// Не null — показаны сохранённые данные с этой даты
  final DateTime? cachedAt;

  /// Почему не удалось обновить (показываем поверх кэша)
  final String? refreshError;

  const PostsLoaded(
    super.filters, {
    required this.visible,
    required this.loadedCount,
    this.hasMore = true,
    this.isLoadingMore = false,
    this.loadMoreError,
    this.cachedAt,
    this.refreshError,
  });

  bool get fromCache => cachedAt != null;

  @override
  List<Object?> get props =>
      [...super.props, visible, loadedCount, hasMore, isLoadingMore, loadMoreError, cachedAt, refreshError];
}

/// Сервер вернул пустой список
class PostsEmpty extends PostsState {
  const PostsEmpty(super.filters);
}

/// Ошибка и показать нечего
class PostsError extends PostsState {
  final String message;

  const PostsError(super.filters, this.message);

  @override
  List<Object?> get props => [...super.props, message];
}
