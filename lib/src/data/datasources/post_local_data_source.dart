import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/error/exceptions.dart';
import '../../../models/post_model.dart';
import '../../../models/user_model.dart';

/// Посты из кэша + время сохранения (в виде Model)
class CachedPostModels {
  final List<PostModel> posts;
  final DateTime savedAt;

  const CachedPostModels(this.posts, this.savedAt);
}

/// Источник данных «телефон» (SharedPreferences): кэш постов, авторов,
/// созданные локально посты и избранное.
abstract interface class PostLocalDataSource {
  /// null — для этого фильтра ничего не сохранено. CacheException — данные испорчены.
  CachedPostModels? readPosts(String key);
  Future<void> savePosts(String key, List<PostModel> posts);

  List<UserModel> readUsers();
  Future<void> saveUsers(List<UserModel> users);

  List<PostModel> readLocalPosts();
  Future<void> saveLocalPosts(List<PostModel> posts);

  List<PostModel> readFavorites();
  Future<void> saveFavorites(List<PostModel> posts);
}

class PostLocalDataSourceImpl implements PostLocalDataSource {
  final SharedPreferences prefs;

  PostLocalDataSourceImpl(this.prefs);

  static const _usersKey = 'users';
  static const _localPostsKey = 'local_posts';
  static const _favoritesKey = 'favorites';

  @override
  CachedPostModels? readPosts(String key) {
    final raw = prefs.getString('posts_$key');
    if (raw == null) return null;
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return CachedPostModels(
        _decodePosts(map['posts'] as List),
        DateTime.parse(map['savedAt'] as String),
      );
    } catch (_) {
      prefs.remove('posts_$key'); // испорченный кэш больше не нужен
      throw const CacheException();
    }
  }

  @override
  Future<void> savePosts(String key, List<PostModel> posts) => prefs.setString(
        'posts_$key',
        jsonEncode({
          'savedAt': DateTime.now().toIso8601String(),
          'posts': posts.map((p) => p.toJson()).toList(),
        }),
      );

  @override
  List<UserModel> readUsers() => _readList(_usersKey, UserModel.fromJson);

  @override
  Future<void> saveUsers(List<UserModel> users) =>
      prefs.setString(_usersKey, jsonEncode(users.map((u) => u.toJson()).toList()));

  @override
  List<PostModel> readLocalPosts() => _readList(_localPostsKey, PostModel.fromJson);

  @override
  Future<void> saveLocalPosts(List<PostModel> posts) =>
      prefs.setString(_localPostsKey, jsonEncode(posts.map((p) => p.toJson()).toList()));

  @override
  List<PostModel> readFavorites() => _readList(_favoritesKey, PostModel.fromJson);

  @override
  Future<void> saveFavorites(List<PostModel> posts) =>
      prefs.setString(_favoritesKey, jsonEncode(posts.map((p) => p.toJson()).toList()));

  List<PostModel> _decodePosts(List list) =>
      list.map((e) => PostModel.fromJson(e as Map<String, dynamic>)).toList();

  List<T> _readList<T>(String key, T Function(Map<String, dynamic>) fromJson) {
    final raw = prefs.getString(key);
    if (raw == null) return [];
    try {
      return (jsonDecode(raw) as List).map((e) => fromJson(e as Map<String, dynamic>)).toList();
    } catch (_) {
      throw const CacheException();
    }
  }
}
