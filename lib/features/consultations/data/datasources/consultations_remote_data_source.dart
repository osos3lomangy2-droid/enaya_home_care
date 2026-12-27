import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_error_handler.dart';
import '../../../../core/network/session_token_store.dart';
import '../models/consultation_message_model.dart';
import '../models/consultation_model.dart';

abstract class ConsultationsRemoteDataSource {
  Future<List<ConsultationModel>> getConsultations({
    int? patientId,
    String? phone,
    String? mrn,
  });

  Future<ConsultationMessageModel> sendMessage({
    required int consultationId,
    required String content,
    String senderType = 'patient',
    String senderName = '',
  });
}

class ConsultationsRemoteDataSourceImpl implements ConsultationsRemoteDataSource {
  final http.Client client;

  ConsultationsRemoteDataSourceImpl({required this.client});

  @override
  Future<List<ConsultationModel>> getConsultations({
    int? patientId,
    String? phone,
    String? mrn,
  }) async {
    final queryParams = <String, String>{};
    if (patientId != null) queryParams['patient_id'] = patientId.toString();
    if (phone != null && phone.isNotEmpty) queryParams['phone'] = phone;
    if (mrn != null && mrn.isNotEmpty) queryParams['mrn'] = mrn;

    final uri = Uri.parse(ApiEndpoints.consultations).replace(
      queryParameters: queryParams.isNotEmpty ? queryParams : null,
    );
    final headers = await SessionTokenStore.authHeaders();
    final response = await ApiErrorHandler.safeGet(client, uri, headers: headers);
    final data = ApiErrorHandler.decodeResponse(response);

    if (response.statusCode == 200 &&
        data['status'] == 'success' &&
        data['consultations'] is List) {
      return (data['consultations'] as List)
          .whereType<Map<String, dynamic>>()
          .map(ConsultationModel.fromJson)
          .toList();
    }

    throw ServerException(
      (data['error'] ?? data['message'] ?? 'تعذر تحميل الاستشارات الطبية')
          .toString(),
    );
  }

  @override
  Future<ConsultationMessageModel> sendMessage({
    required int consultationId,
    required String content,
    String senderType = 'patient',
    String senderName = '',
  }) async {
    final headers = await SessionTokenStore.authHeaders();
    final response = await ApiErrorHandler.safePost(
      client,
      Uri.parse(ApiEndpoints.consultationMessages),
      headers: headers,
      body: jsonEncode({
        'consultation_id': consultationId,
        'content': content,
        'sender_type': senderType,
        'sender_name': senderName,
      }),
    );

    final data = ApiErrorHandler.decodeResponse(response);
    if (response.statusCode == 200 &&
        data['status'] == 'success' &&
        data['message_data'] is Map<String, dynamic>) {
      return ConsultationMessageModel.fromJson(
        Map<String, dynamic>.from(data['message_data']),
      );
    }

    throw ServerException(
      (data['error'] ?? data['message'] ?? 'تعذر إرسال الرسالة حالياً')
          .toString(),
    );
  }
}

