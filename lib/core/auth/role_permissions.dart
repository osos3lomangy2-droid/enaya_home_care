import '../config/app_config.dart';
import '../../features/auth/domain/entities/hospital_user_entity.dart';

/// Central Role-Based Authorization (RBAC) policy for the mobile app.
class RolePermissions {
  static bool get canSwitchRole => AppConfig.isDev;

  static bool canViewClinicalStaffTools(UserRole role) =>
      role == UserRole.doctor || role == UserRole.nurse || role == UserRole.physio;

  static bool canViewCaregiverShifts(UserRole role) =>
      role == UserRole.caregiver;

  static bool canViewExecutiveKpis(UserRole role) =>
      role == UserRole.doctor;

  static bool canViewDriverTrips(UserRole role) =>
      role == UserRole.driver;

  static bool canViewPatientPortal(UserRole role) =>
      role == UserRole.patient;
}

