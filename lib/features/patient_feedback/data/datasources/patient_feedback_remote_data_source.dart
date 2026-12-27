import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_error_handler.dart';
import '../../../../core/network/session_token_store.dart';
import '../models/patient_feedback_model.dart';

abstract class PatientFeedbackRemoteDataSource {
  Future<List<PatientFeedbackModel>> getPendingFeedbacks({
    String? mrn,
    String? phone,
  });

  Future<Map<String, dynamic>> submitFeedback({
    required int patientId,
    required String feedbackTarget,
    required String targetName,
    required int rating,
    required int punctualityRating,
    required int clinicalCareRating,
    required int communicationRating,
    required String comments,
  });
}

class PatientFeedbackRemoteDataSourceImpl
    implements PatientFeedbackRemoteDataSource {
  final http.Client client;

  PatientFeedbackRemoteDataSourceImpl({required this.client});

  @override
  Future<List<PatientFeedbackModel>> getPendingFeedbacks({
    String? mrn,
    String? phone,
  }) async {
    final queryParams = <String, String>{};
    if (mrn != null && mrn.isNotEmpty) queryParams['mrn'] = mrn;
    if (phone != null && phone.isNotEmpty) queryParams['phone'] = phone;

    final uri = Uri.parse(ApiEndpoints.pendingFeedbacks).replace(
      queryParameters: queryParams.isNotEmpty ? queryParams : null,
    );
    final headers = await SessionTokenStore.authHeaders();
    final response = await ApiErrorHandler.safeGet(client, uri, headers: headers);
    final decoded = ApiErrorHandler.decodeResponse(response);

    if (response.statusCode == 200 && decoded['status'] == 'success') {
      return (decoded['pending_services'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(PatientFeedbackModel.fromJson)
          .toList();
    }

    throw ServerException(
      (decoded['error'] ?? decoded['message'] ?? 'تعذر تحميل التقييمات المعلقة')
          .toString(),
    );
  }

  @override
  Future<Map<String, dynamic>> submitFeedback({
    required int patientId,
    required String feedbackTarget,
    required String targetName,
    required int rating,
    required int punctualityRating,
    required int clinicalCareRating,
    required int communicationRating,
    required String comments,
  }) async {
    final headers = await SessionTokenStore.authHeaders();
    final response = await ApiErrorHandler.safePost(
      client,
      Uri.parse(ApiEndpoints.submitFeedback),
      headers: headers,
      body: jsonEncode({
        'patient_id': patientId,
        'feedback_target': feedbackTarget,
        'target_name': targetName,
        'rating': rating,
        'punctuality_rating': punctualityRating,
        'clinical_care_rating': clinicalCareRating,
        'communication_rating': communicationRating,
        'comments': comments,
      }),
    );

    final decoded = ApiErrorHandler.decodeResponse(response);
    if (response.statusCode == 200 && decoded['status'] == 'success') {
      return decoded;
    }

    throw ServerException(
      (decoded['error'] ?? decoded['message'] ?? 'تعذر إرسال التقييم حالياً')
          .toString(),
    );
  }
}

