import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/usecase/usecase.dart';
import '../../domain/entities/post.dart';
import '../../domain/usecases/favorites_usecases.dart';

/// НОВАЯ ФУНКЦИЯ: состояние избранного
class FavoritesState extends Equatable {
  final List<Post> items;
  final String? error;

  const FavoritesState({this.items = const [], this.error});

  bool contains(Post post) => items.any((p) => p.id == post.id && p.isLocal == post.isLocal);

  @override
  List<Object?> get props => [items, error];
}

class FavoritesCubit extends Cubit<FavoritesState> {
  FavoritesCubit(this.getFavorites, this.toggleFavorite) : super(const FavoritesState());

  final GetFavoritesUseCase getFavorites;
  final ToggleFavoriteUseCase toggleFavorite;

  Future<void> load() async {
    final result = await getFavorites(const NoParams());
    emit(result.fold(
      (f) => FavoritesState(items: state.items, error: f.message),
      (items) => FavoritesState(items: items),
    ));
  }

  Future<void> toggle(Post post) async {
    final result = await toggleFavorite(post);
    emit(result.fold(
      (f) => FavoritesState(items: state.items, error: f.message),
      (items) => FavoritesState(items: items),
    ));
  }
}
