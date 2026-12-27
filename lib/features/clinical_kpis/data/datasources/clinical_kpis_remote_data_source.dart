import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_error_handler.dart';
import '../../../../core/network/session_token_store.dart';
import '../models/clinical_kpi_model.dart';

abstract class ClinicalKpisRemoteDataSource {
  Future<List<ClinicalKpiModel>> getClinicalKpis();

  Future<ClinicalKpiModel> publishClinicalKpi({
    required String reportPeriod,
    required double bedOccupancyRate,
    required String notes,
  });
}

class ClinicalKpisRemoteDataSourceImpl implements ClinicalKpisRemoteDataSource {
  final http.Client client;

  ClinicalKpisRemoteDataSourceImpl({required this.client});

  @override
  Future<List<ClinicalKpiModel>> getClinicalKpis() async {
    final uri = Uri.parse(
      '${ApiEndpoints.baseUrl}${ApiEndpoints.clinicalKpis}',
    );
    final headers = await SessionTokenStore.authHeaders();
    final response = await ApiErrorHandler.safeGet(client, uri, headers: headers);
    final decoded = ApiErrorHandler.decodeResponse(response);
    final list = (decoded['kpis'] as List<dynamic>?) ?? const [];
    return list
        .whereType<Map<String, dynamic>>()
        .map(ClinicalKpiModel.fromJson)
        .toList();
  }

  @override
  Future<ClinicalKpiModel> publishClinicalKpi({
    required String reportPeriod,
    required double bedOccupancyRate,
    required String notes,
  }) async {
    final uri = Uri.parse(
      '${ApiEndpoints.baseUrl}${ApiEndpoints.publishClinicalKpi}',
    );
    final headers = await SessionTokenStore.authHeaders();
    final response = await ApiErrorHandler.safePost(
      client,
      uri,
      headers: headers,
      body: jsonEncode({
        'report_period': reportPeriod,
        'bed_occupancy_rate': bedOccupancyRate,
        'notes': notes,
      }),
    );

    final decoded = ApiErrorHandler.decodeResponse(response);
    final data = decoded['kpi'] as Map<String, dynamic>?;
    if (response.statusCode == 200 && data != null) {
      return ClinicalKpiModel.fromJson(data);
    }

    throw ServerException(
      (decoded['error'] ?? decoded['message'] ?? 'تعذر نشر تقرير مؤشرات الجودة')
          .toString(),
    );
  }
}

