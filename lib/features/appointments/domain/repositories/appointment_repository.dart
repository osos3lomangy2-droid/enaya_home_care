import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/appointment_entity.dart';
import '../entities/doctor_entity.dart';

abstract class AppointmentRepository {
  Future<Either<Failure, List<DoctorEntity>>> getDoctors();

  Future<Either<Failure, List<AppointmentEntity>>> getAppointments(int patientId);

  Future<Either<Failure, bool>> bookAppointment({
    required int patientId,
    required int doctorId,
    required String appointmentDate,
    String? symptoms,
    String? consultationType,
  });
}
