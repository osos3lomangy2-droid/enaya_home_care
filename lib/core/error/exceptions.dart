class ServerException implements Exception {
  final String message;
  ServerException([this.message = 'خطأ في استجابة الخادم']);

  @override
  String toString() => message;
}

class NetworkException implements Exception {
  final String message;
  NetworkException([this.message = 'خطأ في الشبكة']);

  @override
  String toString() => message;
}
