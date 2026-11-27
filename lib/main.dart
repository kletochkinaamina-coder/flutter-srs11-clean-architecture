import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'constants/app_strings.dart';
import 'core/di/injection.dart';
import 'src/presentation/bloc/favorites_cubit.dart';
import 'src/presentation/bloc/posts_cubit.dart';
import 'src/presentation/pages/home_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await configureDependencies(); // DI: всё собирается в одном месте
  runApp(const PostExplorerApp());
}

class PostExplorerApp extends StatelessWidget {
  const PostExplorerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: getIt<PostsCubit>()..start()),
        BlocProvider.value(value: getIt<FavoritesCubit>()..load()),
      ],
      child: MaterialApp(
        title: AppStrings.appName,
        debugShowCheckedModeBanner: false,
        theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo), useMaterial3: true),
        home: const HomePage(),
      ),
    );
  }
}
