import 'package:equatable/equatable.dart';

/// Entity поста — то, с чем работает бизнес-логика и интерфейс.
/// Чистый Dart: никакого Flutter, JSON и Dio.
class Post extends Equatable {
  final int id;
  final int authorId;
  final String title;
  final String body;

  /// Пост создан в приложении (сервер JSONPlaceholder его не хранит)
  final bool isLocal;

  const Post({
    required this.id,
    required this.authorId,
    required this.title,
    required this.body,
    this.isLocal = false,
  });

  @override
  List<Object?> get props => [id, authorId, title, body, isLocal];
}
