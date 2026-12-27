import 'package:http/http.dart' as http;
import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_error_handler.dart';
import '../../../../core/network/session_token_store.dart';
import '../models/ambulance_tracking_model.dart';

abstract class LiveTrackingRemoteDataSource {
  Future<AmbulanceTrackingModel?> getActiveTracking({
    String? mrn,
    String? phone,
    int? patientId,
  });
}

class LiveTrackingRemoteDataSourceImpl implements LiveTrackingRemoteDataSource {
  final http.Client client;

  LiveTrackingRemoteDataSourceImpl({required this.client});

  @override
  Future<AmbulanceTrackingModel?> getActiveTracking({
    String? mrn,
    String? phone,
    int? patientId,
  }) async {
    final queryParams = <String, String>{};
    if (mrn != null && mrn.isNotEmpty) queryParams['mrn'] = mrn;
    if (phone != null && phone.isNotEmpty) queryParams['phone'] = phone;
    if (patientId != null) queryParams['patient_id'] = patientId.toString();

    final uri = Uri.parse(ApiEndpoints.activeTracking).replace(
      queryParameters: queryParams.isNotEmpty ? queryParams : null,
    );
    final headers = await SessionTokenStore.authHeaders();
    final response = await ApiErrorHandler.safeGet(client, uri, headers: headers);
    final decoded = ApiErrorHandler.decodeResponse(response);

    if (response.statusCode == 200 && decoded['status'] == 'success') {
      if (decoded['tracking'] is Map<String, dynamic>) {
        return AmbulanceTrackingModel.fromJson(
          decoded['tracking'] as Map<String, dynamic>,
        );
      }
      return null;
    }

    throw ServerException(
      (decoded['error'] ?? decoded['message'] ?? 'تعذر تحميل التتبع المباشر حالياً')
          .toString(),
    );
  }
}
