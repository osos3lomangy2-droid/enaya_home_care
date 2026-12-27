import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/patient_notification_entity.dart';

abstract class NotificationsRepository {
  Future<Either<Failure, List<PatientNotificationEntity>>> getNotifications({
    String? mrn,
    String? phone,
  });

  Future<Either<Failure, Map<String, dynamic>>> markRead({
    int? notificationId,
    bool markAllRead = false,
    String? mrn,
  });
}

