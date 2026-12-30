import 'package:enaya_home_care/core/design_system/widgets/enaya_loaders.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/design_system/app_colors.dart';
import '../../../../core/design_system/app_spacing.dart';
import '../../../../core/design_system/app_typography.dart';
import '../../../../core/di/injection_container.dart';
import '../../domain/entities/home_lab_request_entity.dart';
import '../cubit/home_lab_cubit.dart';
import '../cubit/home_lab_state.dart';

class HomeLabScreen extends StatelessWidget {
  final int patientId;
  final String patientName;
  final String patientMrn;
  final String patientPhone;
  final HomeLabCubit? cubitOverride;

  const HomeLabScreen({
    super.key,
    required this.patientId,
    this.patientName = '',
    this.patientMrn = '',
    this.patientPhone = '',
    this.cubitOverride,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveName = patientName.trim();
    final effectiveMrn = patientMrn.trim();
    final effectivePhone = patientPhone.trim();

    if (cubitOverride != null) {
      return BlocProvider.value(
        value: cubitOverride!
          ..loadHomeLabRequests(
            mrn: effectiveMrn,
            phone: effectivePhone,
            patientId: patientId,
          ),
        child: _HomeLabBody(
          patientId: patientId,
          patientName: effectiveName,
          patientMrn: effectiveMrn,
        ),
      );
    }

    return BlocProvider(
      create: (_) => sl<HomeLabCubit>()
        ..loadHomeLabRequests(
          mrn: effectiveMrn,
          phone: effectivePhone,
          patientId: patientId,
        ),
      child: _HomeLabBody(
        patientId: patientId,
        patientName: effectiveName,
        patientMrn: effectiveMrn,
      ),
    );
  }
}

class _HomeLabBody extends StatelessWidget {
  final int patientId;
  final String patientName;
  final String patientMrn;

  const _HomeLabBody({
    required this.patientId,
    required this.patientName,
    required this.patientMrn,
  });

  void _showDetailsDialog(BuildContext context, HomeLabRequestEntity req) {
    final isResultsReady = req.state == 'results_ready';
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: Wrap(
              spacing: 8,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Icon(
                  isResultsReady
                      ? Icons.fact_check_rounded
                      : Icons.info_outline_rounded,
                  color: AppColors.primaryTeal,
                  size: 24,
                ),
                Text(
                  isResultsReady
                      ? 'ملخص النتائج المخبرية'
                      : 'إرشادات التحضير قبل السحب',
                  style: TextStyle(
                    fontFamily: AppTypography.fontFamilyTajawal,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: AppColors.getHeading(context),
                  ),
                ),
              ],
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    req.testPanelName,
                    style: const TextStyle(
                      fontFamily: AppTypography.fontFamilyTajawal,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: AppColors.primaryTeal,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    isResultsReady && req.resultsSummary.isNotEmpty
                        ? req.resultsSummary
                        : (req.preparationInstructions.isNotEmpty
                            ? req.preparationInstructions
                            : 'يرجى الصيام عن الطعام باستثناء الماء وفق الساعات المحددة.'),
                    style: TextStyle(
                      fontFamily: AppTypography.fontFamilyCairo,
                      fontSize: 13,
                      color: AppColors.getTextSecondary(context),
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              ElevatedButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryTeal,
                  foregroundColor: Colors.white,
                ),
                child: const Text(
                  'إغلاق',
                  style: TextStyle(
                    fontFamily: AppTypography.fontFamilyTajawal,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _openBookingSheet(BuildContext context) {
    final cubit = context.read<HomeLabCubit>();
    String selectedPanel = 'cbc_chem';
    int fastingHours = 8;
    final dateController = TextEditingController(text: '2026-11-30 09:00');
    final instructionsController = TextEditingController(
      text: 'الصيام عن الطعام باستثناء الماء لمدة 8 ساعات قبل سحب العينة.',
    );

    double panelPrice(String panel) {
      switch (panel) {
        case 'lipid_glucose':
          return 220.0;
        case 'cardiac_markers':
          return 420.0;
        case 'urine_culture':
          return 160.0;
        case 'general_checkup':
          return 550.0;
        default:
          return 280.0;
      }
    }

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            final price = panelPrice(selectedPanel);
            return Directionality(
              textDirection: TextDirection.rtl,
              child: Padding(
                padding: EdgeInsetsDirectional.only(
                  start: AppSpacing.md,
                  end: AppSpacing.md,
                  top: AppSpacing.md,
                  bottom: MediaQuery.of(ctx).viewInsets.bottom + AppSpacing.md,
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'حجز فحص مخبري منزلي',
                        style: TextStyle(
                          fontFamily: AppTypography.fontFamilyTajawal,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                          color: AppColors.getHeading(context),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'اختر باقة التحاليل الطبية',
                        style: TextStyle(
                          fontFamily: AppTypography.fontFamilyCairo,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                          color: AppColors.getHeading(context),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          ChoiceChip(
                            key: const Key('panel_cbc_chem'),
                            label: const Text('صورة دم ووظائف كلى'),
                            selected: selectedPanel == 'cbc_chem',
                            onSelected: (_) => setSheetState(
                                () => selectedPanel = 'cbc_chem'),
                          ),
                          ChoiceChip(
                            key: const Key('panel_lipid_glucose'),
                            label: const Text('السكر التراكمي والدهون'),
                            selected: selectedPanel == 'lipid_glucose',
                            onSelected: (_) => setSheetState(
                                () => selectedPanel = 'lipid_glucose'),
                          ),
                          ChoiceChip(
                            key: const Key('panel_general_checkup'),
                            label: const Text('الفحص الدوري الشامل'),
                            selected: selectedPanel == 'general_checkup',
                            onSelected: (_) => setSheetState(
                                () => selectedPanel = 'general_checkup'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        key: const Key('lab_scheduled_date_field'),
                        controller: dateController,
                        style: const TextStyle(
                          fontFamily: AppTypography.fontFamilyTajawal,
                          fontSize: 14,
                        ),
                        decoration: InputDecoration(
                          labelText: 'موعد الزيارة المنزلية',
                          labelStyle: const TextStyle(
                            fontFamily: AppTypography.fontFamilyCairo,
                            fontSize: 13,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          const Text(
                            'ساعات الصيام المطلوبة:',
                            style: TextStyle(
                              fontFamily: AppTypography.fontFamilyCairo,
                              fontSize: 13,
                            ),
                          ),
                          ChoiceChip(
                            label: const Text('بدون صيام'),
                            selected: fastingHours == 0,
                            onSelected: (_) =>
                                setSheetState(() => fastingHours = 0),
                          ),
                          ChoiceChip(
                            label: const Text('8 ساعات'),
                            selected: fastingHours == 8,
                            onSelected: (_) =>
                                setSheetState(() => fastingHours = 8),
                          ),
                          ChoiceChip(
                            label: const Text('12 ساعة'),
                            selected: fastingHours == 12,
                            onSelected: (_) =>
                                setSheetState(() => fastingHours = 12),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.primaryTeal.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          alignment: WrapAlignment.spaceBetween,
                          children: [
                            const Text(
                              'التكلفة المقدرة:',
                              style: TextStyle(
                                fontFamily: AppTypography.fontFamilyCairo,
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              '${price.toStringAsFixed(0)} ر.س',
                              style: const TextStyle(
                                fontFamily: AppTypography.fontFamilyTajawal,
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                                color: AppColors.primaryTeal,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        key: const Key('confirm_home_lab_booking_button'),
                        onPressed: () {
                          final scheduledDate =
                              dateController.text.trim().isEmpty
                                  ? '2026-11-30 09:00'
                                  : dateController.text.trim();
                          final instructions =
                              instructionsController.text.trim();
                          Navigator.of(sheetContext).pop();
                          cubit.bookHomeLab(
                            patientId: patientId,
                            testPanel: selectedPanel,
                            scheduledDate: scheduledDate,
                            fastingHours: fastingHours,
                            instructions: instructions,
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryTeal,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'تأكيد حجز سحب العينة',
                          style: TextStyle(
                            fontFamily: AppTypography.fontFamilyTajawal,
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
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

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'المختبر المنزلي وسحب العينات',
            style: TextStyle(
              fontFamily: AppTypography.fontFamilyTajawal,
              fontWeight: FontWeight.bold,
            ),
          ),
          backgroundColor: AppColors.primaryTeal,
          foregroundColor: Colors.white,
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: ElevatedButton.icon(
              key: const Key('open_book_home_lab_button'),
              onPressed: () => _openBookingSheet(context),
              icon: const Icon(Icons.biotech_rounded),
              label: const Text(
                'حجز فحص مخبري منزلي',
                style: TextStyle(
                  fontFamily: AppTypography.fontFamilyTajawal,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryTeal,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ),
        body: BlocConsumer<HomeLabCubit, HomeLabState>(
          listener: (context, state) {
            if (state is HomeLabLoaded) {
              if (state.errorMessage != null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      state.errorMessage!,
                      style: const TextStyle(
                        fontFamily: AppTypography.fontFamilyCairo,
                      ),
                    ),
                    backgroundColor: AppColors.primaryTeal,
                  ),
                );
                context.read<HomeLabCubit>().clearFeedback();
              } else if (state.successMessage != null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      state.successMessage!,
                      style: const TextStyle(
                        fontFamily: AppTypography.fontFamilyCairo,
                      ),
                    ),
                    backgroundColor: AppColors.successGreen,
                  ),
                );
                context.read<HomeLabCubit>().clearFeedback();
              }
            }
          },
          builder: (context, state) {
            if (state is HomeLabLoading || state is HomeLabInitial) {
              return const EnayaSkeletonList(itemCount: 4);
            }

            if (state is HomeLabError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Text(
                    state.message,
                    style: const TextStyle(
                      fontFamily: AppTypography.fontFamilyCairo,
                      color: AppColors.primaryTeal,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              );
            }

            final loaded = state as HomeLabLoaded;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildPatientHeader(context),
                  const SizedBox(height: AppSpacing.md),
                  _buildStagesCard(
                    context,
                    loaded.requests.isNotEmpty
                        ? loaded.requests.first.state
                        : 'sample_scheduled',
                  ),
                  const SizedBox(height: AppSpacing.md),
                  if (loaded.requests.isEmpty)
                    _buildEmptyState(context)
                  else
                    ...loaded.requests.map(
                      (req) => Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.md),
                        child: _buildRequestCard(context, req),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildPatientHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.primaryTeal.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(
          color: AppColors.primaryTeal.withValues(alpha: 0.25),
        ),
      ),
      child: Wrap(
        spacing: 12,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        alignment: WrapAlignment.spaceBetween,
        children: [
          Wrap(
            spacing: 10,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const Icon(
                Icons.science_rounded,
                color: AppColors.primaryTeal,
                size: 28,
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    patientName,
                    style: TextStyle(
                      fontFamily: AppTypography.fontFamilyTajawal,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: AppColors.getHeading(context),
                    ),
                  ),
                  Text(
                    'المختبر المنزلي وتتبع العينات',
                    style: TextStyle(
                      fontFamily: AppTypography.fontFamilyCairo,
                      fontSize: 12,
                      color: AppColors.getTextSecondary(context),
                    ),
                  ),
                ],
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.getSurface(context),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.getBorder(context)),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                patientMrn,
                style: const TextStyle(
                  fontFamily: AppTypography.fontFamilyTajawal,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                  color: AppColors.primaryTeal,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStagesCard(BuildContext context, String currentState) {
    final stages = [
      ('sample_scheduled', 'مجدولة'),
      ('sample_collected', 'تم السحب'),
      ('analyzing', 'قيد التحليل'),
      ('results_ready', 'النتائج جاهزة'),
    ];
    final activeIdx = stages.indexWhere((s) => s.$1 == currentState);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.getSurface(context),
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.getBorder(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'مراحل معالجة العينة المخبرية',
            style: TextStyle(
              fontFamily: AppTypography.fontFamilyTajawal,
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: AppColors.getHeading(context),
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: List.generate(stages.length, (index) {
              final reached = activeIdx >= index;
              return Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: reached
                      ? AppColors.primaryTeal.withValues(alpha: 0.14)
                      : AppColors.getBorder(context).withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  stages[index].$2,
                  style: TextStyle(
                    fontFamily: AppTypography.fontFamilyTajawal,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    color: reached
                        ? AppColors.primaryTeal
                        : AppColors.getTextSecondary(context),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Container(
      key: const Key('home_lab_empty_state'),
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.getSurface(context),
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.getBorder(context)),
      ),
      child: Column(
        children: [
          Icon(
            Icons.biotech_outlined,
            size: 40,
            color: AppColors.getTextSecondary(context),
          ),
          const SizedBox(height: 10),
          Text(
            'لا توجد طلبات مختبر منزلي حالياً',
            style: TextStyle(
              fontFamily: AppTypography.fontFamilyTajawal,
              fontWeight: FontWeight.bold,
              fontSize: 15,
              color: AppColors.getHeading(context),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            'يمكنك طلب زيارة سحب عينات منزلية عبر الزر أدناه.',
            style: TextStyle(
              fontFamily: AppTypography.fontFamilyCairo,
              fontSize: 13,
              color: AppColors.getTextSecondary(context),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildRequestCard(BuildContext context, HomeLabRequestEntity req) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.getSurface(context),
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.getBorder(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 6,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                req.testPanelName,
                style: TextStyle(
                  fontFamily: AppTypography.fontFamilyTajawal,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                  color: AppColors.getHeading(context),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.primaryTeal.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  req.stateName,
                  style: const TextStyle(
                    fontFamily: AppTypography.fontFamilyTajawal,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    color: AppColors.primaryTeal,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _infoLine(
            context,
            'باركود العينة: ',
            req.sampleBarcode,
            isNumber: true,
          ),
          const SizedBox(height: 4),
          _infoLine(context, 'أخصائي السحب: ', req.phlebotomistName),
          const SizedBox(height: 4),
          _infoLine(
            context,
            'ساعات الصيام المطلوبة: ',
            '${req.fastingHoursRequired} ساعات',
            isNumber: true,
          ),
          const SizedBox(height: 4),
          _infoLine(
            context,
            'موعد السحب: ',
            req.scheduledDate,
            isNumber: true,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                '${req.totalPrice.toStringAsFixed(0)} ر.س',
                style: const TextStyle(
                  fontFamily: AppTypography.fontFamilyTajawal,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                  color: AppColors.primaryTeal,
                ),
              ),
              OutlinedButton.icon(
                key: Key('lab_details_btn_${req.id}'),
                onPressed: () => _showDetailsDialog(context, req),
                icon: const Icon(Icons.description_outlined, size: 17),
                label: Text(
                  req.state == 'results_ready'
                      ? 'ملخص النتائج'
                      : 'إرشادات التحضير',
                  style: const TextStyle(
                    fontFamily: AppTypography.fontFamilyTajawal,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primaryTeal,
                  side: const BorderSide(color: AppColors.primaryTeal),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _infoLine(
    BuildContext context,
    String label,
    String value, {
    bool isNumber = false,
  }) {
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: label,
            style: TextStyle(
              fontFamily: AppTypography.fontFamilyCairo,
              fontSize: 13,
              color: AppColors.getTextSecondary(context),
            ),
          ),
          TextSpan(
            text: value,
            style: TextStyle(
              fontFamily: isNumber
                  ? AppTypography.fontFamilyTajawal
                  : AppTypography.fontFamilyCairo,
              fontWeight: FontWeight.w700,
              fontSize: 13,
              color: AppColors.getHeading(context),
            ),
          ),
        ],
      ),
    );
  }
}

