import 'package:flutter_test/flutter_test.dart';
import 'package:enaya_home_care/core/auth/role_permissions.dart';
import 'package:enaya_home_care/core/config/app_config.dart';
import 'package:enaya_home_care/features/auth/domain/entities/hospital_user_entity.dart';

void main() {
  group('RolePermissions RBAC Policy Tests', () {
    test('canSwitchRole matches AppConfig.isDev', () {
      expect(RolePermissions.canSwitchRole, AppConfig.isDev);
    });

    test('patient role only accesses patient portal', () {
      expect(RolePermissions.canViewPatientPortal(UserRole.patient), isTrue);
      expect(RolePermissions.canViewClinicalStaffTools(UserRole.patient), isFalse);
      expect(RolePermissions.canViewExecutiveKpis(UserRole.patient), isFalse);
      expect(RolePermissions.canViewDriverTrips(UserRole.patient), isFalse);
    });

    test('nurse role accesses clinical staff tools but not executive KPIs or driver trips', () {
      expect(RolePermissions.canViewClinicalStaffTools(UserRole.nurse), isTrue);
      expect(RolePermissions.canViewExecutiveKpis(UserRole.nurse), isFalse);
      expect(RolePermissions.canViewDriverTrips(UserRole.nurse), isFalse);
      expect(RolePermissions.canViewPatientPortal(UserRole.nurse), isFalse);
    });

    test('doctor role accesses clinical staff tools and executive KPIs', () {
      expect(RolePermissions.canViewClinicalStaffTools(UserRole.doctor), isTrue);
      expect(RolePermissions.canViewExecutiveKpis(UserRole.doctor), isTrue);
      expect(RolePermissions.canViewDriverTrips(UserRole.doctor), isFalse);
      expect(RolePermissions.canViewPatientPortal(UserRole.doctor), isFalse);
    });

    test('driver role only accesses driver trips', () {
      expect(RolePermissions.canViewDriverTrips(UserRole.driver), isTrue);
      expect(RolePermissions.canViewClinicalStaffTools(UserRole.driver), isFalse);
      expect(RolePermissions.canViewExecutiveKpis(UserRole.driver), isFalse);
      expect(RolePermissions.canViewPatientPortal(UserRole.driver), isFalse);
    });

    test('physio and caregiver roles enforce Scope of Practice governance', () {
      expect(RolePermissions.canViewClinicalStaffTools(UserRole.physio), isTrue);
      expect(RolePermissions.canViewExecutiveKpis(UserRole.physio), isFalse);
      expect(RolePermissions.canViewCaregiverShifts(UserRole.caregiver), isTrue);
      expect(RolePermissions.canViewClinicalStaffTools(UserRole.caregiver), isFalse);
    });
  });
}

