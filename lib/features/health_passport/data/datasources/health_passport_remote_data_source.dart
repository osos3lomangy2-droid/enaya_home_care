import 'package:http/http.dart' as http;
import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_error_handler.dart';
import '../../../../core/network/session_token_store.dart';
import '../models/health_passport_model.dart';

abstract class HealthPassportRemoteDataSource {
  Future<HealthPassportModel> getHealthPassport({String? mrn, String? phone});

  Future<String> downloadHealthPassportDocument({String? mrn});
}

class HealthPassportRemoteDataSourceImpl
    implements HealthPassportRemoteDataSource {
  final http.Client client;

  HealthPassportRemoteDataSourceImpl({required this.client});

  @override
  Future<HealthPassportModel> getHealthPassport({
    String? mrn,
    String? phone,
  }) async {
    final queryParams = <String, String>{};
    if (mrn != null && mrn.isNotEmpty) queryParams['mrn'] = mrn;
    if (phone != null && phone.isNotEmpty) queryParams['phone'] = phone;

    final uri = Uri.parse(
      ApiEndpoints.healthPassport,
    ).replace(queryParameters: queryParams.isNotEmpty ? queryParams : null);
    final headers = await SessionTokenStore.authHeaders();
    final response = await ApiErrorHandler.safeGet(client, uri, headers: headers);
    final decoded = ApiErrorHandler.decodeResponse(response);

    if (response.statusCode == 200 &&
        decoded['status'] == 'success' &&
        decoded['passport'] is Map<String, dynamic>) {
      return HealthPassportModel.fromJson(
        decoded['passport'] as Map<String, dynamic>,
      );
    }

    throw ServerException(
      (decoded['error'] ?? decoded['message'] ?? 'تعذر تحميل الجواز الصحي الرقمي')
          .toString(),
    );
  }

  @override
  Future<String> downloadHealthPassportDocument({String? mrn}) async {
    final queryParams = <String, String>{};
    if (mrn != null && mrn.isNotEmpty) queryParams['mrn'] = mrn;
    final uri = Uri.parse(ApiEndpoints.healthPassportDownload).replace(
      queryParameters: queryParams.isNotEmpty ? queryParams : null,
    );
    final headers = await SessionTokenStore.authHeaders();
    final response = await ApiErrorHandler.safeGet(client, uri, headers: headers);
    if (response.statusCode == 200 && response.body.isNotEmpty) {
      return response.body;
    }
    ApiErrorHandler.decodeResponse(response);
    throw ServerException('تعذر تحميل وثيقة الجواز الصحي حالياً');
  }
}
