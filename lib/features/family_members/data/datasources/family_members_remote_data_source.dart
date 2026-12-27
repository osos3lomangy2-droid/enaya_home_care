import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_error_handler.dart';
import '../../../../core/network/session_token_store.dart';
import '../models/family_member_model.dart';

abstract class FamilyMembersRemoteDataSource {
  Future<List<FamilyMemberModel>> getFamilyMembers({
    int? patientId,
    String? phone,
    String? mrn,
  });

  Future<FamilyMemberModel> addFamilyMember({
    required int patientId,
    required String name,
    required String relationship,
    required String nationalIdIqama,
    required String birthDate,
    required String gender,
    String bloodType = 'O+',
    String chronicConditions = '',
  });
}

class FamilyMembersRemoteDataSourceImpl implements FamilyMembersRemoteDataSource {
  final http.Client client;

  FamilyMembersRemoteDataSourceImpl({required this.client});

  @override
  Future<List<FamilyMemberModel>> getFamilyMembers({
    int? patientId,
    String? phone,
    String? mrn,
  }) async {
    final queryParams = <String, String>{};
    if (patientId != null) queryParams['patient_id'] = patientId.toString();
    if (phone != null && phone.isNotEmpty) queryParams['phone'] = phone;
    if (mrn != null && mrn.isNotEmpty) queryParams['mrn'] = mrn;

    final uri = Uri.parse(ApiEndpoints.familyMembers).replace(
      queryParameters: queryParams.isNotEmpty ? queryParams : null,
    );
    final headers = await SessionTokenStore.authHeaders();
    final response = await ApiErrorHandler.safeGet(client, uri, headers: headers);
    final data = ApiErrorHandler.decodeResponse(response);

    if (response.statusCode == 200 &&
        data['status'] == 'success' &&
        data['members'] is List) {
      return (data['members'] as List)
          .whereType<Map<String, dynamic>>()
          .map(FamilyMemberModel.fromJson)
          .toList();
    }

    throw ServerException(
      (data['error'] ?? data['message'] ?? 'تعذر تحميل ملفات أفراد العائلة')
          .toString(),
    );
  }

  @override
  Future<FamilyMemberModel> addFamilyMember({
    required int patientId,
    required String name,
    required String relationship,
    required String nationalIdIqama,
    required String birthDate,
    required String gender,
    String bloodType = 'O+',
    String chronicConditions = '',
  }) async {
    final headers = await SessionTokenStore.authHeaders();
    final response = await ApiErrorHandler.safePost(
      client,
      Uri.parse(ApiEndpoints.familyMembers),
      headers: headers,
      body: jsonEncode({
        'patient_id': patientId,
        'name': name,
        'relationship': relationship,
        'national_id_iqama': nationalIdIqama,
        'birth_date': birthDate,
        'gender': gender,
        'blood_type': bloodType,
        'chronic_conditions': chronicConditions,
      }),
    );

    final data = ApiErrorHandler.decodeResponse(response);
    if (response.statusCode == 200 &&
        data['status'] == 'success' &&
        data['member'] is Map<String, dynamic>) {
      return FamilyMemberModel.fromJson(Map<String, dynamic>.from(data['member']));
    }

    throw ServerException(
      (data['error'] ?? data['message'] ?? 'تعذر إضافة فرد العائلة حالياً')
          .toString(),
    );
  }
}

