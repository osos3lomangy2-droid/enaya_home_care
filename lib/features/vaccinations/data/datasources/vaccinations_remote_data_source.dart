import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_error_handler.dart';
import '../../../../core/network/session_token_store.dart';
import '../models/vaccination_model.dart';

abstract class VaccinationsRemoteDataSource {
  Future<List<VaccinationModel>> getVaccinations({
    int? patientId,
    String? phone,
    String? mrn,
  });

  Future<Map<String, dynamic>> scheduleVaccination({
    required int patientId,
    required String vaccineName,
    required String preferredDate,
    required String serviceLocation,
  });
}

class VaccinationsRemoteDataSourceImpl implements VaccinationsRemoteDataSource {
  final http.Client client;

  VaccinationsRemoteDataSourceImpl({required this.client});

  @override
  Future<List<VaccinationModel>> getVaccinations({
    int? patientId,
    String? phone,
    String? mrn,
  }) async {
    final queryParams = <String, String>{};
    if (patientId != null) queryParams['patient_id'] = patientId.toString();
    if (phone != null && phone.isNotEmpty) queryParams['phone'] = phone;
    if (mrn != null && mrn.isNotEmpty) queryParams['mrn'] = mrn;

    final uri = Uri.parse(ApiEndpoints.vaccinations).replace(
      queryParameters: queryParams.isNotEmpty ? queryParams : null,
    );
    final headers = await SessionTokenStore.authHeaders();
    final response = await ApiErrorHandler.safeGet(client, uri, headers: headers);
    final data = ApiErrorHandler.decodeResponse(response);

    if (data['status'] == 'success' && data['vaccinations'] is List) {
      return (data['vaccinations'] as List)
          .whereType<Map<String, dynamic>>()
          .map(VaccinationModel.fromJson)
          .toList();
    }
    return const [];
  }

  @override
  Future<Map<String, dynamic>> scheduleVaccination({
    required int patientId,
    required String vaccineName,
    required String preferredDate,
    required String serviceLocation,
  }) async {
    final headers = await SessionTokenStore.authHeaders();
    final response = await ApiErrorHandler.safePost(
      client,
      Uri.parse(ApiEndpoints.vaccinationSchedule),
      headers: headers,
      body: jsonEncode({
        'patient_id': patientId,
        'vaccine_name': vaccineName,
        'preferred_date': preferredDate,
        'service_location': serviceLocation,
      }),
    );

    final data = ApiErrorHandler.decodeResponse(response);
    if (response.statusCode == 200 && data['status'] == 'success') {
      return {
        'message': (data['message'] ?? 'تم تأكيد حجز موعد التطعيم بنجاح').toString(),
        'reference': (data['reference'] ?? '').toString(),
      };
    }

    throw ServerException(
      (data['error'] ?? data['message'] ?? 'تعذر حجز موعد التطعيم حالياً')
          .toString(),
    );
  }
}

