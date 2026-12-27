import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_error_handler.dart';
import '../../../../core/network/session_token_store.dart';
import '../models/medical_consent_model.dart';

abstract class MedicalConsentsRemoteDataSource {
  Future<List<MedicalConsentModel>> getConsents({
    int? patientId,
    String? mrn,
  });

  Future<MedicalConsentModel> signConsent({
    required int consentId,
    required String guardianName,
    required String guardianNationalId,
    required String guardianRelation,
  });
}

class MedicalConsentsRemoteDataSourceImpl
    implements MedicalConsentsRemoteDataSource {
  final http.Client client;

  MedicalConsentsRemoteDataSourceImpl({required this.client});

  @override
  Future<List<MedicalConsentModel>> getConsents({
    int? patientId,
    String? mrn,
  }) async {
    final queryParams = <String, String>{};
    if (patientId != null) {
      queryParams['patient_id'] = patientId.toString();
    } else if (mrn != null && mrn.isNotEmpty) {
      queryParams['mrn'] = mrn;
    }

    final uri = Uri.parse(
      '${ApiEndpoints.baseUrl}${ApiEndpoints.medicalConsents}',
    ).replace(queryParameters: queryParams.isNotEmpty ? queryParams : null);

    final headers = await SessionTokenStore.authHeaders();
    final response = await ApiErrorHandler.safeGet(client, uri, headers: headers);
    final decoded = ApiErrorHandler.decodeResponse(response);
    final list = (decoded['consents'] as List<dynamic>?) ?? const [];
    return list
        .whereType<Map<String, dynamic>>()
        .map(MedicalConsentModel.fromJson)
        .toList();
  }

  @override
  Future<MedicalConsentModel> signConsent({
    required int consentId,
    required String guardianName,
    required String guardianNationalId,
    required String guardianRelation,
  }) async {
    final uri = Uri.parse(
      '${ApiEndpoints.baseUrl}${ApiEndpoints.signMedicalConsent}',
    );
    final headers = await SessionTokenStore.authHeaders();
    final response = await ApiErrorHandler.safePost(
      client,
      uri,
      headers: headers,
      body: jsonEncode({
        'consent_id': consentId,
        'guardian_name': guardianName,
        'guardian_national_id': guardianNationalId,
        'guardian_relation': guardianRelation,
      }),
    );

    final decoded = ApiErrorHandler.decodeResponse(response);
    final data = decoded['consent'] as Map<String, dynamic>?;
    if (response.statusCode == 200 && data != null) {
      return MedicalConsentModel.fromJson(data);
    }

    throw ServerException(
      (decoded['error'] ?? decoded['message'] ?? 'تعذر توقيع الموافقة الطبية حالياً')
          .toString(),
    );
  }
}

