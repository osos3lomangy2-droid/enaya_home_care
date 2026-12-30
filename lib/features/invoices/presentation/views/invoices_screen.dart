import 'package:enaya_home_care/core/design_system/widgets/enaya_loaders.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/design_system/app_colors.dart';
import '../../../../core/design_system/app_spacing.dart';
import '../../../../core/design_system/app_typography.dart';
import '../../../../core/design_system/widgets/enaya_card.dart';
import '../../../../core/di/injection_container.dart';
import '../../domain/entities/invoice_entity.dart';
import '../cubit/invoices_cubit.dart';
import '../cubit/invoices_state.dart';

class InvoicesScreen extends StatelessWidget {
  final int patientId;
  final String patientName;
  final String patientMrn;

  const InvoicesScreen({
    super.key,
    this.patientId = 0,
    this.patientName = '',
    this.patientMrn = '',
  });

  @override
  Widget build(BuildContext context) {
    final resolvedName = patientName.trim();
    final resolvedMrn = patientMrn.trim();

    return BlocProvider(
      create: (_) => sl<InvoicesCubit>()
        ..fetchInvoices(
          patientId: patientId,
          mrn: resolvedMrn,
        ),
      child: _InvoicesView(
        patientName: resolvedName,
        patientMrn: resolvedMrn,
      ),
    );
  }
}

class _InvoicesView extends StatelessWidget {
  final String patientName;
  final String patientMrn;

  const _InvoicesView({
    required this.patientName,
    required this.patientMrn,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.getBackground(context),
      appBar: AppBar(
        title: const FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            'الفواتير الطبية والسداد',
            style: TextStyle(
              fontFamily: AppTypography.fontFamilyTajawal,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: AppColors.getSurface(context),
        foregroundColor: AppColors.getHeading(context),
      ),
      body: BlocConsumer<InvoicesCubit, InvoicesState>(
        listener: (context, state) {
          if (state is InvoicesLoaded && state.latestReceipt != null) {
            final receipt = state.latestReceipt!;
            context.read<InvoicesCubit>().clearNotifications();
            _showReceiptDialog(context, receipt);
          } else if (state is InvoicesLoaded && state.feedbackMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  state.feedbackMessage!,
                  style: const TextStyle(fontFamily: AppTypography.fontFamilyCairo),
                ),
                backgroundColor: AppColors.primaryTeal,
              ),
            );
            context.read<InvoicesCubit>().clearNotifications();
          }
        },
        builder: (context, state) {
          if (state is InvoicesLoading) {
            return const EnayaSkeletonList(itemCount: 4, showKpiHeader: true);
          }

          if (state is InvoicesError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline_rounded,
                      size: 48,
                      color: AppColors.vitalCritical,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      state.message,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: AppTypography.fontFamilyCairo,
                        color: AppColors.getTextSecondary(context),
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryTeal,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () => context
                          .read<InvoicesCubit>()
                          .fetchInvoices(mrn: patientMrn),
                      child: const Text(
                        'إعادة المحاولة',
                        style: TextStyle(fontFamily: AppTypography.fontFamilyCairo),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          if (state is InvoicesLoaded) {
            return RefreshIndicator(
              onRefresh: () async {
                await context
                    .read<InvoicesCubit>()
                    .fetchInvoices(mrn: patientMrn);
              },
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildPatientHeader(context),
                    const SizedBox(height: AppSpacing.md),
                    _buildSummaryCard(context, state),
                    const SizedBox(height: AppSpacing.md),
                    _buildFilterChips(context, state.activeFilter),
                    const SizedBox(height: AppSpacing.md),
                    if (state.filteredInvoices.isEmpty)
                      _buildEmptyState(context)
                    else
                      ...state.filteredInvoices.map(
                        (inv) => _buildInvoiceCard(
                          context,
                          inv,
                          isPaying: state.payingInvoiceId == inv.id,
                        ),
                      ),
                    const SizedBox(height: AppSpacing.xl),
                  ],
                ),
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
              color: AppColors.primaryTeal.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.receipt_long_rounded,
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
                  style: TextStyle(
                    fontFamily: AppTypography.fontFamilyTajawal,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: AppColors.getHeading(context),
                  ),
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      'رقم الملف الطبي:',
                      style: TextStyle(
                        fontFamily: AppTypography.fontFamilyCairo,
                        fontSize: 12,
                        color: AppColors.getTextSecondary(context),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.getPrimaryLight(context),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        patientMrn,
                        style: const TextStyle(
                          fontFamily: AppTypography.fontFamilyTajawal,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primaryTeal,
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
    );
  }

  Widget _buildSummaryCard(BuildContext context, InvoicesLoaded state) {
    final totalDue = state.totalUnpaidAmount;
    final firstUnpaid = state.firstUnpaidInvoice;
    final hasDue = totalDue > 0 && firstUnpaid != null;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.getSurface(context),
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(
          color: hasDue
              ? AppColors.getPrimary(context).withValues(alpha: 0.3)
              : AppColors.getBorder(context),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'ملخص المدفوعات والإيصالات',
                    style: TextStyle(
                      fontFamily: AppTypography.fontFamilyCairo,
                      fontSize: 13,
                      color: AppColors.getTextSecondary(context),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${totalDue.toStringAsFixed(2)} ر.س',
                    style: TextStyle(
                      fontFamily: AppTypography.fontFamilyTajawal,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: AppColors.getHeading(context),
                    ),
                  ),
                ],
              ),
              if (hasDue)
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryTeal,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  ),
                  onPressed: () => _openPaymentSheet(context, firstUnpaid),
                  icon: const Icon(Icons.payment_rounded, size: 18),
                  label: const Text(
                    'سداد فوري',
                    style: TextStyle(
                      fontFamily: AppTypography.fontFamilyTajawal,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChips(BuildContext context, InvoiceFilter activeFilter) {
    final filters = <(InvoiceFilter, String)>[
      (InvoiceFilter.all, 'الكل'),
      (InvoiceFilter.unpaid, 'غير مسددة'),
      (InvoiceFilter.paid, 'مسددة'),
    ];

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: filters.map((item) {
        final filter = item.$1;
        final label = item.$2;
        final isSelected = activeFilter == filter;

        return ChoiceChip(
          label: Text(
            label,
            style: TextStyle(
              fontFamily: AppTypography.fontFamilyCairo,
              fontSize: 12,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
              color: isSelected ? Colors.white : AppColors.getTextPrimary(context),
            ),
          ),
          selected: isSelected,
          selectedColor: AppColors.primaryTeal,
          backgroundColor: AppColors.getSurface(context),
          side: BorderSide(
            color: isSelected ? AppColors.primaryTeal : AppColors.getBorder(context),
          ),
          onSelected: (_) => context.read<InvoicesCubit>().setFilter(filter),
        );
      }).toList(),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return EnayaCard(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        children: [
          Icon(
            Icons.receipt_outlined,
            size: 44,
            color: AppColors.getTextSecondary(context),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'لا توجد فواتير طبية ضمن هذا التصنيف حالياً',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: AppTypography.fontFamilyCairo,
              fontSize: 14,
              color: AppColors.getTextSecondary(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInvoiceCard(
    BuildContext context,
    InvoiceEntity inv, {
    required bool isPaying,
  }) {
    final isPaid = inv.paymentState == InvoicePaymentState.paid;
    final badgeColor = isPaid
        ? AppColors.vitalNormal
        : (inv.isUnpaid ? AppColors.vitalCritical : AppColors.vitalWarning);

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      child: EnayaCard(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 6,
              children: [
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 6,
                  children: [
                    const Icon(
                      Icons.receipt_long_outlined,
                      size: 18,
                      color: AppColors.primaryTeal,
                    ),
                    Text(
                      inv.name,
                      style: TextStyle(
                        fontFamily: AppTypography.fontFamilyTajawal,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: AppColors.getHeading(context),
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    color: badgeColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    inv.paymentStateLabel,
                    style: TextStyle(
                      fontFamily: AppTypography.fontFamilyTajawal,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: badgeColor,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            Wrap(
              spacing: 12,
              runSpacing: 4,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.medical_information_outlined,
                      size: 15,
                      color: AppColors.primaryTeal,
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        inv.serviceTypeLabel,
                        style: TextStyle(
                          fontFamily: AppTypography.fontFamilyCairo,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.getTextPrimary(context),
                        ),
                      ),
                    ),
                  ],
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.calendar_today_rounded,
                      size: 14,
                      color: AppColors.getTextSecondary(context),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      inv.date,
                      style: TextStyle(
                        fontFamily: AppTypography.fontFamilyTajawal,
                        fontSize: 12,
                        color: AppColors.getTextSecondary(context),
                      ),
                    ),
                  ],
                ),
              ],
            ),

            if (inv.lines.isNotEmpty) ...[
              const SizedBox(height: 8),
              ...inv.lines.map(
                (line) => Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    '• ${line.name}',
                    style: TextStyle(
                      fontFamily: AppTypography.fontFamilyCairo,
                      fontSize: 13,
                      color: AppColors.getTextSecondary(context),
                    ),
                  ),
                ),
              ),
            ],

            const Divider(height: 20),

            Wrap(
              spacing: 12,
              runSpacing: 8,
              alignment: WrapAlignment.spaceBetween,
              children: [
                _buildAmountChip(
                  context,
                  'إجمالي الفاتورة',
                  '${inv.totalAmount.toStringAsFixed(2)} ر.س',
                  AppColors.getTextPrimary(context),
                ),
                _buildAmountChip(
                  context,
                  'الخصم / رصيد الباقة',
                  '${inv.insuranceCoveredAmount.toStringAsFixed(2)} ر.س',
                  AppColors.vitalNormal,
                ),
                _buildAmountChip(
                  context,
                  'المستحق على المريض',
                  '${inv.patientShareAmount.toStringAsFixed(2)} ر.س',
                  AppColors.primaryTeal,
                ),
              ],
            ),

            const SizedBox(height: 12),

            if (inv.isUnpaid)
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryTeal,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                ),
                onPressed: isPaying ? null : () => _openPaymentSheet(context, inv),
                icon: isPaying
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.credit_card_rounded, size: 18),
                label: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'ادفع الآن (${inv.patientShareAmount.toStringAsFixed(2)} ر.س)',
                    style: const TextStyle(
                      fontFamily: AppTypography.fontFamilyTajawal,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              )
            else if (isPaid)
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.vitalNormal,
                  side: BorderSide(color: AppColors.vitalNormal.withValues(alpha: 0.4)),
                  padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                ),
                onPressed: () => _showReceiptDialog(context, {
                  'invoice_id': inv.id,
                  'invoice_name': inv.name,
                  'amount': inv.patientShareAmount,
                  'payment_method': inv.paymentMethodLabel.isNotEmpty ? inv.paymentMethodLabel : 'مدى',
                  'payment_date': inv.paymentDate.isNotEmpty ? inv.paymentDate : inv.date,
                  'transaction_reference': inv.transactionReference.isNotEmpty
                      ? inv.transactionReference
                      : 'TXN-ENAYA-VERIFIED',
                }),
                icon: const Icon(Icons.verified_outlined, size: 18),
                label: const FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'عرض إيصال السداد المعتمد',
                    style: TextStyle(
                      fontFamily: AppTypography.fontFamilyTajawal,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildAmountChip(
    BuildContext context,
    String label,
    String amount,
    Color amountColor,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: TextStyle(
            fontFamily: AppTypography.fontFamilyCairo,
            fontSize: 12,
            color: AppColors.getTextSecondary(context),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          amount,
          style: TextStyle(
            fontFamily: AppTypography.fontFamilyTajawal,
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: amountColor,
          ),
        ),
      ],
    );
  }

  void _openPaymentSheet(BuildContext context, InvoiceEntity invoice) {
    final cubit = context.read<InvoicesCubit>();
    String selectedMethod = 'mada';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (modalCtx, setModalState) {
            return Container(
              padding: EdgeInsetsDirectional.only(
                start: AppSpacing.lg,
                end: AppSpacing.lg,
                top: AppSpacing.lg,
                bottom: MediaQuery.of(sheetCtx).viewInsets.bottom + AppSpacing.xl,
              ),
              decoration: BoxDecoration(
                color: AppColors.getSurface(context),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            'سداد الفاتورة ${invoice.name}',
                            style: TextStyle(
                              fontFamily: AppTypography.fontFamilyTajawal,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppColors.getHeading(context),
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () => Navigator.pop(sheetCtx),
                        ),
                      ],
                    ),
                    const Divider(height: 16),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.getPrimaryLight(context),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          const Text(
                            'المبلغ المطلوب سداده:',
                            style: TextStyle(
                              fontFamily: AppTypography.fontFamilyCairo,
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            '${invoice.patientShareAmount.toStringAsFixed(2)} ر.س',
                            style: const TextStyle(
                              fontFamily: AppTypography.fontFamilyTajawal,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primaryTeal,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'اختر وسيلة الدفع الإلكتروني:',
                      style: TextStyle(
                        fontFamily: AppTypography.fontFamilyTajawal,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _buildMethodTile(
                      context: context,
                      value: 'mada',
                      selectedValue: selectedMethod,
                      title: 'بطاقة مدى البنكية',
                      icon: Icons.credit_card_rounded,
                      onTap: () => setModalState(() => selectedMethod = 'mada'),
                    ),
                    _buildMethodTile(
                      context: context,
                      value: 'apple_pay',
                      selectedValue: selectedMethod,
                      title: 'Apple Pay',
                      icon: Icons.phone_iphone_rounded,
                      onTap: () => setModalState(() => selectedMethod = 'apple_pay'),
                    ),
                    _buildMethodTile(
                      context: context,
                      value: 'card',
                      selectedValue: selectedMethod,
                      title: 'فيزا / ماستركارد',
                      icon: Icons.payment_rounded,
                      onTap: () => setModalState(() => selectedMethod = 'card'),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryTeal,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      onPressed: () {
                        Navigator.pop(sheetCtx);
                        cubit.payInvoice(
                          invoice: invoice,
                          paymentMethod: selectedMethod,
                        );
                      },
                      icon: const Icon(Icons.lock_outline_rounded, size: 18),
                      label: const Text(
                        'تأكيد الدفع الإلكتروني',
                        style: TextStyle(
                          fontFamily: AppTypography.fontFamilyTajawal,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildMethodTile({
    required BuildContext context,
    required String value,
    required String selectedValue,
    required String title,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    final isSelected = value == selectedValue;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: isSelected
                ? AppColors.primaryTeal.withValues(alpha: 0.08)
                : AppColors.getBackground(context),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isSelected ? AppColors.primaryTeal : AppColors.getBorder(context),
              width: isSelected ? 1.5 : 1.0,
            ),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                size: 20,
                color: isSelected ? AppColors.primaryTeal : AppColors.getTextSecondary(context),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontFamily: AppTypography.fontFamilyCairo,
                    fontSize: 13,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              ),
              Icon(
                isSelected ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
                size: 20,
                color: isSelected ? AppColors.primaryTeal : AppColors.getTextSecondary(context),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showReceiptDialog(BuildContext context, Map<String, dynamic> receipt) {
    final amountVal = (receipt['amount'] is num)
        ? (receipt['amount'] as num).toDouble().toStringAsFixed(2)
        : '${receipt['amount'] ?? '0.00'}';

    showDialog(
      context: context,
      builder: (dialogCtx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Row(
            children: [
              Icon(Icons.verified_rounded, color: AppColors.vitalNormal, size: 24),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'إيصال سداد إلكتروني معتمد',
                  style: TextStyle(
                    fontFamily: AppTypography.fontFamilyTajawal,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _receiptRow('رقم الفاتورة', '${receipt['invoice_name'] ?? ''}'),
                _receiptRow('المبلغ المسدد', '$amountVal ر.س'),
                _receiptRow('وسيلة الدفع', '${receipt['payment_method'] ?? 'مدى'}'),
                _receiptRow('تاريخ السداد', '${receipt['payment_date'] ?? ''}'),
                _receiptRow('رمز التحقق المرجعي', '${receipt['transaction_reference'] ?? ''}'),
              ],
            ),
          ),
          actions: [
            TextButton.icon(
              onPressed: () {
                Navigator.pop(dialogCtx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'تم تجهيز الإيصال الإلكتروني للطباعة بنجاح',
                      style: TextStyle(fontFamily: AppTypography.fontFamilyCairo),
                    ),
                    backgroundColor: AppColors.primaryTeal,
                  ),
                );
              },
              icon: const Icon(Icons.print_rounded, size: 18),
              label: const Text(
                'طباعة الإيصال',
                style: TextStyle(fontFamily: AppTypography.fontFamilyTajawal),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryTeal,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.pop(dialogCtx),
              child: const Text(
                'تم',
                style: TextStyle(fontFamily: AppTypography.fontFamilyTajawal),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _receiptRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        spacing: 8,
        runSpacing: 2,
        children: [
          Text(
            '$label:',
            style: const TextStyle(
              fontFamily: AppTypography.fontFamilyCairo,
              fontSize: 13,
              color: Colors.grey,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontFamily: AppTypography.fontFamilyTajawal,
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

