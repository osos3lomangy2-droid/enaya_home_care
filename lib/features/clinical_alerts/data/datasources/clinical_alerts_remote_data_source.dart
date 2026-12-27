import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_error_handler.dart';
import '../../../../core/network/session_token_store.dart';
import '../models/clinical_alert_model.dart';

abstract class ClinicalAlertsRemoteDataSource {
  Future<List<ClinicalAlertModel>> getClinicalAlerts({
    String? mrn,
    String? phone,
    int? patientId,
  });

  Future<Map<String, dynamic>> acknowledgeAlert({
    required int alertId,
    required String actionNotes,
  });
}

class ClinicalAlertsRemoteDataSourceImpl
    implements ClinicalAlertsRemoteDataSource {
  final http.Client client;

  ClinicalAlertsRemoteDataSourceImpl({required this.client});

  @override
  Future<List<ClinicalAlertModel>> getClinicalAlerts({
    String? mrn,
    String? phone,
    int? patientId,
  }) async {
    final queryParams = <String, String>{};
    if (mrn != null && mrn.isNotEmpty) queryParams['mrn'] = mrn;
    if (phone != null && phone.isNotEmpty) queryParams['phone'] = phone;
    if (patientId != null) queryParams['patient_id'] = patientId.toString();

    final uri = Uri.parse(ApiEndpoints.clinicalAlerts).replace(
      queryParameters: queryParams.isNotEmpty ? queryParams : null,
    );
    final headers = await SessionTokenStore.authHeaders();
    final response = await ApiErrorHandler.safeGet(client, uri, headers: headers);
    final decoded = ApiErrorHandler.decodeResponse(response);

    if (response.statusCode == 200 && decoded['status'] == 'success') {
      return (decoded['alerts'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(ClinicalAlertModel.fromJson)
          .toList();
    }

    throw ServerException(
      (decoded['error'] ?? decoded['message'] ?? 'تعذر تحميل التنبيهات السريرية')
          .toString(),
    );
  }

  @override
  Future<Map<String, dynamic>> acknowledgeAlert({
    required int alertId,
    required String actionNotes,
  }) async {
    final headers = await SessionTokenStore.authHeaders();
    final response = await ApiErrorHandler.safePost(
      client,
      Uri.parse(ApiEndpoints.acknowledgeClinicalAlert),
      headers: headers,
      body: jsonEncode({
        'alert_id': alertId,
        'action_notes': actionNotes,
      }),
    );

    final decoded = ApiErrorHandler.decodeResponse(response);
    if (response.statusCode == 200 && decoded['status'] == 'success') {
      return decoded;
    }

    throw ServerException(
      (decoded['error'] ?? decoded['message'] ?? 'تعذر توثيق استلام التنبيه السريري')
          .toString(),
    );
  }
}

