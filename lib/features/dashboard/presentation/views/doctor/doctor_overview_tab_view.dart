import 'package:enaya_home_care/core/design_system/widgets/enaya_loaders.dart';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../../../../core/design_system/app_colors.dart';
import '../../../../../core/design_system/app_spacing.dart';
import '../../../../../core/design_system/widgets/enaya_animations.dart';
import '../../../../../core/design_system/widgets/enaya_card.dart';
import '../../../../../core/network/api_endpoints.dart';
import '../../../../../core/network/session_token_store.dart';
import '../../../../auth/domain/entities/hospital_user_entity.dart';
import '../../../../home_care/domain/models/home_care_visit_model.dart';
import '../../../../home_care/presentation/views/field/field_trip_screen.dart';
import '../../../../home_care/presentation/widgets/digital_staff_id_card.dart';
import '../../../../home_care/presentation/widgets/field_safety_sos_bar.dart';
import '../../../../visit_closure/presentation/views/visit_closure_screen.dart';

class DoctorOverviewTabView extends StatefulWidget {
  final HospitalUserEntity user;
  final ValueChanged<int> onNavigateToTab;

  const DoctorOverviewTabView({
    super.key,
    required this.user,
    required this.onNavigateToTab,
  });

  @override
  State<DoctorOverviewTabView> createState() => _DoctorOverviewTabViewState();
}

class _DoctorOverviewTabViewState extends State<DoctorOverviewTabView> {
  bool _isLoading = true;
  int _appointmentsCount = 0;
  int _homeVisitsCount = 0;
  final int _criticalCount = 0;
  List<Map<String, dynamic>> _queue = [];

  @override
  void initState() {
    super.initState();
    _loadLiveDashboardData();
  }

  Future<void> _loadLiveDashboardData() async {
    if (!mounted) return;
    setState(() => _isLoading = true);

    try {
      final headers = await SessionTokenStore.authHeaders();
      final statsRes = await http
          .get(Uri.parse(ApiEndpoints.homeCareVisits), headers: headers)
          .timeout(const Duration(seconds: 6));
      if (statsRes.statusCode == 200) {
        final data = jsonDecode(statsRes.body);
        if (data['visits'] is List) {
          final visits = List<Map<String, dynamic>>.from(data['visits']);
          _homeVisitsCount = visits.length;
          _appointmentsCount =
              visits.where((v) => v['state'] != 'completed' && v['state'] != 'cancelled').length;
          final seenPatients = <String>{};
          _queue = visits.where((visit) {
            final mrn = (visit['patient_mrn'] ?? '').toString().trim().toLowerCase();
            final name = (visit['patient_name'] ?? '').toString().trim().toLowerCase();
            final key = mrn.isNotEmpty ? mrn : (name.isNotEmpty ? name : visit['id'].toString());
            return seenPatients.add(key);
          }).toList();
        }
      }
    } catch (_) {
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _loadLiveDashboardData,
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
                        Icons.medical_services_outlined,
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
                            '${widget.user.specializationLabel.isNotEmpty ? widget.user.specializationLabel : 'استشاري طب المسنين'} • ${widget.user.departmentLabel.isNotEmpty ? widget.user.departmentLabel : 'الرعاية المنزلية'}',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.getTextSecondary(context),
                            ),
                          ),
                          if (widget.user.licenseNumber.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppColors.getPrimaryLight(context),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                'ترخيص مزاولة: ${widget.user.licenseNumber}',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.getPrimary(context),
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),

            const SizedBox(height: AppSpacing.md),

            Row(
              children: [
                Expanded(
                  child: _buildKpiCard(
                    context,
                    title: 'زيارات اليوم',
                    value: _isLoading ? '...' : _appointmentsCount.toString(),
                    subtitle: 'زيارات مؤكدة',
                    icon: Icons.calendar_today_rounded,
                    color: AppColors.primaryTeal,
                    onTap: () => widget.onNavigateToTab(1),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: _buildKpiCard(
                    context,
                    title: 'زيارات منزلية نشطة',
                    value: _isLoading ? '...' : _homeVisitsCount.toString(),
                    subtitle: 'قيد المتابعة بالمنزل',
                    icon: Icons.home_work_rounded,
                    color: AppColors.accentEmerald,
                    onTap: () => widget.onNavigateToTab(1),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: _buildKpiCard(
                    context,
                    title: 'الحالات الحرجة',
                    value: _isLoading ? '...' : _criticalCount.toString(),
                    subtitle: 'تتطلب متابعة',
                    icon: Icons.warning_amber_rounded,
                    color: AppColors.vitalCritical,
                    onTap: () => widget.onNavigateToTab(1),
                  ),
                ),
              ],
            ),

            const SizedBox(height: AppSpacing.md),
            _buildDoctorClinicalToolsSection(context),
            const SizedBox(height: AppSpacing.md),
            _buildHomeCareFieldBanner(context),
            const SizedBox(height: AppSpacing.lg),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'جدول الزيارات المنزلية اليوم',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.getHeading(context),
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => widget.onNavigateToTab(1),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('عرض الكل'),
                      SizedBox(width: 2),
                      Icon(Icons.chevron_left_rounded, size: 18),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: AppSpacing.xs),

            if (_isLoading)
              const EnayaSkeletonList(itemCount: 3, shrinkWrap: true, padding: EdgeInsets.zero)
            else if (_queue.isEmpty)
              EnayaCard(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Center(
                  child: Text(
                    'لا توجد زيارات منزلية مجدولة حالياً',
                    style: TextStyle(color: AppColors.getTextSecondary(context), fontSize: 13),
                  ),
                ),
              )
            else
              ..._queue.take(3).map((visit) {
                final dateStr = (visit['scheduled_at'] ?? '').toString();
                String timeDisplay = 'غير محدد';
                if (dateStr.isNotEmpty) {
                  try {
                    final dt = DateTime.parse(dateStr.replaceFirst(' ', 'T'));
                    final hour12 = dt.hour == 0 ? 12 : (dt.hour > 12 ? dt.hour - 12 : dt.hour);
                    timeDisplay = '$hour12:${dt.minute.toString().padLeft(2, '0')} ${dt.hour >= 12 ? 'م' : 'ص'}';
                  } catch (_) {
                    timeDisplay = dateStr;
                  }
                }
                final rawState = (visit['state'] ?? '').toString();
                final isDone = rawState == 'completed' || rawState == 'done';
                final vitalsSummary = (visit['vitals_summary'] ?? '').toString().trim();
                final serviceName = (visit['service_name'] ?? '').toString().trim();
                final statusLabel = (visit['state_label'] ?? '').toString().trim();

                return Padding(
                  padding: const EdgeInsets.only(bottom: 8.0),
                  child: _buildPatientQueueItem(
                    context,
                    name: (visit['patient_name'] ?? 'مريض').toString(),
                    mrn: (visit['patient_mrn'] ?? '').toString(),
                    time: timeDisplay,
                    type: serviceName.isNotEmpty ? serviceName : 'زيارة رعاية منزلية',
                    status: statusLabel.isNotEmpty ? statusLabel : (isDone ? 'مكتمل' : 'مؤكد'),
                    statusColor: isDone ? AppColors.vitalNormal : AppColors.primaryTeal,
                    symptoms: vitalsSummary.isNotEmpty
                        ? vitalsSummary
                        : 'تقييم طبي ومتابعة منزلية دورية',
                  ),
                );
              }),

            const SizedBox(height: AppSpacing.lg),

            EnayaCard(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.getPrimaryLight(context),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.home_work_rounded,
                      color: AppColors.primaryTeal,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'متابعة خطط الرعاية المنزلية والتأهيل',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: AppColors.getHeading(context),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'إجمالي الزيارات المجدولة: $_homeVisitsCount • الحالات النشطة بالمنزل',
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
            ),
          ],
        ),
      ),
      ),
    );
  }

  Widget _buildPatientQueueItem(
    BuildContext context, {
    required String name,
    required String mrn,
    required String time,
    required String type,
    required String status,
    required Color statusColor,
    required String symptoms,
  }) {
    return EnayaCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 16,
                      backgroundColor: AppColors.getPrimaryLight(context),
                      child: Text(
                        name.isNotEmpty ? name[0] : 'م',
                        style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primaryTeal, fontSize: 13),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: AppColors.getHeading(context),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            '$mrn • $time',
                            style: TextStyle(fontSize: 12, color: AppColors.getTextSecondary(context)),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  status,
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: statusColor),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            type,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
          ),
          Text(
            symptoms,
            style: TextStyle(fontSize: 12, color: AppColors.getTextSecondary(context)),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primaryTeal,
                  side: const BorderSide(color: AppColors.primaryTeal),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('بدء جلسة الكشف الطبي للمريض: $name')),
                  );
                },
                icon: const Icon(Icons.edit_note_rounded, size: 16),
                label: const Text('كتابة التشخيص والروشتة', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDoctorClinicalToolsSection(BuildContext context) {
    final tools = [
      (
        title: 'جدول زيارات اليوم',
        icon: Icons.calendar_today_rounded,
        color: AppColors.primaryTeal,
        onTap: () => widget.onNavigateToTab(1),
      ),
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
        title: 'الهوية الرقمية للطبيب',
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
      (
        title: 'إنذار NEWS2 واستغاثة SOS',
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
                  visitId: 0,
                  staffName: widget.user.name,
                ),
              ),
            ),
          ),
        ),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'أدوات الطبيب المنزلي',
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
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.md,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(icon, color: color, size: 20),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      value,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.getHeading(context),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              title,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: AppColors.getTextPrimary(context),
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 12,
                color: AppColors.getTextSecondary(context),
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHomeCareFieldBanner(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.getSurface(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primaryTeal.withValues(alpha: 0.3)),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryTeal.withValues(alpha: 0.05),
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
                  color: AppColors.primaryTeal.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.home_work_rounded, color: AppColors.primaryTeal, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'زيارات الرعاية المنزلية اليوم',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: AppColors.getHeading(context),
                      ),
                    ),
                    Text(
                      'لديك زيارة منزلية مجدولة مع سائق نقل الطاقم',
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
                        'موقع المريض: نورة بنت عبدالله السبيعي',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.getHeading(context)),
                      ),
                      Text(
                        'حي الياسمين، شارع القادسية • الرمز الوطني: YASM8821',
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
                    initialVisit: HomeCareVisitModel.sampleVisits()[1],
                    currentUser: widget.user,
                  ),
                ),
              );
            },
            icon: const Icon(Icons.map_rounded, size: 18),
            label: const Text('فتح مسار الزيارة وتحديد موقع المريض'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryTeal,
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(42),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              textStyle: const TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}
