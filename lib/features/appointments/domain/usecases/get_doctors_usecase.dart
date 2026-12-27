import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/doctor_entity.dart';
import '../repositories/appointment_repository.dart';

class GetDoctorsUseCase {
  final AppointmentRepository repository;

  GetDoctorsUseCase(this.repository);

  Future<Either<Failure, List<DoctorEntity>>> call() {
    return repository.getDoctors();
  }
}
