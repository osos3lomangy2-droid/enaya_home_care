import 'package:equatable/equatable.dart';
import '../../domain/entities/clinical_kpi_entity.dart';

abstract class ClinicalKpisState extends Equatable {
  const ClinicalKpisState();

  @override
  List<Object?> get props => [];
}

class ClinicalKpisInitial extends ClinicalKpisState {
  const ClinicalKpisInitial();
}

class ClinicalKpisLoading extends ClinicalKpisState {
  const ClinicalKpisLoading();
}

class ClinicalKpisLoaded extends ClinicalKpisState {
  final List<ClinicalKpiEntity> kpis;

  const ClinicalKpisLoaded({required this.kpis});

  @override
  List<Object?> get props => [kpis];
}

class ClinicalKpiPublishedSuccess extends ClinicalKpisState {
  final ClinicalKpiEntity kpi;
  final List<ClinicalKpiEntity> kpis;

  const ClinicalKpiPublishedSuccess({
    required this.kpi,
    required this.kpis,
  });

  @override
  List<Object?> get props => [kpi, kpis];
}

class ClinicalKpisError extends ClinicalKpisState {
  final String message;

  const ClinicalKpisError(this.message);

  @override
  List<Object?> get props => [message];
}

