import 'package:flutter/material.dart';

import '../constants/app_strings.dart';
import '../src/domain/entities/post.dart';

/// Карточка поста. Работает с Entity Post, а не с моделью сервера.
class PostTile extends StatelessWidget {
  const PostTile({
    super.key,
    required this.post,
    required this.authorName,
    required this.isFavorite,
    required this.onTap,
    required this.onFavorite,
  });

  final Post post;
  final String authorName;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback onFavorite;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(child: Text('${post.id}')),
        title: Text(post.title, maxLines: 2, overflow: TextOverflow.ellipsis),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(authorName),
            if (post.isLocal)
              Container(
                margin: const EdgeInsets.only(top: 4),
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.orange.shade100,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text(
                  AppStrings.createdLocally,
                  style: TextStyle(fontSize: 12, color: Colors.deepOrange),
                ),
              ),
          ],
        ),
        trailing: IconButton(
          tooltip: isFavorite ? 'Убрать из избранного' : 'В избранное',
          icon: Icon(
            isFavorite ? Icons.favorite : Icons.favorite_border,
            color: isFavorite ? Colors.red : null,
          ),
          onPressed: onFavorite,
        ),
      ),
    );
  }
}
