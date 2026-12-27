import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/design_system/app_colors.dart';
import '../../../../core/design_system/app_spacing.dart';
import '../../../../core/design_system/app_typography.dart';
import '../../../../core/di/injection_container.dart' as di;
import '../../domain/entities/medical_consent_entity.dart';
import '../cubit/medical_consents_cubit.dart';
import '../cubit/medical_consents_state.dart';

class MedicalConsentsScreen extends StatefulWidget {
  final int patientId;
  final String patientName;
  final String patientMrn;
  final MedicalConsentsCubit? cubitOverride;

  const MedicalConsentsScreen({
    super.key,
    this.patientId = 101,
    this.patientName = 'عبدالرحمن الشهري',
    this.patientMrn = 'MRN-2026-9021',
    this.cubitOverride,
  });

  @override
  State<MedicalConsentsScreen> createState() => _MedicalConsentsScreenState();
}

class _MedicalConsentsScreenState extends State<MedicalConsentsScreen> {
  late final MedicalConsentsCubit _cubit;
  late final bool _ownsCubit;

  @override
  void initState() {
    super.initState();
    if (widget.cubitOverride != null) {
      _cubit = widget.cubitOverride!;
      _ownsCubit = false;
    } else {
      _cubit = di.sl<MedicalConsentsCubit>();
      _ownsCubit = true;
      _cubit.loadConsents(
        patientId: widget.patientId,
        mrn: widget.patientMrn,
      );
    }
  }

  @override
  void dispose() {
    if (_ownsCubit) {
      _cubit.close();
    }
    super.dispose();
  }

  String _consentTypeLabel(String type) {
    switch (type) {
      case 'pdpl_privacy':
        return 'إقرار الخصوصية PDPL';
      case 'family_delegation':
        return 'تفويض ولي الأمر';
      case 'invasive_procedure':
        return 'موافقة إجراء تداخلي';
      case 'home_care_agreement':
        return 'اتفاقية الرعاية المنزلية';
      default:
        return type;
    }
  }

  String _stateLabel(String state) {
    switch (state) {
      case 'pending_signature':
        return 'بانتظار التوقيع';
      case 'signed':
        return 'موقع ومعتمد إلكترونياً';
      case 'revoked':
        return 'ملغي / مسحوب';
      default:
        return state;
    }
  }

  Color _stateColor(String state) {
    switch (state) {
      case 'signed':
        return AppColors.successGreen;
      case 'revoked':
        return AppColors.primaryTeal;
      case 'pending_signature':
      default:
        return AppColors.headingPetrol;
    }
  }

  void _openSignBottomSheet(MedicalConsentEntity consent) {
    final nameController = TextEditingController(
      text: consent.guardianName.isNotEmpty
          ? consent.guardianName
          : 'خالد عبدالرحمن الشهري',
    );
    final idController = TextEditingController(
      text: consent.guardianNationalId.isNotEmpty
          ? consent.guardianNationalId
          : '1098765432',
    );
    final relationController = TextEditingController(
      text: consent.guardianRelation.isNotEmpty
          ? consent.guardianRelation
          : 'الابن - الوكيل الشرعي',
    );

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
                  'توقيع الإقرار إلكترونياً',
                  style: TextStyle(
                    fontFamily: AppTypography.fontFamilyCairo,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.getHeading(sheetContext),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                TextField(
                  controller: nameController,
                  style: const TextStyle(
                    fontFamily: AppTypography.fontFamilyCairo,
                  ),
                  decoration: InputDecoration(
                    labelText: 'اسم المفوض أو ولي الأمر',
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
                  controller: idController,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(
                    fontFamily: AppTypography.fontFamilyTajawal,
                  ),
                  decoration: InputDecoration(
                    labelText: 'رقم الهوية الوطنية للمفوض',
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
                  controller: relationController,
                  style: const TextStyle(
                    fontFamily: AppTypography.fontFamilyCairo,
                  ),
                  decoration: InputDecoration(
                    labelText: 'صلة القرابة بالمريض',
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
                    _cubit.signConsent(
                      consentId: consent.id,
                      guardianName: nameController.text.trim(),
                      guardianNationalId: idController.text.trim(),
                      guardianRelation: relationController.text.trim(),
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
                    'اعتماد التوقيع الرقمي',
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
            'الموافقات الطبية والتفويض الأسري',
            style: TextStyle(
              fontFamily: AppTypography.fontFamilyCairo,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        body: BlocConsumer<MedicalConsentsCubit, MedicalConsentsState>(
          bloc: _cubit,
          listener: (context, state) {
            if (state is MedicalConsentSignedSuccess) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'تم اعتماد التوقيع الإلكتروني للإقرار الطبي بنجاح',
                    style: TextStyle(fontFamily: AppTypography.fontFamilyCairo),
                  ),
                ),
              );
            }
          },
          builder: (context, state) {
            if (state is MedicalConsentsLoading ||
                state is MedicalConsentsInitial) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state is MedicalConsentsError) {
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
                        onPressed: () => _cubit.loadConsents(
                          patientId: widget.patientId,
                          mrn: widget.patientMrn,
                        ),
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

            final consents = state is MedicalConsentsLoaded
                ? state.consents
                : state is MedicalConsentSignedSuccess
                    ? state.consents
                    : const <MedicalConsentEntity>[];

            final signedCount =
                consents.where((c) => c.state == 'signed').length;
            final pendingCount =
                consents.where((c) => c.state == 'pending_signature').length;

            return ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.md,
                32,
              ),
              children: [
                _buildPatientHeaderCard(context),
                const SizedBox(height: AppSpacing.md),
                if (consents.isEmpty)
                  _buildEmptyState(context)
                else ...[
                  _buildSummaryStrip(context, signedCount, pendingCount),
                  const SizedBox(height: AppSpacing.md),
                  ...consents.map(
                    (item) => Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.md),
                      child: _buildConsentCard(context, item),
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

  Widget _buildPatientHeaderCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.getSurface(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.getBorder(context)),
      ),
      child: Wrap(
        spacing: 8,
        runSpacing: 4,
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Wrap(
            spacing: 10,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primaryTeal.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.person_outline_rounded,
                  color: AppColors.primaryTeal,
                  size: 22,
                ),
              ),
              Text(
                widget.patientName,
                style: TextStyle(
                  fontFamily: AppTypography.fontFamilyCairo,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.getHeading(context),
                ),
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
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
    );
  }

  Widget _buildSummaryStrip(
    BuildContext context,
    int signedCount,
    int pendingCount,
  ) {
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      children: [
        _buildMetricChip(
          context,
          label: 'الإقرارات الموقعة',
          value: '$signedCount',
        ),
        _buildMetricChip(
          context,
          label: 'بانتظار التوقيع',
          value: '$pendingCount',
        ),
      ],
    );
  }

  Widget _buildMetricChip(
    BuildContext context, {
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.getPrimaryLight(context),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Wrap(
        spacing: 6,
        runSpacing: 2,
        children: [
          Text(
            '$label:',
            style: TextStyle(
              fontFamily: AppTypography.fontFamilyCairo,
              fontSize: 12,
              color: AppColors.getTextSecondary(context),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontFamily: AppTypography.fontFamilyTajawal,
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.getHeading(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConsentCard(
    BuildContext context,
    MedicalConsentEntity item,
  ) {
    final statusColor = _stateColor(item.state);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.getSurface(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: statusColor.withValues(alpha: 0.35)),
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
                _consentTypeLabel(item.consentType),
                style: const TextStyle(
                  fontFamily: AppTypography.fontFamilyCairo,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primaryTeal,
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _stateLabel(item.state),
                  style: TextStyle(
                    fontFamily: AppTypography.fontFamilyCairo,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: statusColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            item.consentTitle,
            style: TextStyle(
              fontFamily: AppTypography.fontFamilyCairo,
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.getHeading(context),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            item.consentBody,
            style: TextStyle(
              fontFamily: AppTypography.fontFamilyCairo,
              fontSize: 13,
              color: AppColors.getTextSecondary(context),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              Text(
                item.name,
                style: const TextStyle(
                  fontFamily: AppTypography.fontFamilyTajawal,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primaryTeal,
                ),
              ),
              if (item.explainingDoctorName.isNotEmpty)
                Text(
                  item.explainingDoctorName,
                  style: TextStyle(
                    fontFamily: AppTypography.fontFamilyCairo,
                    fontSize: 12,
                    color: AppColors.getTextSecondary(context),
                  ),
                ),
            ],
          ),
          if (item.guardianName.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                _buildMetricChip(
                  context,
                  label: 'المفوض',
                  value: item.guardianName,
                ),
                if (item.guardianNationalId.isNotEmpty)
                  _buildMetricChip(
                    context,
                    label: 'الهوية',
                    value: item.guardianNationalId,
                  ),
                if (item.signatureRef.isNotEmpty)
                  _buildMetricChip(
                    context,
                    label: 'مرجع التوقيع',
                    value: item.signatureRef,
                  ),
              ],
            ),
          ],
          if (item.state == 'pending_signature') ...[
            const SizedBox(height: AppSpacing.md),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _openSignBottomSheet(item),
                icon: const Icon(Icons.draw_outlined),
                label: const Text(
                  'توقيع الإقرار إلكترونياً',
                  style: TextStyle(
                    fontFamily: AppTypography.fontFamilyCairo,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryTeal,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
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
            Icons.assignment_turned_in_outlined,
            size: 40,
            color: AppColors.primaryTeal,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'لا توجد موافقات أو إقرارات طبية مسجلة حالياً',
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

