import 'package:equatable/equatable.dart';
import '../../domain/entities/vaccination_entity.dart';

enum VaccinationFilter { all, completed, upcoming }

abstract class VaccinationsState extends Equatable {
  const VaccinationsState();

  @override
  List<Object?> get props => [];
}

class VaccinationsInitial extends VaccinationsState {}

class VaccinationsLoading extends VaccinationsState {}

class VaccinationsLoaded extends VaccinationsState {
  final List<VaccinationEntity> allVaccinations;
  final VaccinationFilter activeFilter;
  final bool isScheduling;
  final String? feedbackMessage;

  const VaccinationsLoaded({
    required this.allVaccinations,
    this.activeFilter = VaccinationFilter.all,
    this.isScheduling = false,
    this.feedbackMessage,
  });

  VaccinationEntity? get nextUpcomingVaccination {
    for (final v in allVaccinations) {
      if (v.isUpcoming) return v;
    }
    return null;
  }

  List<VaccinationEntity> get filteredVaccinations {
    return switch (activeFilter) {
      VaccinationFilter.all => allVaccinations,
      VaccinationFilter.completed =>
        allVaccinations.where((v) => v.state == VaccinationState.completed).toList(),
      VaccinationFilter.upcoming =>
        allVaccinations.where((v) => v.isUpcoming).toList(),
    };
  }

  VaccinationsLoaded copyWith({
    List<VaccinationEntity>? allVaccinations,
    VaccinationFilter? activeFilter,
    bool? isScheduling,
    String? feedbackMessage,
    bool clearFeedbackMessage = false,
  }) {
    return VaccinationsLoaded(
      allVaccinations: allVaccinations ?? this.allVaccinations,
      activeFilter: activeFilter ?? this.activeFilter,
      isScheduling: isScheduling ?? this.isScheduling,
      feedbackMessage: clearFeedbackMessage ? null : (feedbackMessage ?? this.feedbackMessage),
    );
  }

  @override
  List<Object?> get props => [
        allVaccinations,
        activeFilter,
        isScheduling,
        feedbackMessage,
      ];
}

class VaccinationsError extends VaccinationsState {
  final String message;

  const VaccinationsError(this.message);

  @override
  List<Object?> get props => [message];
}

