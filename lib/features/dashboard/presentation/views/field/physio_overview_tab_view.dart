import 'package:enaya_home_care/core/design_system/widgets/enaya_loaders.dart';
import 'package:flutter/material.dart';
import '../../../../../core/design_system/app_colors.dart';
import '../../../../../core/design_system/app_spacing.dart';
import '../../../../../core/design_system/widgets/enaya_card.dart';
import '../../../../../core/design_system/widgets/enaya_empty_state.dart';
import '../../../../../core/network/api_client.dart';
import '../../../../../core/network/api_endpoints.dart';
import '../../../../auth/domain/entities/hospital_user_entity.dart';
import '../../../../home_care/domain/models/home_care_visit_model.dart';
import '../../../../home_care/presentation/views/field/field_trip_screen.dart';
import '../../../../visit_closure/presentation/views/visit_closure_screen.dart';

/// لوحة متابعة أخصائي العلاج الطبيعي والتأهيل المنزلي (مربوطة مباشرة بـ /api/homecare/visits)
class PhysioOverviewTabView extends StatefulWidget {
  final HospitalUserEntity user;
  final ValueChanged<int> onNavigateToTab;
  final ApiClient? apiClient;

  const PhysioOverviewTabView({
    super.key,
    required this.user,
    required this.onNavigateToTab,
    this.apiClient,
  });

  @override
  State<PhysioOverviewTabView> createState() => _PhysioOverviewTabViewState();
}

class _PhysioOverviewTabViewState extends State<PhysioOverviewTabView> {
  late final ApiClient _apiClient = widget.apiClient ?? ApiClient();
  List<HomeCareVisitModel> _visits = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadPhysioVisits();
  }

  Future<void> _loadPhysioVisits() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final data = await _apiClient.getJson('${ApiEndpoints.homeCareVisits}?role=physio');
      final rawList = (data['visits'] as List<dynamic>? ?? const []);
      final parsed = rawList
          .whereType<Map<String, dynamic>>()
          .map(HomeCareVisitModel.fromJson)
          .toList();
      if (!mounted) return;
      setState(() {
        _visits = parsed;
        _isLoading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = e.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = 'تعذر تحميل جلسات العلاج الطبيعي من الخادم. تحقق من الاتصال وحاول مرة أخرى.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final completedCount =
        _visits.where((v) => v.status == HomeCareVisitStatus.completed).length;

    return RefreshIndicator(
      onRefresh: _loadPhysioVisits,
      color: AppColors.primaryTeal,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.md, AppSpacing.md, 108),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            EnayaCard(
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 26,
                    backgroundColor: AppColors.primaryTeal.withValues(alpha: 0.14),
                    child: const Icon(
                      Icons.accessibility_new_rounded,
                      color: AppColors.primaryTeal,
                      size: 28,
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
                            fontWeight: FontWeight.w700,
                            color: AppColors.getHeading(context),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          widget.user.licenseNumber.isNotEmpty
                              ? '${widget.user.specializationLabel.isNotEmpty ? widget.user.specializationLabel : "أخصائي علاج طبيعي منزلي"} • ترخيص ${widget.user.licenseNumber}'
                              : (widget.user.specializationLabel.isNotEmpty
                                  ? widget.user.specializationLabel
                                  : 'أخصائي علاج طبيعي منزلي'),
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
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: _metricCard(
                    context,
                    'جلسات اليوم',
                    '${_visits.length}',
                    'مجدولة بالمنزل',
                    AppColors.primaryTeal,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: _metricCard(
                    context,
                    'الجلسات المكتملة',
                    '$completedCount',
                    'موثقة في النظام',
                    AppColors.accentEmerald,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'جلسات العلاج الطبيعي المجدولة',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.getHeading(context),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            if (_isLoading)
              const EnayaSkeletonList(itemCount: 3, shrinkWrap: true, padding: EdgeInsets.zero)
            else if (_errorMessage != null)
              EnayaEmptyState.networkError(
                title: 'تعذر تحميل جلسات العلاج الطبيعي',
                message: _errorMessage!,
                onRetry: _loadPhysioVisits,
              )
            else if (_visits.isEmpty)
              EnayaEmptyState(
                icon: Icons.accessibility_new_outlined,
                title: 'لا توجد جلسات علاج طبيعي مجدولة حالياً',
                message: 'اسحب للأسفل لتحديث قائمة الزيارات المنزلية المجدولة لك.',
                actionLabel: 'تحديث القائمة',
                onAction: _loadPhysioVisits,
              )
            else
              ..._visits.map((visit) => Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: EnayaCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  visit.patientName.isNotEmpty ? visit.patientName : 'مريض',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.getHeading(context),
                                  ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: AppColors.primaryTeal.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
                                ),
                                child: Text(
                                  visit.status.label,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.primaryTeal,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            [
                              if (visit.serviceTitle.isNotEmpty) visit.serviceTitle,
                              if (visit.fullAddress.isNotEmpty) visit.fullAddress,
                              '${visit.scheduledTime.year}-${visit.scheduledTime.month.toString().padLeft(2, '0')}-${visit.scheduledTime.day.toString().padLeft(2, '0')} ${visit.scheduledTime.hour.toString().padLeft(2, '0')}:${visit.scheduledTime.minute.toString().padLeft(2, '0')}',
                            ].join(' • '),
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.getTextSecondary(context),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Row(
                            children: [
                              Expanded(
                                child: ElevatedButton.icon(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.primaryTeal,
                                    foregroundColor: Colors.white,
                                  ),
                                  onPressed: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => FieldTripScreen(
                                        initialVisit: visit,
                                        currentUser: widget.user,
                                      ),
                                    ),
                                  ),
                                  icon: const Icon(Icons.directions_rounded, size: 18),
                                  label: const Text('فتح الزيارة'),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => VisitClosureScreen(
                                        patientId: visit.id,
                                        patientName: visit.patientName,
                                        patientMrn: visit.patientMrn,
                                        patientPhone: visit.patientPhone,
                                      ),
                                    ),
                                  ),
                                  icon: const Icon(Icons.draw_rounded, size: 18),
                                  label: const Text('إغلاق وتوقيع'),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  )),
          ],
        ),
      ),
    );
  }

  Widget _metricCard(BuildContext context, String title, String value, String sub, Color accent) {
    return EnayaCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(fontSize: 12, color: AppColors.getTextSecondary(context))),
          const SizedBox(height: 4),
          Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: accent)),
          Text(sub, style: TextStyle(fontSize: 12, color: AppColors.getTextSecondary(context))),
        ],
      ),
    );
  }
}
