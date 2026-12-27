import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/design_system/app_colors.dart';
import '../../../../core/design_system/app_spacing.dart';
import '../../../../core/design_system/app_typography.dart';
import '../../../../core/design_system/widgets/enaya_card.dart';
import '../../../../core/di/injection_container.dart';
import '../../domain/entities/medical_report_entity.dart';
import '../cubit/medical_reports_cubit.dart';
import '../cubit/medical_reports_state.dart';

class MedicalReportsScreen extends StatelessWidget {
  final int patientId;
  final String patientName;
  final String patientMrn;
  final bool isEmbedded;

  const MedicalReportsScreen({
    super.key,
    required this.patientId,
    required this.patientName,
    required this.patientMrn,
    this.isEmbedded = false,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<MedicalReportsCubit>()
        ..fetchReports(
          patientId: patientId,
          mrn: patientMrn,
        ),
      child: _MedicalReportsView(
        patientName: patientName,
        patientMrn: patientMrn,
        isEmbedded: isEmbedded,
      ),
    );
  }
}

class _MedicalReportsView extends StatelessWidget {
  final String patientName;
  final String patientMrn;
  final bool isEmbedded;

  const _MedicalReportsView({
    required this.patientName,
    required this.patientMrn,
    this.isEmbedded = false,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.getBackground(context),
      appBar: isEmbedded
          ? null
          : AppBar(
        title: const Text(
          'التقارير والفحوصات الطبية',
          style: TextStyle(
            fontFamily: AppTypography.headingFont,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: AppColors.getSurface(context),
        foregroundColor: AppColors.getHeading(context),
      ),
      body: BlocBuilder<MedicalReportsCubit, MedicalReportsState>(
        builder: (context, state) {
          if (state is MedicalReportsLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is MedicalReportsError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.error_outline_rounded, size: 48, color: AppColors.vitalCritical),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      state.message,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppColors.getTextSecondary(context), fontSize: 14),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryTeal,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () => context.read<MedicalReportsCubit>().fetchReports(mrn: patientMrn),
                      child: const Text('إعادة المحاولة'),
                    ),
                  ],
                ),
              ),
            );
          }

          if (state is MedicalReportsLoaded) {
            return RefreshIndicator(
              onRefresh: () async {
                await context.read<MedicalReportsCubit>().fetchReports(mrn: patientMrn);
              },
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.md),
                children: [
                  _buildPatientHeader(context),
                  const SizedBox(height: AppSpacing.md),
                  _buildFilterChips(context, state.activeFilter),
                  const SizedBox(height: AppSpacing.md),
                  if (state.filteredReports.isEmpty)
                    _buildEmptyState(context)
                  else
                    ...state.filteredReports.map((report) => _buildReportCard(context, report)),
                  const SizedBox(height: AppSpacing.xl),
                ],
              ),
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildPatientHeader(BuildContext context) {
    return EnayaCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.primaryTeal.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.assignment_turned_in_outlined,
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
                  patientName,
                  style: const TextStyle(
                    fontFamily: AppTypography.headingFont,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'رقم الملف الطبي: $patientMrn • سجل التقارير المعتمد',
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
    );
  }

  Widget _buildFilterChips(BuildContext context, MedicalReportType? activeFilter) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _buildChip(
            context,
            title: 'الكل',
            isSelected: activeFilter == null,
            onTap: () => context.read<MedicalReportsCubit>().setFilter(null),
          ),
          const SizedBox(width: 8),
          _buildChip(
            context,
            title: 'تحاليل مخبرية',
            isSelected: activeFilter == MedicalReportType.lab,
            onTap: () => context.read<MedicalReportsCubit>().setFilter(MedicalReportType.lab),
          ),
          const SizedBox(width: 8),
          _buildChip(
            context,
            title: 'أشعة وتصوير',
            isSelected: activeFilter == MedicalReportType.radiology,
            onTap: () => context.read<MedicalReportsCubit>().setFilter(MedicalReportType.radiology),
          ),
          const SizedBox(width: 8),
          _buildChip(
            context,
            title: 'تقييم تأهيلي',
            isSelected: activeFilter == MedicalReportType.rehab,
            onTap: () => context.read<MedicalReportsCubit>().setFilter(MedicalReportType.rehab),
          ),
        ],
      ),
    );
  }

  Widget _buildChip(
    BuildContext context, {
    required String title,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryTeal : AppColors.getSurface(context),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppColors.primaryTeal : AppColors.getBorder(context),
          ),
        ),
        child: Text(
          title,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            color: isSelected ? Colors.white : AppColors.getTextPrimary(context),
            fontFamily: AppTypography.bodyFont,
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 40),
        child: Column(
          children: [
            Icon(Icons.folder_open_rounded, size: 48, color: AppColors.getTextSecondary(context).withValues(alpha: 0.5)),
            const SizedBox(height: 12),
            Text(
              'لا توجد تقارير في هذا القسم حالياً',
              style: TextStyle(fontSize: 14, color: AppColors.getTextSecondary(context)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReportCard(BuildContext context, MedicalReportEntity report) {
    IconData typeIcon;
    Color iconColor;
    switch (report.reportType) {
      case MedicalReportType.lab:
        typeIcon = Icons.science_outlined;
        iconColor = AppColors.primaryTeal;
        break;
      case MedicalReportType.radiology:
        typeIcon = Icons.medical_services_outlined;
        iconColor = AppColors.headingPetrol;
        break;
      case MedicalReportType.rehab:
        typeIcon = Icons.accessibility_new_rounded;
        iconColor = AppColors.accentEmerald;
        break;
      case MedicalReportType.clinicalSummary:
        typeIcon = Icons.summarize_outlined;
        iconColor = AppColors.primaryTeal;
        break;
    }

    Color statusColor;
    switch (report.statusFlag) {
      case MedicalReportStatus.normal:
        statusColor = AppColors.vitalNormal;
        break;
      case MedicalReportStatus.abnormal:
        statusColor = AppColors.headingPetrol;
        break;
      case MedicalReportStatus.critical:
        statusColor = AppColors.vitalCritical;
        break;
    }

    final dateStr = '${report.date.year}/${report.date.month.toString().padLeft(2, '0')}/${report.date.day.toString().padLeft(2, '0')}';

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: EnayaCard(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Row: Type icon + Title + Status badge in responsive Wrap
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: iconColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(typeIcon, color: iconColor, size: 22),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        report.title,
                        style: const TextStyle(
                          fontFamily: AppTypography.headingFont,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          Text(
                            '${report.reportTypeLabel} • $dateStr',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.getTextSecondary(context),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                            decoration: BoxDecoration(
                              color: statusColor.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: statusColor.withValues(alpha: 0.3)),
                            ),
                            child: Text(
                              report.statusFlagLabel,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: statusColor,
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

            if (report.resultValue.isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.getSurface(context),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.getBorder(context)),
                ),
                child: SizedBox(
                  width: double.infinity,
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        'النتيجة: ${report.resultValue}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                      if (report.normalRange.isNotEmpty)
                        Text(
                          'المعدل المرجعي: ${report.normalRange}',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.getTextSecondary(context),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],

            if (report.summary.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(
                report.summary,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.getTextSecondary(context),
                  height: 1.35,
                ),
              ),
            ],

            const SizedBox(height: 12),
            const Divider(height: 1),
            const SizedBox(height: 8),

            // Actions row: Details button & PDF preview button
            SizedBox(
              width: double.infinity,
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  TextButton.icon(
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
                      alignment: AlignmentDirectional.centerStart,
                    ),
                    onPressed: () => _showReportDetailsModal(context, report),
                    icon: const Icon(Icons.description_outlined, size: 16),
                    label: const Text(
                      'التفاصيل السريرية',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                  ),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primaryTeal,
                      side: BorderSide(color: AppColors.primaryTeal.withValues(alpha: 0.5)),
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    onPressed: () => _showPdfReportDialog(context, report),
                    icon: const Icon(Icons.picture_as_pdf_outlined, size: 15),
                    label: const Text(
                      'التقرير الرسمي (PDF)',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showReportDetailsModal(BuildContext context, MedicalReportEntity report) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          decoration: BoxDecoration(
            color: AppColors.getSurface(context),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          padding: const EdgeInsets.all(AppSpacing.lg),
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.85,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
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
              const SizedBox(height: 16),
              Text(
                report.title,
                style: const TextStyle(
                  fontFamily: AppTypography.headingFont,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'رقم التقرير: ${report.reportNumber} • ${report.laboratoryName}',
                style: TextStyle(fontSize: 12, color: AppColors.getTextSecondary(context)),
              ),
              const SizedBox(height: 16),
              const Divider(height: 1),
              const SizedBox(height: 12),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildDetailRow(context, 'الطبيب المشرف:', report.doctorName),
                      _buildDetailRow(context, 'تاريخ الاعتماد:', '${report.date.year}/${report.date.month}/${report.date.day}'),
                      if (report.resultValue.isNotEmpty)
                        _buildDetailRow(context, 'النتيجة المعتمدة:', report.resultValue),
                      if (report.normalRange.isNotEmpty)
                        _buildDetailRow(context, 'المعدل الطبيعي:', report.normalRange),
                      const SizedBox(height: 12),
                      const Text(
                        'الخلاصة والنتائج السريرية:',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.getBackground(context),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.getBorder(context)),
                        ),
                        child: Text(
                          report.summary.isNotEmpty ? report.summary : 'لا توجد ملاحظات إضافية.',
                          style: const TextStyle(fontSize: 13, height: 1.4),
                        ),
                      ),
                      if (report.recommendations.isNotEmpty) ...[
                        const SizedBox(height: 14),
                        const Text(
                          'توصيات الطبيب وخطة المتابعة:',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.primaryTeal.withValues(alpha: 0.05),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppColors.primaryTeal.withValues(alpha: 0.2)),
                          ),
                          child: Text(
                            report.recommendations,
                            style: const TextStyle(fontSize: 13, height: 1.4),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryTeal,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  onPressed: () {
                    Navigator.pop(ctx);
                    _showPdfReportDialog(context, report);
                  },
                  icon: const Icon(Icons.picture_as_pdf_outlined, size: 18),
                  label: const Text('معاينة وطباعة التقرير الطبي المعتمد'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDetailRow(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: TextStyle(fontSize: 13, color: AppColors.getTextSecondary(context)),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  void _showPdfReportDialog(BuildContext context, MedicalReportEntity report) {
    showDialog(
      context: context,
      builder: (dialogCtx) {
        return AlertDialog(
          backgroundColor: AppColors.getSurface(context),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(
            children: [
              const Icon(Icons.verified_rounded, color: AppColors.primaryTeal, size: 24),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'تقرير طبي رسمي معتمد',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                report.title,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
              ),
              const SizedBox(height: 6),
              Text(
                'الرقم المرجعي: ${report.reportNumber}\nالمريض: ${report.patientName} (${report.patientMrn})\nالطبيب المعالج: ${report.doctorName}\nالجهة: ${report.laboratoryName}',
                style: TextStyle(fontSize: 12, color: AppColors.getTextSecondary(context), height: 1.4),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.vitalNormal.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.vitalNormal.withValues(alpha: 0.3)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.qr_code_2_rounded, size: 28, color: AppColors.vitalNormal),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'يحمل هذا التقرير رمز توثيق إلكتروني معتمد رسمياً من العالمية للرعاية المنزلية.',
                        style: TextStyle(fontSize: 12, color: AppColors.vitalNormal),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogCtx),
              child: const Text('إغلاق'),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryTeal,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.pop(dialogCtx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('تم تنزيل وحفظ التقرير الطبي (${report.reportNumber}) بنجاح'),
                    backgroundColor: AppColors.vitalNormal,
                  ),
                );
              },
              icon: const Icon(Icons.download_rounded, size: 16),
              label: const Text('تحميل التقرير (PDF)'),
            ),
          ],
        );
      },
    );
  }
}
