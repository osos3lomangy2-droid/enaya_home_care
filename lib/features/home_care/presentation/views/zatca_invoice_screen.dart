import 'package:enaya_home_care/core/design_system/widgets/enaya_loaders.dart';
import 'package:flutter/material.dart';
import '../../../../core/design_system/app_colors.dart';
import '../../../../core/design_system/app_spacing.dart';
import '../../../../core/design_system/widgets/enaya_empty_state.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';

/// Saudi ZATCA-ready Tax Invoice screen (0% Citizen / 15% Resident)
/// with TLV Base64 QR verification badge and Mada / POS RRN / BNPL payment options.
class ZatcaInvoiceScreen extends StatefulWidget {
  final String patientName;
  final bool isCitizen;
  final ApiClient? apiClient;

  const ZatcaInvoiceScreen({
    super.key,
    required this.patientName,
    this.isCitizen = true,
    this.apiClient,
  });

  @override
  State<ZatcaInvoiceScreen> createState() => _ZatcaInvoiceScreenState();
}

class _ZatcaInvoiceScreenState extends State<ZatcaInvoiceScreen> {
  late final ApiClient _apiClient = widget.apiClient ?? ApiClient();
  final TextEditingController _rrnController = TextEditingController();
  bool _isLoading = true;
  String? _errorMessage;
  bool _hasInvoice = false;
  int? _invoiceId;
  String _invoiceRef = '';
  double _subtotal = 0.0;
  double _vatRate = 0.0;
  double _vatAmount = 0.0;
  double _total = 0.0;
  String _paymentMethod = 'mada';
  String _state = 'posted';
  String _qrBase64 = '';
  bool _isPaying = false;

  @override
  void initState() {
    super.initState();
    _vatRate = widget.isCitizen ? 0.0 : 15.0;
    _loadInvoiceFromOdoo();
  }

  @override
  void dispose() {
    _rrnController.dispose();
    super.dispose();
  }

  Future<void> _loadInvoiceFromOdoo() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final data = await _apiClient.getJson(ApiEndpoints.homeCareZatcaInvoices);
      final list = data['invoices'] as List<dynamic>? ?? const [];
      if (!mounted) return;
      if (list.isEmpty) {
        setState(() {
          _hasInvoice = false;
          _isLoading = false;
        });
        return;
      }
      final inv = Map<String, dynamic>.from(list.first as Map);
      setState(() {
        _hasInvoice = true;
        _invoiceId = (inv['id'] as num?)?.toInt();
        _invoiceRef = (inv['ref'] ?? inv['name'] ?? '').toString();
        _subtotal = (inv['subtotal_amount'] as num?)?.toDouble() ?? 0.0;
        _vatRate = (inv['vat_rate'] as num?)?.toDouble() ?? (widget.isCitizen ? 0.0 : 15.0);
        _vatAmount = (inv['vat_amount'] as num?)?.toDouble() ?? 0.0;
        _total = (inv['total_amount'] as num?)?.toDouble() ?? _subtotal + _vatAmount;
        _state = (inv['state'] ?? 'posted').toString();
        _qrBase64 = (inv['zatca_qr_base64'] ?? '').toString();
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
        _errorMessage = 'تعذر تحميل الفاتورة الضريبية. تحقق من الاتصال وحاول مرة أخرى.';
      });
    }
  }

  Future<void> _confirmPayment() async {
    if (_paymentMethod == 'pos_mada' && _rrnController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('يرجى إدخال رقم مرجع إيصال جهاز مدى (POS RRN) للتوثيق المالي'),
          backgroundColor: AppColors.headingPetrol,
        ),
      );
      return;
    }
    setState(() => _isPaying = true);
    try {
      await _apiClient.postJson(
        ApiEndpoints.homeCareZatcaPay,
        body: {
          if (_invoiceId != null) 'invoice_id': _invoiceId,
          'payment_method': _paymentMethod,
          'pos_rrn': _rrnController.text.trim(),
        },
      );
      if (!mounted) return;
      setState(() {
        _state = 'paid';
        _isPaying = false;
      });
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('تم تأكيد سداد الفاتورة الضريبية ($_invoiceRef) بنجاح'),
            backgroundColor: AppColors.accentEmerald,
          ),
        );
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _isPaying = false);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(e.message), backgroundColor: AppColors.vitalCritical),
        );
    } catch (_) {
      if (!mounted) return;
      setState(() => _isPaying = false);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('تعذر إتمام السداد حالياً. تحقق من الاتصال وحاول مرة أخرى.'),
            backgroundColor: AppColors.vitalCritical,
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isPaid = _state == 'paid';

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.getBackground(context),
        appBar: AppBar(
          title: const Text('الفاتورة الضريبية (ZATCA QR)'),
          backgroundColor: AppColors.getSurface(context),
          foregroundColor: AppColors.getHeading(context),
          elevation: 0.5,
        ),
        body: _isLoading
            ? const EnayaBrandLoader(message: 'جاري تجهيز الفاتورة الضريبية...')
            : _errorMessage != null
                ? EnayaEmptyState.networkError(
                    title: 'تعذر تحميل الفاتورة الضريبية',
                    message: _errorMessage!,
                    onRetry: _loadInvoiceFromOdoo,
                  )
                : !_hasInvoice
                    ? EnayaEmptyState(
                        icon: Icons.receipt_long_outlined,
                        title: 'لا توجد فواتير ضريبية حالياً',
                        message: 'ستظهر فواتيرك الضريبية المعتمدة هنا فور إصدارها.',
                        actionLabel: 'تحديث',
                        onAction: _loadInvoiceFromOdoo,
                      )
                    : ListView(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.getSurface(context),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.primaryTeal.withValues(alpha: 0.25)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'شركة عناية للرعاية المنزلية',
                            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.headingPetrol),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'الرقم الضريبي: 310987654300003',
                            style: TextStyle(fontSize: 12, color: AppColors.getTextSecondary(context)),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: (isPaid ? AppColors.accentEmerald : AppColors.primaryTeal).withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          isPaid ? 'مدفوعة ومعتمدة' : 'مصدّرة (ZATCA)',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: isPaid ? AppColors.accentEmerald : AppColors.primaryTeal,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 20),
                  _row('رقم الفاتورة', _invoiceRef),
                  _row('المستفيد', widget.patientName),
                  _row('الإعفاء الضريبي', _vatRate == 0 ? 'مواطن سعودي (0% ضريبة)' : 'مقيم / زائر (15% ضريبة)'),
                  _row('المبلغ قبل الضريبة', '${_subtotal.toStringAsFixed(2)} ر.س'),
                  _row('ضريبة القيمة المضافة (${_vatRate.toStringAsFixed(0)}%)', '${_vatAmount.toStringAsFixed(2)} ر.س'),
                  const Divider(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'الإجمالي المستحق',
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.headingPetrol),
                      ),
                      Text(
                        '${_total.toStringAsFixed(2)} ر.س',
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primaryTeal),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.getBackground(context),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.getBorder(context)),
                    ),
                    child: Column(
                      children: [
                        const Icon(Icons.qr_code_2_rounded, size: 78, color: AppColors.headingPetrol),
                        const SizedBox(height: 6),
                        const Text(
                          'رمز QR متوافق مع هيئة الزكاة والضريبة والجمارك (ZATCA TLV)',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.headingPetrol),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _qrBase64.length > 36 ? '${_qrBase64.substring(0, 36)}...' : _qrBase64,
                          style: TextStyle(fontSize: 12, color: AppColors.getTextSecondary(context)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (!isPaid) ...[
              const SizedBox(height: AppSpacing.md),
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.getSurface(context),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.getBorder(context)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'اختر وسيلة السداد:',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.headingPetrol),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _methodChip('mada', 'مدى / Apple Pay'),
                        _methodChip('pos_mada', 'جهاز مدى بالمنزل (POS)'),
                        _methodChip('bnpl', 'تمارا / تابي (تقسيط)'),
                      ],
                    ),
                    if (_paymentMethod == 'pos_mada') ...[
                      const SizedBox(height: 12),
                      TextField(
                        controller: _rrnController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: 'رقم مرجع إيصال جهاز مدى (POS RRN)',
                          hintText: 'مثال: 612489001234',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ],
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _isPaying ? null : _confirmPayment,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryTeal,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        icon: const Icon(Icons.verified_rounded, size: 18),
                        label: Text(
                          _isPaying ? 'جاري التوثيق...' : 'تأكيد السداد وإصدار الإيصال الضريبي',
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _methodChip(String key, String label) {
    final selected = _paymentMethod == key;
    return ChoiceChip(
      label: Text(label, style: TextStyle(fontSize: 12, color: selected ? Colors.white : AppColors.headingPetrol)),
      selected: selected,
      selectedColor: AppColors.primaryTeal,
      onSelected: (_) => setState(() => _paymentMethod = key),
    );
  }

  Widget _row(String k, String v) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(k, style: TextStyle(fontSize: 12, color: AppColors.getTextSecondary(context))),
          Text(
            v,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.getHeading(context),
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
