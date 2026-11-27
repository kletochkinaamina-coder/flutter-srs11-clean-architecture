import 'package:fpdart/fpdart.dart';

import '../../../core/error/exception_mapper.dart';
import '../../../core/error/failures.dart';
import '../../domain/entities/post.dart';
import '../../domain/repositories/favorites_repository.dart';
import '../datasources/post_local_data_source.dart';
import '../mapper/post_mapper.dart';

/// НОВАЯ ФУНКЦИЯ: избранное хранится в SharedPreferences
class FavoritesRepositoryImpl implements FavoritesRepository {
  final PostLocalDataSource local;

  FavoritesRepositoryImpl(this.local);

  @override
  Future<Either<Failure, List<Post>>> getFavorites() async {
    try {
      return Right(local.readFavorites().map((m) => m.toEntity()).toList());
    } catch (e) {
      return Left(mapExceptionToFailure(e));
    }
  }

  @override
  Future<Either<Failure, List<Post>>> toggleFavorite(Post post) async {
    try {
      final current = local.readFavorites().map((m) => m.toEntity()).toList();
      final exists = current.any((p) => p.id == post.id && p.isLocal == post.isLocal);
      final updated = exists
          ? current.where((p) => !(p.id == post.id && p.isLocal == post.isLocal)).toList()
          : [post, ...current];
      await local.saveFavorites(updated.map((p) => p.toModel()).toList());
      return Right(updated);
    } catch (e) {
      return Left(mapExceptionToFailure(e));
    }
  }
}
