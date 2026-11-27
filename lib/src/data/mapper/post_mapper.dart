import '../../../models/comment_model.dart';
import '../../../models/post_model.dart';
import '../../../models/user_model.dart';
import '../../domain/entities/author.dart';
import '../../domain/entities/comment.dart';
import '../../domain/entities/post.dart';

/// Model (JSON сервера) -> Entity (для бизнес-логики и UI) и обратно.
extension PostModelMapper on PostModel {
  Post toEntity() => Post(id: id, authorId: userId, title: title, body: body, isLocal: isLocal);
}

extension PostEntityMapper on Post {
  PostModel toModel() => PostModel(id: id, userId: authorId, title: title, body: body, isLocal: isLocal);
}

extension CommentModelMapper on CommentModel {
  Comment toEntity() => Comment(id: id, title: name, authorEmail: email ?? '', text: body);
}

extension UserModelMapper on UserModel {
  Author toEntity() => Author(
        id: id,
        name: name,
        username: username,
        email: email,
        phone: phone,
        website: website,
        city: address?.city,
        company: company?.name,
      );
}
