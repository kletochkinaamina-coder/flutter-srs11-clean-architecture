import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../../models/comment_model.dart';
import '../../models/create_post_request.dart';
import '../../models/post_model.dart';
import '../../models/user_model.dart';

part 'post_api.g.dart';

/// Описание запросов к JSONPlaceholder (код генерирует Retrofit).
/// Используется только Remote DataSource.
@RestApi()
abstract class PostApi {
  factory PostApi(Dio dio, {String? baseUrl}) = _PostApi;

  @GET('/posts')
  Future<List<PostModel>> getPosts({
    @Query('_page') required int page,
    @Query('_limit') required int limit,
    @Query('userId') int? userId,
    @Query('_sort') String sort = 'id',
    @Query('_order') String order = 'asc',
  });

  @GET('/posts/{id}')
  Future<PostModel> getPost(@Path('id') int id);

  @GET('/posts')
  Future<List<PostModel>> getPostsByUser(@Query('userId') int userId);

  @GET('/posts/{id}/comments')
  Future<List<CommentModel>> getComments(@Path('id') int postId);

  @POST('/posts')
  Future<PostModel> createPost(@Body() CreatePostRequest request);

  @GET('/users')
  Future<List<UserModel>> getUsers();

  @GET('/users/{id}')
  Future<UserModel> getUser(@Path('id') int id);
}
