import 'package:fpdart/fpdart.dart';

import '../../../core/error/failures.dart';
import '../../../core/usecase/usecase.dart';
import '../entities/post.dart';
import '../repositories/post_repository.dart';

/// Посты, созданные в приложении
class GetLocalPostsUseCase implements UseCase<List<Post>, NoParams> {
  final PostRepository repository;

  GetLocalPostsUseCase(this.repository);

  @override
  Future<Either<Failure, List<Post>>> call(NoParams params) => repository.getLocalPosts();
}
