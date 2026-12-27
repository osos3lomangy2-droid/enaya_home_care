import 'package:http/http.dart' as http;
import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_error_handler.dart';
import '../../../../core/network/session_token_store.dart';
import '../models/medical_report_model.dart';

abstract class MedicalReportsRemoteDataSource {
  Future<List<MedicalReportModel>> getMedicalReports({
    int? patientId,
    String? phone,
    String? mrn,
    String? reportType,
  });
}

class MedicalReportsRemoteDataSourceImpl implements MedicalReportsRemoteDataSource {
  final http.Client client;

  MedicalReportsRemoteDataSourceImpl({required this.client});

  @override
  Future<List<MedicalReportModel>> getMedicalReports({
    int? patientId,
    String? phone,
    String? mrn,
    String? reportType,
  }) async {
    final queryParams = <String, String>{};
    if (patientId != null) queryParams['patient_id'] = patientId.toString();
    if (phone != null && phone.isNotEmpty) queryParams['phone'] = phone;
    if (mrn != null && mrn.isNotEmpty) queryParams['mrn'] = mrn;
    if (reportType != null && reportType.isNotEmpty) {
      queryParams['report_type'] = reportType;
    }

    final uri = Uri.parse(ApiEndpoints.medicalReports).replace(
      queryParameters: queryParams.isNotEmpty ? queryParams : null,
    );
    final headers = await SessionTokenStore.authHeaders();
    final response = await ApiErrorHandler.safeGet(client, uri, headers: headers);
    final data = ApiErrorHandler.decodeResponse(response);

    if (response.statusCode == 200 &&
        data['status'] == 'success' &&
        data['reports'] is List) {
      return (data['reports'] as List)
          .whereType<Map<String, dynamic>>()
          .map(MedicalReportModel.fromJson)
          .toList();
    }

    throw ServerException(
      (data['error'] ?? data['message'] ?? 'تعذر تحميل التقارير الطبية حالياً')
          .toString(),
    );
  }
}
