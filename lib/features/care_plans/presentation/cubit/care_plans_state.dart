import 'package:equatable/equatable.dart';
import '../../domain/entities/care_plan_entity.dart';

abstract class CarePlansState extends Equatable {
  const CarePlansState();

  @override
  List<Object?> get props => [];
}

class CarePlansInitial extends CarePlansState {
  const CarePlansInitial();
}

class CarePlansLoading extends CarePlansState {
  const CarePlansLoading();
}

class CarePlansLoaded extends CarePlansState {
  final CarePlanEntity? carePlan;

  const CarePlansLoaded({required this.carePlan});

  @override
  List<Object?> get props => [carePlan];
}

class CarePlansError extends CarePlansState {
  final String message;

  const CarePlansError(this.message);

  @override
  List<Object?> get props => [message];
}

