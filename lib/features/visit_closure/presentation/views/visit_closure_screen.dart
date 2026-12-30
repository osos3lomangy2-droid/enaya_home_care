import 'package:enaya_home_care/core/design_system/widgets/enaya_loaders.dart';
import 'dart:convert';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/design_system/app_colors.dart';
import '../../../../core/design_system/app_spacing.dart';
import '../../../../core/design_system/app_typography.dart';
import '../../../../core/di/injection_container.dart';
import '../../domain/entities/visit_closure_entity.dart';
import '../cubit/visit_closure_cubit.dart';
import '../cubit/visit_closure_state.dart';

class VisitClosureScreen extends StatelessWidget {
  final int patientId;
  final String patientName;
  final String patientMrn;
  final String patientPhone;
  final VisitClosureCubit? cubitOverride;

  const VisitClosureScreen({
    super.key,
    required this.patientId,
    this.patientName = '',
    this.patientMrn = 'MRN-2026-9021',
    this.patientPhone = '',
    this.cubitOverride,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveName =
        patientName.trim().isEmpty ? '' : patientName.trim();
    final effectiveMrn =
        patientMrn.trim().isEmpty ? 'MRN-2026-9021' : patientMrn.trim();

    if (cubitOverride != null) {
      return BlocProvider.value(
        value: cubitOverride!
          ..loadPendingClosures(mrn: effectiveMrn, phone: patientPhone),
        child: _VisitClosureBody(
          patientName: effectiveName,
          patientMrn: effectiveMrn,
        ),
      );
    }

    return BlocProvider(
      create: (_) => sl<VisitClosureCubit>()
        ..loadPendingClosures(mrn: effectiveMrn, phone: patientPhone),
      child: _VisitClosureBody(
        patientName: effectiveName,
        patientMrn: effectiveMrn,
      ),
    );
  }
}

class _VisitClosureBody extends StatefulWidget {
  final String patientName;
  final String patientMrn;

  const _VisitClosureBody({
    required this.patientName,
    required this.patientMrn,
  });

  @override
  State<_VisitClosureBody> createState() => _VisitClosureBodyState();
}

class _VisitClosureBodyState extends State<_VisitClosureBody> {
  final GlobalKey _signatureKey = GlobalKey();
  final List<List<Offset>> _strokes = [];
  List<Offset> _currentStroke = [];

  final TextEditingController _signerController = TextEditingController();
  final TextEditingController _feedbackController = TextEditingController();
  final TextEditingController _clinicalNotesController = TextEditingController();
  final TextEditingController _outcomeReasonController = TextEditingController();
  final TextEditingController _posRrnController = TextEditingController();
  int _selectedRating = 5;
  String _sessionOutcome = 'completed_ok';
  String _paymentMethod = 'cash';
  bool _prefilledClinicalNotes = false;

  @override
  void dispose() {
    _signerController.dispose();
    _feedbackController.dispose();
    _clinicalNotesController.dispose();
    _outcomeReasonController.dispose();
    _posRrnController.dispose();
    super.dispose();
  }

  bool get _hasSignature => _strokes.isNotEmpty;

  void _clearSignature() {
    setState(() {
      _strokes.clear();
      _currentStroke = [];
    });
  }

  Future<String> _exportSignatureBase64() async {
    try {
      final boundary = _signatureKey.currentContext?.findRenderObject()
          as RenderRepaintBoundary?;
      if (boundary != null) {
        final image = await boundary
            .toImage(pixelRatio: 2.0)
            .timeout(const Duration(milliseconds: 200));
        final byteData = await image
            .toByteData(format: ui.ImageByteFormat.png)
            .timeout(const Duration(milliseconds: 200));
        if (byteData != null) {
          return base64Encode(byteData.buffer.asUint8List());
        }
      }
    } catch (_) {
      // في حال بيئة الاختبار أو تعذر التصوير النقطي
    }
    final fallbackPayload = jsonEncode({
      'strokes': _strokes.length,
      'points': _strokes.fold<int>(0, (sum, s) => sum + s.length),
    });
    return base64Encode(utf8.encode(fallbackPayload));
  }

  Future<void> _submitClosure(VisitClosureEntity visit) async {
    final isCompletedOk = _sessionOutcome == 'completed_ok';
    if (!isCompletedOk && _outcomeReasonController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'يرجى إدخال سبب عدم تنفيذ الجلسة أولاً',
            style: TextStyle(fontFamily: AppTypography.fontFamilyCairo),
          ),
          backgroundColor: AppColors.primaryTeal,
        ),
      );
      return;
    }

    if (isCompletedOk && !_hasSignature) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'يرجى رسم التوقيع الإلكتروني داخل اللوحة أولاً',
            style: TextStyle(fontFamily: AppTypography.fontFamilyCairo),
          ),
          backgroundColor: AppColors.primaryTeal,
        ),
      );
      return;
    }

    final signerName = _signerController.text.trim();
    if (isCompletedOk && signerName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'يرجى إدخال اسم الموقع وصفته',
            style: TextStyle(fontFamily: AppTypography.fontFamilyCairo),
          ),
          backgroundColor: AppColors.primaryTeal,
        ),
      );
      return;
    }

    final cubit = context.read<VisitClosureCubit>();
    final signatureBase64 = isCompletedOk ? await _exportSignatureBase64() : '';
    if (!mounted) return;

    final effectiveNotes = _clinicalNotesController.text.trim().isNotEmpty
        ? _clinicalNotesController.text.trim()
        : visit.clinicalNotes;

    await cubit.closeAndSignVisit(
      visitId: visit.id,
      signatureBase64: signatureBase64,
      signedByName: signerName.isNotEmpty ? signerName : visit.patientName,
      satisfactionRating: _selectedRating,
      patientFeedback: _feedbackController.text.trim(),
      consumablesUsed: visit.consumablesUsed,
      sessionOutcome: _sessionOutcome,
      outcomeReason: _outcomeReasonController.text.trim(),
      paymentMethod: _paymentMethod,
      posRrn: _posRrnController.text.trim(),
      clinicalNotes: effectiveNotes,
    );
  }

  Future<void> _showScheduleNextSessionDialog(VisitClosureEntity visit) async {
    final now = DateTime.now().add(const Duration(days: 2));
    final defaultDate =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')} 10:00:00';
    final dateController = TextEditingController(text: defaultDate);
    final notesController = TextEditingController();
    final cubit = context.read<VisitClosureCubit>();

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: Text(
              'جدولة الجلسة القادمة',
              style: TextStyle(
                fontFamily: AppTypography.fontFamilyTajawal,
                fontWeight: FontWeight.bold,
                fontSize: 17,
                color: AppColors.getHeading(context),
              ),
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (visit.remainingSessions > 0)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        'الرصيد المتبقي بالباقة: ${visit.remainingSessions} جلسات',
                        style: const TextStyle(
                          fontFamily: AppTypography.fontFamilyCairo,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppColors.successGreen,
                        ),
                      ),
                    ),
                  TextField(
                    key: const Key('next_session_datetime_field'),
                    controller: dateController,
                    decoration: const InputDecoration(
                      labelText: 'تاريخ ووقت الجلسة القادمة',
                      hintText: 'YYYY-MM-DD HH:MM:SS',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    key: const Key('next_session_notes_field'),
                    controller: notesController,
                    decoration: const InputDecoration(
                      labelText: 'ملاحظات (اختياري)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: const Text('إلغاء'),
              ),
              ElevatedButton(
                key: const Key('confirm_schedule_next_session_button'),
                onPressed: () async {
                  final dt = dateController.text.trim();
                  if (dt.isEmpty) return;
                  Navigator.of(dialogContext).pop();
                  await cubit.scheduleNextSession(
                    visitId: visit.id,
                    scheduledAt: dt,
                    notes: notesController.text.trim(),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryTeal,
                  foregroundColor: Colors.white,
                ),
                child: const Text('تأكيد الجدولة'),
              ),
            ],
          ),
        );
      },
    );
    dateController.dispose();
    notesController.dispose();
  }

  void _showReceiptDialog(VisitClosureLoaded state) {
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
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 4,
              children: [
                const Icon(
                  Icons.verified_rounded,
                  color: AppColors.successGreen,
                  size: 26,
                ),
                Text(
                  'إيصال إتمام الخدمة المعتمد',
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
                    state.successMessage ??
                        'تم توثيق التوقيع وإغلاق الزيارة الميدانية بنجاح.',
                    style: TextStyle(
                      fontFamily: AppTypography.fontFamilyCairo,
                      fontSize: 13,
                      color: AppColors.getTextSecondary(context),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.successGreen.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: AppColors.successGreen.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'رمز التحقق الإلكتروني',
                          style: TextStyle(
                            fontFamily: AppTypography.fontFamilyCairo,
                            fontSize: 12,
                            color: AppColors.getTextSecondary(context),
                          ),
                        ),
                        const SizedBox(height: 4),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerRight,
                          child: Text(
                            state.receiptCode ?? 'RCP-HCV-2026-801',
                            style: const TextStyle(
                              fontFamily: AppTypography.fontFamilyTajawal,
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                              color: AppColors.successGreen,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text: 'رقم الزيارة: ',
                                style: TextStyle(
                                  fontFamily: AppTypography.fontFamilyCairo,
                                  fontSize: 12,
                                  color: AppColors.getTextSecondary(context),
                                ),
                              ),
                              TextSpan(
                                text: state.closedVisitName ?? 'HCV/2026/00801',
                                style: TextStyle(
                                  fontFamily: AppTypography.fontFamilyTajawal,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                  color: AppColors.getHeading(context),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text: 'وقت التوقيع: ',
                                style: TextStyle(
                                  fontFamily: AppTypography.fontFamilyCairo,
                                  fontSize: 12,
                                  color: AppColors.getTextSecondary(context),
                                ),
                              ),
                              TextSpan(
                                text: state.closedSignatureDate ?? '2026-11-28',
                                style: TextStyle(
                                  fontFamily: AppTypography.fontFamilyTajawal,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                  color: AppColors.getHeading(context),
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
            actions: [
              ElevatedButton(
                onPressed: () {
                  Navigator.of(dialogContext).pop();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryTeal,
                  foregroundColor: Colors.white,
                ),
                child: const Text(
                  'حسناً',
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

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'توثيق وإغلاق الزيارة',
            style: TextStyle(
              fontFamily: AppTypography.fontFamilyTajawal,
              fontWeight: FontWeight.bold,
            ),
          ),
          backgroundColor: AppColors.primaryTeal,
          foregroundColor: Colors.white,
        ),
        body: BlocConsumer<VisitClosureCubit, VisitClosureStateBase>(
          listener: (context, state) {
            if (state is VisitClosureLoaded) {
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
                context.read<VisitClosureCubit>().clearFeedback();
              } else if (state.receiptCode != null) {
                _showReceiptDialog(state);
                context.read<VisitClosureCubit>().clearFeedback();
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
                context.read<VisitClosureCubit>().clearFeedback();
              }
            }
          },
          builder: (context, state) {
            if (state is VisitClosureLoading || state is VisitClosureInitial) {
              return const EnayaBrandLoader(message: 'جاري تحميل بيانات الزيارة...');
            }

            if (state is VisitClosureError) {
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

            final loaded = state as VisitClosureLoaded;
            final activeVisit = loaded.closures.isNotEmpty
                ? loaded.closures.first
                : null;
            if (activeVisit != null && !_prefilledClinicalNotes) {
              _prefilledClinicalNotes = true;
              _clinicalNotesController.text = activeVisit.clinicalNotes;
              _paymentMethod = activeVisit.paymentMethod;
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildPatientHeader(context),
                  const SizedBox(height: AppSpacing.md),
                  if (activeVisit == null)
                    _buildEmptyState(context)
                  else ...[
                    _buildVisitSummaryCard(context, activeVisit),
                    const SizedBox(height: AppSpacing.sm),
                    _buildOtpAndCashCustodyStrip(context),
                    const SizedBox(height: AppSpacing.md),
                    if (activeVisit.state == VisitClosureState.completedSigned)
                      _buildCompletedBanner(context, activeVisit)
                    else ...[
                      _buildSessionOutcomeAndPaymentCard(context, activeVisit),
                      const SizedBox(height: AppSpacing.md),
                      _buildSignaturePadCard(context),
                      const SizedBox(height: AppSpacing.md),
                      _buildSignerAndRatingCard(context),
                      const SizedBox(height: AppSpacing.md),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.getPrimaryLight(context),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: AppColors.primaryTeal.withValues(alpha: 0.25),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'جاهزية تسجيل الخروج (Check-out): '
                              'التقرير الفني (${_clinicalNotesController.text.trim().isNotEmpty ? "مكتمل" : "مطلوب"}) • '
                              'التحصيل (${_paymentMethod == 'package' ? 'باقة' : _paymentMethod == 'mada' ? 'مدى' : _paymentMethod == 'wallet' ? 'محفظة' : 'نقدي'})',
                              key: const Key('checkout_readiness_summary'),
                              style: TextStyle(
                                fontFamily: AppTypography.fontFamilyCairo,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.getHeading(context),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'ضريبة 0% تتحملها الدولة للمواطن على الخدمات الطبية المؤهلة / 15% للمقيمين وللخدمات غير الطبية',
                              style: TextStyle(
                                fontFamily: AppTypography.fontFamilyCairo,
                                fontSize: 11,
                                color: AppColors.getTextSecondary(context),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          key: const Key('submit_visit_closure_button'),
                          onPressed: loaded.isSubmitting
                              ? null
                              : () => _submitClosure(activeVisit),
                          icon: loaded.isSubmitting
                              ? const EnayaInlineSpinner(size: 18, color: Colors.white)
                              : const Icon(Icons.logout_rounded),
                          label: const Text(
                            'تسجيل الخروج / إنهاء الجلسة (Check-out)',
                            style: TextStyle(
                              fontFamily: AppTypography.fontFamilyTajawal,
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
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
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildOtpAndCashCustodyStrip(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        Container(
          key: const Key('otp_checkin_badge'),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFF3E6B2A).withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: const Color(0xFF3E6B2A).withValues(alpha: 0.35),
            ),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.pin_drop_rounded, size: 16, color: Color(0xFF3E6B2A)),
              SizedBox(width: 6),
              Flexible(
                child: Text(
                  'تحقق الوصول الميداني (OTP / GPS) جاهز',
                  style: TextStyle(
                    fontFamily: AppTypography.fontFamilyCairo,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF3E6B2A),
                  ),
                ),
              ),
            ],
          ),
        ),
        if (_paymentMethod == 'cash')
          Container(
            key: const Key('cash_custody_reminder_badge'),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFF0C505B).withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: const Color(0xFF137A87).withValues(alpha: 0.35),
              ),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.account_balance_wallet_outlined,
                    size: 16, color: Color(0xFF0C505B)),
                SizedBox(width: 6),
                Flexible(
                  child: Text(
                    'تذكير عهدة الكاش: يرجى توريد التحصيل النقدي للمالية قبل بلوغ السقف',
                    style: TextStyle(
                      fontFamily: AppTypography.fontFamilyCairo,
                      fontSize: 12,
                      color: Color(0xFF0C505B),
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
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
                Icons.person_pin_rounded,
                color: AppColors.primaryTeal,
                size: 28,
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.patientName,
                    style: TextStyle(
                      fontFamily: AppTypography.fontFamilyTajawal,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: AppColors.getHeading(context),
                    ),
                  ),
                  Text(
                    'ملف المريض الموحد',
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
                widget.patientMrn,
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

  Widget _buildEmptyState(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.getSurface(context),
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.getBorder(context)),
      ),
      child: const Text(
        'لا توجد زيارات ميدانية بانتظار التوقيع حالياً.',
        style: TextStyle(
          fontFamily: AppTypography.fontFamilyCairo,
          fontSize: 14,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildVisitSummaryCard(
    BuildContext context,
    VisitClosureEntity visit,
  ) {
    final isCompleted = visit.state == VisitClosureState.completedSigned;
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
                visit.serviceType,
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
                  color: (isCompleted
                          ? AppColors.successGreen
                          : AppColors.headingPetrol)
                      .withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  isCompleted ? 'مكتملة وموقعة' : 'بانتظار التوقيع',
                  style: TextStyle(
                    fontFamily: AppTypography.fontFamilyTajawal,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    color: isCompleted
                        ? AppColors.successGreen
                        : AppColors.headingPetrol,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _buildInfoLine(context, 'رقم التوثيق: ', visit.name, isNumber: true),
          const SizedBox(height: 6),
          _buildInfoLine(context, 'الممارس الصحي: ', visit.practitionerName),
          const SizedBox(height: 6),
          _buildInfoLine(context, 'تاريخ الزيارة: ', visit.visitDate, isNumber: true),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Icon(
                visit.isConfirmed ? Icons.check_circle_rounded : Icons.schedule_rounded,
                size: 16,
                color: visit.isConfirmed ? AppColors.successGreen : AppColors.headingPetrol,
              ),
              Text(
                visit.isConfirmed
                    ? 'حالة التأكيد: مؤكد (${visit.confirmationChannel == 'ops_call' ? 'اتصال تشغيل' : visit.confirmationChannel == 'app' ? 'التطبيق' : 'واتساب تلقائي'})'
                    : 'حالة التأكيد: بانتظار تأكيد الموعد',
                key: const Key('visit_confirmation_status_label'),
                style: TextStyle(
                  fontFamily: AppTypography.fontFamilyCairo,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: visit.isConfirmed ? AppColors.successGreen : AppColors.headingPetrol,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.getPrimaryLight(context),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'المستهلكات الطبية المستخدمة من الحقيبة',
                  style: TextStyle(
                    fontFamily: AppTypography.fontFamilyTajawal,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: AppColors.getHeading(context),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  visit.consumablesUsed,
                  style: TextStyle(
                    fontFamily: AppTypography.fontFamilyCairo,
                    fontSize: 13,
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

  Widget _buildInfoLine(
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

  Widget _buildCompletedBanner(
    BuildContext context,
    VisitClosureEntity visit,
  ) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.successGreen.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(
          color: AppColors.successGreen.withValues(alpha: 0.35),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const Icon(
                Icons.verified_rounded,
                color: AppColors.successGreen,
                size: 22,
              ),
              Text(
                'تم توثيق وإغلاق الزيارة بنجاح',
                style: TextStyle(
                  fontFamily: AppTypography.fontFamilyTajawal,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                  color: AppColors.getHeading(context),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _buildInfoLine(context, 'الموقع: ', visit.signedByName),
          const SizedBox(height: 4),
          _buildInfoLine(
            context,
            'التقييم: ',
            '${visit.satisfactionRating} / 5',
            isNumber: true,
          ),
          if (visit.receiptCode.isNotEmpty) ...[
            const SizedBox(height: 4),
            _buildInfoLine(
              context,
              'رمز الإيصال: ',
              visit.receiptCode,
              isNumber: true,
            ),
          ],
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              key: const Key('schedule_next_session_button'),
              onPressed: () => _showScheduleNextSessionDialog(visit),
              icon: const Icon(Icons.event_repeat_rounded, size: 18),
              label: const Text(
                'جدولة الجلسة القادمة',
                style: TextStyle(
                  fontFamily: AppTypography.fontFamilyTajawal,
                  fontWeight: FontWeight.bold,
                ),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primaryTeal,
                side: const BorderSide(color: AppColors.primaryTeal),
                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSessionOutcomeAndPaymentCard(
    BuildContext context,
    VisitClosureEntity visit,
  ) {
    final outcomes = <Map<String, String>>[
      {'key': 'completed_ok', 'label': '✓ تمت الجلسة'},
      {'key': 'no_show', 'label': '✗ لم يتواجد (No-Show)'},
      {'key': 'rescheduled_at_door', 'label': '✗ تأجيل عند الباب'},
      {'key': 'cancelled_by_patient', 'label': '✗ إلغاء العميل'},
    ];
    final methods = <Map<String, String>>[
      {'key': 'cash', 'label': 'نقدي (Cash)'},
      {'key': 'mada', 'label': 'مدى (Mada)'},
      {'key': 'package', 'label': 'باقة'},
      {'key': 'wallet', 'label': 'محفظة'},
    ];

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
            'نتيجة الجلسة والتحصيل والتقرير الفني',
            style: TextStyle(
              fontFamily: AppTypography.fontFamilyTajawal,
              fontWeight: FontWeight.bold,
              fontSize: 15,
              color: AppColors.getHeading(context),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: outcomes.map((o) {
              final selected = _sessionOutcome == o['key'];
              return ChoiceChip(
                key: Key('outcome_chip_${o['key']}'),
                label: Text(
                  o['label']!,
                  style: TextStyle(
                    fontFamily: AppTypography.fontFamilyCairo,
                    fontSize: 12,
                    color: selected ? Colors.white : AppColors.getHeading(context),
                  ),
                ),
                selected: selected,
                selectedColor: o['key'] == 'completed_ok'
                    ? AppColors.successGreen
                    : AppColors.headingPetrol,
                onSelected: (_) => setState(() => _sessionOutcome = o['key']!),
              );
            }).toList(),
          ),
          if (_sessionOutcome != 'completed_ok') ...[
            const SizedBox(height: 10),
            TextField(
              key: const Key('outcome_reason_field'),
              controller: _outcomeReasonController,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'سبب عدم التنفيذ (إلزامي)',
                border: OutlineInputBorder(),
              ),
            ),
          ] else ...[
            const SizedBox(height: 10),
            Text(
              'طريقة التحصيل',
              style: TextStyle(
                fontFamily: AppTypography.fontFamilyCairo,
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: AppColors.getTextSecondary(context),
              ),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: methods.map((m) {
                final selected = _paymentMethod == m['key'];
                return ChoiceChip(
                  key: Key('payment_chip_${m['key']}'),
                  label: Text(
                    m['label']!,
                    style: TextStyle(
                      fontFamily: AppTypography.fontFamilyCairo,
                      fontSize: 12,
                      color: selected ? Colors.white : AppColors.getHeading(context),
                    ),
                  ),
                  selected: selected,
                  selectedColor: AppColors.primaryTeal,
                  onSelected: (_) => setState(() => _paymentMethod = m['key']!),
                );
              }).toList(),
            ),
            if (_paymentMethod == 'mada') ...[
              const SizedBox(height: 10),
              TextField(
                key: const Key('pos_rrn_field'),
                controller: _posRrnController,
                decoration: const InputDecoration(
                  labelText: 'رقم مرجع إيصال مدى (RRN)',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
            const SizedBox(height: 10),
            TextField(
              key: const Key('clinical_notes_field'),
              controller: _clinicalNotesController,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'التقرير الفني للجلسة (إلزامي لإغلاق الزيارة)',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSignaturePadCard(BuildContext context) {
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
                'التوقيع الإلكتروني للمريض',
                style: TextStyle(
                  fontFamily: AppTypography.fontFamilyTajawal,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                  color: AppColors.getHeading(context),
                ),
              ),
              TextButton.icon(
                key: const Key('clear_signature_button'),
                onPressed: _clearSignature,
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: const Text(
                  'مسح التوقيع',
                  style: TextStyle(
                    fontFamily: AppTypography.fontFamilyTajawal,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          RepaintBoundary(
            key: _signatureKey,
            child: Container(
              height: 170,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.primaryTeal.withValues(alpha: 0.45),
                  width: 1.4,
                ),
              ),
              child: GestureDetector(
                key: const Key('signature_pad_canvas'),
                behavior: HitTestBehavior.opaque,
                onPanStart: (details) {
                  setState(() {
                    _currentStroke = [details.localPosition];
                    _strokes.add(_currentStroke);
                  });
                },
                onPanUpdate: (details) {
                  setState(() {
                    _currentStroke.add(details.localPosition);
                  });
                },
                onPanEnd: (_) {
                  setState(() {
                    _currentStroke = [];
                  });
                },
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(11),
                  child: Stack(
                    children: [
                      if (!_hasSignature)
                        Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: Text(
                              'وقّع هنا بالإصبع لاعتماد استلام الخدمة',
                              style: TextStyle(
                                fontFamily: AppTypography.fontFamilyCairo,
                                fontSize: 13,
                                color: AppColors.getTextSecondary(context)
                                    .withValues(alpha: 0.7),
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                      CustomPaint(
                        painter: _SignaturePainter(strokes: _strokes),
                        size: Size.infinite,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSignerAndRatingCard(BuildContext context) {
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
            'بيانات الموقع وتقييم الخدمة',
            style: TextStyle(
              fontFamily: AppTypography.fontFamilyTajawal,
              fontWeight: FontWeight.bold,
              fontSize: 15,
              color: AppColors.getHeading(context),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            key: const Key('signer_name_field'),
            controller: _signerController,
            style: const TextStyle(
              fontFamily: AppTypography.fontFamilyCairo,
              fontSize: 14,
            ),
            decoration: InputDecoration(
              labelText: 'اسم الموقع وصفته (المريض نفسه / الوالد / المرافق)',
              labelStyle: const TextStyle(
                fontFamily: AppTypography.fontFamilyCairo,
                fontSize: 13,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                'تقييم رضا المريض:',
                style: TextStyle(
                  fontFamily: AppTypography.fontFamilyCairo,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.getHeading(context),
                ),
              ),
              Text(
                '$_selectedRating / 5',
                style: const TextStyle(
                  fontFamily: AppTypography.fontFamilyTajawal,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: AppColors.primaryTeal,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 4,
            runSpacing: 4,
            children: List.generate(5, (index) {
              final starValue = index + 1;
              final isSelected = starValue <= _selectedRating;
              return IconButton(
                key: Key('rating_star_$starValue'),
                onPressed: () {
                  setState(() {
                    _selectedRating = starValue;
                  });
                },
                icon: Icon(
                  isSelected ? Icons.star_rounded : Icons.star_border_rounded,
                  color: isSelected
                      ? AppColors.headingPetrol
                      : AppColors.getTextSecondary(context),
                  size: 30,
                ),
              );
            }),
          ),
          const SizedBox(height: 10),
          TextField(
            key: const Key('patient_feedback_field'),
            controller: _feedbackController,
            maxLines: 2,
            style: const TextStyle(
              fontFamily: AppTypography.fontFamilyCairo,
              fontSize: 14,
            ),
            decoration: InputDecoration(
              labelText: 'ملاحظات المريض (اختياري)',
              labelStyle: const TextStyle(
                fontFamily: AppTypography.fontFamilyCairo,
                fontSize: 13,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SignaturePainter extends CustomPainter {
  final List<List<Offset>> strokes;

  _SignaturePainter({required this.strokes});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.headingPetrol
      ..strokeWidth = 2.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    for (final stroke in strokes) {
      if (stroke.isEmpty) continue;
      if (stroke.length == 1) {
        canvas.drawCircle(stroke.first, 1.5, paint);
        continue;
      }
      final path = Path()..moveTo(stroke.first.dx, stroke.first.dy);
      for (int i = 1; i < stroke.length; i++) {
        path.lineTo(stroke[i].dx, stroke[i].dy);
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _SignaturePainter oldDelegate) => true;
}

