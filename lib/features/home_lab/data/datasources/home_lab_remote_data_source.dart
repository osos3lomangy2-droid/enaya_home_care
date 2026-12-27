import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_error_handler.dart';
import '../../../../core/network/session_token_store.dart';
import '../models/home_lab_request_model.dart';

abstract class HomeLabRemoteDataSource {
  Future<List<HomeLabRequestModel>> getHomeLabRequests({
    String? mrn,
    String? phone,
    int? patientId,
  });

  Future<HomeLabRequestModel> bookHomeLab({
    required int patientId,
    required String testPanel,
    required String scheduledDate,
    required int fastingHours,
    required String instructions,
  });
}

class HomeLabRemoteDataSourceImpl implements HomeLabRemoteDataSource {
  final http.Client client;

  HomeLabRemoteDataSourceImpl({required this.client});

  @override
  Future<List<HomeLabRequestModel>> getHomeLabRequests({
    String? mrn,
    String? phone,
    int? patientId,
  }) async {
    final queryParams = <String, String>{};
    if (mrn != null && mrn.isNotEmpty) queryParams['mrn'] = mrn;
    if (phone != null && phone.isNotEmpty) queryParams['phone'] = phone;
    if (patientId != null) queryParams['patient_id'] = patientId.toString();

    final uri = Uri.parse(ApiEndpoints.homeLabRequests).replace(
      queryParameters: queryParams.isNotEmpty ? queryParams : null,
    );
    final headers = await SessionTokenStore.authHeaders();
    final response = await ApiErrorHandler.safeGet(client, uri, headers: headers);
    final decoded = ApiErrorHandler.decodeResponse(response);

    if (response.statusCode == 200 &&
        (decoded['status'] == 'success' || decoded['ok'] == true)) {
      final list = (decoded['requests'] as List<dynamic>? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(HomeLabRequestModel.fromJson)
          .toList();
      return list;
    }

    throw ServerException(
      (decoded['error'] ?? decoded['message'] ?? 'تعذر تحميل طلبات المختبر المنزلي')
          .toString(),
    );
  }

  @override
  Future<HomeLabRequestModel> bookHomeLab({
    required int patientId,
    required String testPanel,
    required String scheduledDate,
    required int fastingHours,
    required String instructions,
  }) async {
    final headers = await SessionTokenStore.authHeaders();
    final response = await ApiErrorHandler.safePost(
      client,
      Uri.parse(ApiEndpoints.bookHomeLab),
      headers: headers,
      body: jsonEncode({
        'patient_id': patientId,
        'test_panel': testPanel,
        'scheduled_date': scheduledDate,
        'fasting_hours': fastingHours,
        'instructions': instructions,
      }),
    );

    final decoded = ApiErrorHandler.decodeResponse(response);
    if (response.statusCode >= 200 &&
        response.statusCode < 300 &&
        (decoded['status'] == 'success' || decoded['ok'] == true) &&
        decoded['request'] is Map<String, dynamic>) {
      return HomeLabRequestModel.fromJson(
        decoded['request'] as Map<String, dynamic>,
      );
    }

    throw ServerException(
      (decoded['error'] ?? decoded['message'] ?? 'تعذر إنشاء طلب سحب العينة المنزلية')
          .toString(),
    );
  }
}
