import 'package:fpdart/fpdart.dart';

import '../../../core/error/failures.dart';
import '../entities/post.dart';

/// НОВАЯ ФУНКЦИЯ СРС 11: избранные посты, сохраняются на телефоне
abstract interface class FavoritesRepository {
  Future<Either<Failure, List<Post>>> getFavorites();

  /// Добавляет или убирает пост. Возвращает новый список избранного.
  Future<Either<Failure, List<Post>>> toggleFavorite(Post post);
}
