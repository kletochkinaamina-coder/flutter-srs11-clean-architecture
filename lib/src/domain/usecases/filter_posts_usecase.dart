import '../entities/post.dart';

class FilterPostsParams {
  final List<Post> posts;
  final String query;
  final int? authorId;

  const FilterPostsParams(this.posts, {this.query = '', this.authorId});
}

/// Поиск по заголовку и фильтр по автору среди УЖЕ загруженных постов.
/// Чистая функция без сети — поэтому синхронная и без Either.
class FilterPostsUseCase {
  List<Post> call(FilterPostsParams params) {
    final q = params.query.trim().toLowerCase();
    return params.posts.where((p) {
      final byAuthor = params.authorId == null || p.authorId == params.authorId;
      final byTitle = q.isEmpty || p.title.toLowerCase().contains(q);
      return byAuthor && byTitle;
    }).toList();
  }
}
