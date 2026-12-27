import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/design_system/app_colors.dart';
import '../../../../core/design_system/app_spacing.dart';
import '../../../../core/design_system/app_typography.dart';
import '../../../../core/di/injection_container.dart' as di;
import '../../domain/entities/clinical_kpi_entity.dart';
import '../cubit/clinical_kpis_cubit.dart';
import '../cubit/clinical_kpis_state.dart';

class ClinicalKpisScreen extends StatefulWidget {
  final String patientName;
  final String patientMrn;
  final ClinicalKpisCubit? cubitOverride;

  const ClinicalKpisScreen({
    super.key,
    this.patientName = 'عبدالرحمن الشهري',
    this.patientMrn = 'MRN-2026-9021',
    this.cubitOverride,
  });

  @override
  State<ClinicalKpisScreen> createState() => _ClinicalKpisScreenState();
}

class _ClinicalKpisScreenState extends State<ClinicalKpisScreen> {
  late final ClinicalKpisCubit _cubit;
  late final bool _ownsCubit;

  @override
  void initState() {
    super.initState();
    if (widget.cubitOverride != null) {
      _cubit = widget.cubitOverride!;
      _ownsCubit = false;
    } else {
      _cubit = di.sl<ClinicalKpisCubit>();
      _ownsCubit = true;
      _cubit.loadClinicalKpis();
    }
  }

  @override
  void dispose() {
    if (_ownsCubit) {
      _cubit.close();
    }
    super.dispose();
  }

  void _openPublishBottomSheet() {
    final periodController =
        TextEditingController(text: 'الربع الأول 2027 - العالمية للرعاية المنزلية');
    final occupancyController = TextEditingController(text: '91.0');
    final notesController = TextEditingController();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.getSurface(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsetsDirectional.only(
            start: AppSpacing.md,
            end: AppSpacing.md,
            top: AppSpacing.md,
            bottom: MediaQuery.of(sheetContext).viewInsets.bottom + AppSpacing.md,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'اعتماد تقرير مؤشرات جديد',
                  style: TextStyle(
                    fontFamily: AppTypography.fontFamilyCairo,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.getHeading(sheetContext),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                TextField(
                  controller: periodController,
                  style: const TextStyle(
                    fontFamily: AppTypography.fontFamilyCairo,
                  ),
                  decoration: InputDecoration(
                    labelText: 'فترة التقرير',
                    labelStyle: const TextStyle(
                      fontFamily: AppTypography.fontFamilyCairo,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                TextField(
                  controller: occupancyController,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(
                    fontFamily: AppTypography.fontFamilyTajawal,
                  ),
                  decoration: InputDecoration(
                    labelText: 'نسبة إشغال الأسرة (%)',
                    labelStyle: const TextStyle(
                      fontFamily: AppTypography.fontFamilyCairo,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                TextField(
                  controller: notesController,
                  maxLines: 2,
                  style: const TextStyle(
                    fontFamily: AppTypography.fontFamilyCairo,
                  ),
                  decoration: InputDecoration(
                    labelText: 'التوصيات التنفيذية وملاحظات الجودة',
                    labelStyle: const TextStyle(
                      fontFamily: AppTypography.fontFamilyCairo,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                ElevatedButton(
                  onPressed: () {
                    final occupancy =
                        double.tryParse(occupancyController.text.trim()) ??
                            88.5;
                    _cubit.publishClinicalKpi(
                      reportPeriod: periodController.text.trim(),
                      bedOccupancyRate: occupancy,
                      notes: notesController.text.trim().isNotEmpty
                          ? notesController.text.trim()
                          : 'تقرير معتمد وفق معايير الجودة CBAHI',
                    );
                    Navigator.of(sheetContext).pop();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryTeal,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'اعتماد ونشر التقرير',
                    style: TextStyle(
                      fontFamily: AppTypography.fontFamilyCairo,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: AppBar(
          title: const Text(
            'مؤشرات جودة الرعاية المنزلية',
            style: TextStyle(
              fontFamily: AppTypography.fontFamilyCairo,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        body: BlocConsumer<ClinicalKpisCubit, ClinicalKpisState>(
          bloc: _cubit,
          listener: (context, state) {
            if (state is ClinicalKpiPublishedSuccess) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'تم اعتماد ونشر تقرير مؤشرات الأداء التنفيذية بنجاح',
                    style: TextStyle(fontFamily: AppTypography.fontFamilyCairo),
                  ),
                ),
              );
            }
          },
          builder: (context, state) {
            if (state is ClinicalKpisLoading || state is ClinicalKpisInitial) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state is ClinicalKpisError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        state.message,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: AppTypography.fontFamilyCairo,
                          color: AppColors.getHeading(context),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      ElevatedButton(
                        onPressed: () => _cubit.loadClinicalKpis(),
                        child: const Text(
                          'إعادة المحاولة',
                          style: TextStyle(
                            fontFamily: AppTypography.fontFamilyCairo,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }

            final kpis = state is ClinicalKpisLoaded
                ? state.kpis
                : state is ClinicalKpiPublishedSuccess
                    ? state.kpis
                    : const <ClinicalKpiEntity>[];

            return ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.md,
                32,
              ),
              children: [
                _buildExecutiveHeaderCard(
                  context,
                  kpis.isNotEmpty ? kpis.first : null,
                ),
                const SizedBox(height: AppSpacing.md),
                if (kpis.isEmpty)
                  _buildEmptyState(context)
                else ...[
                  _buildKpiGrid(context, kpis.first),
                  const SizedBox(height: AppSpacing.md),
                  _buildQualityNotesCard(context, kpis.first),
                  const SizedBox(height: AppSpacing.md),
                  ElevatedButton.icon(
                    onPressed: _openPublishBottomSheet,
                    icon: const Icon(Icons.analytics_outlined),
                    label: const Text(
                      'اعتماد تقرير مؤشرات جديد',
                      style: TextStyle(
                        fontFamily: AppTypography.fontFamilyCairo,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryTeal,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        vertical: 14,
                        horizontal: 16,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildExecutiveHeaderCard(
    BuildContext context,
    ClinicalKpiEntity? kpi,
  ) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.getSurface(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.getBorder(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 4,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                widget.patientName,
                style: TextStyle(
                  fontFamily: AppTypography.fontFamilyCairo,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.getHeading(context),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.getPrimaryLight(context),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  widget.patientMrn,
                  style: const TextStyle(
                    fontFamily: AppTypography.fontFamilyTajawal,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryTeal,
                  ),
                ),
              ),
            ],
          ),
          if (kpi != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                Text(
                  kpi.reportPeriod,
                  style: TextStyle(
                    fontFamily: AppTypography.fontFamilyCairo,
                    fontSize: 13,
                    color: AppColors.getTextSecondary(context),
                  ),
                ),
                Text(
                  kpi.name,
                  style: const TextStyle(
                    fontFamily: AppTypography.fontFamilyTajawal,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryTeal,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildKpiGrid(BuildContext context, ClinicalKpiEntity kpi) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _buildKpiTile(
          context,
          title: 'إشغال الأسرة',
          value: '${kpi.bedOccupancyRate}%',
          color: AppColors.primaryTeal,
        ),
        _buildKpiTile(
          context,
          title: 'متوسط برادن',
          value: '${kpi.avgBradenScore}',
          color: AppColors.headingPetrol,
        ),
        _buildKpiTile(
          context,
          title: 'حالات السقوط العالية',
          value: '${kpi.highFallRiskCount}',
          color: AppColors.primaryTeal,
        ),
        _buildKpiTile(
          context,
          title: 'التجديد التلقائي للباقات',
          value: '${kpi.dischargeReadinessAvg}%',
          color: AppColors.successGreen,
        ),
        _buildKpiTile(
          context,
          title: 'زمن استجابة 937',
          value: '${kpi.avgTicketSlaHours} ساعة',
          color: AppColors.primaryTeal,
        ),
        _buildKpiTile(
          context,
          title: 'الالتزام بمواعيد الزيارات',
          value: '${kpi.preauthApprovalRate}%',
          color: AppColors.successGreen,
        ),
        _buildKpiTile(
          context,
          title: 'رضا المرضى',
          value: '${kpi.patientSatisfactionScore} / 5',
          color: AppColors.primaryTeal,
        ),
      ],
    );
  }

  Widget _buildKpiTile(
    BuildContext context, {
    required String title,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.getSurface(context),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            title,
            style: TextStyle(
              fontFamily: AppTypography.fontFamilyCairo,
              fontSize: 12,
              color: AppColors.getTextSecondary(context),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontFamily: AppTypography.fontFamilyTajawal,
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQualityNotesCard(BuildContext context, ClinicalKpiEntity kpi) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.getSurface(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.getBorder(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'التوصيات التنفيذية وملاحظات الجودة (CBAHI)',
            style: TextStyle(
              fontFamily: AppTypography.fontFamilyCairo,
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.getHeading(context),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            kpi.notes,
            style: TextStyle(
              fontFamily: AppTypography.fontFamilyCairo,
              fontSize: 13,
              color: AppColors.getHeading(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.getSurface(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.getBorder(context)),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.analytics_outlined,
            size: 40,
            color: AppColors.primaryTeal,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'لا توجد تقارير مؤشرات أداء مسجلة حالياً',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: AppTypography.fontFamilyCairo,
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.getHeading(context),
            ),
          ),
        ],
      ),
    );
  }
}

