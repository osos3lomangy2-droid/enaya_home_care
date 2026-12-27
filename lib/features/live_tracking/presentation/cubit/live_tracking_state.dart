import 'package:equatable/equatable.dart';
import '../../domain/entities/ambulance_tracking_entity.dart';

abstract class LiveTrackingState extends Equatable {
  const LiveTrackingState();

  @override
  List<Object?> get props => [];
}

class LiveTrackingInitial extends LiveTrackingState {
  const LiveTrackingInitial();
}

class LiveTrackingLoading extends LiveTrackingState {
  const LiveTrackingLoading();
}

class LiveTrackingLoaded extends LiveTrackingState {
  final AmbulanceTrackingEntity? tracking;

  const LiveTrackingLoaded({this.tracking});

  @override
  List<Object?> get props => [tracking];
}

class LiveTrackingError extends LiveTrackingState {
  final String message;

  const LiveTrackingError({required this.message});

  @override
  List<Object?> get props => [message];
}
