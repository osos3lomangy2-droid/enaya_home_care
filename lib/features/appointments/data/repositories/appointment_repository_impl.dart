import 'package:dartz/dartz.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/appointment_entity.dart';
import '../../domain/entities/doctor_entity.dart';
import '../../domain/repositories/appointment_repository.dart';
import '../datasources/appointment_remote_data_source.dart';

class AppointmentRepositoryImpl implements AppointmentRepository {
  final AppointmentRemoteDataSource remoteDataSource;

  AppointmentRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<DoctorEntity>>> getDoctors() async {
    try {
      final doctors = await remoteDataSource.getDoctors();
      return Right(doctors);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('حدث خطأ أثناء جلب الأطباء: $e'));
    }
  }

  @override
  Future<Either<Failure, List<AppointmentEntity>>> getAppointments(int patientId) async {
    try {
      final appointments = await remoteDataSource.getAppointments(patientId);
      return Right(appointments);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('حدث خطأ أثناء جلب المواعيد: $e'));
    }
  }

  @override
  Future<Either<Failure, bool>> bookAppointment({
    required int patientId,
    required int doctorId,
    required String appointmentDate,
    String? symptoms,
    String? consultationType,
  }) async {
    try {
      final success = await remoteDataSource.bookAppointment(
        patientId: patientId,
        doctorId: doctorId,
        appointmentDate: appointmentDate,
        symptoms: symptoms,
        consultationType: consultationType,
      );
      return Right(success);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('حدث خطأ أثناء حجز الموعد: $e'));
    }
  }
}
