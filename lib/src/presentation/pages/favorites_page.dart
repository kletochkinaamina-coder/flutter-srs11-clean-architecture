import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../components/post_tile.dart';
import '../../../components/state_views.dart';
import '../../../constants/app_strings.dart';
import '../bloc/favorites_cubit.dart';
import '../bloc/posts_cubit.dart';
import 'post_details_page.dart';

/// НОВАЯ ФУНКЦИЯ: экран избранного. Работает и без интернета.
class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final filters = context.watch<PostsCubit>().state.filters;
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.favorites)),
      body: BlocBuilder<FavoritesCubit, FavoritesState>(
        builder: (context, state) {
          if (state.items.isEmpty) {
            return Center(
              child: EmptyView(message: state.error ?? AppStrings.noFavorites, icon: Icons.favorite_border),
            );
          }
          return ListView(
            children: [
              for (final post in state.items)
                PostTile(
                  post: post,
                  authorName: filters.authorName(post.authorId),
                  isFavorite: true,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PostDetailsPage(post: post, authorName: filters.authorName(post.authorId)),
                    ),
                  ),
                  onFavorite: () => context.read<FavoritesCubit>().toggle(post),
                ),
            ],
          );
        },
      ),
    );
  }
}
