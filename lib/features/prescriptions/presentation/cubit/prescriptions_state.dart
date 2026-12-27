import 'package:equatable/equatable.dart';
import '../../domain/entities/prescription_entity.dart';

enum PrescriptionFilter { all, active, dispensed, previous }

abstract class PrescriptionsState extends Equatable {
  const PrescriptionsState();

  @override
  List<Object?> get props => [];
}

class PrescriptionsInitial extends PrescriptionsState {}

class PrescriptionsLoading extends PrescriptionsState {}

class PrescriptionsLoaded extends PrescriptionsState {
  final List<PrescriptionEntity> allPrescriptions;
  final PrescriptionFilter activeFilter;
  final int? requestingLineId;
  final String? feedbackMessage;

  const PrescriptionsLoaded({
    required this.allPrescriptions,
    this.activeFilter = PrescriptionFilter.all,
    this.requestingLineId,
    this.feedbackMessage,
  });

  List<PrescriptionEntity> get filteredPrescriptions {
    return switch (activeFilter) {
      PrescriptionFilter.all => allPrescriptions,
      PrescriptionFilter.active =>
        allPrescriptions.where((p) => p.state == PrescriptionStatus.active).toList(),
      PrescriptionFilter.dispensed =>
        allPrescriptions.where((p) => p.state == PrescriptionStatus.dispensed).toList(),
      PrescriptionFilter.previous => allPrescriptions
          .where((p) =>
              p.state == PrescriptionStatus.completed ||
              p.state == PrescriptionStatus.cancelled)
          .toList(),
    };
  }

  PrescriptionsLoaded copyWith({
    List<PrescriptionEntity>? allPrescriptions,
    PrescriptionFilter? activeFilter,
    int? requestingLineId,
    bool clearRequestingLineId = false,
    String? feedbackMessage,
    bool clearFeedbackMessage = false,
  }) {
    return PrescriptionsLoaded(
      allPrescriptions: allPrescriptions ?? this.allPrescriptions,
      activeFilter: activeFilter ?? this.activeFilter,
      requestingLineId: clearRequestingLineId ? null : (requestingLineId ?? this.requestingLineId),
      feedbackMessage: clearFeedbackMessage ? null : (feedbackMessage ?? this.feedbackMessage),
    );
  }

  @override
  List<Object?> get props => [
        allPrescriptions,
        activeFilter,
        requestingLineId,
        feedbackMessage,
      ];
}

class PrescriptionsError extends PrescriptionsState {
  final String message;

  const PrescriptionsError(this.message);

  @override
  List<Object?> get props => [message];
}

