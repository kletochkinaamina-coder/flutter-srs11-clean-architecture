import 'package:equatable/equatable.dart';

import 'post.dart';

/// Параметры загрузки списка: фильтр по автору и сортировка по ID
class PostsQuery extends Equatable {
  final int? authorId; // null — все авторы
  final bool ascending;

  const PostsQuery({this.authorId, this.ascending = true});

  PostsQuery copyWith({int? Function()? authorId, bool? ascending}) => PostsQuery(
        authorId: authorId != null ? authorId() : this.authorId,
        ascending: ascending ?? this.ascending,
      );

  @override
  List<Object?> get props => [authorId, ascending];
}

/// Сохранённые на телефоне посты + время сохранения
class CachedPosts extends Equatable {
  final List<Post> posts;
  final DateTime savedAt;

  const CachedPosts(this.posts, this.savedAt);

  @override
  List<Object?> get props => [posts, savedAt];
}

/// Данные нового поста из формы
class NewPost extends Equatable {
  final String title;
  final String body;
  final int? authorId;

  const NewPost({required this.title, required this.body, required this.authorId});

  @override
  List<Object?> get props => [title, body, authorId];
}
