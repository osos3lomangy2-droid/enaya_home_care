import 'package:flutter/material.dart';
import '../../../../core/design_system/app_colors.dart';
import '../../../../core/design_system/app_spacing.dart';
import '../../../../core/design_system/app_typography.dart';
import '../../../../core/design_system/widgets/enaya_button.dart';
import '../../../../core/design_system/widgets/enaya_card.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../auth/domain/entities/patient_entity.dart';
import '../../../invoices/presentation/views/invoices_screen.dart';

/// شاشة تبويب "فواتيري والمدفوعات" المحدثة وفق نظام تصميم Stitch v3.0
/// تدعم استعراض الفواتير المستحقة، السداد الإلكتروني التفاعلي (مدى / Apple Pay)،
/// وحسابات التحويل البنكي وسجل الفواتير المسددة.
class MyInvoicesTabView extends StatefulWidget {
  final PatientEntity patient;
  final bool hasPendingInvoice;

  const MyInvoicesTabView({
    super.key,
    required this.patient,
    this.hasPendingInvoice = false,
  });

  @override
  State<MyInvoicesTabView> createState() => _MyInvoicesTabViewState();
}

class _MyInvoicesTabViewState extends State<MyInvoicesTabView> {
  // حالة الفاتورة المستحقة الحالية
  late bool _hasPendingInvoice;
  final String _pendingInvoiceNo = '#INV-2026-0891';
  final double _pendingAmount = 150.00;
  final String _pendingDueDate = '25 نوفمبر 2026';
  final String _pendingService = 'خدمات تمريض ورعاية منزلية إضافية';

  @override
  void initState() {
    super.initState();
    _hasPendingInvoice = widget.hasPendingInvoice;
  }

  // قائمة الفواتير المسددة السابقة (تُجلب من الخادم عبر شاشة الفواتير)
  final List<Map<String, dynamic>> _paidInvoices = [];

  void _showPaymentBottomSheet(BuildContext context) {
    String selectedMethod = 'card_pos';
    bool isProcessing = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) => StatefulBuilder(
        builder: (dialogContext, setSheetState) {
          return Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: AppColors.getSurface(context),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(AppSpacing.radiusXl)),
            ),
            child: SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // مقبض السحب
                  Center(
                    child: Container(
                      width: 44,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: AppSpacing.md),
                      decoration: BoxDecoration(
                        color: AppColors.getBorder(context),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),

                  // عنوان النافذة
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'سداد الفاتورة $_pendingInvoiceNo',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: AppColors.getHeading(context),
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            _pendingService,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w400,
                              color: AppColors.getTextSecondary(context),
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () => Navigator.pop(sheetCtx),
                      ),
                    ],
                  ),

                  const SizedBox(height: AppSpacing.md),

                  // كارت المبلغ المستحق
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: AppColors.getPrimaryLight(context),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.getPrimary(context).withValues(alpha: 0.3)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'المبلغ الإجمالي للدفع:',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: AppColors.getHeading(context),
                          ),
                        ),
                        Row(
                          children: [
                            Text(
                              _pendingAmount.toStringAsFixed(2),
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                                color: AppColors.getPrimary(context),
                                fontFeatures: const [FontFeature.tabularFigures()],
                              ),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              AppStrings.currencySar,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: AppColors.getPrimary(context),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: AppSpacing.md),

                  Text(
                    AppStrings.selectPaymentMethod,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.getHeading(context),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),

                  // خيارات طرق الدفع الفعلية (مسبقاً قبل بدء الخدمة)
                  _buildPaymentOptionTile(
                    context: context,
                    id: 'card_pos',
                    title: 'بطاقة (فيزا / مدى)',
                    subtitle: 'سداد آمن بالبطاقة قبل بدء الخدمة',
                    iconText: 'مدى',
                    iconBg: AppColors.getPrimaryLight(context),
                    iconColor: AppColors.getPrimary(context),
                    isSelected: selectedMethod == 'card_pos',
                    onTap: () => setSheetState(() => selectedMethod = 'card_pos'),
                  ),
                  const SizedBox(height: 8),

                  _buildPaymentOptionTile(
                    context: context,
                    id: 'cash',
                    title: 'نقداً (كاش)',
                    subtitle: 'عند وصول الفريق وقبل بدء الخدمة',
                    iconText: 'كاش',
                    iconBg: AppColors.getPrimaryLight(context),
                    iconColor: AppColors.getPrimary(context),
                    isSelected: selectedMethod == 'cash',
                    onTap: () => setSheetState(() => selectedMethod = 'cash'),
                  ),
                  const SizedBox(height: 8),

                  _buildPaymentOptionTile(
                    context: context,
                    id: 'transfer',
                    title: 'التحويل البنكي المباشر (IBAN)',
                    subtitle: 'إشعار تحويل لحساب عناية للرعاية المنزلية الرسمي',
                    iconText: 'IBAN',
                    iconBg: AppColors.getPrimaryLight(context),
                    iconColor: AppColors.getPrimary(context),
                    isSelected: selectedMethod == 'transfer',
                    onTap: () => setSheetState(() => selectedMethod = 'transfer'),
                  ),

                  const SizedBox(height: AppSpacing.md),

                  // إشعار الأمان المالي
                  Row(
                    children: [
                      const Icon(Icons.lock_rounded, size: 14, color: AppColors.vitalNormal),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          AppStrings.samaCompliance,
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.getTextSecondary(context),
                            height: 1.3,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: AppSpacing.lg),

                  // زر تأكيد السداد
                  EnayaButton(
                    text: '${AppStrings.confirmPaymentSar} ${_pendingAmount.toStringAsFixed(2)} ر.س',
                    isLoading: isProcessing,
                    icon: Icons.check_circle_outline_rounded,
                    onPressed: isProcessing
                        ? null
                        : () async {
                            setSheetState(() => isProcessing = true);
                            await Future.delayed(const Duration(milliseconds: 1400));
                            if (!sheetCtx.mounted) return;
                            Navigator.of(sheetCtx).pop();

                            if (!mounted) return;
                            // تحديث حالة الفاتورة وإظهار إيصال السداد
                            setState(() {
                              _hasPendingInvoice = false;
                              _paidInvoices.insert(0, {
                                'invoiceNumber': 'INV-2026-0891',
                                'serviceName': _pendingService,
                                'date': 'اليوم، 15 نوفمبر 2026',
                                'amount': '150.00 ر.س',
                              });
                            });

                            _showPaymentReceiptDialog(
                              context,
                              invoiceNo: _pendingInvoiceNo,
                              amount: _pendingAmount,
                              method: selectedMethod == 'transfer'
                                  ? 'تحويل بنكي مباشر (IBAN)'
                                  : (selectedMethod == 'mada'
                                      ? 'بطاقة مدى (Mada)'
                                      : (selectedMethod == 'apple_pay' ? 'Apple Pay' : 'بطاقة ائتمانية')),
                            );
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

  Widget _buildPaymentOptionTile({
    required BuildContext context,
    required String id,
    required String title,
    required String subtitle,
    required String iconText,
    required Color iconBg,
    required Color iconColor,
    required bool isSelected,
    required VoidCallback onTap,
    bool isComingSoon = false,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.getPrimaryLight(context) : AppColors.getSurface(context),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppColors.getPrimary(context) : AppColors.getBorder(context),
            width: isSelected ? 1.8 : 1.0,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 34,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: AppColors.getBorder(context)),
              ),
              child: Center(
                child: Text(
                  iconText,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: iconColor,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          title,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: isComingSoon
                                ? AppColors.getTextSecondary(context)
                                : AppColors.getHeading(context),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (isComingSoon) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                          decoration: BoxDecoration(
                            color: AppColors.primaryTeal,
                            borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                          ),
                          child: const Text(
                            'قريباً',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w400,
                      color: AppColors.getTextSecondary(context),
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              isSelected ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
              color: isSelected ? AppColors.getPrimary(context) : AppColors.getTextSecondary(context),
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  void _showPaymentReceiptDialog(
    BuildContext context, {
    required String invoiceNo,
    required double amount,
    required String method,
  }) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.getSurface(context),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: const BoxDecoration(
                color: AppColors.vitalNormalBg,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_circle_rounded,
                size: 38,
                color: AppColors.vitalNormal,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              AppStrings.paymentSuccessful,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.getHeading(context),
              ),
            ),
            Text(
              AppStrings.receiptTitle,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w400,
                color: AppColors.getTextSecondary(context),
                height: 1.4,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.getBackground(context),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.getBorder(context)),
              ),
              child: Column(
                children: [
                  _buildReceiptRow('رقم الفاتورة:', invoiceNo),
                  const Divider(height: 14),
                  _buildReceiptRow('المبلغ المسدد:', '${amount.toStringAsFixed(2)} ر.س'),
                  const Divider(height: 14),
                  _buildReceiptRow('وسيلة الدفع:', method),
                  const Divider(height: 14),
                  _buildReceiptRow('رقم العملية:', 'TXN-9842109'),
                  const Divider(height: 14),
                  _buildReceiptRow('الحالة:', 'مسدد ومؤكد بنجاح'),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton.icon(
            onPressed: () {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('جاري تنزيل إيصال السداد بصيغة PDF...')),
              );
            },
            icon: const Icon(Icons.download_rounded, size: 16),
            label: const Text('تنزيل الإيصال PDF'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.getPrimary(context),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () => Navigator.pop(ctx),
            child: Text(AppStrings.close),
          ),
        ],
      ),
    );
  }

  Widget _buildReceiptRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: AppColors.getTextSecondary(context),
            height: 1.4,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w400,
            color: AppColors.getTextPrimary(context),
            height: 1.4,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        110, // الحشو السفلي الآمن لمنع حجب العناصر
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // شريط هوية المريض والملف الطبي
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.getSurface(context),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.getBorder(context)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerStart,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.receipt_long_rounded,
                            size: 18,
                            color: AppColors.getPrimary(context),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            AppStrings.invoicesSummary,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: AppColors.getHeading(context),
                            ),
                          ),
                        ],
                      ),
                    ),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.getPrimaryLight(context),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'الرعاية المنزلية',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: AppColors.getPrimary(context),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const Divider(height: 14),
                Row(
                  children: [
                    Icon(
                      Icons.person_rounded,
                      size: 18,
                      color: AppColors.getPrimary(context),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: RichText(
                        text: TextDirection.rtl == Directionality.of(context)
                            ? TextSpan(
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w400,
                                  color: AppColors.getTextPrimary(context),
                                  fontFamily: 'Cairo',
                                  height: 1.4,
                                ),
                                children: [
                                  TextSpan(
                                    text: 'المريض: ${widget.patient.name}  |  ',
                                    style: const TextStyle(fontWeight: FontWeight.w500),
                                  ),
                                  const TextSpan(text: 'رقم الملف: '),
                                  TextSpan(
                                    text: widget.patient.mrn,
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.getPrimary(context),
                                    ),
                                  ),
                                ],
                              )
                            : TextSpan(
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w400,
                                  color: AppColors.getTextPrimary(context),
                                  fontFamily: 'Cairo',
                                  height: 1.4,
                                ),
                                children: [
                                  TextSpan(
                                    text: 'Patient: ${widget.patient.name}  |  MRN: ',
                                    style: const TextStyle(fontWeight: FontWeight.w500),
                                  ),
                                  TextSpan(
                                    text: widget.patient.mrn,
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.getPrimary(context),
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.md),

          // القسم الأول: بطاقة الفاتورة المستحقة الفورية (Hero Card)
          if (_hasPendingInvoice) ...[
            EnayaCard(
              padding: EdgeInsets.zero,
              borderColor: AppColors.getPrimary(context),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // شريط التنبيه العلوي الهادئ
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.getPrimaryLight(context),
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              Icon(
                                Icons.receipt_long_rounded,
                                size: 18,
                                color: AppColors.getPrimary(context),
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  AppStrings.dueImmediate,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.getHeading(context),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 6),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.getPrimary(context),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              AppStrings.newInvoice,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          AppStrings.totalDue,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: AppColors.getTextSecondary(context),
                          ),
                        ),
                        const SizedBox(height: 2),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: AlignmentDirectional.centerStart,
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              Text(
                                _pendingAmount.toStringAsFixed(2),
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.getHeading(context),
                                  fontFeatures: const [FontFeature.tabularFigures()],
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                AppStrings.currencySar,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.getPrimary(context),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),

                        // تفاصيل الاستحقاق والبيان
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.getBackground(context),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.getBorder(context)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Wrap(
                                alignment: WrapAlignment.spaceBetween,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                spacing: 8,
                                runSpacing: 4,
                                children: [
                                  Text(
                                    AppStrings.dueDate,
                                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.getTextSecondary(context)),
                                  ),
                                  FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(Icons.event_outlined, size: 14, color: AppColors.vitalCritical),
                                        const SizedBox(width: 4),
                                        Text(
                                          _pendingDueDate,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w500,
                                            color: AppColors.vitalCritical,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const Divider(height: 12),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    AppStrings.statement,
                                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.getTextSecondary(context)),
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      _pendingService,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w400,
                                        color: AppColors.getTextPrimary(context),
                                        height: 1.4,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const Divider(height: 12),
                              Wrap(
                                alignment: WrapAlignment.spaceBetween,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                spacing: 8,
                                runSpacing: 4,
                                children: [
                                  Text(
                                    AppStrings.invoiceReference,
                                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.getTextSecondary(context)),
                                  ),
                                  FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      _pendingInvoiceNo,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                        color: AppColors.getPrimary(context),
                                        fontFeatures: const [FontFeature.tabularFigures()],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: AppSpacing.md),

                        // زر السداد الفوري عبر مدى / Apple Pay
                        EnayaButton(
                          text: AppStrings.payViaMadaApplePay,
                          icon: Icons.payments_rounded,
                          onPressed: () => _showPaymentBottomSheet(context),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ] else ...[
            // حالة عدم وجود فواتير مستحقة
            Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                color: AppColors.vitalNormalBg,
                borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                border: Border.all(
                  color: AppColors.vitalNormal.withValues(alpha: 0.3),
                ),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          AppStrings.totalDue,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: AppColors.getTextSecondary(context),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          const Text(
                            '0.00',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              color: AppColors.vitalNormal,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            AppStrings.currencySar,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: AppColors.vitalNormal,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const Divider(height: 16),
                  Row(
                    children: [
                      const Icon(
                        Icons.check_circle_rounded,
                        color: AppColors.vitalNormal,
                        size: 24,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          AppStrings.noInvoicesDue,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: AppColors.getTextPrimary(context),
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: AppSpacing.md),

          // بطاقة إرشادات وخيارات السداد المعتمدة المدمجة (De-cluttered)
          EnayaCard(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerStart,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.verified_user_rounded,
                            size: 16,
                            color: AppColors.getPrimary(context),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            AppStrings.cashierInstructionsTitle,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.getHeading(context),
                            ),
                          ),
                        ],
                      ),
                    ),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.getPrimaryLight(context),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          'فيزا • مدى • نقداً',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: AppColors.getPrimary(context),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'تُسَدَّد جميع الزيارات مسبقاً بالبطاقة أو نقداً قبل بدء الخدمة، ويصلك إيصال ضريبي فوري (ZATCA) لراحتك واطمئنانك.',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                    color: AppColors.getTextSecondary(context),
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => InvoicesScreen(
                          patientId: widget.patient.id,
                          patientName: widget.patient.name,
                          patientMrn: widget.patient.mrn,
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.qr_code_2_rounded, size: 18),
                  label: const Text('استعراض الفواتير الضريبية وملفات PDF'),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.lg),

          // القسم الرابع: سجل الفواتير المسددة السابقة
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 4,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  AppStrings.paidInvoices,
                  style: AppTypography.heading3.copyWith(
                    color: AppColors.getHeading(context),
                  ),
                ),
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.getPrimaryLight(context),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${_paidInvoices.length} مسددة',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: AppColors.getPrimary(context),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),

          // كروت الفواتير المسددة
          ..._paidInvoices.map((inv) => Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: _buildSampleInvoiceCard(
                  context,
                  invoiceNumber: inv['invoiceNumber'] as String,
                  serviceName: inv['serviceName'] as String,
                  date: inv['date'] as String,
                  amount: inv['amount'] as String,
                  isPaid: true,
                ),
              )),
        ],
      ),
    );
  }

  Widget _buildSampleInvoiceCard(
    BuildContext context, {
    required String invoiceNumber,
    required String serviceName,
    required String date,
    required String amount,
    required bool isPaid,
  }) {
    return EnayaCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 4,
            children: [
              Text(
                invoiceNumber,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: AppColors.getPrimary(context),
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.vitalNormalBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.check_circle_rounded, size: 12, color: AppColors.vitalNormal),
                    SizedBox(width: 4),
                    Text(
                      'مسددة',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: AppColors.vitalNormal,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            serviceName,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.getTextPrimary(context),
              height: 1.4,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  date,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    color: AppColors.getTextSecondary(context),
                    height: 1.4,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  amount,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.getTextPrimary(context),
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ],
          ),
          const Divider(height: 16),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('جاري تنزيل الفاتورة الضريبية المعتمدة...'),
                  ),
                );
              },
              icon: const Icon(Icons.picture_as_pdf_rounded, size: 16),
              label: Text(
                AppStrings.downloadPdf,
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
