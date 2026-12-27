import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_error_handler.dart';
import '../../domain/entities/referral_profile_entity.dart';

abstract class ReferralsRemoteDataSource {
  Future<ReferralProfileEntity> getPatientReferralProfile(int patientId);

  Future<Map<String, dynamic>> applyReferralCode({
    required String referralCode,
    required String phone,
    String patientName = '',
  });
}

class ReferralsRemoteDataSourceImpl implements ReferralsRemoteDataSource {
  final http.Client client;

  ReferralsRemoteDataSourceImpl({required this.client});

  @override
  Future<ReferralProfileEntity> getPatientReferralProfile(int patientId) async {
    final uri = Uri.parse(ApiEndpoints.homeCarePatientReferral(patientId));
    final response = await ApiErrorHandler.safeGet(
      client,
      uri,
      headers: {'Accept': 'application/json'},
      timeout: const Duration(seconds: 8),
    );
    final decoded = ApiErrorHandler.decodeResponse(response);
    if (response.statusCode == 200 && decoded['ok'] == true) {
      return ReferralProfileEntity.fromJson(decoded);
    }
    throw ServerException(
      (decoded['error'] ?? decoded['message'] ?? 'تعذر تحميل بيانات الإحالة وعضوية VIP حالياً')
          .toString(),
    );
  }

  @override
  Future<Map<String, dynamic>> applyReferralCode({
    required String referralCode,
    required String phone,
    String patientName = '',
  }) async {
    final uri = Uri.parse(ApiEndpoints.homeCareReferralsApply);
    final response = await ApiErrorHandler.safePost(
      client,
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode({
        'referral_code': referralCode.trim().toUpperCase(),
        'phone': phone.trim(),
        'patient_name': patientName.trim(),
      }),
      timeout: const Duration(seconds: 8),
    );
    final decoded = ApiErrorHandler.decodeResponse(response);
    if (response.statusCode >= 200 && response.statusCode < 300 && decoded['ok'] == true) {
      return decoded;
    }
    throw ServerException(
      (decoded['error'] ?? decoded['message'] ?? 'تعذر تطبيق كود الإحالة').toString(),
    );
  }
}
