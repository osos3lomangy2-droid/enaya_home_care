import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_error_handler.dart';
import '../../../../core/network/session_token_store.dart';
import '../models/hospital_user_model.dart';

abstract class AuthRemoteDataSource {
  Future<HospitalUserModel> loginOrRegister({
    required String phone,
    String? name,
    String? nationalId,
    String? gender,
    String? bloodGroup,
  });

  Future<Map<String, dynamic>> requestOtp({
    required String phone,
    String? name,
    String? nationalId,
    String? gender,
    String? bloodGroup,
  });

  Future<HospitalUserModel> verifyOtp({
    required String phone,
    required String otpCode,
  });

  Future<HospitalUserModel> staffLogin({
    required String email,
    required String password,
  });
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final http.Client client;

  AuthRemoteDataSourceImpl({required this.client});

  @override
  Future<HospitalUserModel> loginOrRegister({
    required String phone,
    String? name,
    String? nationalId,
    String? gender,
    String? bloodGroup,
  }) async {
    final cleanIdentifier = phone.trim();
    final isEmail = cleanIdentifier.contains('@');

    final loginPayload = <String, dynamic>{
      'phone': cleanIdentifier,
      'email': isEmail ? cleanIdentifier : '',
      'identifier': cleanIdentifier,
      if (name != null && name.trim().isNotEmpty) 'name': name.trim(),
      if (nationalId != null && nationalId.trim().isNotEmpty)
        'national_id': nationalId.trim(),
      if (gender != null && gender.trim().isNotEmpty) 'gender': gender.trim(),
      if (bloodGroup != null && bloodGroup.trim().isNotEmpty)
        'blood_group': bloodGroup.trim(),
    };

    final loginResponse = await ApiErrorHandler.safePost(
      client,
      Uri.parse(ApiEndpoints.login),
      headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
      body: jsonEncode(loginPayload),
      timeout: const Duration(seconds: 12),
    );

    final data = ApiErrorHandler.decodeResponse(loginResponse);
    if (loginResponse.statusCode == 200 &&
        data['status'] == 'success' &&
        data['user'] != null) {
      if (data['token'] is String && (data['token'] as String).isNotEmpty) {
        await SessionTokenStore.saveToken(data['token'] as String);
      }
      return HospitalUserModel.fromJson(
        data['user'],
        defaultRole: data['role'] ?? 'patient',
      );
    }

    throw ServerException(
      _localizeAuthError(
        data['message']?.toString() ?? data['error']?.toString() ?? '',
        fallback: 'تعذر تسجيل الدخول. يرجى التحقق من البيانات والمحاولة مرة أخرى.',
      ),
    );
  }

  String _localizeAuthError(String rawMessage, {required String fallback}) {
    final lower = rawMessage.toLowerCase();
    if (lower.contains('patient not found')) {
      return 'رقم الجوال غير مسجل لدينا. يرجى العودة وفتح "بيانات المريض الجديد" لإدخال الاسم والهوية.';
    }
    if (lower.contains('invalid or expired otp')) {
      return 'رمز التحقق غير صحيح أو منتهي الصلاحية. يرجى التأكد والمحاولة مرة أخرى.';
    }
    if (lower.contains('phone is required') || lower.contains('otp_code')) {
      return 'يرجى إدخال رقم الجوال ورمز التحقق بشكل صحيح.';
    }
    if (rawMessage.trim().isEmpty) return fallback;
    return rawMessage;
  }

  Map<String, dynamic>? _tryDecodeJsonMap(http.Response response) {
    final raw = utf8.decode(response.bodyBytes).trim();
    if (raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map) {
        return Map<String, dynamic>.from(decoded);
      }
    } catch (_) {
      return null;
    }
    return null;
  }

  @override
  Future<Map<String, dynamic>> requestOtp({
    required String phone,
    String? name,
    String? nationalId,
    String? gender,
    String? bloodGroup,
  }) async {
    try {
      final payload = <String, dynamic>{'phone': phone.trim()};
      if (name != null && name.trim().isNotEmpty) {
        payload['name'] = name.trim();
      }
      if (nationalId != null && nationalId.trim().isNotEmpty) {
        payload['national_id'] = nationalId.trim();
      }
      if (gender != null && gender.trim().isNotEmpty) {
        payload['gender'] = gender.trim();
      }
      if (bloodGroup != null && bloodGroup.trim().isNotEmpty) {
        payload['blood_group'] = bloodGroup.trim();
      }
      final response = await client
          .post(
            Uri.parse(ApiEndpoints.requestOtp),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(payload),
          )
          .timeout(const Duration(seconds: 12));

      final data = _tryDecodeJsonMap(response);
      if (response.statusCode == 200 && data?['status'] == 'success') {
        return data!;
      }
      if (data == null) {
        throw ServerException(
          'تعذر إرسال رمز التحقق (استجابة غير صالحة من الخادم: HTTP ${response.statusCode}).',
        );
      }
      throw ServerException(
        _localizeAuthError(
          data['message']?.toString() ?? '',
          fallback: 'تعذر إرسال رمز التحقق، يرجى المحاولة مرة أخرى.',
        ),
      );
    } on ServerException {
      rethrow;
    } catch (_) {
      throw ServerException('تعذر الاتصال بخادم الرعاية المنزلية لإرسال رمز التحقق.');
    }
  }

  @override
  Future<HospitalUserModel> verifyOtp({
    required String phone,
    required String otpCode,
  }) async {
    try {
      final response = await client
          .post(
            Uri.parse(ApiEndpoints.verifyOtp),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'phone': phone.trim(),
              'otp_code': otpCode.trim(),
            }),
          )
          .timeout(const Duration(seconds: 12));

      final data = _tryDecodeJsonMap(response);
      if (response.statusCode == 200 &&
          data?['status'] == 'success' &&
          data?['user'] != null) {
        if (data!['token'] is String && (data['token'] as String).isNotEmpty) {
          await SessionTokenStore.saveToken(data['token'] as String);
        }
        return HospitalUserModel.fromJson(
          data['user'],
          defaultRole: data['role'] ?? 'patient',
        );
      }
      if (data == null) {
        throw ServerException(
          'تعذر التحقق من الرمز (استجابة غير صالحة من الخادم: HTTP ${response.statusCode}).',
        );
      }
      throw ServerException(
        _localizeAuthError(
          data['message']?.toString() ?? '',
          fallback: 'رمز التحقق غير صحيح أو منتهي الصلاحية.',
        ),
      );
    } on ServerException {
      rethrow;
    } catch (_) {
      throw ServerException('تعذر الاتصال بخادم الرعاية المنزلية للتحقق من الرمز.');
    }
  }

  @override
  Future<HospitalUserModel> staffLogin({
    required String email,
    required String password,
  }) async {
    try {
      final response = await client
          .post(
            Uri.parse(ApiEndpoints.staffLogin),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'email': email.trim(),
              'password': password,
            }),
          )
          .timeout(const Duration(seconds: 12));

      final data = _tryDecodeJsonMap(response);
      if (response.statusCode == 200 &&
          data?['status'] == 'success' &&
          data?['user'] != null) {
        if (data!['token'] is String && (data['token'] as String).isNotEmpty) {
          await SessionTokenStore.saveToken(data['token'] as String);
        }
        return HospitalUserModel.fromJson(
          data['user'],
          defaultRole: data['role'] ?? 'doctor',
        );
      }
      if (data == null) {
        throw ServerException(
          'تعذر تسجيل دخول الكادر (استجابة غير صالحة من الخادم: HTTP ${response.statusCode}).',
        );
      }
      throw ServerException(
        data['message']?.toString() ?? 'البريد الإلكتروني أو كلمة المرور غير صحيحة.',
      );
    } on ServerException {
      rethrow;
    } catch (_) {
      throw ServerException('تعذر الاتصال بخادم الرعاية المنزلية لتسجيل دخول الكادر.');
    }
  }
}
