# СРС 11. Рефакторинг Post Explorer на Clean Architecture

Проект СРС 8/9 (Post Explorer — посты JSONPlaceholder) переработан по принципам Clean Architecture.
Новая функция: **Избранное с локальным сохранением**.

Выполнила: Ильяс Амина

## Запуск

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run
flutter test
```

## Структура

```
lib/
├── components/          общие виджеты: PostTile, ErrorView, EmptyView, CachedBanner
├── constants/           ApiConstants (URL, таймауты, размер страницы), AppStrings
├── models/              DTO сервера (json_serializable): PostModel, CommentModel, UserModel, CreatePostRequest
├── core/
│   ├── rest_client/     DioClient, ApiInterceptor, PostApi (Retrofit)
│   ├── error/           failures.dart, exceptions.dart, exception_mapper.dart
│   ├── usecase/         базовый класс UseCase
│   └── di/              injection.dart (GetIt)
├── src/
│   ├── data/
│   │   ├── datasources/ PostRemoteDataSource, PostLocalDataSource
│   │   ├── mapper/      Model -> Entity
│   │   └── repositories/PostRepositoryImpl, FavoritesRepositoryImpl
│   ├── domain/
│   │   ├── entities/    Post, Comment, Author, PostsQuery, NewPost
│   │   ├── repositories/PostRepository, FavoritesRepository (абстракции)
│   │   └── usecases/    10 UseCase
│   └── presentation/
│       ├── pages/       Home, Posts, PostDetails, Author, CreatePost, Favorites
│       ├── widgets/     PostsFilterBar
│       └── bloc/        PostsCubit, PostDetailsCubit, AuthorCubit, CreatePostCubit, FavoritesCubit
└── main.dart
```

## Направление зависимостей

```
Presentation ──▶ Domain ◀── Data
   (Cubit)      (UseCase,     (RepositoryImpl,
                 Entity,       DataSource, Model,
                 Repository    Dio, Retrofit,
                 абстракция)   SharedPreferences)
```

Domain ни от кого не зависит: в нём нет Flutter, Dio, JSON. Это проверяет `test/architecture_test.dart`.

## UseCase'ы

| UseCase | Бизнес-действие |
|---|---|
| GetPostsUseCase | Страница постов с сервера (проверяет номер страницы) |
| GetCachedPostsUseCase | Сохранённые посты |
| GetPostDetailsUseCase | Пост + комментарии параллельно; для локального поста — без запроса |
| GetAuthorsUseCase | Список авторов |
| GetAuthorProfileUseCase | Автор + его посты |
| CreatePostUseCase | Проверка полей (5–100, 10–1000, автор) и создание |
| GetLocalPostsUseCase | Посты, созданные в приложении |
| FilterPostsUseCase | Поиск по заголовку и фильтр по автору |
| GetFavoritesUseCase / ToggleFavoriteUseCase | **Новая функция**: избранное |

## Обработка ошибок

DataSource бросает исключения Data Layer → Repository через `mapExceptionToFailure` превращает их в Failure → Cubit показывает `failure.message`.

| Ситуация | Исключение | Failure |
|---|---|---|
| Нет интернета | NetworkException | NetworkFailure |
| Таймаут | RequestTimeoutException | TimeoutFailure |
| HTTP 400 | ServerException(400) | ValidationFailure |
| HTTP 401 | ServerException(401) | UnauthorizedFailure |
| HTTP 404 | ServerException(404) | NotFoundFailure |
| HTTP 5xx | ServerException(500) | ServerFailure |
| Неверный JSON | ParseException | ParseFailure |
| Нет кэша | CacheException | CacheFailure |
| Пустой результат | — | состояние PostsEmpty |
| Всё остальное | — | UnknownFailure |

## Тесты

```
flutter test  ->  All tests passed! (32)
```

| Файл | Что проверяет |
|---|---|
| domain/usecases_test.dart | Бизнес-правила UseCase без сети |
| data/post_repository_impl_test.dart | 400/401/404/500, нет сети, таймаут, плохой JSON, кэш, POST, избранное |
| presentation/posts_cubit_test.dart | Loading/Loaded/Empty/Error, кэш при ошибке, защита от дублей, смена фильтра |
| presentation/app_widget_test.dart | Всё приложение через настоящий DI: список и избранное |
| architecture_test.dart | Domain не импортирует Flutter/Dio/Data; UI не импортирует Data/Dio |
