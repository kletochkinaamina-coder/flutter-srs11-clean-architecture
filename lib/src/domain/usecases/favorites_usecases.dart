import 'package:fpdart/fpdart.dart';

import '../../../core/error/failures.dart';
import '../../../core/usecase/usecase.dart';
import '../entities/post.dart';
import '../repositories/favorites_repository.dart';

/// НОВАЯ ФУНКЦИЯ: получить избранное
class GetFavoritesUseCase implements UseCase<List<Post>, NoParams> {
  final FavoritesRepository repository;

  GetFavoritesUseCase(this.repository);

  @override
  Future<Either<Failure, List<Post>>> call(NoParams params) => repository.getFavorites();
}

/// НОВАЯ ФУНКЦИЯ: добавить / убрать из избранного
class ToggleFavoriteUseCase implements UseCase<List<Post>, Post> {
  final FavoritesRepository repository;

  ToggleFavoriteUseCase(this.repository);

  @override
  Future<Either<Failure, List<Post>>> call(Post post) => repository.toggleFavorite(post);
}
