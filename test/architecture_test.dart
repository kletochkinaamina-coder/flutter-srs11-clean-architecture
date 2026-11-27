import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Проверка правил Clean Architecture прямо по исходникам:
/// зависимости должны быть направлены внутрь.
void main() {
  List<File> dartFiles(String dir) =>
      Directory(dir).listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.dart')).toList();

  List<String> imports(File f) =>
      f.readAsLinesSync().where((l) => l.startsWith('import ')).toList();

  test('Domain не импортирует Flutter, Dio, Retrofit, SharedPreferences, Data и Presentation', () {
    const forbidden = ['package:flutter/', 'package:dio', 'package:retrofit', 'package:shared_preferences',
      'package:json_annotation', '/data/', '/presentation/', 'models/'];

    for (final file in dartFiles('lib/src/domain')) {
      for (final line in imports(file)) {
        for (final f in forbidden) {
          expect(line.contains(f), isFalse, reason: '${file.path}: $line');
        }
      }
    }
  });

  test('Presentation не обращается к Data Layer, Dio и моделям API напрямую', () {
    const forbidden = ['/data/', 'package:dio', 'rest_client', 'models/', 'package:shared_preferences'];
    final files = [...dartFiles('lib/src/presentation'), ...dartFiles('lib/components')];

    for (final file in files) {
      for (final line in imports(file)) {
        for (final f in forbidden) {
          expect(line.contains(f), isFalse, reason: '${file.path}: $line');
        }
      }
    }
  });
}
