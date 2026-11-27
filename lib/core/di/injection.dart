import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../src/data/datasources/post_local_data_source.dart';
import '../../src/data/datasources/post_remote_data_source.dart';
import '../../src/data/repositories/favorites_repository_impl.dart';
import '../../src/data/repositories/post_repository_impl.dart';
import '../../src/domain/repositories/favorites_repository.dart';
import '../../src/domain/repositories/post_repository.dart';
import '../../src/domain/usecases/create_post_usecase.dart';
import '../../src/domain/usecases/favorites_usecases.dart';
import '../../src/domain/usecases/filter_posts_usecase.dart';
import '../../src/domain/usecases/get_author_profile_usecase.dart';
import '../../src/domain/usecases/get_authors_usecase.dart';
import '../../src/domain/usecases/get_cached_posts_usecase.dart';
import '../../src/domain/usecases/get_local_posts_usecase.dart';
import '../../src/domain/usecases/get_post_details_usecase.dart';
import '../../src/domain/usecases/get_posts_usecase.dart';
import '../../src/presentation/bloc/author_cubit.dart';
import '../../src/presentation/bloc/create_post_cubit.dart';
import '../../src/presentation/bloc/favorites_cubit.dart';
import '../../src/presentation/bloc/post_details_cubit.dart';
import '../../src/presentation/bloc/posts_cubit.dart';
import '../rest_client/dio_client.dart';
import '../rest_client/post_api.dart';

final getIt = GetIt.instance;

/// Все зависимости регистрируются здесь, в порядке «снаружи внутрь»:
/// внешние библиотеки -> DataSource -> Repository -> UseCase -> Cubit.
/// Экраны и Cubit сами ничего не создают — только получают готовое.
Future<void> configureDependencies({Dio? dio, SharedPreferences? prefs}) async {
  // 1. Внешние зависимости
  getIt.registerSingleton<SharedPreferences>(prefs ?? await SharedPreferences.getInstance());
  getIt.registerLazySingleton<Dio>(() => dio ?? createDio());
  getIt.registerLazySingleton<PostApi>(() => PostApi(getIt()));

  // 2. DataSources
  getIt.registerLazySingleton<PostRemoteDataSource>(() => PostRemoteDataSourceImpl(getIt()));
  getIt.registerLazySingleton<PostLocalDataSource>(() => PostLocalDataSourceImpl(getIt()));

  // 3. Repositories (регистрируем под абстрактным типом из Domain)
  getIt.registerLazySingleton<PostRepository>(() => PostRepositoryImpl(getIt(), getIt()));
  getIt.registerLazySingleton<FavoritesRepository>(() => FavoritesRepositoryImpl(getIt()));

  // 4. UseCases
  getIt.registerFactory(() => GetPostsUseCase(getIt()));
  getIt.registerFactory(() => GetCachedPostsUseCase(getIt()));
  getIt.registerFactory(() => GetPostDetailsUseCase(getIt()));
  getIt.registerFactory(() => GetAuthorsUseCase(getIt()));
  getIt.registerFactory(() => GetAuthorProfileUseCase(getIt()));
  getIt.registerFactory(() => CreatePostUseCase(getIt()));
  getIt.registerFactory(() => GetLocalPostsUseCase(getIt()));
  getIt.registerFactory(() => FilterPostsUseCase());
  getIt.registerFactory(() => GetFavoritesUseCase(getIt()));
  getIt.registerFactory(() => ToggleFavoriteUseCase(getIt()));

  // 5. Cubits: список и избранное живут всё время, экранные — создаются заново
  getIt.registerLazySingleton(() => PostsCubit(
        getPosts: getIt(),
        getCachedPosts: getIt(),
        getAuthors: getIt(),
        getLocalPosts: getIt(),
        filterPosts: getIt(),
      ));
  getIt.registerLazySingleton(() => FavoritesCubit(getIt(), getIt()));
  getIt.registerFactory(() => PostDetailsCubit(getIt()));
  getIt.registerFactory(() => AuthorCubit(getIt()));
  getIt.registerFactory(() => CreatePostCubit(getIt()));
}
