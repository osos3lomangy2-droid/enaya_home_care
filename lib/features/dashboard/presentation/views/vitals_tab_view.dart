import 'package:enaya_home_care/core/design_system/widgets/enaya_loaders.dart';
import 'package:flutter/material.dart';
import '../../../../core/design_system/app_colors.dart';
import '../../../../core/design_system/app_spacing.dart';
import '../../../../core/design_system/widgets/enaya_card.dart';
import '../../../../core/design_system/widgets/responsive_content.dart';
import '../../../../core/logging/app_logger.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../auth/domain/entities/patient_entity.dart';

/// مؤشرات المريض الحيوية المسجلة فعلياً خلال زيارات الرعاية المنزلية
class VitalsTabView extends StatefulWidget {
  final PatientEntity patient;

  const VitalsTabView({super.key, required this.patient});

  @override
  State<VitalsTabView> createState() => _VitalsTabViewState();
}

class _VitalsTabViewState extends State<VitalsTabView> {
  bool _loading = true;
  bool _loadError = false;
  Map<String, String>? _latestVitals;
  String? _recordedAt;

  @override
  void initState() {
    super.initState();
    _fetchLatestVitals();
  }

  Future<void> _fetchLatestVitals() async {
    setState(() {
      _loading = true;
      _loadError = false;
    });
    try {
      final decoded = await ApiClient().getJson(
        '${ApiEndpoints.homeCareVisits}?role=patient',
      );
      if (decoded['visits'] is List) {
        final visits = (decoded['visits'] as List).whereType<Map>();
        Map<String, String>? found;
        String? when;
        for (final v in visits) {
          final mrn = (v['patient_mrn'] ?? '').toString();
          final name = (v['patient_name'] ?? '').toString();
          final matchesPatient =
              (widget.patient.mrn.isNotEmpty && mrn == widget.patient.mrn) ||
                  (widget.patient.name.isNotEmpty && name == widget.patient.name);
          if (!matchesPatient) continue;

          final bp = (v['blood_pressure'] ?? v['bp'] ?? '').toString().trim();
          final hr = (v['heart_rate'] ?? v['hr'] ?? '').toString().trim();
          final temp = (v['temperature'] ?? v['temp'] ?? '').toString().trim();
          final spo2 = (v['spo2'] ?? '').toString().trim();

          if (bp.isNotEmpty || hr.isNotEmpty || temp.isNotEmpty || spo2.isNotEmpty) {
            found = {
              if (bp.isNotEmpty) 'bp': bp,
              if (hr.isNotEmpty) 'hr': hr,
              if (temp.isNotEmpty) 'temp': temp,
              if (spo2.isNotEmpty) 'spo2': spo2,
            };
            when = (v['scheduled_at'] ?? v['visit_date'] ?? '').toString();
            break;
          }
        }
        if (mounted) {
          setState(() {
            _latestVitals = found;
            _recordedAt = when;
            _loading = false;
          });
        }
        return;
      }
      if (mounted) {
        setState(() {
          _loading = false;
          _loadError = true;
        });
      }
    } catch (e) {
      AppLogger.warn('VitalsTabView', 'Failed to load vitals', e);
      if (mounted) {
        setState(() {
          _loading = false;
          _loadError = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    return RefreshIndicator(
      onRefresh: _fetchLatestVitals,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.xl,
        ),
        child: ResponsiveContent(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // رأس دافئ وبسيط بدون زحام
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.darkSurfaceHigh
                            : AppColors.primaryTeal.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        Icons.favorite_rounded,
                        color: AppColors.getPrimary(context),
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.smd),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'اطمئنانك يبدأ من هنا',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppColors.getTextPrimary(context),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${widget.patient.name} • ملف ${widget.patient.mrn}',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.getTextSecondary(context),
                              fontFeatures: const [FontFeature.tabularFigures()],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              if (_loading)
                const EnayaSkeletonList(itemCount: 2, showKpiHeader: true, shrinkWrap: true, padding: EdgeInsets.zero)
              else if (_latestVitals != null)
                EnayaCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'أحدث القراءات من زيارتك المنزلية',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppColors.getTextPrimary(context),
                        ),
                      ),
                      if (_recordedAt != null && _recordedAt!.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          _recordedAt!,
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.getTextSecondary(context),
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                      const SizedBox(height: AppSpacing.smd),
                      Row(
                        children: [
                          Expanded(
                            child: _HomeVitalTile(
                              label: 'ضغط الدم',
                              value: _latestVitals!['bp'] != null
                                  ? '${_latestVitals!['bp']} mmHg'
                                  : '—',
                              icon: Icons.favorite_rounded,
                              forceLtr: true,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: _HomeVitalTile(
                              label: 'النبض',
                              value: _latestVitals!['hr'] != null
                                  ? '${_latestVitals!['hr']} نبضة/د'
                                  : '—',
                              icon: Icons.timeline_rounded,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Row(
                        children: [
                          Expanded(
                            child: _HomeVitalTile(
                              label: 'الحرارة',
                              value: _latestVitals!['temp'] != null
                                  ? '${_latestVitals!['temp']} °C'
                                  : '—',
                              icon: Icons.thermostat_rounded,
                              forceLtr: true,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: _HomeVitalTile(
                              label: 'الأكسجين (SpO₂)',
                              value: _latestVitals!['spo2'] != null
                                  ? '${_latestVitals!['spo2']}%'
                                  : '—',
                              icon: Icons.air_rounded,
                              forceLtr: true,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                )
              else
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: AppSpacing.xl,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.getSurface(context),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppColors.darkSurfaceHigh
                              : AppColors.successBgLight,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          _loadError
                              ? Icons.wifi_off_rounded
                              : Icons.spa_rounded,
                          size: 26,
                          color: _loadError
                              ? AppColors.getTextSecondary(context)
                              : (isDark
                                  ? AppColors.successGreenDark
                                  : AppColors.successGreen),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.smd),
                      Text(
                        _loadError
                            ? 'تعذر تحديث قراءاتك الآن'
                            : 'صحتك في أيدٍ أمينة',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppColors.getTextPrimary(context),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _loadError
                            ? 'اسحب للأسفل لإعادة المحاولة عندما يعود الاتصال.'
                            : 'لا توجد قراءات مسجلة بعد — ستظهر هنا تلقائياً فور إتمام أول زيارة منزلية.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          height: 1.5,
                          color: AppColors.getTextSecondary(context),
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
}

class _HomeVitalTile extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final bool forceLtr;

  const _HomeVitalTile({
    required this.label,
    required this.value,
    required this.icon,
    this.forceLtr = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.smd),
      decoration: BoxDecoration(
        color: AppColors.getSurfaceHigh(context),
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 15, color: AppColors.getPrimary(context)),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.getTextSecondary(context),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textDirection: forceLtr ? TextDirection.ltr : null,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.getTextPrimary(context),
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
