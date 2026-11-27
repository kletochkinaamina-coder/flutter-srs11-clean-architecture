import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../components/post_tile.dart';
import '../../../components/state_views.dart';
import '../../../constants/app_strings.dart';
import '../../domain/entities/post.dart';
import '../bloc/favorites_cubit.dart';
import '../bloc/posts_cubit.dart';
import '../bloc/posts_state.dart';
import '../widgets/posts_filter_bar.dart';
import 'create_post_page.dart';
import 'post_details_page.dart';

/// Экран списка. Только показывает состояние и передаёт действия в Cubit.
class PostsPage extends StatefulWidget {
  const PostsPage({super.key});

  @override
  State<PostsPage> createState() => _PostsPageState();
}

class _PostsPageState extends State<PostsPage> {
  final _scroll = ScrollController();
  final _search = TextEditingController();

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      if (_scroll.position.pixels >= _scroll.position.maxScrollExtent - 200) {
        context.read<PostsCubit>().loadNextPage();
      }
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    _search.dispose();
    super.dispose();
  }

  Future<void> _openCreate(PostsFilters filters) async {
    final cubit = context.read<PostsCubit>();
    final created = await Navigator.push<Post>(
      context,
      MaterialPageRoute(builder: (_) => CreatePostPage(authors: filters.authors)),
    );
    if (created != null) cubit.refreshLocalPosts();
  }

  void _openDetails(Post post, String authorName) => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => PostDetailsPage(post: post, authorName: authorName)),
      );

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PostsCubit, PostsState>(
      builder: (context, state) {
        final cubit = context.read<PostsCubit>();
        return Scaffold(
          appBar: AppBar(
            title: const Text(AppStrings.appName),
            actions: [
              IconButton(
                tooltip: 'Сортировка по ID',
                icon: Icon(state.filters.query.ascending ? Icons.arrow_upward : Icons.arrow_downward),
                onPressed: cubit.toggleSort,
              ),
              IconButton(
                tooltip: 'Сбросить фильтры',
                icon: const Icon(Icons.filter_alt_off),
                onPressed: () {
                  _search.clear();
                  cubit.resetFilters();
                },
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _openCreate(state.filters),
            icon: const Icon(Icons.add),
            label: const Text(AppStrings.newPost),
          ),
          body: Column(
            children: [
              PostsFilterBar(
                filters: state.filters,
                loadedCount: state is PostsLoaded ? state.loadedCount : 0,
                searchController: _search,
                onSearch: cubit.search,
                onAuthor: cubit.selectAuthor,
              ),
              if (state case PostsLoaded(:final cachedAt?, :final refreshError))
                CachedBanner(savedAt: cachedAt, error: refreshError),
              Expanded(child: _buildBody(state, cubit)),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBody(PostsState state, PostsCubit cubit) {
    return switch (state) {
      PostsInitial() || PostsLoading() => const Center(child: CircularProgressIndicator()),
      PostsError(:final message) => ErrorView(message: message, onRetry: cubit.loadFirstPage),
      PostsEmpty() => RefreshIndicator(
          onRefresh: cubit.loadFirstPage,
          child: ListView(children: const [EmptyView(message: AppStrings.noPosts)]),
        ),
      PostsLoaded() => _buildList(state, cubit),
    };
  }

  Widget _buildList(PostsLoaded state, PostsCubit cubit) {
    final posts = state.visible;
    return BlocBuilder<FavoritesCubit, FavoritesState>(
      builder: (context, favorites) => RefreshIndicator(
        onRefresh: cubit.loadFirstPage,
        child: ListView.builder(
          controller: _scroll,
          physics: const AlwaysScrollableScrollPhysics(),
          itemCount: posts.length + 1,
          itemBuilder: (context, i) {
            if (i == posts.length) return _buildFooter(state, cubit);
            final post = posts[i];
            final author = state.filters.authorName(post.authorId);
            return PostTile(
              post: post,
              authorName: author,
              isFavorite: favorites.contains(post),
              onTap: () => _openDetails(post, author),
              onFavorite: () => context.read<FavoritesCubit>().toggle(post),
            );
          },
        ),
      ),
    );
  }

  Widget _buildFooter(PostsLoaded state, PostsCubit cubit) {
    if (state.visible.isEmpty) return const EmptyView(message: AppStrings.nothingFound);
    if (state.isLoadingMore) {
      return const Padding(padding: EdgeInsets.all(16), child: Center(child: CircularProgressIndicator()));
    }
    if (state.loadMoreError case final error?) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(error, textAlign: TextAlign.center),
            TextButton.icon(
              onPressed: cubit.loadNextPage,
              icon: const Icon(Icons.refresh),
              label: const Text(AppStrings.retry),
            ),
          ],
        ),
      );
    }
    if (!state.hasMore) {
      return const Padding(
        padding: EdgeInsets.fromLTRB(16, 16, 16, 88),
        child: Center(child: Text(AppStrings.noMorePosts, style: TextStyle(color: Colors.grey))),
      );
    }
    return const SizedBox(height: 88);
  }
}
