import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/patient_notification_entity.dart';
import '../../domain/repositories/notifications_repository.dart';
import '../datasources/notifications_remote_data_source.dart';

class NotificationsRepositoryImpl implements NotificationsRepository {
  final NotificationsRemoteDataSource remoteDataSource;

  NotificationsRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<PatientNotificationEntity>>> getNotifications({
    String? mrn,
    String? phone,
  }) async {
    try {
      final result = await remoteDataSource.getNotifications(
        mrn: mrn,
        phone: phone,
      );
      return Right(result);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> markRead({
    int? notificationId,
    bool markAllRead = false,
    String? mrn,
  }) async {
    try {
      final result = await remoteDataSource.markRead(
        notificationId: notificationId,
        markAllRead: markAllRead,
        mrn: mrn,
      );
      return Right(result);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}

