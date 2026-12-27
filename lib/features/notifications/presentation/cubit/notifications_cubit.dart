import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/notifications_repository.dart';
import 'notifications_state.dart';

class NotificationsCubit extends Cubit<NotificationsState> {
  final NotificationsRepository repository;

  NotificationsCubit({required this.repository})
      : super(const NotificationsInitial());

  Future<void> loadNotifications({String? mrn, String? phone}) async {
    emit(const NotificationsLoading());
    final result = await repository.getNotifications(mrn: mrn, phone: phone);
    result.fold(
      (failure) => emit(NotificationsError(failure.message)),
      (items) => emit(NotificationsLoaded(notifications: items)),
    );
  }

  void setFilter(NotificationsFilter filter) {
    final current = state;
    if (current is NotificationsLoaded) {
      emit(current.copyWith(activeFilter: filter, clearFeedback: true));
    }
  }

  Future<void> markNotificationAsRead(int notificationId) async {
    final current = state;
    if (current is! NotificationsLoaded) return;

    final target = current.notifications.where((n) => n.id == notificationId);
    if (target.isNotEmpty && target.first.isRead) return;

    final updatedList = current.notifications.map((item) {
      if (item.id == notificationId) {
        return item.copyWith(isRead: true);
      }
      return item;
    }).toList();

    emit(current.copyWith(notifications: updatedList, clearFeedback: true));
    await repository.markRead(notificationId: notificationId);
  }

  Future<void> markAllAsRead({String? mrn}) async {
    final current = state;
    if (current is! NotificationsLoaded) return;

    emit(current.copyWith(isUpdating: true, clearFeedback: true));
    final result = await repository.markRead(markAllRead: true, mrn: mrn);

    result.fold(
      (failure) => emit(current.copyWith(
        isUpdating: false,
        feedbackMessage: failure.message,
      )),
      (data) {
        final updatedList =
            current.notifications.map((n) => n.copyWith(isRead: true)).toList();
        emit(current.copyWith(
          notifications: updatedList,
          isUpdating: false,
          feedbackMessage: (data['message'] ??
                  'تم تحديد جميع الإشعارات كمقروءة بنجاح')
              .toString(),
        ));
      },
    );
  }

  void clearFeedback() {
    final current = state;
    if (current is NotificationsLoaded) {
      emit(current.copyWith(clearFeedback: true));
    }
  }
}

