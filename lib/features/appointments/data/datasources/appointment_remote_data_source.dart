import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_endpoints.dart';
import '../models/appointment_model.dart';
import '../models/doctor_model.dart';

abstract class AppointmentRemoteDataSource {
  Future<List<DoctorModel>> getDoctors();

  Future<List<AppointmentModel>> getAppointments(int patientId);

  Future<bool> bookAppointment({
    required int patientId,
    required int doctorId,
    required String appointmentDate,
    String? symptoms,
    String? consultationType,
  });
}

class AppointmentRemoteDataSourceImpl implements AppointmentRemoteDataSource {
  final http.Client client;

  AppointmentRemoteDataSourceImpl({required this.client});

  @override
  Future<List<DoctorModel>> getDoctors() async {
    try {
      final response = await client.get(Uri.parse(ApiEndpoints.doctors));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['status'] == 'success') {
          final list = data['doctors'] as List;
          return list.map((json) => DoctorModel.fromJson(json)).toList();
        }
        throw ServerException(data['message'] ?? 'تعذر جلب قائمة الأطباء');
      }
      debugPrint('AppointmentRemoteDataSource.getDoctors failed: ${response.statusCode}');
      throw ServerException('تعذر تحميل قائمة الأطباء المتاحة، يرجى المحاولة مرة أخرى');
    } catch (e) {
      if (e is ServerException) rethrow;
      debugPrint('AppointmentRemoteDataSource.getDoctors exception: $e');
      throw NetworkException('تعذر الاتصال بالخادم، يرجى التحقق من الشبكة');
    }
  }

  @override
  Future<List<AppointmentModel>> getAppointments(int patientId) async {
    try {
      final response = await client.get(
        Uri.parse('${ApiEndpoints.appointments}?patient_id=$patientId'),
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['status'] == 'success') {
          final list = data['appointments'] as List;
          return list.map((json) => AppointmentModel.fromJson(json)).toList();
        }
        throw ServerException(data['message'] ?? 'تعذر جلب المواعيد');
      }
      debugPrint('AppointmentRemoteDataSource.getAppointments failed: ${response.statusCode}');
      throw ServerException('تعذر تحميل مواعيدك الطبية، يرجى المحاولة مرة أخرى');
    } catch (e) {
      if (e is ServerException) rethrow;
      debugPrint('AppointmentRemoteDataSource.getAppointments exception: $e');
      throw NetworkException('تعذر الاتصال بالخادم، يرجى التحقق من الشبكة');
    }
  }

  @override
  Future<bool> bookAppointment({
    required int patientId,
    required int doctorId,
    required String appointmentDate,
    String? symptoms,
    String? consultationType,
  }) async {
    try {
      final response = await client.post(
        Uri.parse(ApiEndpoints.appointments),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'patient_id': patientId,
          'doctor_id': doctorId,
          'appointment_date': appointmentDate,
          'symptoms': symptoms ?? '',
          'consultation_type': consultationType ?? 'first_visit',
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['status'] == 'success';
      }
      debugPrint('AppointmentRemoteDataSource.bookAppointment failed: ${response.statusCode}');
      throw ServerException('تعذر إتمام حجز الموعد حالياً، يرجى المحاولة مرة أخرى');
    } catch (e) {
      if (e is ServerException) rethrow;
      debugPrint('AppointmentRemoteDataSource.bookAppointment exception: $e');
      throw NetworkException('تعذر الاتصال بالخادم، يرجى التحقق من الشبكة');
    }
  }
}
