import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/auth/role_permissions.dart';
import '../../../../core/design_system/app_colors.dart';
import '../../../../core/design_system/app_spacing.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/theme/app_settings_cubit.dart';
import '../../../auth/domain/entities/hospital_user_entity.dart';
import '../../../auth/domain/entities/patient_entity.dart';
import '../../../family_members/domain/entities/family_member_entity.dart';
import '../../../family_members/presentation/cubit/family_members_cubit.dart';
import '../../../family_members/presentation/cubit/family_members_state.dart';
import '../../../home_care/domain/models/family_member_model.dart';
import '../cubit/dashboard_cubit.dart';
import '../widgets/side_nav_bar.dart';
import '../views/overview_tab_view.dart';
import '../views/doctor/doctor_overview_tab_view.dart';
import '../views/doctor/doctor_appointments_tab_view.dart';
import '../views/doctor/doctor_profile_tab_view.dart';
import '../views/nurse/nurse_overview_tab_view.dart';
import '../views/nurse/nurse_vitals_tab_view.dart';
import '../views/nurse/nurse_profile_tab_view.dart';
import '../views/driver/driver_profile_tab_view.dart';
import '../views/field/physio_overview_tab_view.dart';
import '../views/field/caregiver_overview_tab_view.dart';
import '../views/my_health_tab_view.dart';
import '../views/my_account_tab_view.dart';
import '../../../home_care/presentation/views/home_care_catalog_screen.dart';
import '../widgets/enaya_floating_glass_nav_bar.dart';
import '../../../home_care/presentation/views/field/driver_field_trips_view.dart';

class DashboardScreen extends StatelessWidget {
  final PatientEntity? patient;
  final HospitalUserEntity? user;

  const DashboardScreen({
    super.key,
    this.patient,
    this.user,
  }) : assert(patient != null || user != null, 'Either patient or user must be provided');

  HospitalUserEntity get activeUser {
    if (user != null) return user!;
    return HospitalUserEntity(
      id: patient!.id,
      name: patient!.name,
      phone: patient!.phone,
      role: UserRole.patient,
      mrn: patient!.mrn,
      gender: patient!.gender,
      age: patient!.age,
      bloodGroup: patient!.bloodGroup,
      isAdmitted: patient!.isAdmitted,
      bedName: patient!.bedName,
    );
  }

  PatientEntity get activePatient => patient ?? activeUser.toPatientEntity();

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<DashboardCubit>()),
        BlocProvider(create: (_) => sl<FamilyMembersCubit>()),
      ],
      child: _DashboardView(
        user: activeUser,
        patient: activePatient,
      ),
    );
  }
}

class _DashboardView extends StatefulWidget {
  final HospitalUserEntity user;
  final PatientEntity patient;

  const _DashboardView({
    required this.user,
    required this.patient,
  });

  @override
  State<_DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends State<_DashboardView> {
  late HospitalUserEntity _currentUser;
  late List<FamilyMember> _familyMembers;
  late List<CaregiverAccess> _caregivers;
  String _selectedFamilyId = 'self';
  DateTime? _lastBackPressAt;

  @override
  void initState() {
    super.initState();
    _currentUser = widget.user;
    _initFamilyState();
  }

  void _initFamilyState() {
    _familyMembers = [
      FamilyMember(
        id: 'self',
        name: widget.patient.name,
        relationship: 'self',
        relationshipLabel: 'ملفي الشخصي',
        age: widget.patient.age > 0 ? widget.patient.age : 35,
        gender: widget.patient.gender.isNotEmpty ? widget.patient.gender : 'male',
        mrn: widget.patient.mrn,
      ),
    ];
    _caregivers = <CaregiverAccess>[];
  }

  void _syncFamilyFromOdoo(List<FamilyMemberEntity> entities) {
    final selfMember = FamilyMember(
      id: 'self',
      name: widget.patient.name,
      relationship: 'self',
      relationshipLabel: 'ملفي الشخصي',
      age: widget.patient.age > 0 ? widget.patient.age : 35,
      gender: widget.patient.gender.isNotEmpty ? widget.patient.gender : 'male',
      mrn: widget.patient.mrn,
    );
    final synced = entities.map((e) {
      final birthYear = int.tryParse(e.birthDate.split('-').first);
      final computedAge = birthYear != null ? (DateTime.now().year - birthYear).clamp(1, 120) : 30;
      return FamilyMember(
        id: 'odoo_${e.id}',
        patientId: e.patientId > 0 ? e.patientId : null,
        name: e.name,
        relationship: e.relationship.name,
        relationshipLabel: e.relationshipLabel,
        age: computedAge,
        gender: e.gender,
        nationalId: e.nationalIdIqama,
        chronicDiseases: e.chronicConditions,
        mrn: e.patientMrn,
      );
    }).toList();

    setState(() {
      _familyMembers = [selfMember, ...synced];
      if (!_familyMembers.any((m) => m.id == _selectedFamilyId)) {
        _selectedFamilyId = 'self';
      }
    });
  }

  FamilyMember get _activeFamilyMember {
    return _familyMembers.firstWhere(
      (m) => m.id == _selectedFamilyId,
      orElse: () => _familyMembers.first,
    );
  }

  PatientEntity get _effectivePatient {
    final active = _activeFamilyMember;
    if (active.isSelf) return widget.patient;
    return PatientEntity(
      id: active.patientId ?? widget.patient.id,
      mrn: active.mrn ?? widget.patient.mrn,
      name: active.name,
      phone: widget.patient.phone,
      gender: active.gender,
      age: active.age,
      bloodGroup: widget.patient.bloodGroup,
      isAdmitted: false,
      bedName: '',
    );
  }

  void _selectFamilyMember(String id) {
    setState(() => _selectedFamilyId = id);
  }

  void _addFamilyMember(FamilyMember member) {
    setState(() {
      _familyMembers.add(member);
      _selectedFamilyId = member.id;
    });
  }

  void _addCaregiver(CaregiverAccess caregiver) {
    setState(() {
      _caregivers.add(caregiver);
    });
  }

  @override
  void didUpdateWidget(covariant _DashboardView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.user != oldWidget.user) {
      _currentUser = widget.user;
    }
    if (widget.patient != oldWidget.patient) {
      _initFamilyState();
    }
  }

  void _switchRole(UserRole role) {
    setState(() {
      if (role == UserRole.doctor) {
        _currentUser = const HospitalUserEntity(
          id: 1,
          name: 'د. خالد القحطاني',
          phone: '',
          role: UserRole.doctor,
          specialization: 'home_medicine',
          specializationLabel: 'طبيب رعاية منزلية واستشارات',
          department: 'home_care_doctors',
          departmentLabel: 'قسم الأطباء والاستشارات المنزلية',
          licenseNumber: 'DOC-KSA-99482',
        );
      } else if (role == UserRole.nurse) {
        _currentUser = const HospitalUserEntity(
          id: 2,
          name: 'أ. مريم السالم',
          phone: '0559876543',
          role: UserRole.nurse,
          specialization: 'home_care_nursing',
          specializationLabel: 'تمريض الرعاية المنزلية وسحب العينات',
          department: 'home_care_nursing',
          departmentLabel: 'قسم التمريض المنزلي والتأهيل',
          shift: 'morning',
          shiftLabel: 'الوردية الصباحية (07:00 ص - 03:00 م)',
          licenseNumber: 'NUR-KSA-44109',
          assignedWards: ['شمال الرياض', 'وسط الرياض'],
        );
      } else if (role == UserRole.physio) {
        _currentUser = const HospitalUserEntity(
          id: 5,
          name: 'د. عمر الغامدي',
          phone: '0551002002',
          role: UserRole.physio,
          specialization: 'physiotherapy',
          specializationLabel: 'أخصائي علاج طبيعي وتأهيل حركي',
          department: 'home_physio',
          departmentLabel: 'قسم العلاج الطبيعي المنزلي',
          licenseNumber: 'PT-SA-51890',
        );
      } else if (role == UserRole.caregiver) {
        _currentUser = const HospitalUserEntity(
          id: 6,
          name: 'أ. أميرة الحربي',
          phone: '0551002003',
          role: UserRole.caregiver,
          specialization: 'elderly_caregiver',
          specializationLabel: 'مرافق منزلي لكبار السن',
          department: 'home_caregiver',
          departmentLabel: 'قسم المرافق المنزلي',
          licenseNumber: 'CG-SA-10294',
        );
      } else if (role == UserRole.driver) {
        _currentUser = const HospitalUserEntity(
          id: 3,
          name: 'أحمد العنزي',
          phone: '0543322110',
          role: UserRole.driver,
          specialization: 'staff_transport_driver',
          specializationLabel: 'سائق نقل الطاقم الطبي',
          department: 'staff_transport',
          departmentLabel: 'إدارة نقل الطاقم الميداني',
          licenseNumber: 'DRV-KSA-88301',
        );
      } else {
        _currentUser = HospitalUserEntity(
          id: widget.patient.id,
          name: widget.patient.name,
          phone: widget.patient.phone,
          role: UserRole.patient,
          mrn: widget.patient.mrn,
          gender: widget.patient.gender,
          age: widget.patient.age,
          bloodGroup: widget.patient.bloodGroup,
          isAdmitted: widget.patient.isAdmitted,
          bedName: widget.patient.bedName,
        );
      }
    });
    context.read<DashboardCubit>().selectTab(0);
  }

  void _showRoleSwitchSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.getSurface(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) {
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.md),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.getBorder(context),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.getPrimaryLight(context),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        Icons.swap_horiz_rounded,
                        color: AppColors.getPrimary(context),
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'تبديل صلاحية العرض السريع',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppColors.getHeading(context),
                            ),
                          ),
                          Text(
                            'اختر الصلاحية لتجربة واجهاتها المخصصة على الجوال فوراً',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.getTextSecondary(context),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                _buildRoleOptionCard(
                  context: sheetCtx,
                  role: UserRole.doctor,
                  title: 'واجهة الطبيب المنزلي',
                  subtitle: 'د. خالد القحطاني • طبيب رعاية منزلية',
                  description: 'الزيارات المنزلية، الاستشارات الطبية، الخطط العلاجية',
                  icon: Icons.medical_services_rounded,
                  accentColor: AppColors.primaryTeal,
                  isSelected: _currentUser.isDoctor,
                ),
                const SizedBox(height: AppSpacing.sm),
                _buildRoleOptionCard(
                  context: sheetCtx,
                  role: UserRole.nurse,
                  title: 'واجهة طاقم التمريض المنزلي',
                  subtitle: 'أ. مريم السالم • ممرضة ميدانية',
                  description: 'الزيارات المنزلية، سحب العينات، العلامات الحيوية',
                  icon: Icons.local_hospital_rounded,
                  accentColor: AppColors.accentEmerald,
                  isSelected: _currentUser.isNurse,
                ),
                const SizedBox(height: AppSpacing.sm),
                _buildRoleOptionCard(
                  context: sheetCtx,
                  role: UserRole.physio,
                  title: 'واجهة العلاج الطبيعي والتأهيل',
                  subtitle: 'د. عمر الغامدي • أخصائي تأهيل حركي',
                  description: 'جلسات التأهيل المنزلي، تقييم الحركة FIM',
                  icon: Icons.accessibility_new_rounded,
                  accentColor: AppColors.primaryTeal,
                  isSelected: _currentUser.isPhysio,
                ),
                const SizedBox(height: AppSpacing.sm),
                _buildRoleOptionCard(
                  context: sheetCtx,
                  role: UserRole.driver,
                  title: 'واجهة سائق نقل الطاقم',
                  subtitle: 'أحمد العنزي • سيارة نقل الطاقم 04',
                  description: 'مهام النقل، مسار GPS المباشر، خرائط Google',
                  icon: Icons.directions_car_rounded,
                  accentColor: AppColors.headingPetrol,
                  isSelected: _currentUser.isDriver,
                ),
                const SizedBox(height: AppSpacing.sm),
                _buildRoleOptionCard(
                  context: sheetCtx,
                  role: UserRole.patient,
                  title: 'واجهة المريض',
                  subtitle: '${widget.patient.name} • ملف طبي',
                  description: 'حجز المواعيد، السجل الطبي والتحاليل، الفواتير',
                  icon: Icons.person_rounded,
                  accentColor: AppColors.getPrimary(context),
                  isSelected: _currentUser.isPatient,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildRoleOptionCard({
    required BuildContext context,
    required UserRole role,
    required String title,
    required String subtitle,
    required String description,
    required IconData icon,
    required Color accentColor,
    required bool isSelected,
  }) {
    return InkWell(
      onTap: () {
        Navigator.pop(context);
        _switchRole(role);
      },
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: isSelected ? accentColor.withValues(alpha: 0.08) : AppColors.getSurface(context),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? accentColor : AppColors.getBorder(context),
            width: isSelected ? 1.8 : 1.0,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: accentColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: accentColor, size: 24),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          title,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: AppColors.getHeading(context),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (isSelected) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: accentColor,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            'الحالي',
                            style: TextStyle(fontSize: 12, color: Colors.white, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: accentColor,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    description,
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.getTextSecondary(context),
                      height: 1.35,
                    ),
                    maxLines: 2,
                    softWrap: true,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Icon(
              isSelected ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
              color: isSelected ? accentColor : AppColors.getTextSecondary(context).withValues(alpha: 0.4),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRoleBadge(BuildContext context) {
    Color badgeBg;
    Color badgeColor;
    IconData icon;
    String label;

    if (_currentUser.isDoctor) {
      badgeBg = AppColors.primaryTeal.withValues(alpha: 0.12);
      badgeColor = AppColors.primaryTeal;
      icon = Icons.medical_services_rounded;
      label = 'طبيب';
    } else if (_currentUser.isNurse) {
      badgeBg = AppColors.accentEmerald.withValues(alpha: 0.12);
      badgeColor = AppColors.accentEmerald;
      icon = Icons.local_hospital_rounded;
      label = 'تمريض';
    } else if (_currentUser.isPhysio) {
      badgeBg = AppColors.primaryTeal.withValues(alpha: 0.12);
      badgeColor = AppColors.primaryTeal;
      icon = Icons.accessibility_new_rounded;
      label = 'تأهيل';
    } else if (_currentUser.isCaregiver) {
      badgeBg = AppColors.accentEmerald.withValues(alpha: 0.12);
      badgeColor = AppColors.accentEmerald;
      icon = Icons.elderly_rounded;
      label = 'مرافق';
    } else if (_currentUser.isDriver) {
      badgeBg = AppColors.getPrimaryLight(context);
      badgeColor = AppColors.getPrimary(context);
      icon = Icons.directions_car_rounded;
      label = 'سائق';
    } else {
      badgeBg = AppColors.getPrimaryLight(context);
      badgeColor = AppColors.getPrimary(context);
      icon = Icons.person_rounded;
      label = 'مريض';
    }

    return InkWell(
      onTap: RolePermissions.canSwitchRole ? () => _showRoleSwitchSheet(context) : null,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: badgeBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: badgeColor.withValues(alpha: 0.35)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 13, color: badgeColor),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: badgeColor,
              ),
            ),
            if (RolePermissions.canSwitchRole) ...[
              const SizedBox(width: 2),
              Icon(Icons.arrow_drop_down_rounded, size: 16, color: badgeColor),
            ],
          ],
        ),
      ),
    );
  }

  List<String> get tabTitles {
    if (_currentUser.isDoctor) {
      return const [
        'لوحة متابعة الطبيب المنزلي',
        'الزيارات المنزلية',
        'حسابي وبيانات الطبيب',
      ];
    } else if (_currentUser.isNurse) {
      return const [
        'لوحة التمريض المنزلي',
        'العلامات الحيوية بالمنزل',
        'حسابي والورديات',
      ];
    } else if (_currentUser.isPhysio) {
      return const [
        'لوحة العلاج الطبيعي المنزلي',
        'حسابي وبياناتي',
      ];
    } else if (_currentUser.isCaregiver) {
      return const [
        'لوحة وردية المرافق المنزلي',
        'حسابي والورديات',
      ];
    } else if (_currentUser.isDriver) {
      return const [
        'مهام التوصيل والزيارات الميدانية',
        'حسابي وبيانات المركبة',
      ];
    } else {
      return [
        AppStrings.tabHome,
        AppStrings.tabServices,
        AppStrings.tabMyHealth,
        AppStrings.tabMyAccount,
      ];
    }
  }

  List<Widget> _getTabViews(DashboardCubit cubit) {
    if (_currentUser.isDoctor) {
      return [
        DoctorOverviewTabView(
          user: _currentUser,
          onNavigateToTab: (index) => cubit.selectTab(index),
        ),
        DoctorAppointmentsTabView(user: _currentUser),
        DoctorProfileTabView(user: _currentUser),
      ];
    } else if (_currentUser.isNurse) {
      return [
        NurseOverviewTabView(
          user: _currentUser,
          onNavigateToTab: (index) => cubit.selectTab(index),
        ),
        NurseVitalsTabView(user: _currentUser),
        NurseProfileTabView(user: _currentUser),
      ];
    } else if (_currentUser.isPhysio) {
      return [
        PhysioOverviewTabView(
          user: _currentUser,
          onNavigateToTab: (index) => cubit.selectTab(index),
        ),
        NurseProfileTabView(user: _currentUser),
      ];
    } else if (_currentUser.isCaregiver) {
      return [
        CaregiverOverviewTabView(
          user: _currentUser,
          onNavigateToTab: (index) => cubit.selectTab(index),
        ),
        NurseProfileTabView(user: _currentUser),
      ];
    } else if (_currentUser.isDriver) {
      return [
        DriverFieldTripsView(user: _currentUser, isEmbedded: true),
        DriverProfileTabView(user: _currentUser),
      ];
    } else {
      final activePatient = _effectivePatient;
      return [
        OverviewTabView(
          patient: activePatient,
          userRole: _currentUser.role,
          familyMembers: _familyMembers,
          activeFamilyMember: _activeFamilyMember,
          onSelectFamilyMember: _selectFamilyMember,
          onAddFamilyMember: _addFamilyMember,
          onNavigateToTab: (index) => cubit.selectTab(index),
        ),
        HomeCareCatalogScreen(
          patientId: activePatient.id,
          patientName: activePatient.name,
          patientPhone: activePatient.phone,
          patientMrn: activePatient.mrn,
          isEmbedded: true,
          familyMembers: _familyMembers,
        ),
        MyHealthTabView(patient: activePatient),
        MyAccountTabView(
          patient: activePatient,
          familyMembers: _familyMembers,
          activeFamilyMember: _activeFamilyMember,
          caregivers: _caregivers,
          onSelectFamilyMember: _selectFamilyMember,
          onAddFamilyMember: _addFamilyMember,
          onAddCaregiver: _addCaregiver,
        ),
      ];
    }
  }

  List<EnayaNavItem> get _navBarItems {
    if (_currentUser.isDoctor) {
      return const [
        EnayaNavItem(
          unselectedIcon: Icons.dashboard_outlined,
          selectedIcon: Icons.dashboard_rounded,
          label: 'المتابعة',
        ),
        EnayaNavItem(
          unselectedIcon: Icons.calendar_month_outlined,
          selectedIcon: Icons.calendar_month_rounded,
          label: 'الزيارات',
        ),
        EnayaNavItem(
          unselectedIcon: Icons.person_outline_rounded,
          selectedIcon: Icons.person_rounded,
          label: 'حسابي',
        ),
      ];
    } else if (_currentUser.isNurse) {
      return const [
        EnayaNavItem(
          unselectedIcon: Icons.dashboard_outlined,
          selectedIcon: Icons.dashboard_rounded,
          label: 'المهام',
        ),
        EnayaNavItem(
          unselectedIcon: Icons.favorite_border_rounded,
          selectedIcon: Icons.favorite_rounded,
          label: 'العلامات',
        ),
        EnayaNavItem(
          unselectedIcon: Icons.person_outline_rounded,
          selectedIcon: Icons.person_rounded,
          label: 'حسابي',
        ),
      ];
    } else if (_currentUser.isPhysio) {
      return const [
        EnayaNavItem(
          unselectedIcon: Icons.accessibility_new_outlined,
          selectedIcon: Icons.accessibility_new_rounded,
          label: 'التأهيل',
        ),
        EnayaNavItem(
          unselectedIcon: Icons.person_outline_rounded,
          selectedIcon: Icons.person_rounded,
          label: 'حسابي',
        ),
      ];
    } else if (_currentUser.isCaregiver) {
      return const [
        EnayaNavItem(
          unselectedIcon: Icons.elderly_outlined,
          selectedIcon: Icons.elderly_rounded,
          label: 'الوردية',
        ),
        EnayaNavItem(
          unselectedIcon: Icons.person_outline_rounded,
          selectedIcon: Icons.person_rounded,
          label: 'حسابي',
        ),
      ];
    } else if (_currentUser.isDriver) {
      return const [
        EnayaNavItem(
          unselectedIcon: Icons.directions_car_outlined,
          selectedIcon: Icons.directions_car_rounded,
          label: 'المهام',
        ),
        EnayaNavItem(
          unselectedIcon: Icons.person_outline_rounded,
          selectedIcon: Icons.person_rounded,
          label: 'حسابي',
        ),
      ];
    } else {
      return [
        EnayaNavItem(
          unselectedIcon: Icons.home_outlined,
          selectedIcon: Icons.home_rounded,
          label: AppStrings.tabHome,
        ),
        EnayaNavItem(
          unselectedIcon: Icons.medical_services_outlined,
          selectedIcon: Icons.medical_services_rounded,
          label: AppStrings.tabServices,
        ),
        EnayaNavItem(
          unselectedIcon: Icons.medical_information_outlined,
          selectedIcon: Icons.medical_information_rounded,
          label: AppStrings.tabMyHealth,
        ),
        EnayaNavItem(
          unselectedIcon: Icons.person_outline_rounded,
          selectedIcon: Icons.person_rounded,
          label: AppStrings.tabMyAccount,
        ),
      ];
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isDesktop = screenWidth >= 900;

    return BlocListener<FamilyMembersCubit, FamilyMembersState>(
      listener: (context, familyState) {
        if (familyState is FamilyMembersLoaded && familyState.members.isNotEmpty) {
          _syncFamilyFromOdoo(familyState.members);
        }
      },
      child: BlocBuilder<DashboardCubit, DashboardState>(
      builder: (context, state) {
        final cubit = context.read<DashboardCubit>();
        final tabViews = _getTabViews(cubit);
        final safeIndex = state.selectedIndex < tabViews.length ? state.selectedIndex : 0;

        void handleBackNavigation() {
          if (safeIndex != 0) {
            cubit.selectTab(0);
            return;
          }
          final now = DateTime.now();
          if (_lastBackPressAt == null ||
              now.difference(_lastBackPressAt!) > const Duration(seconds: 2)) {
            _lastBackPressAt = now;
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                const SnackBar(
                  content: Text('اضغط رجوع مرة أخرى للخروج من التطبيق'),
                  duration: Duration(seconds: 2),
                ),
              );
            return;
          }
          SystemNavigator.pop();
        }

        final Widget contentScaffold = isDesktop
            ? Scaffold(
                backgroundColor: AppColors.getBackground(context),
                body: Row(
                  children: [
                    // Right Side Navigation Bar (RTL)
                    SideNavBar(
                      patient: widget.patient,
                      user: _currentUser,
                      selectedIndex: safeIndex,
                      onItemSelected: (index) {
                        HapticFeedback.selectionClick();
                        cubit.selectTab(index);
                      },
                    ),

                    // Main Content Area
                    Expanded(
                      child: Column(
                        children: [
                          // Top Bar Header
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.lg,
                              vertical: AppSpacing.md,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.getSurface(context),
                              border: Border(
                                bottom: BorderSide(
                                  color: AppColors.getBorder(context),
                                  width: 1.0,
                                ),
                              ),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    tabTitles[safeIndex],
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.getHeading(context),
                                    ),
                                    maxLines: 2,
                                    softWrap: true,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                // Role Badge & Switcher Button
                                _buildRoleBadge(context),
                                const SizedBox(width: AppSpacing.sm),
                                // Theme Mode Toggle Button
                                BlocBuilder<AppSettingsCubit, AppSettingsState>(
                                  builder: (context, settings) {
                                    final isDark = settings.themeMode == ThemeMode.dark;
                                    return IconButton(
                                      icon: Icon(
                                        isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                                        color: AppColors.getPrimary(context),
                                      ),
                                      tooltip: isDark ? AppStrings.themeLight : AppStrings.themeDark,
                                      onPressed: () => context.read<AppSettingsCubit>().toggleTheme(),
                                    );
                                  },
                                ),
                                // Language Switch Button
                                BlocBuilder<AppSettingsCubit, AppSettingsState>(
                                  builder: (context, settings) {
                                    return TextButton(
                                      onPressed: () => context.read<AppSettingsCubit>().toggleLanguage(),
                                      child: Text(
                                        settings.isArabic ? 'English' : 'عربي',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.getPrimary(context),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                // Real-time Sync Badge
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.sm + 2,
                                    vertical: AppSpacing.xs,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.getPrimaryLight(context),
                                    borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.sync_rounded,
                                        size: 15,
                                        color: AppColors.getPrimary(context),
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        AppStrings.realTimeSync,
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.getPrimary(context),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.sm),
                              ],
                            ),
                          ),

                          // Content Body
                          Expanded(
                            child: IndexedStack(
                              index: safeIndex,
                              children: tabViews,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              )
            : Scaffold(
                backgroundColor: AppColors.getBackground(context),
                extendBody: true,
                appBar: AppBar(
                  backgroundColor: AppColors.getBackground(context),
                  surfaceTintColor: Colors.transparent,
                  elevation: 0,
                  scrolledUnderElevation: 0,
                  toolbarHeight: 62,
                  centerTitle: false,
                  title: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        safeIndex == 0
                            ? (_currentUser.isPatient
                                ? 'عناية للرعاية المنزلية'
                                : tabTitles[safeIndex])
                            : tabTitles[safeIndex],
                        maxLines: 2,
                        softWrap: true,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: AppColors.getHeading(context),
                          height: 1.25,
                        ),
                      ),
                      if (safeIndex != 0 || !_currentUser.isPatient) ...[
                        const SizedBox(height: 1),
                        Text(
                          _currentUser.isDoctor
                              ? '${_currentUser.name} • طبيب منزلي'
                              : _currentUser.isNurse
                                  ? '${_currentUser.name} • التمريض المنزلي'
                                  : _effectivePatient.name,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: _currentUser.isDoctor
                                ? AppColors.getPrimary(context)
                                : _currentUser.isNurse
                                    ? AppColors.vitalNormal
                                    : AppColors.getTextSecondary(context),
                          ),
                          maxLines: 2,
                          softWrap: true,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                  actions: [
                    if (RolePermissions.canSwitchRole && !_currentUser.isPatient) ...[
                      _buildRoleBadge(context),
                      const SizedBox(width: 4),
                    ],
                    const SizedBox(width: 4),
                  ],
                ),
                drawer: null,
                body: IndexedStack(
                  index: safeIndex,
                  children: tabViews,
                ),
                bottomNavigationBar: EnayaFloatingGlassNavBar(
                  selectedIndex: safeIndex,
                  onItemSelected: (index) {
                    HapticFeedback.selectionClick();
                    cubit.selectTab(index);
                  },
                  items: _navBarItems,
                ),
              );

        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, _) {
            if (didPop) return;
            handleBackNavigation();
          },
          child: contentScaffold,
        );
      },
      ),
    );
  }
}
