import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/design_system/app_colors.dart';
import '../../../../core/design_system/app_spacing.dart';
import '../../../../core/design_system/app_typography.dart';
import '../../../../core/di/injection_container.dart';
import '../../domain/entities/caregiver_request_entity.dart';
import '../cubit/caregivers_cubit.dart';
import '../cubit/caregivers_state.dart';

class CaregiverRequestsScreen extends StatelessWidget {
  final int patientId;
  final String patientName;
  final String patientMrn;
  final String patientPhone;
  final CaregiversCubit? cubitOverride;

  const CaregiverRequestsScreen({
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
          ..loadCaregiverRequests(
            mrn: effectiveMrn,
            phone: effectivePhone,
            patientId: patientId,
          ),
        child: _CaregiverRequestsBody(
          patientId: patientId,
          patientName: effectiveName,
          patientMrn: effectiveMrn,
        ),
      );
    }

    return BlocProvider(
      create: (_) => sl<CaregiversCubit>()
        ..loadCaregiverRequests(
          mrn: effectiveMrn,
          phone: effectivePhone,
          patientId: patientId,
        ),
      child: _CaregiverRequestsBody(
        patientId: patientId,
        patientName: effectiveName,
        patientMrn: effectiveMrn,
      ),
    );
  }
}

class _CaregiverRequestsBody extends StatelessWidget {
  final int patientId;
  final String patientName;
  final String patientMrn;

  const _CaregiverRequestsBody({
    required this.patientId,
    required this.patientName,
    required this.patientMrn,
  });

  void _openBookingSheet(BuildContext context) {
    final cubit = context.read<CaregiversCubit>();
    String selectedService = 'companion';
    String selectedShift = 'day_12h';
    String selectedGender = 'no_preference';
    final startDateController = TextEditingController(text: '2026-11-30');
    final requirementsController = TextEditingController();

    double estimatedCost(String shift) {
      switch (shift) {
        case 'night_12h':
          return 380.0;
        case 'full_24h':
          return 650.0;
        default:
          return 350.0;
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
            final cost = estimatedCost(selectedShift);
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
                        'حجز مرافق شخصي جديد',
                        style: TextStyle(
                          fontFamily: AppTypography.fontFamilyTajawal,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                          color: AppColors.getHeading(context),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'نوع الخدمة',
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
                            key: const Key('service_companion'),
                            label: const Text('جليس مسن'),
                            selected: selectedService == 'companion',
                            onSelected: (_) => setSheetState(
                                () => selectedService = 'companion'),
                          ),
                          ChoiceChip(
                            key: const Key('service_certified_aide'),
                            label: const Text('مساعد تمريضي'),
                            selected: selectedService == 'certified_aide',
                            onSelected: (_) => setSheetState(
                                () => selectedService = 'certified_aide'),
                          ),
                          ChoiceChip(
                            key: const Key('service_escort'),
                            label: const Text('مرافق مواعيد خارجية'),
                            selected: selectedService == 'escort',
                            onSelected: (_) =>
                                setSheetState(() => selectedService = 'escort'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'النوبة المطلوبة',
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
                            key: const Key('shift_day_12h'),
                            label: const Text('12 ساعة نهارية'),
                            selected: selectedShift == 'day_12h',
                            onSelected: (_) =>
                                setSheetState(() => selectedShift = 'day_12h'),
                          ),
                          ChoiceChip(
                            key: const Key('shift_night_12h'),
                            label: const Text('12 ساعة ليلية'),
                            selected: selectedShift == 'night_12h',
                            onSelected: (_) => setSheetState(
                                () => selectedShift = 'night_12h'),
                          ),
                          ChoiceChip(
                            key: const Key('shift_full_24h'),
                            label: const Text('24 ساعة'),
                            selected: selectedShift == 'full_24h',
                            onSelected: (_) =>
                                setSheetState(() => selectedShift = 'full_24h'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'تفضيل جنس المرافق',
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
                            label: const Text('لا يوجد تفضيل'),
                            selected: selectedGender == 'no_preference',
                            onSelected: (_) => setSheetState(
                                () => selectedGender = 'no_preference'),
                          ),
                          ChoiceChip(
                            label: const Text('أنثى'),
                            selected: selectedGender == 'female',
                            onSelected: (_) =>
                                setSheetState(() => selectedGender = 'female'),
                          ),
                          ChoiceChip(
                            label: const Text('ذكر'),
                            selected: selectedGender == 'male',
                            onSelected: (_) =>
                                setSheetState(() => selectedGender = 'male'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        key: const Key('caregiver_start_date_field'),
                        controller: startDateController,
                        style: const TextStyle(
                          fontFamily: AppTypography.fontFamilyTajawal,
                          fontSize: 14,
                        ),
                        decoration: InputDecoration(
                          labelText: 'تاريخ البدء',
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
                      TextField(
                        key: const Key('caregiver_requirements_field'),
                        controller: requirementsController,
                        maxLines: 2,
                        style: const TextStyle(
                          fontFamily: AppTypography.fontFamilyCairo,
                          fontSize: 14,
                        ),
                        decoration: InputDecoration(
                          labelText: 'متطلبات الرعاية الخاصة',
                          labelStyle: const TextStyle(
                            fontFamily: AppTypography.fontFamilyCairo,
                            fontSize: 13,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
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
                              '${cost.toStringAsFixed(0)} ر.س',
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
                        key: const Key('confirm_caregiver_booking_button'),
                        onPressed: () {
                          final startDate =
                              startDateController.text.trim().isEmpty
                                  ? '2026-11-30'
                                  : startDateController.text.trim();
                          final requirements =
                              requirementsController.text.trim();
                          Navigator.of(sheetContext).pop();
                          cubit.bookCaregiver(
                            patientId: patientId,
                            serviceType: selectedService,
                            shiftType: selectedShift,
                            startDate: startDate,
                            endDate: startDate,
                            genderPreference: selectedGender,
                            requirements: requirements,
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
                          'تأكيد حجز المرافق',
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
            'مرافق المريض والمساعدة اليومية',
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
              key: const Key('open_book_caregiver_button'),
              onPressed: () => _openBookingSheet(context),
              icon: const Icon(Icons.person_add_alt_1_rounded),
              label: const Text(
                'حجز مرافق جديد',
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
        body: BlocConsumer<CaregiversCubit, CaregiversState>(
          listener: (context, state) {
            if (state is CaregiversLoaded) {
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
                context.read<CaregiversCubit>().clearFeedback();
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
                context.read<CaregiversCubit>().clearFeedback();
              }
            }
          },
          builder: (context, state) {
            if (state is CaregiversLoading || state is CaregiversInitial) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state is CaregiversError) {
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

            final loaded = state as CaregiversLoaded;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildPatientHeader(context),
                  const SizedBox(height: AppSpacing.md),
                  _buildInfoBanner(context),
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
                Icons.support_agent_rounded,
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
                    'خدمات المرافق الشخصي المعتمدة',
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

  Widget _buildInfoBanner(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.getPrimaryLight(context),
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      ),
      child: Text(
        'يوفر العالمية للرعاية المنزلية مرافقين ومساعدين شخصيين معتمدين لرعاية كبار السن ومرافقة المرضى في المواعيد والفحوصات الخارجية.',
        style: TextStyle(
          fontFamily: AppTypography.fontFamilyCairo,
          fontSize: 13,
          color: AppColors.getHeading(context),
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Container(
      key: const Key('caregivers_empty_state'),
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.getSurface(context),
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.getBorder(context)),
      ),
      child: Column(
        children: [
          Icon(
            Icons.people_outline_rounded,
            size: 40,
            color: AppColors.getTextSecondary(context),
          ),
          const SizedBox(height: 10),
          Text(
            'لا توجد طلبات مرافقين حالياً',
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
            'يمكنك حجز مرافق شخصي أو مساعد تمريضي عبر الزر أدناه.',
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

  Widget _buildRequestCard(
    BuildContext context,
    CaregiverRequestEntity req,
  ) {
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
                req.serviceTypeName,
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
                  color: AppColors.successGreen.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  req.stateName,
                  style: const TextStyle(
                    fontFamily: AppTypography.fontFamilyTajawal,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    color: AppColors.successGreen,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _infoLine(context, 'رقم الطلب: ', req.name, isNumber: true),
          const SizedBox(height: 4),
          _infoLine(context, 'النوبة: ', req.shiftTypeName),
          const SizedBox(height: 4),
          _infoLine(context, 'المرافق المعين: ', req.assignedCaregiverName),
          const SizedBox(height: 4),
          _infoLine(
            context,
            'هاتف المرافق: ',
            req.assignedCaregiverPhone,
            isNumber: true,
          ),
          const SizedBox(height: 4),
          _infoLine(
            context,
            'تاريخ البدء: ',
            req.startDate,
            isNumber: true,
          ),
          const SizedBox(height: 6),
          Text(
            '${req.totalCost.toStringAsFixed(0)} ر.س',
            style: const TextStyle(
              fontFamily: AppTypography.fontFamilyTajawal,
              fontWeight: FontWeight.bold,
              fontSize: 15,
              color: AppColors.primaryTeal,
            ),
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

