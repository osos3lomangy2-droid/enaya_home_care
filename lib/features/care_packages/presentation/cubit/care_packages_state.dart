import 'package:equatable/equatable.dart';
import '../../domain/entities/care_package_entity.dart';
import '../../domain/entities/patient_package_entity.dart';

enum CarePackageTab { active, previous, catalog }

abstract class CarePackagesState extends Equatable {
  const CarePackagesState();

  @override
  List<Object?> get props => [];
}

class CarePackagesInitial extends CarePackagesState {}

class CarePackagesLoading extends CarePackagesState {}

class CarePackagesLoaded extends CarePackagesState {
  final List<PatientPackageEntity> patientPackages;
  final List<CarePackageEntity> catalog;
  final CarePackageTab activeTab;
  final bool isBooking;
  final String? feedbackMessage;

  const CarePackagesLoaded({
    required this.patientPackages,
    required this.catalog,
    this.activeTab = CarePackageTab.active,
    this.isBooking = false,
    this.feedbackMessage,
  });

  List<PatientPackageEntity> get activePackages => patientPackages
      .where((p) => p.state == PatientPackageState.active)
      .toList();

  List<PatientPackageEntity> get previousPackages => patientPackages
      .where((p) => p.state != PatientPackageState.active)
      .toList();

  CarePackagesLoaded copyWith({
    List<PatientPackageEntity>? patientPackages,
    List<CarePackageEntity>? catalog,
    CarePackageTab? activeTab,
    bool? isBooking,
    String? feedbackMessage,
    bool clearFeedbackMessage = false,
  }) {
    return CarePackagesLoaded(
      patientPackages: patientPackages ?? this.patientPackages,
      catalog: catalog ?? this.catalog,
      activeTab: activeTab ?? this.activeTab,
      isBooking: isBooking ?? this.isBooking,
      feedbackMessage: clearFeedbackMessage ? null : (feedbackMessage ?? this.feedbackMessage),
    );
  }

  @override
  List<Object?> get props => [
        patientPackages,
        catalog,
        activeTab,
        isBooking,
        feedbackMessage,
      ];
}

class CarePackagesError extends CarePackagesState {
  final String message;

  const CarePackagesError(this.message);

  @override
  List<Object?> get props => [message];
}

