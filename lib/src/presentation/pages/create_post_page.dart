import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/di/injection.dart';
import '../../domain/entities/author.dart';
import '../../domain/entities/posts_query.dart';
import '../../domain/usecases/create_post_usecase.dart';
import '../bloc/create_post_cubit.dart';

class CreatePostPage extends StatelessWidget {
  const CreatePostPage({super.key, required this.authors});

  final List<Author> authors;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<CreatePostCubit>(),
      child: _CreatePostView(authors: authors),
    );
  }
}

class _CreatePostView extends StatefulWidget {
  const _CreatePostView({required this.authors});

  final List<Author> authors;

  @override
  State<_CreatePostView> createState() => _CreatePostViewState();
}

class _CreatePostViewState extends State<_CreatePostView> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _body = TextEditingController();
  int? _authorId;

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  void _submit() {
    // Правила проверки живут в Domain (CreatePostUseCase), форма лишь их показывает
    if (!_formKey.currentState!.validate()) return;
    context.read<CreatePostCubit>().submit(NewPost(title: _title.text, body: _body.text, authorId: _authorId));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Новый пост')),
      body: BlocConsumer<CreatePostCubit, CreatePostState>(
        listener: (context, state) {
          if (state is CreatePostError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message), backgroundColor: Colors.red),
            );
          }
        },
        builder: (context, state) => switch (state) {
          CreatePostSuccess(:final post) => ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Icon(Icons.check_circle, color: Colors.green, size: 56),
                const Text('Сервер принял пост',
                    textAlign: TextAlign.center, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('id: ${post.id}'),
                        Text('userId: ${post.authorId}'),
                        Text('title: ${post.title}'),
                        Text('body: ${post.body}'),
                      ],
                    ),
                  ),
                ),
                const Text(
                  'JSONPlaceholder не сохраняет новые посты. Пост добавлен в список с пометкой «создан локально».',
                  style: TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 16),
                FilledButton(onPressed: () => Navigator.pop(context, post), child: const Text('К списку')),
              ],
            ),
          _ => _form(sending: state is CreatePostSending),
        },
      ),
    );
  }

  Widget _form({required bool sending}) {
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextFormField(
            controller: _title,
            enabled: !sending,
            maxLength: 100,
            validator: CreatePostUseCase.validateTitle,
            decoration: const InputDecoration(labelText: 'Заголовок *', border: OutlineInputBorder()),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _body,
            enabled: !sending,
            maxLength: 1000,
            maxLines: 5,
            validator: CreatePostUseCase.validateBody,
            decoration: const InputDecoration(
              labelText: 'Текст *',
              border: OutlineInputBorder(),
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<int>(
            initialValue: _authorId,
            validator: CreatePostUseCase.validateAuthor,
            items: [for (final a in widget.authors) DropdownMenuItem(value: a.id, child: Text(a.name))],
            onChanged: sending ? null : (v) => setState(() => _authorId = v),
            decoration: const InputDecoration(labelText: 'Автор *', border: OutlineInputBorder()),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 48,
            child: FilledButton.icon(
              onPressed: sending ? null : _submit, // во время отправки кнопка заблокирована
              icon: sending
                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.send),
              label: Text(sending ? 'Отправка…' : 'Отправить'),
            ),
          ),
        ],
      ),
    );
  }
}
