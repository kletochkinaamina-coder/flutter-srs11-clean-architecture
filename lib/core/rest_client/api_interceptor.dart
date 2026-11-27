import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// Добавляет технические заголовки к каждому запросу и пишет ошибки в лог.
class ApiInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.headers['Accept'] = 'application/json';
    options.headers['X-App-Name'] = 'PostExplorer';
    options.headers['X-Request-Id'] = DateTime.now().microsecondsSinceEpoch.toString();
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    debugPrint('[API] ${err.requestOptions.method} ${err.requestOptions.uri} '
        '-> ${err.response?.statusCode ?? '-'} (${err.type.name})');
    handler.next(err);
  }
}
