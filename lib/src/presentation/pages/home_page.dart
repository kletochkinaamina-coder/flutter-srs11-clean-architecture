import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../constants/app_strings.dart';
import '../bloc/favorites_cubit.dart';
import 'favorites_page.dart';
import 'posts_page.dart';

/// Нижнее меню: Посты / Избранное
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final count = context.watch<FavoritesCubit>().state.items.length;
    return Scaffold(
      body: IndexedStack(index: _tab, children: const [PostsPage(), FavoritesPage()]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: [
          const NavigationDestination(icon: Icon(Icons.article_outlined), label: 'Посты'),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: count > 0,
              label: Text('$count'),
              child: const Icon(Icons.favorite_border),
            ),
            label: AppStrings.favorites,
          ),
        ],
      ),
    );
  }
}
