import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/design_system/app_colors.dart';
import '../../../../core/design_system/app_spacing.dart';
import '../../../../core/design_system/app_typography.dart';
import '../../../../core/design_system/widgets/enaya_card.dart';
import '../../../../core/di/injection_container.dart';
import '../../../appointments/presentation/screens/book_appointment_screen.dart';
import '../../../auth/domain/entities/patient_entity.dart';
import '../../../home_care/domain/models/home_care_service_model.dart';
import '../../../home_care/presentation/views/home_care_booking_screen.dart';
import '../../domain/entities/family_member_entity.dart';
import '../cubit/family_members_cubit.dart';
import '../cubit/family_members_state.dart';

class FamilyMembersScreen extends StatelessWidget {
  final int patientId;
  final String patientName;
  final String patientMrn;
  final String patientPhone;

  const FamilyMembersScreen({
    super.key,
    this.patientId = 101,
    this.patientName = 'عبدالرحمن الشهري',
    this.patientMrn = 'MRN-2026-9021',
    this.patientPhone = '0500000000',
  });

  @override
  Widget build(BuildContext context) {
    final resolvedName = patientName.trim().isNotEmpty ? patientName : 'عبدالرحمن الشهري';
    final resolvedMrn = patientMrn.trim().isNotEmpty ? patientMrn : 'MRN-2026-9021';

    return BlocProvider(
      create: (_) => sl<FamilyMembersCubit>()
        ..fetchFamilyMembers(
          patientId: patientId,
          mrn: resolvedMrn,
        ),
      child: _FamilyMembersView(
        patientId: patientId,
        patientName: resolvedName,
        patientMrn: resolvedMrn,
        patientPhone: patientPhone,
      ),
    );
  }
}

class _FamilyMembersView extends StatelessWidget {
  final int patientId;
  final String patientName;
  final String patientMrn;
  final String patientPhone;

  const _FamilyMembersView({
    required this.patientId,
    required this.patientName,
    required this.patientMrn,
    required this.patientPhone,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.getBackground(context),
      appBar: AppBar(
        title: const FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            'الملف العائلي والتابعون',
            style: TextStyle(
              fontFamily: AppTypography.fontFamilyTajawal,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: AppColors.getSurface(context),
        foregroundColor: AppColors.getHeading(context),
      ),
      body: BlocConsumer<FamilyMembersCubit, FamilyMembersState>(
        listener: (context, state) {
          if (state is FamilyMembersLoaded && state.feedbackMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  state.feedbackMessage!,
                  style: const TextStyle(fontFamily: AppTypography.fontFamilyCairo),
                ),
                backgroundColor: AppColors.primaryTeal,
              ),
            );
            context.read<FamilyMembersCubit>().clearFeedback();
          }
        },
        builder: (context, state) {
          if (state is FamilyMembersLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is FamilyMembersError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline_rounded,
                      size: 48,
                      color: AppColors.vitalCritical,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      state.message,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: AppTypography.fontFamilyCairo,
                        color: AppColors.getTextSecondary(context),
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryTeal,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () => context
                          .read<FamilyMembersCubit>()
                          .fetchFamilyMembers(mrn: patientMrn),
                      child: const Text(
                        'إعادة المحاولة',
                        style: TextStyle(fontFamily: AppTypography.fontFamilyCairo),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          if (state is FamilyMembersLoaded) {
            return RefreshIndicator(
              onRefresh: () async {
                await context
                    .read<FamilyMembersCubit>()
                    .fetchFamilyMembers(mrn: patientMrn);
              },
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildHeadOfFamilyHeader(context),
                    const SizedBox(height: AppSpacing.md),
                    _buildSummaryCard(context, state),
                    const SizedBox(height: AppSpacing.md),
                    if (state.members.isEmpty)
                      _buildEmptyState(context)
                    else
                      ...state.members.map((member) => _buildMemberCard(context, member)),
                    const SizedBox(height: AppSpacing.xl),
                  ],
                ),
              ),
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildHeadOfFamilyHeader(BuildContext context) {
    return EnayaCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.primaryTeal.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.family_restroom_rounded,
              color: AppColors.primaryTeal,
              size: 26,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'رب الأسرة: $patientName',
                  style: TextStyle(
                    fontFamily: AppTypography.fontFamilyTajawal,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: AppColors.getHeading(context),
                  ),
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      'رقم الملف الطبي:',
                      style: TextStyle(
                        fontFamily: AppTypography.fontFamilyCairo,
                        fontSize: 12,
                        color: AppColors.getTextSecondary(context),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.getPrimaryLight(context),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        patientMrn,
                        style: const TextStyle(
                          fontFamily: AppTypography.fontFamilyTajawal,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primaryTeal,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(BuildContext context, FamilyMembersLoaded state) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.getSurface(context),
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.getBorder(context)),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12,
        runSpacing: 12,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'إجمالي التابعين في الملف العائلي',
                style: TextStyle(
                  fontFamily: AppTypography.fontFamilyCairo,
                  fontSize: 13,
                  color: AppColors.getTextSecondary(context),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${state.members.length} أفراد مسجلين',
                style: TextStyle(
                  fontFamily: AppTypography.fontFamilyTajawal,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.getHeading(context),
                ),
              ),
            ],
          ),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryTeal,
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            ),
            onPressed: state.isAdding ? null : () => _openAddMemberSheet(context),
            icon: const Icon(Icons.person_add_alt_1_rounded, size: 18),
            label: const FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                'إضافة تابع جديد',
                style: TextStyle(
                  fontFamily: AppTypography.fontFamilyTajawal,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return EnayaCard(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        children: [
          Icon(
            Icons.group_outlined,
            size: 44,
            color: AppColors.getTextSecondary(context),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'لا يوجد تابعون مسجلون في الملف العائلي حالياً',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: AppTypography.fontFamilyCairo,
              fontSize: 14,
              color: AppColors.getTextSecondary(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMemberCard(BuildContext context, FamilyMemberEntity member) {
    final relColor = switch (member.relationship) {
      FamilyRelationship.father || FamilyRelationship.mother => AppColors.primaryTeal,
      FamilyRelationship.spouse => AppColors.headingPetrol,
      FamilyRelationship.son || FamilyRelationship.daughter => AppColors.accentEmerald,
      _ => AppColors.headingPetrol,
    };

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      child: EnayaCard(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 6,
              children: [
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  children: [
                    CircleAvatar(
                      radius: 18,
                      backgroundColor: relColor.withValues(alpha: 0.14),
                      child: Icon(Icons.person_rounded, size: 20, color: relColor),
                    ),
                    Text(
                      member.name,
                      style: TextStyle(
                        fontFamily: AppTypography.fontFamilyTajawal,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: AppColors.getHeading(context),
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    color: relColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    member.relationshipLabel,
                    style: TextStyle(
                      fontFamily: AppTypography.fontFamilyTajawal,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: relColor,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 12,
              runSpacing: 6,
              children: [
                if (member.nationalIdIqama.isNotEmpty)
                  _buildMetaSpan(
                    context,
                    Icons.badge_outlined,
                    'الهوية: ${member.nationalIdIqama}',
                  ),
                if (member.birthDate.isNotEmpty)
                  _buildMetaSpan(
                    context,
                    Icons.cake_outlined,
                    'الميلاد: ${member.birthDate}',
                  ),
                if (member.bloodType.isNotEmpty)
                  _buildMetaSpan(
                    context,
                    Icons.bloodtype_outlined,
                    'فصيلة الدم: ${member.bloodType}',
                  ),
              ],
            ),
            if (member.chronicConditions.isNotEmpty) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.vitalWarning.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: AppColors.vitalWarning.withValues(alpha: 0.35),
                  ),
                ),
                child: Text.rich(
                  TextSpan(
                    children: [
                      const WidgetSpan(
                        alignment: PlaceholderAlignment.middle,
                        child: Padding(
                          padding: EdgeInsetsDirectional.only(end: 6),
                          child: Icon(
                            Icons.health_and_safety_outlined,
                            size: 16,
                            color: AppColors.vitalWarning,
                          ),
                        ),
                      ),
                      TextSpan(
                        text: 'تنبيه صحي: ${member.chronicConditions}',
                        style: const TextStyle(
                          fontFamily: AppTypography.fontFamilyTajawal,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppColors.vitalWarning,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            const Divider(height: 20),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primaryTeal,
                    side: BorderSide(color: AppColors.primaryTeal.withValues(alpha: 0.4)),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  ),
                  onPressed: () {
                    final dependentAsPatient = PatientEntity(
                      id: member.patientId,
                      name: member.name,
                      mrn: member.patientMrn,
                      phone: patientPhone,
                      bloodGroup: member.bloodType,
                      gender: member.gender,
                      age: 35,
                      isAdmitted: false,
                      bedName: '',
                    );
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => BookAppointmentScreen(patient: dependentAsPatient),
                      ),
                    );
                  },
                  icon: const Icon(Icons.calendar_month_rounded, size: 16),
                  label: const FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      'حجز زيارة منزلية',
                      style: TextStyle(
                        fontFamily: AppTypography.fontFamilyTajawal,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryTeal,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => HomeCareBookingScreen(
                          initialService: HomeCareService.defaultServices.first,
                          patientId: member.patientId,
                          patientName: member.name,
                          patientPhone: patientPhone,
                          patientMrn: member.patientMrn,
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.home_work_rounded, size: 16),
                  label: const FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      'طلب رعاية منزلية',
                      style: TextStyle(
                        fontFamily: AppTypography.fontFamilyTajawal,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetaSpan(BuildContext context, IconData icon, String text) {
    return Text.rich(
      TextSpan(
        children: [
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: Padding(
              padding: const EdgeInsetsDirectional.only(end: 4),
              child: Icon(icon, size: 14, color: AppColors.primaryTeal),
            ),
          ),
          TextSpan(
            text: text,
            style: TextStyle(
              fontFamily: AppTypography.fontFamilyTajawal,
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.getTextPrimary(context),
            ),
          ),
        ],
      ),
    );
  }

  void _openAddMemberSheet(BuildContext context) {
    final cubit = context.read<FamilyMembersCubit>();
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController();
    final idController = TextEditingController();
    final birthController = TextEditingController(text: '2015-01-01');
    final chronicController = TextEditingController();
    String selectedRelationship = 'son';
    String selectedGender = 'male';
    String selectedBloodType = 'O+';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (modalCtx, setModalState) {
            return Container(
              padding: EdgeInsetsDirectional.only(
                start: AppSpacing.lg,
                end: AppSpacing.lg,
                top: AppSpacing.lg,
                bottom: MediaQuery.of(sheetCtx).viewInsets.bottom + AppSpacing.xl,
              ),
              decoration: BoxDecoration(
                color: AppColors.getSurface(context),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Expanded(
                            child: Text(
                              'إضافة تابع جديد للملف العائلي',
                              style: TextStyle(
                                fontFamily: AppTypography.fontFamilyTajawal,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close_rounded),
                            onPressed: () => Navigator.pop(sheetCtx),
                          ),
                        ],
                      ),
                      const Divider(height: 16),
                      TextFormField(
                        controller: nameController,
                        decoration: const InputDecoration(
                          labelText: 'اسم التابع بالكامل',
                          border: OutlineInputBorder(),
                        ),
                        validator: (v) =>
                            (v == null || v.trim().isEmpty) ? 'يرجى إدخال الاسم' : null,
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: idController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'رقم الهوية الوطنية / الإقامة',
                          border: OutlineInputBorder(),
                        ),
                        validator: (v) => (v == null || v.trim().length < 10)
                            ? 'يرجى إدخال رقم هوية صحيح (10 أرقام)'
                            : null,
                      ),
                      const SizedBox(height: 10),
                      DropdownButtonFormField<String>(
                        initialValue: selectedRelationship,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'صلة القرابة',
                          border: OutlineInputBorder(),
                        ),
                        items: const [
                          DropdownMenuItem(value: 'father', child: Text('والد')),
                          DropdownMenuItem(value: 'mother', child: Text('والدة')),
                          DropdownMenuItem(value: 'spouse', child: Text('زوج / زوجة')),
                          DropdownMenuItem(value: 'son', child: Text('ابن')),
                          DropdownMenuItem(value: 'daughter', child: Text('ابنة')),
                          DropdownMenuItem(value: 'sibling', child: Text('أخ / أخت')),
                        ],
                        onChanged: (val) {
                          if (val != null) {
                            setModalState(() => selectedRelationship = val);
                          }
                        },
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          ChoiceChip(
                            label: const Text('ذكر'),
                            selected: selectedGender == 'male',
                            onSelected: (_) => setModalState(() => selectedGender = 'male'),
                          ),
                          ChoiceChip(
                            label: const Text('أنثى'),
                            selected: selectedGender == 'female',
                            onSelected: (_) => setModalState(() => selectedGender = 'female'),
                          ),
                          DropdownButton<String>(
                            value: selectedBloodType,
                            items: const ['O+', 'O-', 'A+', 'A-', 'B+', 'B-', 'AB+', 'AB-']
                                .map((b) => DropdownMenuItem(value: b, child: Text('فصيلة $b')))
                                .toList(),
                            onChanged: (val) {
                              if (val != null) {
                                setModalState(() => selectedBloodType = val);
                              }
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: birthController,
                        decoration: const InputDecoration(
                          labelText: 'تاريخ الميلاد (YYYY-MM-DD)',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: chronicController,
                        decoration: const InputDecoration(
                          labelText: 'الأمراض المزمنة أو التنبيهات الصحية (اختياري)',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryTeal,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        onPressed: () {
                          if (!(formKey.currentState?.validate() ?? false)) return;
                          Navigator.pop(sheetCtx);
                          cubit.addFamilyMember(
                            patientId: patientId,
                            name: nameController.text.trim(),
                            relationship: selectedRelationship,
                            nationalIdIqama: idController.text.trim(),
                            birthDate: birthController.text.trim(),
                            gender: selectedGender,
                            bloodType: selectedBloodType,
                            chronicConditions: chronicController.text.trim(),
                          );
                        },
                        icon: const Icon(Icons.save_rounded, size: 18),
                        label: const Text(
                          'حفظ التابع في الملف العائلي',
                          style: TextStyle(
                            fontFamily: AppTypography.fontFamilyTajawal,
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
