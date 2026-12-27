import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_error_handler.dart';
import '../../../../core/network/session_token_store.dart';
import '../models/prescription_model.dart';

abstract class PrescriptionsRemoteDataSource {
  Future<List<PrescriptionModel>> getPrescriptions({
    int? patientId,
    String? phone,
    String? mrn,
  });

  Future<Map<String, dynamic>> requestRefill({
    required int prescriptionId,
    required int lineId,
    int currentRemaining = 1,
  });
}

class PrescriptionsRemoteDataSourceImpl implements PrescriptionsRemoteDataSource {
  final http.Client client;

  PrescriptionsRemoteDataSourceImpl({required this.client});

  @override
  Future<List<PrescriptionModel>> getPrescriptions({
    int? patientId,
    String? phone,
    String? mrn,
  }) async {
    final queryParams = <String, String>{};
    if (patientId != null) queryParams['patient_id'] = patientId.toString();
    if (phone != null && phone.isNotEmpty) queryParams['phone'] = phone;
    if (mrn != null && mrn.isNotEmpty) queryParams['mrn'] = mrn;

    final uri = Uri.parse(ApiEndpoints.prescriptions).replace(
      queryParameters: queryParams.isNotEmpty ? queryParams : null,
    );
    final headers = await SessionTokenStore.authHeaders();
    final response = await ApiErrorHandler.safeGet(client, uri, headers: headers);
    final data = ApiErrorHandler.decodeResponse(response);

    if (data['status'] == 'success' && data['prescriptions'] is List) {
      return (data['prescriptions'] as List)
          .whereType<Map<String, dynamic>>()
          .map(PrescriptionModel.fromJson)
          .toList();
    }
    return const [];
  }

  @override
  Future<Map<String, dynamic>> requestRefill({
    required int prescriptionId,
    required int lineId,
    int currentRemaining = 1,
  }) async {
    final headers = await SessionTokenStore.authHeaders();
    final response = await ApiErrorHandler.safePost(
      client,
      Uri.parse(ApiEndpoints.prescriptionRefill),
      headers: headers,
      body: jsonEncode({
        'prescription_id': prescriptionId,
        'line_id': lineId,
        'current_remaining': currentRemaining,
      }),
    );

    final data = ApiErrorHandler.decodeResponse(response);
    if (response.statusCode == 200 && data['status'] == 'success') {
      return {
        'message': data['message'] ?? 'تم إرسال طلب إعادة الصرف بنجاح',
        'refills_remaining': data['refills_remaining'] ??
            (currentRemaining > 0 ? currentRemaining - 1 : 0),
      };
    }

    throw ServerException(
      (data['error'] ?? data['message'] ?? 'تعذر إرسال طلب إعادة الصرف حالياً')
          .toString(),
    );
  }
}

