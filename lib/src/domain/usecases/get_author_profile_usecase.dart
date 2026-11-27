import 'package:fpdart/fpdart.dart';

import '../../../core/error/failures.dart';
import '../../../core/usecase/usecase.dart';
import '../entities/author.dart';
import '../repositories/post_repository.dart';

/// Автор + все его посты
class GetAuthorProfileUseCase implements UseCase<AuthorProfile, int> {
  final PostRepository repository;

  GetAuthorProfileUseCase(this.repository);

  @override
  Future<Either<Failure, AuthorProfile>> call(int authorId) async {
    final (author, posts) =
        await (repository.getAuthor(authorId), repository.getAuthorPosts(authorId)).wait;
    return author.flatMap((a) => posts.map((p) => AuthorProfile(a, p)));
  }
}
