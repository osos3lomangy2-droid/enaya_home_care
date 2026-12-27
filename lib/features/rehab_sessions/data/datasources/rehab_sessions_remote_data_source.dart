import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_error_handler.dart';
import '../../../../core/network/session_token_store.dart';
import '../models/rehab_session_model.dart';

abstract class RehabSessionsRemoteDataSource {
  Future<List<RehabSessionModel>> getRehabSessions({
    int? patientId,
    String? mrn,
  });

  Future<RehabSessionModel> bookRehabSession({
    required String therapyType,
    required String sessionDate,
    required int durationMinutes,
    required String notes,
  });
}

class RehabSessionsRemoteDataSourceImpl
    implements RehabSessionsRemoteDataSource {
  final http.Client client;

  RehabSessionsRemoteDataSourceImpl({required this.client});

  @override
  Future<List<RehabSessionModel>> getRehabSessions({
    int? patientId,
    String? mrn,
  }) async {
    final queryParams = <String, String>{};
    if (patientId != null) queryParams['patient_id'] = patientId.toString();
    if (mrn != null && mrn.isNotEmpty) queryParams['mrn'] = mrn;

    final uri = Uri.parse(ApiEndpoints.rehabSessions).replace(
      queryParameters: queryParams.isNotEmpty ? queryParams : null,
    );
    final headers = await SessionTokenStore.authHeaders();
    final response = await ApiErrorHandler.safeGet(client, uri, headers: headers);
    final decoded = ApiErrorHandler.decodeResponse(response);

    if (response.statusCode == 200 && decoded['status'] == 'success') {
      return (decoded['sessions'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(RehabSessionModel.fromJson)
          .toList();
    }

    throw ServerException(
      (decoded['error'] ?? decoded['message'] ?? 'تعذر تحميل جلسات التأهيل والعلاج الطبيعي')
          .toString(),
    );
  }

  @override
  Future<RehabSessionModel> bookRehabSession({
    required String therapyType,
    required String sessionDate,
    required int durationMinutes,
    required String notes,
  }) async {
    final headers = await SessionTokenStore.authHeaders();
    final response = await ApiErrorHandler.safePost(
      client,
      Uri.parse(ApiEndpoints.bookRehabSession),
      headers: headers,
      body: jsonEncode({
        'therapy_type': therapyType,
        'session_date': sessionDate,
        'duration_minutes': durationMinutes,
        'notes': notes,
      }),
    );

    final decoded = ApiErrorHandler.decodeResponse(response);
    if (response.statusCode == 200 &&
        decoded['status'] == 'success' &&
        decoded['session'] is Map<String, dynamic>) {
      return RehabSessionModel.fromJson(
        decoded['session'] as Map<String, dynamic>,
      );
    }

    throw ServerException(
      (decoded['error'] ?? decoded['message'] ?? 'تعذر حجز جلسة التأهيل حالياً')
          .toString(),
    );
  }
}

