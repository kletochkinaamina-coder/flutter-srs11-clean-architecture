import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../components/state_views.dart';
import '../../../core/di/injection.dart';
import '../bloc/author_cubit.dart';

class AuthorPage extends StatelessWidget {
  const AuthorPage({super.key, required this.authorId});

  final int authorId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<AuthorCubit>()..load(authorId),
      child: BlocBuilder<AuthorCubit, AuthorState>(
        builder: (context, state) => Scaffold(
          appBar: AppBar(
            title: Text(state is AuthorLoaded ? state.profile.author.name : 'Автор #$authorId'),
          ),
          body: switch (state) {
            AuthorLoading() => const Center(child: CircularProgressIndicator()),
            AuthorError(:final message) =>
              ErrorView(message: message, onRetry: () => context.read<AuthorCubit>().load(authorId)),
            AuthorLoaded(:final profile) => ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(profile.author.name, style: Theme.of(context).textTheme.titleLarge),
                          Text('@${profile.author.username}'),
                          const SizedBox(height: 8),
                          for (final (icon, value) in [
                            (Icons.mail, profile.author.email),
                            (Icons.phone, profile.author.phone),
                            (Icons.language, profile.author.website),
                            (Icons.home, profile.author.city),
                            (Icons.business, profile.author.company),
                          ])
                            if (value != null)
                              Padding(
                                padding: const EdgeInsets.symmetric(vertical: 2),
                                child: Row(children: [
                                  Icon(icon, size: 18, color: Colors.grey),
                                  const SizedBox(width: 8),
                                  Expanded(child: Text(value)),
                                ]),
                              ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text('Посты автора (${profile.posts.length})', style: Theme.of(context).textTheme.titleMedium),
                  for (final p in profile.posts)
                    ListTile(dense: true, leading: Text('#${p.id}'), title: Text(p.title)),
                ],
              ),
          },
        ),
      ),
    );
  }
}
