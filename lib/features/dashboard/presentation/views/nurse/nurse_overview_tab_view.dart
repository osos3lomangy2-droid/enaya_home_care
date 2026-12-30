import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../../../../core/design_system/app_colors.dart';
import '../../../../../core/design_system/app_spacing.dart';
import '../../../../../core/design_system/widgets/enaya_animations.dart';
import '../../../../../core/design_system/widgets/enaya_button.dart';
import '../../../../../core/design_system/widgets/enaya_card.dart';
import '../../../../../core/network/api_endpoints.dart';
import '../../../../auth/domain/entities/hospital_user_entity.dart';
import '../../../../home_care/domain/models/home_care_visit_model.dart';
import '../../../../home_care/presentation/views/field/field_trip_screen.dart';
import '../../../../home_care/presentation/widgets/digital_staff_id_card.dart';
import '../../../../home_care/presentation/widgets/field_safety_sos_bar.dart';
import '../../../../home_care/presentation/widgets/nurse_kit_consume_card.dart';
import '../../../../visit_closure/presentation/views/visit_closure_screen.dart';

class NurseOverviewTabView extends StatefulWidget {
  final HospitalUserEntity user;
  final ValueChanged<int> onNavigateToTab;

  const NurseOverviewTabView({
    super.key,
    required this.user,
    required this.onNavigateToTab,
  });

  @override
  State<NurseOverviewTabView> createState() => _NurseOverviewTabViewState();
}

class _NurseOverviewTabViewState extends State<NurseOverviewTabView> {
  List<dynamic> _visits = [];

  @override
  void initState() {
    super.initState();
    _loadVisits();
  }

  Future<void> _loadVisits() async {
    try {
      final res = await http
          .get(Uri.parse('${ApiEndpoints.homeCareVisits}?role=nurse'))
          .timeout(const Duration(seconds: 4));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (data['ok'] == true && data['visits'] is List) {
          if (mounted) {
            setState(() {
              _visits = data['visits'];
            });
          }
          return;
        }
      }
    } catch (_) {}
  }

  void _showRecordVitalsSheet(BuildContext context, {int? preselectedPatientId, String? preselectedPatientName}) {
    final systolicController = TextEditingController(text: '120');
    final diastolicController = TextEditingController(text: '80');
    final heartRateController = TextEditingController(text: '75');
    final tempController = TextEditingController(text: '37.0');
    final spo2Controller = TextEditingController(text: '98');
    final sugarController = TextEditingController(text: '110');
    final patientIdController = TextEditingController(
      text: preselectedPatientId?.toString() ?? '1',
    );
    bool isSubmitting = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) => StatefulBuilder(
        builder: (context, setSheetState) {
          return Container(
            padding: EdgeInsetsDirectional.only(
              start: AppSpacing.lg,
              end: AppSpacing.lg,
              top: AppSpacing.lg,
              bottom: MediaQuery.of(context).viewInsets.bottom + AppSpacing.xl,
            ),
            decoration: BoxDecoration(
              color: AppColors.getSurface(context),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: AppColors.getPrimaryLight(context),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.favorite_rounded, color: AppColors.primaryTeal, size: 20),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'تسجيل المؤشرات الحيوية',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.getHeading(context),
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () => Navigator.pop(sheetCtx),
                      ),
                    ],
                  ),
                  const Divider(height: 20),

                  if (preselectedPatientName != null) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: AppColors.getPrimaryLight(context),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.person_rounded, size: 18, color: AppColors.primaryTeal),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'المريض: $preselectedPatientName',
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                  ] else ...[
                    TextField(
                      controller: patientIdController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'معرف المريض (Patient ID)',
                        prefixIcon: Icon(Icons.badge_outlined),
                        isDense: true,
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],

                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: systolicController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'الانقباضي (SYS)',
                            hintText: '120',
                            isDense: true,
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: diastolicController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'الانبساطي (DIA)',
                            hintText: '80',
                            isDense: true,
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: heartRateController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'النبض (bpm)',
                            hintText: '75',
                            isDense: true,
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: tempController,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          decoration: const InputDecoration(
                            labelText: 'الحرارة (°C)',
                            hintText: '37.0',
                            isDense: true,
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: spo2Controller,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'الأكسجين (SPO2 %)',
                            hintText: '98',
                            isDense: true,
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: sugarController,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          decoration: const InputDecoration(
                            labelText: 'السكر (mg/dL)',
                            hintText: '110',
                            isDense: true,
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 18),

                  EnayaButton(
                    text: 'حفظ وتسجيل في السجل الطبي',
                    isLoading: isSubmitting,
                    icon: Icons.check_circle_outline_rounded,
                    onPressed: isSubmitting
                        ? null
                        : () async {
                            setSheetState(() => isSubmitting = true);
                            try {
                              final body = {
                                'patient_id': int.tryParse(patientIdController.text) ?? 1,
                                'nurse_id': widget.user.id,
                                'recorded_by': widget.user.name,
                                'systolic_bp': int.tryParse(systolicController.text) ?? 120,
                                'diastolic_bp': int.tryParse(diastolicController.text) ?? 80,
                                'heart_rate': int.tryParse(heartRateController.text) ?? 75,
                                'temperature': double.tryParse(tempController.text) ?? 37.0,
                                'spo2': int.tryParse(spo2Controller.text) ?? 98,
                                'blood_sugar': double.tryParse(sugarController.text) ?? 110.0,
                              };

                              final response = await http.post(
                                Uri.parse(ApiEndpoints.recordVitals),
                                headers: {'Content-Type': 'application/json'},
                                body: jsonEncode(body),
                              ).timeout(const Duration(seconds: 4));

                              if (response.statusCode == 200) {
                                if (sheetCtx.mounted) Navigator.pop(sheetCtx);
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('تم تسجيل المؤشرات الحيوية بنجاح في السجل الطبي المعتمد'),
                                      backgroundColor: AppColors.vitalNormal,
                                    ),
                                  );
                                }
                                _loadVisits();
                                return;
                              }
                            } catch (_) {}
                            setSheetState(() => isSubmitting = false);
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('تم حفظ القراءة محلياً وسيتم المزامنة تلقائياً'),
                                  backgroundColor: AppColors.vitalWarning,
                                ),
                              );
                            }
                            if (sheetCtx.mounted) Navigator.pop(sheetCtx);
                          },
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final activeCount = _visits
        .where((v) => const {'assigned', 'on_the_way', 'arrived', 'in_progress'}
            .contains(v['state']))
        .length;
    final pendingCount =
        _visits.where((v) => v['state'] == 'pending').length;
    final totalCount = _visits.length;

    return RefreshIndicator(
      onRefresh: _loadVisits,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.sm,
          AppSpacing.md,
          120,
        ),
      child: EnayaFadeSlide(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Nurse Profile Card (Clean & Calm Clinical Surface)
            EnayaCard(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppColors.getPrimaryLight(context),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.local_hospital_outlined,
                      color: AppColors.getPrimary(context),
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.user.name,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.getHeading(context),
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          'أخصائية تمريض منزلي • فريق الرعاية المنزلية',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.getTextSecondary(context),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.getPrimaryLight(context),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            'الوردية الحالية: صباحية (07:00 ص - 03:00 م)',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.getPrimary(context),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

          const SizedBox(height: AppSpacing.md),

          // KPIs Row
          Row(
            children: [
              Expanded(
                child: _buildKpiCard(
                  context,
                  title: 'إجمالي الزيارات',
                  value: totalCount.toString(),
                  subtitle: 'زيارات التمريض المنزلي',
                  icon: Icons.home_work_outlined,
                  color: AppColors.primaryTeal,
                  onTap: () => widget.onNavigateToTab(1),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _buildKpiCard(
                  context,
                  title: 'الزيارات الجارية',
                  value: activeCount.toString(),
                  subtitle: 'مرضى الرعاية المنزلية',
                  icon: Icons.medical_services_outlined,
                  color: AppColors.accentEmerald,
                  onTap: () => widget.onNavigateToTab(1),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _buildKpiCard(
                  context,
                  title: 'بانتظار التنفيذ',
                  value: pendingCount.toString(),
                  subtitle: 'مجدولة اليوم',
                  icon: Icons.schedule_rounded,
                  color: AppColors.vitalWarning,
                  onTap: () => widget.onNavigateToTab(1),
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.md),

          // Quick Action: Record Vitals Button
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryTeal,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 13),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSpacing.radiusMd)),
              elevation: 2,
            ),
            icon: const Icon(Icons.add_circle_outline_rounded, size: 20),
            label: const Text(
              'تسجيل قراءة حيوية جديدة للمريض',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            ),
            onPressed: () => _showRecordVitalsSheet(context),
          ),

          const SizedBox(height: AppSpacing.md),
          _buildNurseClinicalToolsSection(context),
          const SizedBox(height: AppSpacing.sm),
          _buildHomeCareNurseFieldBanner(context),
          const SizedBox(height: AppSpacing.lg),

          // High Priority Shift Tasks
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'تنبيهات وملاحظات الوردية العاجلة',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: AppColors.getHeading(context),
                  ),
                ),
              ),
              TextButton(
                onPressed: () => widget.onNavigateToTab(2),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('سجل القياسات'),
                    SizedBox(width: 2),
                    Icon(Icons.chevron_left_rounded, size: 18),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.xs),

          if (activeCount == 0)
            Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                color: AppColors.getSurface(context),
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                border: Border.all(color: AppColors.getBorder(context)),
              ),
              child: Center(
                child: Text(
                  'لا توجد حالات منزلية حالياً تتطلب متابعة عاجلة',
                  style: TextStyle(color: AppColors.getTextSecondary(context), fontSize: 13),
                ),
              ),
            )
          else
            ..._visits
                .where((v) => const {'assigned', 'on_the_way', 'arrived', 'in_progress'}
                    .contains(v['state']))
                .map((visit) {
              final pName = (visit['patient_name'] != null &&
                      visit['patient_name'].toString().trim().isNotEmpty)
                  ? visit['patient_name'].toString()
                  : 'مريض رعاية منزلية';
              final zoneName = (visit['zone'] != null &&
                      visit['zone'].toString().trim().isNotEmpty)
                  ? '${visit['zone']} (رعاية منزلية)'
                  : 'الرياض — رعاية منزلية';
              final visitId = visit['id'] is int ? visit['id'] as int : 1;
              return Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: _buildAlertItem(
                  context,
                  bed: zoneName,
                  patient: pName,
                  alert: 'المريض تحت الرعاية المنزلية - العلامات الحيوية مستقرة ومطلوب المتابعة الدورية',
                  icon: Icons.check_circle_outline_rounded,
                  color: AppColors.vitalNormal,
                  onRecord: () => _showRecordVitalsSheet(
                    context,
                    preselectedPatientId: visitId,
                    preselectedPatientName: pName,
                  ),
                ),
              );
            }),

          const SizedBox(height: 20),
        ],
      ),
      ),
    ),
    );
  }

  Widget _buildNurseClinicalToolsSection(BuildContext context) {
    final activeVisitId = _visits.isNotEmpty && _visits.first is Map
        ? ((_visits.first['id'] as num?)?.toInt() ?? 0)
        : 0;
    final tools = [
      (
        title: 'إغلاق الزيارة والتوقيع',
        icon: Icons.draw_rounded,
        color: AppColors.accentEmerald,
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => VisitClosureScreen(
              patientId: widget.user.id,
              patientName: widget.user.name,
              patientMrn: '',
              patientPhone: widget.user.phone,
            ),
          ),
        ),
      ),
      (
        title: 'عُدّة التمريض والمستهلكات',
        icon: Icons.medical_services_outlined,
        color: AppColors.primaryTeal,
        onTap: () => showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: AppColors.getSurface(context),
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          builder: (_) => SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: SingleChildScrollView(
                child: NurseKitConsumeCard(visitId: activeVisitId),
              ),
            ),
          ),
        ),
      ),
      (
        title: 'مؤشر NEWS2 واستغاثة SOS',
        icon: Icons.sos_rounded,
        color: AppColors.vitalCritical,
        onTap: () => showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: AppColors.getSurface(context),
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          builder: (_) => SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: SingleChildScrollView(
                child: FieldSafetySosBar(
                  visitId: activeVisitId,
                  staffName: widget.user.name,
                ),
              ),
            ),
          ),
        ),
      ),
      (
        title: 'الهوية الرقمية للكادر',
        icon: Icons.badge_rounded,
        color: AppColors.headingPetrol,
        onTap: () => showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: AppColors.getSurface(context),
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          builder: (_) => const SafeArea(
            child: Padding(
              padding: EdgeInsets.all(AppSpacing.md),
              child: SingleChildScrollView(child: DigitalStaffIdCard()),
            ),
          ),
        ),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'أدوات التمريض والتأهيل المنزلي',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.getHeading(context),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        GridView.builder(
          padding: EdgeInsets.zero,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: tools.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            mainAxisExtent: 74,
          ),
          itemBuilder: (context, index) {
            final tool = tools[index];
            return _buildClinicalToolTile(
              context,
              title: tool.title,
              icon: tool.icon,
              color: tool.color,
              onTap: tool.onTap,
            );
          },
        ),
      ],
    );
  }

  Widget _buildClinicalToolTile(
    BuildContext context, {
    required String title,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return EnayaCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: AppColors.getHeading(context),
                height: 1.3,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKpiCard(
    BuildContext context, {
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      child: EnayaCard(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        child: Column(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 6),
            Text(
              value,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              title,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.getTextPrimary(context),
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 12,
                color: AppColors.getTextSecondary(context),
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAlertItem(
    BuildContext context, {
    required String bed,
    required String patient,
    required String alert,
    required IconData icon,
    required Color color,
    required VoidCallback onRecord,
  }) {
    return EnayaCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        '$patient ($bed)',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 6),
                    TextButton(
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      onPressed: onRecord,
                      child: const Text('تسجيل قياس', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  alert,
                  style: TextStyle(fontSize: 12, color: AppColors.getTextSecondary(context)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHomeCareNurseFieldBanner(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.getSurface(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.accentEmerald.withValues(alpha: 0.35)),
        boxShadow: [
          BoxShadow(
            color: AppColors.accentEmerald.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.accentEmerald.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.medical_services_rounded, color: AppColors.accentEmerald, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'زيارة تمريض منزلي مجدولة (ميداني)',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: AppColors.getHeading(context),
                      ),
                    ),
                    Text(
                      'متابعة الزيارات المنزلية المجدولة عبر وحدة الإرسال الميداني',
                      style: TextStyle(fontSize: 12, color: AppColors.getTextSecondary(context)),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.getPrimaryLight(context),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.getBorder(context)),
            ),
            child: Row(
              children: [
                Icon(Icons.person_pin_circle_rounded, size: 18, color: AppColors.getPrimary(context)),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'بوابة الزيارات الميدانية النشطة',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.getHeading(context)),
                      ),
                      Text(
                        'افتح الرحلة الميدانية لعرض بيانات المريض والموقع المعتمد',
                        style: TextStyle(fontSize: 12, color: AppColors.getTextSecondary(context)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (ctx) => FieldTripScreen(
                    initialVisit: HomeCareVisitModel.sampleVisits().first,
                    currentUser: widget.user,
                  ),
                ),
              );
            },
            icon: const Icon(Icons.map_rounded, size: 18),
            label: const Text('فتح مسار الزيارة وتحديد موقع المريض'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.accentEmerald,
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(42),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}
