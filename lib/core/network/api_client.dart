import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:http/http.dart' as http;
import '../logging/app_logger.dart';
import 'session_token_store.dart';

/// Structured API exception mapped to a calm Arabic message for UI layers.
class ApiException implements Exception {
  final int? statusCode;
  final String message;
  final String requestId;

  const ApiException({
    this.statusCode,
    required this.message,
    required this.requestId,
  });

  @override
  String toString() => 'ApiException($statusCode, $requestId): $message';
}

/// Unified HTTP client enforcing:
/// - `Authorization: Bearer` header via `SessionTokenStore`
/// - `X-Request-Id` tracing header
/// - Configurable timeout
/// - Single retry for idempotent `GET` requests on transient failures (never retries `POST`)
/// - UTF-8 safe JSON decoding and consistent Arabic error mapping
class ApiClient {
  final http.Client _client;
  final Duration defaultTimeout;
  static final Random _rng = Random();

  ApiClient({
    http.Client? client,
    this.defaultTimeout = const Duration(seconds: 8),
  }) : _client = client ?? http.Client();

  String _generateRequestId() {
    final ts = DateTime.now().microsecondsSinceEpoch.toRadixString(36);
    final salt = _rng.nextInt(0xFFFFFF).toRadixString(36);
    return 'ahc-$ts-$salt';
  }

  Future<Map<String, String>> _buildHeaders(
    String requestId,
    Map<String, String>? extra,
  ) async {
    final headers = await SessionTokenStore.authHeaders();
    headers['X-Request-Id'] = requestId;
    if (extra != null && extra.isNotEmpty) {
      headers.addAll(extra);
    }
    return headers;
  }

  Future<Map<String, dynamic>> getJson(
    String url, {
    Map<String, String>? headers,
    Duration? timeout,
    int maxRetries = 1,
  }) async {
    final requestId = _generateRequestId();
    final mergedHeaders = await _buildHeaders(requestId, headers);
    final uri = Uri.parse(url);
    final effectiveTimeout = timeout ?? defaultTimeout;

    Object? lastError;
    for (int attempt = 0; attempt <= maxRetries; attempt++) {
      try {
        final res = await _client
            .get(uri, headers: mergedHeaders)
            .timeout(effectiveTimeout);
        return _decodeResponse(res, requestId);
      } on ApiException {
        rethrow;
      } catch (e) {
        lastError = e;
        AppLogger.warn('ApiClient', 'GET attempt ${attempt + 1} failed ($requestId): $url', e);
        if (attempt < maxRetries) {
          await Future.delayed(Duration(milliseconds: 250 * (attempt + 1)));
        }
      }
    }

    throw ApiException(
      message: lastError is TimeoutException
          ? 'انتهت مهلة الاتصال بالخادم. تحقق من الشبكة وحاول مرة أخرى.'
          : 'تعذر الاتصال بالخادم. تحقق من الإنترنت وإعدادات الخادم ثم حاول مرة أخرى.',
      requestId: requestId,
      statusCode: lastError is TimeoutException ? 408 : null,
    );
  }

  Future<Map<String, dynamic>> postJson(
    String url, {
    Map<String, dynamic>? body,
    Map<String, String>? headers,
    Duration? timeout,
  }) async {
    final requestId = _generateRequestId();
    final mergedHeaders = await _buildHeaders(requestId, headers);
    final uri = Uri.parse(url);

    try {
      final res = await _client
          .post(
            uri,
            headers: mergedHeaders,
            body: body != null ? jsonEncode(body) : null,
          )
          .timeout(timeout ?? defaultTimeout);
      return _decodeResponse(res, requestId);
    } on ApiException {
      rethrow;
    } catch (e, st) {
      AppLogger.error('ApiClient', 'POST failed ($requestId): $url', e, st);
      throw ApiException(
        message: e is TimeoutException
            ? 'انتهت مهلة الاتصال بالخادم أثناء إرسال الطلب. حاول مرة أخرى.'
            : 'تعذر الاتصال بالخادم لإرسال الطلب. تحقق من الإنترنت وحاول مرة أخرى.',
        requestId: requestId,
        statusCode: e is TimeoutException ? 408 : null,
      );
    }
  }

  Map<String, dynamic> _decodeResponse(http.Response res, String requestId) {
    final raw = utf8.decode(res.bodyBytes);
    Map<String, dynamic>? parsed;
    if (raw.trim().isNotEmpty) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is Map) {
          parsed = Map<String, dynamic>.from(decoded);
        }
      } catch (e) {
        AppLogger.warn('ApiClient', 'Invalid JSON ($requestId, HTTP ${res.statusCode})', e);
      }
    }

    if (res.statusCode >= 200 && res.statusCode < 300) {
      return parsed ?? <String, dynamic>{'ok': true};
    }

    final serverMsg = parsed?['error']?.toString().trim();
    throw ApiException(
      statusCode: res.statusCode,
      requestId: requestId,
      message: (serverMsg != null && serverMsg.isNotEmpty)
          ? serverMsg
          : _defaultMessageForStatus(res.statusCode),
    );
  }

  String _defaultMessageForStatus(int status) {
    if (status == 401 || status == 403) {
      return 'انتهت صلاحية الجلسة أو ليس لديك صلاحية الوصول. يرجى تسجيل الدخول مرة أخرى.';
    }
    if (status == 404) {
      return 'الخدمة غير متوفرة حالياً على الخادم.';
    }
    if (status >= 500) {
      return 'حدث خطأ مؤقت في الخادم. يرجى المحاولة بعد قليل.';
    }
    return 'تعذر إتمام الطلب. يرجى التحقق من البيانات والمحاولة مجدداً.';
  }
}
