import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../components/state_views.dart';
import '../../../constants/app_strings.dart';
import '../../../core/di/injection.dart';
import '../../domain/entities/post.dart';
import '../bloc/post_details_cubit.dart';
import 'author_page.dart';

class PostDetailsPage extends StatelessWidget {
  const PostDetailsPage({super.key, required this.post, required this.authorName});

  final Post post;
  final String authorName;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      // Cubit берём из DI-контейнера, а не создаём вручную
      create: (_) => getIt<PostDetailsCubit>()..load(post),
      child: Scaffold(
        appBar: AppBar(title: Text('Пост #${post.id}')),
        body: BlocBuilder<PostDetailsCubit, PostDetailsState>(
          builder: (context, state) {
            final shown = state is PostDetailsLoaded ? state.details.post : post;
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(shown.title, style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerLeft,
                  child: ActionChip(
                    avatar: const Icon(Icons.person, size: 18),
                    label: Text(authorName),
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => AuthorPage(authorId: shown.authorId)),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(shown.body, style: const TextStyle(fontSize: 16)),
                const Divider(height: 32),
                Text(AppStrings.comments, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                ..._comments(context, state),
              ],
            );
          },
        ),
      ),
    );
  }

  List<Widget> _comments(BuildContext context, PostDetailsState state) {
    return switch (state) {
      PostDetailsLoading() => const [Center(child: CircularProgressIndicator())],
      PostDetailsError(:final message) => [
          ErrorView(message: message, onRetry: () => context.read<PostDetailsCubit>().load(post)),
        ],
      PostDetailsLoaded() when post.isLocal => const [
          EmptyView(message: 'Пост создан локально. JSONPlaceholder его не хранит, поэтому комментариев нет.'),
        ],
      PostDetailsLoaded(:final details) when details.comments.isEmpty => const [
          EmptyView(message: AppStrings.noComments),
        ],
      PostDetailsLoaded(:final details) => [
          for (final c in details.comments)
            Card(
              child: ListTile(
                title: Text(c.title, style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Text('${c.authorEmail}\n${c.text}'),
                isThreeLine: true,
              ),
            ),
        ],
    };
  }
}
