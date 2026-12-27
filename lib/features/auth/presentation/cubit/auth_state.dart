import 'package:equatable/equatable.dart';
import '../../domain/entities/hospital_user_entity.dart';
import '../../domain/entities/patient_entity.dart';

abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}

class AuthSuccess extends AuthState {
  final HospitalUserEntity user;

  const AuthSuccess(this.user);

  /// Backward compatibility getter for existing screens
  PatientEntity get patient => user.toPatientEntity();

  @override
  List<Object?> get props => [user];
}

class AuthError extends AuthState {
  final String message;

  const AuthError(this.message);

  @override
  List<Object?> get props => [message];
}
