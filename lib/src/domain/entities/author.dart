import 'package:equatable/equatable.dart';

import 'post.dart';

/// Автор постов (на сервере — User)
class Author extends Equatable {
  final int id;
  final String name;
  final String username;
  final String? email;
  final String? phone;
  final String? website;
  final String? city;
  final String? company;

  const Author({
    required this.id,
    required this.name,
    required this.username,
    this.email,
    this.phone,
    this.website,
    this.city,
    this.company,
  });

  @override
  List<Object?> get props => [id, name, username, email, phone, website, city, company];
}

/// Профиль автора: сам автор + его посты
class AuthorProfile extends Equatable {
  final Author author;
  final List<Post> posts;

  const AuthorProfile(this.author, this.posts);

  @override
  List<Object?> get props => [author, posts];
}
