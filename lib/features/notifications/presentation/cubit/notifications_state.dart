import 'package:equatable/equatable.dart';
import '../../domain/entities/patient_notification_entity.dart';

enum NotificationsFilter {
  all,
  unread,
  appointmentsAndHomeCare,
  reportsAndPrescriptions,
  invoices,
}

abstract class NotificationsState extends Equatable {
  const NotificationsState();

  @override
  List<Object?> get props => [];
}

class NotificationsInitial extends NotificationsState {
  const NotificationsInitial();
}

class NotificationsLoading extends NotificationsState {
  const NotificationsLoading();
}

class NotificationsLoaded extends NotificationsState {
  final List<PatientNotificationEntity> notifications;
  final NotificationsFilter activeFilter;
  final bool isUpdating;
  final String? feedbackMessage;

  const NotificationsLoaded({
    required this.notifications,
    this.activeFilter = NotificationsFilter.all,
    this.isUpdating = false,
    this.feedbackMessage,
  });

  int get unreadCount => notifications.where((n) => !n.isRead).length;

  List<PatientNotificationEntity> get filteredNotifications {
    switch (activeFilter) {
      case NotificationsFilter.all:
        return notifications;
      case NotificationsFilter.unread:
        return notifications.where((n) => !n.isRead).toList();
      case NotificationsFilter.appointmentsAndHomeCare:
        return notifications
            .where((n) =>
                n.type == PatientNotificationType.appointment ||
                n.type == PatientNotificationType.homeCare)
            .toList();
      case NotificationsFilter.reportsAndPrescriptions:
        return notifications
            .where((n) =>
                n.type == PatientNotificationType.report ||
                n.type == PatientNotificationType.prescription)
            .toList();
      case NotificationsFilter.invoices:
        return notifications
            .where((n) => n.type == PatientNotificationType.invoice)
            .toList();
    }
  }

  NotificationsLoaded copyWith({
    List<PatientNotificationEntity>? notifications,
    NotificationsFilter? activeFilter,
    bool? isUpdating,
    String? feedbackMessage,
    bool clearFeedback = false,
  }) {
    return NotificationsLoaded(
      notifications: notifications ?? this.notifications,
      activeFilter: activeFilter ?? this.activeFilter,
      isUpdating: isUpdating ?? this.isUpdating,
      feedbackMessage:
          clearFeedback ? null : (feedbackMessage ?? this.feedbackMessage),
    );
  }

  @override
  List<Object?> get props => [
        notifications,
        activeFilter,
        isUpdating,
        feedbackMessage,
      ];
}

class NotificationsError extends NotificationsState {
  final String message;

  const NotificationsError(this.message);

  @override
  List<Object?> get props => [message];
}

