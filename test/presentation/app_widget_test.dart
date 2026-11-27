import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:srs11_app/core/di/injection.dart';
import 'package:srs11_app/main.dart';

/// Всё приложение целиком через настоящий DI, сеть заменена mock-адаптером
void main() {
  setUp(() async {
    await getIt.reset();
    SharedPreferences.setMockInitialValues({});
    final dio = Dio(BaseOptions(baseUrl: 'https://test.local'));
    DioAdapter(dio: dio)
      ..onGet('/users', (s) => s.reply(200, [
            {'id': 1, 'name': 'Leanne Graham', 'username': 'Bret'},
          ]))
      ..onGet(
        '/posts',
        (s) => s.reply(200, [
          {'userId': 1, 'id': 1, 'title': 'Clean architecture', 'body': 'b'},
          {'userId': 1, 'id': 2, 'title': 'Dart tips', 'body': 'b'},
        ]),
        queryParameters: {'_page': 1, '_limit': 10, '_sort': 'id', '_order': 'asc'},
      );
    await configureDependencies(dio: dio, prefs: await SharedPreferences.getInstance());
  });

  testWidgets('список загружается, пост добавляется в Избранное и виден на вкладке', (tester) async {
    await tester.pumpWidget(const PostExplorerApp());
    await tester.pumpAndSettle();

    expect(find.text('Clean architecture'), findsOneWidget);
    expect(find.text('Leanne Graham'), findsWidgets);

    // Ставим сердечко у первого поста
    await tester.tap(find.byTooltip('В избранное').first);
    await tester.pumpAndSettle();
    expect(find.byTooltip('Убрать из избранного'), findsOneWidget);

    // Вкладка «Избранное»
    await tester.tap(find.text('Избранное'));
    await tester.pumpAndSettle();
    expect(find.text('Clean architecture'), findsWidgets);
  });
}
