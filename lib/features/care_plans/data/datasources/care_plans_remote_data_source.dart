import 'package:http/http.dart' as http;
import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_error_handler.dart';
import '../../../../core/network/session_token_store.dart';
import '../models/care_plan_model.dart';

abstract class CarePlansRemoteDataSource {
  Future<CarePlanModel?> getActiveCarePlan({
    String? mrn,
    String? phone,
    int? patientId,
  });
}

class CarePlansRemoteDataSourceImpl implements CarePlansRemoteDataSource {
  final http.Client client;

  CarePlansRemoteDataSourceImpl({required this.client});

  @override
  Future<CarePlanModel?> getActiveCarePlan({
    String? mrn,
    String? phone,
    int? patientId,
  }) async {
    final queryParams = <String, String>{};
    if (mrn != null && mrn.isNotEmpty) queryParams['mrn'] = mrn;
    if (phone != null && phone.isNotEmpty) queryParams['phone'] = phone;
    if (patientId != null) queryParams['patient_id'] = patientId.toString();

    final uri = Uri.parse(ApiEndpoints.activeCarePlan).replace(
      queryParameters: queryParams.isNotEmpty ? queryParams : null,
    );
    final headers = await SessionTokenStore.authHeaders();
    final response = await ApiErrorHandler.safeGet(client, uri, headers: headers);
    final decoded = ApiErrorHandler.decodeResponse(response);

    if (response.statusCode == 200 && decoded['status'] == 'success') {
      if (decoded['has_active_plan'] == false || decoded['care_plan'] == null) {
        return null;
      }
      return CarePlanModel.fromJson(
        decoded['care_plan'] as Map<String, dynamic>,
      );
    }

    throw ServerException(
      (decoded['error'] ?? decoded['message'] ?? 'تعذر تحميل خطة الرعاية النشطة')
          .toString(),
    );
  }
}

