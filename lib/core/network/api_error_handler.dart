import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../error/exceptions.dart';

/// معالج أخطاء الشبكة والخادم المركزي لتطبيق العالمية للرعاية المنزلية
/// يوحّد التعامل مع انقطاع الإنترنت، انتهاء المهلة، أخطاء 401/403/404/500، وأخطاء تنسيق JSON.
class ApiErrorHandler {
  static Future<http.Response> safeGet(
    http.Client client,
    Uri uri, {
    Map<String, String>? headers,
    Duration timeout = const Duration(seconds: 8),
  }) async {
    try {
      return await client.get(uri, headers: headers).timeout(timeout);
    } on TimeoutException {
      throw ServerException('انتهت مهلة الاتصال بالخادم، يرجى المحاولة مرة أخرى.');
    } on SocketException {
      throw NetworkException('تعذر الوصول إلى الخادم، يرجى التحقق من اتصال الشبكة.');
    } on http.ClientException {
      throw NetworkException('حدث انقطاع في الاتصال بالشبكة، يرجى المحاولة مجدداً.');
    } catch (e) {
      if (e is ServerException || e is NetworkException) rethrow;
      throw ServerException('حدث خطأ غير متوقع أثناء الاتصال بالخادم.');
    }
  }

  static Future<http.Response> safePost(
    http.Client client,
    Uri uri, {
    Map<String, String>? headers,
    Object? body,
    Duration timeout = const Duration(seconds: 10),
  }) async {
    try {
      return await client
          .post(uri, headers: headers, body: body)
          .timeout(timeout);
    } on TimeoutException {
      throw ServerException('انتهت مهلة إرسال الطلب، يرجى المحاولة مرة أخرى.');
    } on SocketException {
      throw NetworkException('تعذر الوصول إلى الخادم، يرجى التحقق من اتصال الشبكة.');
    } on http.ClientException {
      throw NetworkException('حدث انقطاع في الاتصال بالشبكة أثناء إرسال البيانات.');
    } catch (e) {
      if (e is ServerException || e is NetworkException) rethrow;
      throw ServerException('حدث خطأ غير متوقع أثناء تنفيذ العملية.');
    }
  }

  /// فك ترميز JSON بأمان مع معالجة حالات 401/403/404/500
  static Map<String, dynamic> decodeResponse(
    http.Response response, {
    bool allowNotFoundAsEmpty = false,
  }) {
    if (response.statusCode == 404) {
      if (allowNotFoundAsEmpty) {
        return {'status': 'success', 'not_found': true};
      }
      throw ServerException('الخدمة غير متوفرة حالياً على الخادم.');
    }
    if (response.statusCode == 401 || response.statusCode == 403) {
      throw ServerException('انتهت صلاحية الجلسة أو ليس لديك صلاحية الوصول، يرجى إعادة تسجيل الدخول.');
    }
    if (response.statusCode >= 500) {
      throw ServerException('حدث خطأ مؤقت في الخادم، يرجى المحاولة بعد قليل.');
    }

    try {
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
      throw ServerException('تنسيق الاستجابة غير متوقع من الخادم.');
    } on FormatException {
      if (allowNotFoundAsEmpty && response.statusCode == 404) {
        return {'status': 'success', 'not_found': true};
      }
      throw ServerException('تعذر قراءة استجابة الخادم.');
    }
  }
}
