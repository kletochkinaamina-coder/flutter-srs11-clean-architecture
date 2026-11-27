/// Настройки сети
class ApiConstants {
  ApiConstants._();

  static const baseUrl = 'https://jsonplaceholder.typicode.com';
  static const connectTimeout = Duration(seconds: 10);
  static const receiveTimeout = Duration(seconds: 15);

  /// Сколько постов на одной странице
  static const pageSize = 10;
}
