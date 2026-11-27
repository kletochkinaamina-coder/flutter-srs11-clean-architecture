import 'dart:io';

import 'package:dio/dio.dart';
import 'package:json_annotation/json_annotation.dart';

import '../../../core/error/exceptions.dart';
import '../../../core/rest_client/post_api.dart';
import '../../../models/comment_model.dart';
import '../../../models/create_post_request.dart';
import '../../../models/post_model.dart';
import '../../../models/user_model.dart';

/// Источник данных «сервер». Знает про Retrofit и Dio,
/// наружу отдаёт Model или бросает DataException.
abstract interface class PostRemoteDataSource {
  Future<List<PostModel>> getPosts({required int page, required int limit, int? userId, required bool ascending});
  Future<PostModel> getPost(int id);
  Future<List<PostModel>> getPostsByUser(int userId);
  Future<List<CommentModel>> getComments(int postId);
  Future<PostModel> createPost(CreatePostRequest request);
  Future<List<UserModel>> getUsers();
  Future<UserModel> getUser(int id);
}

class PostRemoteDataSourceImpl implements PostRemoteDataSource {
  final PostApi api;

  PostRemoteDataSourceImpl(this.api);

  @override
  Future<List<PostModel>> getPosts({required int page, required int limit, int? userId, required bool ascending}) =>
      _call(() => api.getPosts(page: page, limit: limit, userId: userId, order: ascending ? 'asc' : 'desc'));

  @override
  Future<PostModel> getPost(int id) => _call(() => api.getPost(id));

  @override
  Future<List<PostModel>> getPostsByUser(int userId) => _call(() => api.getPostsByUser(userId));

  @override
  Future<List<CommentModel>> getComments(int postId) => _call(() => api.getComments(postId));

  @override
  Future<PostModel> createPost(CreatePostRequest request) => _call(() => api.createPost(request));

  @override
  Future<List<UserModel>> getUsers() => _call(api.getUsers);

  @override
  Future<UserModel> getUser(int id) => _call(() => api.getUser(id));

  /// Ошибки Dio и JSON -> исключения Data Layer
  Future<T> _call<T>(Future<T> Function() request) async {
    try {
      return await request();
    } on DioException catch (e) {
      throw _fromDio(e);
    } on CheckedFromJsonException catch (e) {
      throw ParseException(e);
    } on TypeError catch (e) {
      throw ParseException(e);
    } on FormatException catch (e) {
      throw ParseException(e);
    }
  }

  DataException _fromDio(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const RequestTimeoutException();
      case DioExceptionType.connectionError:
        return const NetworkException();
      case DioExceptionType.badResponse:
        return ServerException(e.response?.statusCode ?? 0);
      default:
        final inner = e.error;
        if (inner is SocketException) return const NetworkException();
        if (inner is CheckedFromJsonException || inner is TypeError || inner is FormatException) {
          return ParseException(inner);
        }
        return ServerException(e.response?.statusCode ?? 0);
    }
  }
}
