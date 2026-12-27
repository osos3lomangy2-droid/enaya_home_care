import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_error_handler.dart';
import '../../../../core/network/session_token_store.dart';
import '../models/equipment_loan_model.dart';

abstract class EquipmentLoansRemoteDataSource {
  Future<List<EquipmentLoanModel>> getActiveEquipmentLoans({
    String? mrn,
    String? phone,
    int? patientId,
  });

  Future<Map<String, dynamic>> requestMaintenance({
    required int equipmentId,
    required String notes,
  });
}

class EquipmentLoansRemoteDataSourceImpl
    implements EquipmentLoansRemoteDataSource {
  final http.Client client;

  EquipmentLoansRemoteDataSourceImpl({required this.client});

  @override
  Future<List<EquipmentLoanModel>> getActiveEquipmentLoans({
    String? mrn,
    String? phone,
    int? patientId,
  }) async {
    final queryParams = <String, String>{};
    if (mrn != null && mrn.isNotEmpty) queryParams['mrn'] = mrn;
    if (phone != null && phone.isNotEmpty) queryParams['phone'] = phone;
    if (patientId != null) queryParams['patient_id'] = patientId.toString();

    final uri = Uri.parse(ApiEndpoints.activeEquipmentLoans).replace(
      queryParameters: queryParams.isNotEmpty ? queryParams : null,
    );
    final headers = await SessionTokenStore.authHeaders();
    final response = await ApiErrorHandler.safeGet(client, uri, headers: headers);
    final decoded = ApiErrorHandler.decodeResponse(response);

    if (response.statusCode == 200 && decoded['status'] == 'success') {
      return (decoded['equipments'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(EquipmentLoanModel.fromJson)
          .toList();
    }

    throw ServerException(
      (decoded['error'] ?? decoded['message'] ?? 'تعذر تحميل الأجهزة الطبية المنصرفة')
          .toString(),
    );
  }

  @override
  Future<Map<String, dynamic>> requestMaintenance({
    required int equipmentId,
    required String notes,
  }) async {
    final headers = await SessionTokenStore.authHeaders();
    final response = await ApiErrorHandler.safePost(
      client,
      Uri.parse(ApiEndpoints.requestEquipmentMaintenance),
      headers: headers,
      body: jsonEncode({
        'equipment_id': equipmentId,
        'notes': notes,
      }),
    );

    final decoded = ApiErrorHandler.decodeResponse(response);
    if (response.statusCode == 200 && decoded['status'] == 'success') {
      return decoded;
    }

    throw ServerException(
      (decoded['error'] ?? decoded['message'] ?? 'تعذر تسجيل طلب الصيانة الفنية')
          .toString(),
    );
  }
}

