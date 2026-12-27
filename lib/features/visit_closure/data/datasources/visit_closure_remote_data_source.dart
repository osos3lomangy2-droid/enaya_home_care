import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_error_handler.dart';
import '../../../../core/network/session_token_store.dart';
import '../../domain/entities/visit_closure_entity.dart';
import '../models/visit_closure_model.dart';

abstract class VisitClosureRemoteDataSource {
  Future<List<VisitClosureModel>> getPendingClosures({
    String? mrn,
    String? phone,
  });

  Future<Map<String, dynamic>> closeAndSignVisit({
    required int visitId,
    required String signatureBase64,
    required String signedByName,
    required int satisfactionRating,
    required String patientFeedback,
    required String consumablesUsed,
    String sessionOutcome = 'completed_ok',
    String outcomeReason = '',
    String paymentMethod = 'cash',
    String posRrn = '',
    String clinicalNotes = '',
  });

  Future<Map<String, dynamic>> scheduleNextSession({
    required int visitId,
    required String scheduledAt,
    String notes = '',
  });
}

class VisitClosureRemoteDataSourceImpl implements VisitClosureRemoteDataSource {
  final http.Client client;

  VisitClosureRemoteDataSourceImpl({required this.client});

  @override
  Future<List<VisitClosureModel>> getPendingClosures({
    String? mrn,
    String? phone,
  }) async {
    final queryParams = <String, String>{'state': 'active'};
    if (mrn != null && mrn.isNotEmpty) queryParams['mrn'] = mrn;
    if (phone != null && phone.isNotEmpty) queryParams['phone'] = phone;

    final uri = Uri.parse(ApiEndpoints.homeCareVisits).replace(
      queryParameters: queryParams,
    );
    final headers = await SessionTokenStore.authHeaders();
    final response = await ApiErrorHandler.safeGet(
      client,
      uri,
      headers: headers,
      timeout: const Duration(seconds: 8),
    );
    final decoded = ApiErrorHandler.decodeResponse(response);
    if (response.statusCode == 200 &&
        (decoded['ok'] == true || decoded['status'] == 'success')) {
      final rawList = (decoded['visits'] ?? decoded['closures'] ?? []) as List<dynamic>;
      return rawList.whereType<Map<String, dynamic>>().map((v) {
        final rawState = (v['state'] ?? '').toString();
        final isCompleted = rawState == 'completed' || rawState == 'completed_signed';
        return VisitClosureModel(
          id: (v['id'] is int) ? v['id'] as int : int.tryParse('${v['id']}') ?? 0,
          name: (v['ref'] ?? v['name'] ?? '').toString(),
          patientId: (v['patient_id'] is int)
              ? v['patient_id'] as int
              : int.tryParse('${v['patient_id']}') ?? 0,
          patientName: (v['patient_name'] ?? '').toString(),
          patientMrn: (v['patient_mrn'] ?? v['mrn'] ?? '').toString(),
          practitionerName: (v['staff_name'] ?? v['practitioner_name'] ?? '').toString(),
          serviceType: (v['service_name'] ?? v['service_type'] ?? '').toString(),
          visitDate: (v['scheduled_at'] ?? v['visit_date'] ?? '').toString(),
          consumablesUsed: (v['consumables_used'] ?? '').toString(),
          clinicalNotes: (v['clinical_notes'] ?? '').toString(),
          signedByName: (v['signed_by_name'] ?? '').toString(),
          signatureDate: (v['signature_date'] ?? '').toString(),
          satisfactionRating: (v['rating'] is int)
              ? v['rating'] as int
              : int.tryParse('${v['rating'] ?? 5}') ?? 5,
          patientFeedback: (v['patient_feedback'] ?? '').toString(),
          state: isCompleted
              ? VisitClosureState.completedSigned
              : VisitClosureState.pendingSignature,
          receiptCode: (v['receipt_code'] ?? v['ref'] ?? '').toString(),
        );
      }).toList();
    }
    throw ServerException(
      (decoded['error'] ?? decoded['message'] ?? 'تعذر تحميل الزيارات بانتظار الإغلاق')
          .toString(),
    );
  }

  @override
  Future<Map<String, dynamic>> closeAndSignVisit({
    required int visitId,
    required String signatureBase64,
    required String signedByName,
    required int satisfactionRating,
    required String patientFeedback,
    required String consumablesUsed,
    String sessionOutcome = 'completed_ok',
    String outcomeReason = '',
    String paymentMethod = 'cash',
    String posRrn = '',
    String clinicalNotes = '',
  }) async {
    final headers = await SessionTokenStore.authHeaders();
    final combinedNotes = [
      if (clinicalNotes.trim().isNotEmpty) clinicalNotes.trim(),
      if (consumablesUsed.trim().isNotEmpty) 'المستهلكات: ${consumablesUsed.trim()}',
      if (signedByName.trim().isNotEmpty) 'توقيع المستلم: ${signedByName.trim()}',
      if (patientFeedback.trim().isNotEmpty) 'ملاحظة المريض: ${patientFeedback.trim()}',
    ].join('\n');

    final response = await ApiErrorHandler.safePost(
      client,
      Uri.parse(ApiEndpoints.homeCareVisitOutcome),
      headers: headers,
      body: jsonEncode({
        'visit_id': visitId,
        'session_outcome': sessionOutcome,
        'outcome_reason': outcomeReason,
        'payment_method': paymentMethod,
        'pos_rrn': posRrn,
        'clinical_notes': combinedNotes,
        'signed_by_name': signedByName,
        'satisfaction_rating': satisfactionRating,
        'patient_feedback': patientFeedback,
        'consumables_used': consumablesUsed,
        if (signatureBase64.isNotEmpty) 'signature_base64': signatureBase64,
      }),
      timeout: const Duration(seconds: 10),
    );

    final decoded = ApiErrorHandler.decodeResponse(response);
    if (response.statusCode >= 200 &&
        response.statusCode < 300 &&
        (decoded['ok'] == true || decoded['status'] == 'success')) {
      return {
        ...decoded,
        'status': 'success',
        'message': sessionOutcome == 'completed_ok'
            ? 'تم توثيق التوقيع وإغلاق الزيارة الميدانية بنجاح'
            : 'تم تسجيل حالة عدم التنفيذ وتحديث سجل التشغيل',
        'visit_id': decoded['visit_id'] ?? visitId,
        'name': decoded['visit_ref'] ?? decoded['name'] ?? 'HCV-$visitId',
        'state': decoded['state'] ?? 'completed',
        'receipt_code': decoded['visit_ref'] ?? decoded['receipt_code'] ?? 'HCV-$visitId',
      };
    }

    throw ServerException(
      (decoded['error'] ?? decoded['message'] ?? 'تعذر إغلاق الزيارة وتوثيق التوقيع')
          .toString(),
    );
  }

  @override
  Future<Map<String, dynamic>> scheduleNextSession({
    required int visitId,
    required String scheduledAt,
    String notes = '',
  }) async {
    final headers = await SessionTokenStore.authHeaders();
    final response = await ApiErrorHandler.safePost(
      client,
      Uri.parse(ApiEndpoints.homeCareVisitScheduleNext),
      headers: headers,
      body: jsonEncode({
        'visit_id': visitId,
        'scheduled_at': scheduledAt,
        'notes': notes,
      }),
      timeout: const Duration(seconds: 10),
    );

    final decoded = ApiErrorHandler.decodeResponse(response);
    if (response.statusCode >= 200 &&
        response.statusCode < 300 &&
        decoded['ok'] == true) {
      return decoded;
    }
    throw ServerException(
      (decoded['error'] ?? decoded['message'] ?? 'تعذر جدولة الجلسة القادمة')
          .toString(),
    );
  }
}
