import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/author.dart';
import '../../domain/usecases/get_author_profile_usecase.dart';

sealed class AuthorState extends Equatable {
  const AuthorState();

  @override
  List<Object?> get props => [];
}

class AuthorLoading extends AuthorState {
  const AuthorLoading();
}

class AuthorLoaded extends AuthorState {
  final AuthorProfile profile;

  const AuthorLoaded(this.profile);

  @override
  List<Object?> get props => [profile];
}

class AuthorError extends AuthorState {
  final String message;

  const AuthorError(this.message);

  @override
  List<Object?> get props => [message];
}

class AuthorCubit extends Cubit<AuthorState> {
  AuthorCubit(this.getAuthorProfile) : super(const AuthorLoading());

  final GetAuthorProfileUseCase getAuthorProfile;
  bool _busy = false;

  Future<void> load(int authorId) async {
    if (_busy) return;
    _busy = true;
    emit(const AuthorLoading());
    final result = await getAuthorProfile(authorId);
    _busy = false;
    if (isClosed) return;
    emit(result.fold((f) => AuthorError(f.message), AuthorLoaded.new));
  }
}
