import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_error_handler.dart';
import '../../../../core/network/session_token_store.dart';
import '../models/care_package_model.dart';
import '../models/patient_package_model.dart';

abstract class CarePackagesRemoteDataSource {
  Future<({List<PatientPackageModel> patientPackages, List<CarePackageModel> catalog})>
      getCarePackages({
    int? patientId,
    String? phone,
    String? mrn,
  });

  Future<Map<String, dynamic>> bookSession({
    required int patientPackageId,
    required String sessionDate,
    required String notes,
    required int currentConsumed,
    required int totalSessions,
  });
}

class CarePackagesRemoteDataSourceImpl implements CarePackagesRemoteDataSource {
  final http.Client client;

  CarePackagesRemoteDataSourceImpl({required this.client});

  @override
  Future<({List<PatientPackageModel> patientPackages, List<CarePackageModel> catalog})>
      getCarePackages({
    int? patientId,
    String? phone,
    String? mrn,
  }) async {
    final queryParams = <String, String>{};
    if (patientId != null) queryParams['patient_id'] = patientId.toString();
    if (phone != null && phone.isNotEmpty) queryParams['phone'] = phone;
    if (mrn != null && mrn.isNotEmpty) queryParams['mrn'] = mrn;

    final uri = Uri.parse(ApiEndpoints.carePackages).replace(
      queryParameters: queryParams.isNotEmpty ? queryParams : null,
    );
    final headers = await SessionTokenStore.authHeaders();
    final response = await ApiErrorHandler.safeGet(client, uri, headers: headers);
    final data = ApiErrorHandler.decodeResponse(response);

    if (response.statusCode == 200 &&
        (data['status'] == 'success' || data['ok'] == true)) {
      final rawSubs = data['patient_packages'] is List
          ? data['patient_packages'] as List
          : const [];
      final rawCatalog = data['catalog'] is List
          ? data['catalog'] as List
          : (data['packages'] is List ? data['packages'] as List : const []);

      return (
        patientPackages: rawSubs
            .whereType<Map<String, dynamic>>()
            .map(PatientPackageModel.fromJson)
            .toList(),
        catalog: rawCatalog
            .whereType<Map<String, dynamic>>()
            .map(CarePackageModel.fromJson)
            .toList(),
      );
    }

    throw ServerException(
      (data['error'] ?? data['message'] ?? 'تعذر تحميل باقات الرعاية المنزلية')
          .toString(),
    );
  }

  @override
  Future<Map<String, dynamic>> bookSession({
    required int patientPackageId,
    required String sessionDate,
    required String notes,
    required int currentConsumed,
    required int totalSessions,
  }) async {
    final headers = await SessionTokenStore.authHeaders();
    final response = await ApiErrorHandler.safePost(
      client,
      Uri.parse(ApiEndpoints.bookPackageSession),
      headers: headers,
      body: jsonEncode({
        'patient_package_id': patientPackageId,
        'session_date': sessionDate,
        'notes': notes,
        'current_consumed': currentConsumed,
        'total_sessions': totalSessions,
      }),
    );

    final data = ApiErrorHandler.decodeResponse(response);
    if (response.statusCode == 200 &&
        (data['status'] == 'success' || data['ok'] == true)) {
      return {
        'message': (data['message'] ?? 'تم تأكيد حجز الجلسة بنجاح').toString(),
        'consumed_sessions': data['consumed_sessions'] ?? (currentConsumed + 1),
        'remaining_sessions':
            data['remaining_sessions'] ?? (totalSessions - currentConsumed - 1),
      };
    }

    throw ServerException(
      (data['error'] ?? data['message'] ?? 'تعذر حجز الجلسة من الباقة حالياً')
          .toString(),
    );
  }
}

