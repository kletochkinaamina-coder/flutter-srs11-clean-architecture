import 'package:json_annotation/json_annotation.dart';

part 'post_model.g.dart';

/// DTO поста — точная копия JSON от сервера / из кэша.
/// В Presentation Layer не попадает: Mapper превращает её в Entity Post.
@JsonSerializable(checked: true)
class PostModel {
  final int id;
  final int userId;
  final String title;
  @JsonKey(defaultValue: '')
  final String body;
  @JsonKey(defaultValue: false)
  final bool isLocal;

  const PostModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.body,
    this.isLocal = false,
  });

  factory PostModel.fromJson(Map<String, dynamic> json) => _$PostModelFromJson(json);

  Map<String, dynamic> toJson() => _$PostModelToJson(this);
}
