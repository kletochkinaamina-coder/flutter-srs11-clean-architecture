import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/post.dart';
import '../../domain/entities/posts_query.dart';
import '../../domain/usecases/create_post_usecase.dart';

sealed class CreatePostState extends Equatable {
  const CreatePostState();

  @override
  List<Object?> get props => [];
}

class CreatePostInitial extends CreatePostState {
  const CreatePostInitial();
}

class CreatePostSending extends CreatePostState {
  const CreatePostSending();
}

class CreatePostSuccess extends CreatePostState {
  final Post post;

  const CreatePostSuccess(this.post);

  @override
  List<Object?> get props => [post];
}

class CreatePostError extends CreatePostState {
  final String message;

  const CreatePostError(this.message);

  @override
  List<Object?> get props => [message];
}

class CreatePostCubit extends Cubit<CreatePostState> {
  CreatePostCubit(this.createPost) : super(const CreatePostInitial());

  final CreatePostUseCase createPost;

  Future<void> submit(NewPost post) async {
    // Блокируем повторную отправку, пока идёт запрос
    if (state is CreatePostSending) return;
    emit(const CreatePostSending());
    final result = await createPost(post);
    if (isClosed) return;
    emit(result.fold((f) => CreatePostError(f.message), CreatePostSuccess.new));
  }
}
