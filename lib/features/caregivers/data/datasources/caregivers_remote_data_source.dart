import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_error_handler.dart';
import '../../../../core/network/session_token_store.dart';
import '../models/caregiver_request_model.dart';

abstract class CaregiversRemoteDataSource {
  Future<List<CaregiverRequestModel>> getCaregiverRequests({
    String? mrn,
    String? phone,
    int? patientId,
  });

  Future<CaregiverRequestModel> bookCaregiver({
    required int patientId,
    required String serviceType,
    required String shiftType,
    required String startDate,
    required String endDate,
    required String genderPreference,
    required String requirements,
  });
}

class CaregiversRemoteDataSourceImpl implements CaregiversRemoteDataSource {
  final http.Client client;

  CaregiversRemoteDataSourceImpl({required this.client});

  @override
  Future<List<CaregiverRequestModel>> getCaregiverRequests({
    String? mrn,
    String? phone,
    int? patientId,
  }) async {
    final queryParams = <String, String>{};
    if (mrn != null && mrn.isNotEmpty) queryParams['mrn'] = mrn;
    if (phone != null && phone.isNotEmpty) queryParams['phone'] = phone;
    if (patientId != null) queryParams['patient_id'] = patientId.toString();

    final uri = Uri.parse(ApiEndpoints.caregiverRequests).replace(
      queryParameters: queryParams.isNotEmpty ? queryParams : null,
    );
    final headers = await SessionTokenStore.authHeaders();
    final response = await ApiErrorHandler.safeGet(client, uri, headers: headers);
    final decoded = ApiErrorHandler.decodeResponse(response);

    if (response.statusCode == 200 && decoded['status'] == 'success') {
      return (decoded['requests'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(CaregiverRequestModel.fromJson)
          .toList();
    }

    throw ServerException(
      (decoded['error'] ?? decoded['message'] ?? 'تعذر تحميل طلبات المرافق المنزلي')
          .toString(),
    );
  }

  @override
  Future<CaregiverRequestModel> bookCaregiver({
    required int patientId,
    required String serviceType,
    required String shiftType,
    required String startDate,
    required String endDate,
    required String genderPreference,
    required String requirements,
  }) async {
    final headers = await SessionTokenStore.authHeaders();
    final response = await ApiErrorHandler.safePost(
      client,
      Uri.parse(ApiEndpoints.bookCaregiver),
      headers: headers,
      body: jsonEncode({
        'patient_id': patientId,
        'service_type': serviceType,
        'shift_type': shiftType,
        'start_date': startDate,
        'end_date': endDate,
        'gender_preference': genderPreference,
        'requirements': requirements,
      }),
    );

    final decoded = ApiErrorHandler.decodeResponse(response);
    if (response.statusCode == 200 &&
        decoded['status'] == 'success' &&
        decoded['request'] is Map<String, dynamic>) {
      return CaregiverRequestModel.fromJson(
        decoded['request'] as Map<String, dynamic>,
      );
    }

    throw ServerException(
      (decoded['error'] ?? decoded['message'] ?? 'تعذر إرسال طلب المرافق المنزلي')
          .toString(),
    );
  }
}

