import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_error_handler.dart';
import '../../../../core/network/session_token_store.dart';
import '../models/patient_ticket_model.dart';

abstract class PatientTicketsRemoteDataSource {
  Future<List<PatientTicketModel>> getTickets({
    int? patientId,
    String? mrn,
  });

  Future<PatientTicketModel> createTicket({
    required int patientId,
    required String ticketCategory,
    required String priority,
    required String subject,
    required String description,
  });
}

class PatientTicketsRemoteDataSourceImpl
    implements PatientTicketsRemoteDataSource {
  final http.Client client;

  PatientTicketsRemoteDataSourceImpl({required this.client});

  @override
  Future<List<PatientTicketModel>> getTickets({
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
      '${ApiEndpoints.baseUrl}${ApiEndpoints.patientTickets}',
    ).replace(queryParameters: queryParams.isNotEmpty ? queryParams : null);

    final headers = await SessionTokenStore.authHeaders();
    final response = await ApiErrorHandler.safeGet(client, uri, headers: headers);
    final decoded = ApiErrorHandler.decodeResponse(response);
    final list = (decoded['tickets'] as List<dynamic>?) ?? const [];
    return list
        .whereType<Map<String, dynamic>>()
        .map(PatientTicketModel.fromJson)
        .toList();
  }

  @override
  Future<PatientTicketModel> createTicket({
    required int patientId,
    required String ticketCategory,
    required String priority,
    required String subject,
    required String description,
  }) async {
    final uri = Uri.parse(
      '${ApiEndpoints.baseUrl}${ApiEndpoints.createPatientTicket}',
    );
    final headers = await SessionTokenStore.authHeaders();
    final response = await ApiErrorHandler.safePost(
      client,
      uri,
      headers: headers,
      body: jsonEncode({
        'patient_id': patientId,
        'ticket_category': ticketCategory,
        'priority': priority,
        'subject': subject,
        'description': description,
      }),
    );

    final decoded = ApiErrorHandler.decodeResponse(response);
    final data = decoded['ticket'] as Map<String, dynamic>?;
    if (response.statusCode >= 200 && response.statusCode < 300 && data != null) {
      return PatientTicketModel.fromJson(data);
    }

    throw ServerException(
      (decoded['error'] ?? decoded['message'] ?? 'تعذر إنشاء تذكرة الدعم حالياً')
          .toString(),
    );
  }
}

