import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../repositories/appointment_repository.dart';

class BookAppointmentParams {
  final int patientId;
  final int doctorId;
  final String appointmentDate;
  final String? symptoms;
  final String? consultationType;

  BookAppointmentParams({
    required this.patientId,
    required this.doctorId,
    required this.appointmentDate,
    this.symptoms,
    this.consultationType,
  });
}

class BookAppointmentUseCase {
  final AppointmentRepository repository;

  BookAppointmentUseCase(this.repository);

  Future<Either<Failure, bool>> call(BookAppointmentParams params) {
    if (params.patientId <= 0) {
      return Future.value(const Left(ValidationFailure('معرف المريض غير صالح')));
    }
    if (params.doctorId <= 0) {
      return Future.value(const Left(ValidationFailure('يرجى اختيار الطبيب')));
    }
    if (params.appointmentDate.isEmpty) {
      return Future.value(const Left(ValidationFailure('يرجى تحديد موعد الكشف')));
    }

    return repository.bookAppointment(
      patientId: params.patientId,
      doctorId: params.doctorId,
      appointmentDate: params.appointmentDate,
      symptoms: params.symptoms,
      consultationType: params.consultationType,
    );
  }
}
