import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/post.dart';
import '../../domain/usecases/get_post_details_usecase.dart';

sealed class PostDetailsState extends Equatable {
  const PostDetailsState();

  @override
  List<Object?> get props => [];
}

class PostDetailsLoading extends PostDetailsState {
  const PostDetailsLoading();
}

class PostDetailsLoaded extends PostDetailsState {
  final PostDetails details;

  const PostDetailsLoaded(this.details);

  @override
  List<Object?> get props => [details];
}

class PostDetailsError extends PostDetailsState {
  final String message;

  const PostDetailsError(this.message);

  @override
  List<Object?> get props => [message];
}

class PostDetailsCubit extends Cubit<PostDetailsState> {
  PostDetailsCubit(this.getPostDetails) : super(const PostDetailsLoading());

  final GetPostDetailsUseCase getPostDetails;
  bool _busy = false;

  Future<void> load(Post post) async {
    if (_busy) return; // запрос уже идёт — второй не нужен
    _busy = true;
    emit(const PostDetailsLoading());
    final result = await getPostDetails(post);
    _busy = false;
    if (isClosed) return;
    emit(result.fold((f) => PostDetailsError(f.message), PostDetailsLoaded.new));
  }
}
