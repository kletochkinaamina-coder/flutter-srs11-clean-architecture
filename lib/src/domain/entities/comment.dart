import 'package:equatable/equatable.dart';

class Comment extends Equatable {
  final int id;
  final String title;
  final String authorEmail;
  final String text;

  const Comment({
    required this.id,
    required this.title,
    required this.authorEmail,
    required this.text,
  });

  @override
  List<Object?> get props => [id, title, authorEmail, text];
}
