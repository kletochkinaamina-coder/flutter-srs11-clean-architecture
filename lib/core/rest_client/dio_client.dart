import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../constants/api_constants.dart';
import 'api_interceptor.dart';

/// Создаёт единственный экземпляр Dio (регистрируется в GetIt как singleton).
Dio createDio({String baseUrl = ApiConstants.baseUrl}) {
  final dio = Dio(
    BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: ApiConstants.connectTimeout,
      receiveTimeout: ApiConstants.receiveTimeout,
      contentType: Headers.jsonContentType,
    ),
  );
  dio.interceptors.add(ApiInterceptor());
  if (kDebugMode) {
    dio.interceptors.add(LogInterceptor(logPrint: (o) => debugPrint(o.toString())));
  }
  return dio;
}
