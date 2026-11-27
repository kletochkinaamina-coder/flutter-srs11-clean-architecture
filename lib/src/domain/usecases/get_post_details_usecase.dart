import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';

import '../../../core/error/failures.dart';
import '../../../core/usecase/usecase.dart';
import '../entities/comment.dart';
import '../entities/post.dart';
import '../repositories/post_repository.dart';

class PostDetails extends Equatable {
  final Post post;
  final List<Comment> comments;

  const PostDetails(this.post, this.comments);

  @override
  List<Object?> get props => [post, comments];
}

/// Пост + комментарии. Оба запроса идут параллельно.
class GetPostDetailsUseCase implements UseCase<PostDetails, Post> {
  final PostRepository repository;

  GetPostDetailsUseCase(this.repository);

  @override
  Future<Either<Failure, PostDetails>> call(Post post) async {
    // Локальный пост сервер не знает — запросы не нужны
    if (post.isLocal) return Right(PostDetails(post, const []));

    final (postResult, commentsResult) =
        await (repository.getPost(post.id), repository.getComments(post.id)).wait;

    return postResult.flatMap(
      (fresh) => commentsResult.map((comments) => PostDetails(fresh, comments)),
    );
  }
}
