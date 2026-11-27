import 'package:flutter/material.dart';

import '../../../constants/app_strings.dart';
import '../bloc/posts_state.dart';

/// Поиск + выбор автора над списком
class PostsFilterBar extends StatelessWidget {
  const PostsFilterBar({
    super.key,
    required this.filters,
    required this.loadedCount,
    required this.searchController,
    required this.onSearch,
    required this.onAuthor,
  });

  final PostsFilters filters;
  final int loadedCount;
  final TextEditingController searchController;
  final ValueChanged<String> onSearch;
  final ValueChanged<int?> onAuthor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
      child: Column(
        children: [
          TextField(
            controller: searchController,
            onChanged: onSearch,
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search),
              hintText: AppStrings.searchHint,
              helperText: 'Ищем среди загруженных постов ($loadedCount)',
              border: const OutlineInputBorder(),
              isDense: true,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.person_search, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: DropdownButton<int?>(
                  isExpanded: true,
                  value: filters.query.authorId,
                  items: [
                    const DropdownMenuItem(value: null, child: Text(AppStrings.allPosts)),
                    for (final a in filters.authors) DropdownMenuItem(value: a.id, child: Text(a.name)),
                  ],
                  onChanged: onAuthor,
                ),
              ),
              Text(
                filters.query.ascending ? 'ID ↑' : 'ID ↓',
                style: const TextStyle(color: Colors.grey),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
