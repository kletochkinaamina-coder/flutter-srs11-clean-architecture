import 'package:fpdart/fpdart.dart';

import '../../../core/error/failures.dart';
import '../../../core/usecase/usecase.dart';
import '../entities/post.dart';
import '../entities/posts_query.dart';
import '../repositories/post_repository.dart';

/// Создать пост. Бизнес-правила (длина полей, автор) проверяются здесь,
/// а не в виджете: так их можно протестировать и переиспользовать.
class CreatePostUseCase implements UseCase<Post, NewPost> {
  final PostRepository repository;

  CreatePostUseCase(this.repository);

  @override
  Future<Either<Failure, Post>> call(NewPost post) async {
    final error = validateTitle(post.title) ?? validateBody(post.body) ?? validateAuthor(post.authorId);
    if (error != null) return Left(ValidationFailure(error));

    return repository.createPost(
      NewPost(title: post.title.trim(), body: post.body.trim(), authorId: post.authorId),
    );
  }

  // Правила формы. Возвращают текст ошибки или null.
  static String? validateTitle(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Введите заголовок';
    if (v.length < 5) return 'Минимум 5 символов';
    if (v.length > 100) return 'Максимум 100 символов';
    return null;
  }

  static String? validateBody(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Введите текст поста';
    if (v.length < 10) return 'Минимум 10 символов';
    if (v.length > 1000) return 'Максимум 1000 символов';
    return null;
  }

  static String? validateAuthor(int? authorId) => authorId == null ? 'Выберите автора' : null;
}
