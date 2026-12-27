import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_error_handler.dart';
import '../../../../core/network/session_token_store.dart';
import '../models/patient_notification_model.dart';

abstract class NotificationsRemoteDataSource {
  Future<List<PatientNotificationModel>> getNotifications({
    String? mrn,
    String? phone,
  });

  Future<Map<String, dynamic>> markRead({
    int? notificationId,
    bool markAllRead = false,
    String? mrn,
  });
}

class NotificationsRemoteDataSourceImpl implements NotificationsRemoteDataSource {
  final http.Client client;

  NotificationsRemoteDataSourceImpl({required this.client});

  @override
  Future<List<PatientNotificationModel>> getNotifications({
    String? mrn,
    String? phone,
  }) async {
    final queryParams = <String, String>{};
    if (mrn != null && mrn.isNotEmpty) queryParams['mrn'] = mrn;
    if (phone != null && phone.isNotEmpty) queryParams['phone'] = phone;

    final uri = Uri.parse(ApiEndpoints.notifications).replace(
      queryParameters: queryParams.isNotEmpty ? queryParams : null,
    );
    final headers = await SessionTokenStore.authHeaders();
    final response = await ApiErrorHandler.safeGet(client, uri, headers: headers);
    final decoded = ApiErrorHandler.decodeResponse(response);

    if (decoded['status'] == 'success') {
      return (decoded['notifications'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(PatientNotificationModel.fromJson)
          .toList();
    }
    return const [];
  }

  @override
  Future<Map<String, dynamic>> markRead({
    int? notificationId,
    bool markAllRead = false,
    String? mrn,
  }) async {
    final headers = await SessionTokenStore.authHeaders();
    final response = await ApiErrorHandler.safePost(
      client,
      Uri.parse(ApiEndpoints.notificationMarkRead),
      headers: headers,
      body: jsonEncode({
        'notification_id': ?notificationId,
        'mark_all_read': markAllRead,
        if (mrn != null && mrn.isNotEmpty) 'mrn': mrn,
      }),
    );

    final decoded = ApiErrorHandler.decodeResponse(response);
    if (response.statusCode == 200 && decoded['status'] == 'success') {
      return decoded;
    }

    throw ServerException(
      (decoded['error'] ?? decoded['message'] ?? 'تعذر تحديث حالة الإشعار')
          .toString(),
    );
  }
}
