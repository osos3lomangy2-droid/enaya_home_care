import 'package:enaya_home_care/core/design_system/widgets/enaya_loaders.dart';
import 'package:flutter/material.dart';
import '../../../../core/design_system/app_colors.dart';
import '../../../../core/design_system/app_spacing.dart';
import '../../../../core/design_system/widgets/enaya_empty_state.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import 'zatca_invoice_screen.dart';
import '../widgets/digital_staff_id_card.dart';

/// Family Care Log & 1-Tap Package Renewal screen.
class FamilyCareLogScreen extends StatefulWidget {
  final String patientName;
  final String patientPhone;
  final ApiClient? apiClient;

  const FamilyCareLogScreen({
    super.key,
    required this.patientName,
    this.patientPhone = '',
    this.apiClient,
  });

  @override
  State<FamilyCareLogScreen> createState() => _FamilyCareLogScreenState();
}

class _FamilyCareLogScreenState extends State<FamilyCareLogScreen> {
  late final ApiClient _apiClient = widget.apiClient ?? ApiClient();
  bool _isLoading = true;
  String? _errorMessage;
  bool _isRenewing = false;
  int _selectedRating = 5;
  int? _subscriptionId;
  String _packageName = '';
  int _totalSessions = 0;
  int _remainingSessions = 0;
  double _packagePrice = 0.0;
  String _checkinOtp = '';
  String _checkoutOtp = '';
  int? _latestVisitId;
  String _latestStaff = '';
  String _latestVitals = '';
  String _latestNotes = '';
  List<Map<String, dynamic>> _medSchedule = [];

  @override
  void initState() {
    super.initState();
    _loadCareLog();
  }

  Future<void> _loadCareLog() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final phoneQuery = widget.patientPhone.trim().isNotEmpty
          ? '?phone=${Uri.encodeComponent(widget.patientPhone.trim())}'
          : '';
      final data = await _apiClient.getJson('${ApiEndpoints.homeCareFamilyCareLog}$phoneQuery');
      final sub = data['subscription'] as Map<String, dynamic>?;
      final visits = data['recent_visits'] as List<dynamic>? ?? const [];

      List<Map<String, dynamic>> meds = [];
      try {
        final medData = await _apiClient.getJson(ApiEndpoints.homeCareMedsSchedule);
        final rawMeds = medData['schedule'] ?? medData['meds'] ?? const [];
        if (rawMeds is List) {
          meds = rawMeds
              .whereType<Map>()
              .map((m) => Map<String, dynamic>.from(m))
              .toList();
        }
      } catch (_) {
        // Optional meds schedule; main care log still renders
      }

      if (!mounted) return;
      setState(() {
        if (sub != null) {
          _subscriptionId = (sub['id'] as num?)?.toInt();
          _packageName = (sub['package_name'] ?? '').toString();
          _totalSessions = (sub['total_sessions'] as num?)?.toInt() ?? 0;
          _remainingSessions = (sub['remaining_sessions'] as num?)?.toInt() ?? 0;
          _packagePrice = (sub['price'] as num?)?.toDouble() ?? 0.0;
        }
        if (visits.isNotEmpty && visits.first is Map) {
          final v = Map<String, dynamic>.from(visits.first as Map);
          _latestVisitId = (v['id'] as num?)?.toInt();
          _latestStaff = (v['staff_name'] ?? '').toString();
          _latestVitals = (v['vitals_summary'] ?? '').toString();
          _latestNotes = (v['clinical_notes'] ?? '').toString();
          _checkinOtp = (v['checkin_otp'] ?? '').toString();
          _checkoutOtp = (v['checkout_otp'] ?? '').toString();
        }
        _medSchedule = meds;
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
        _errorMessage = 'تعذر تحميل سجل الرعاية العائلية. تحقق من الاتصال وحاول مرة أخرى.';
      });
    }
  }

  Future<void> _renewPackage() async {
    setState(() => _isRenewing = true);
    try {
      final decoded = await _apiClient.postJson(
        ApiEndpoints.homeCarePackageRenew,
        body: {'subscription_id': _subscriptionId},
      );
      final message = (decoded['message'] ?? 'تم تجديد الباقة بنجاح').toString();
      if (!mounted) return;
      setState(() {
        _isRenewing = false;
      });
      await _loadCareLog();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: AppColors.accentEmerald),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _isRenewing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message), backgroundColor: AppColors.vitalCritical),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _isRenewing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تعذر تجديد الباقة حالياً. تحقق من الاتصال وحاول مرة أخرى.'),
          backgroundColor: AppColors.vitalCritical,
        ),
      );
    }
  }

  Future<void> _submitRating(int stars) async {
    if (_latestVisitId == null) return;
    setState(() => _selectedRating = stars);
    try {
      await _apiClient.postJson(
        ApiEndpoints.homeCareVisitStatus,
        body: {'visit_id': _latestVisitId, 'rating': stars},
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('شكراً لتقييمك ($stars/5) — تم حفظ التقييم في ملف الجودة'),
          backgroundColor: AppColors.primaryTeal,
        ),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message), backgroundColor: AppColors.vitalCritical),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تعذر حفظ التقييم حالياً. حاول مرة أخرى.'),
          backgroundColor: AppColors.vitalCritical,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final progress = _totalSessions > 0 ? (_remainingSessions / _totalSessions).clamp(0.0, 1.0) : 0.0;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.getBackground(context),
        appBar: AppBar(
          title: const Text('ملخص رعاية الوالدين والباقة'),
          backgroundColor: AppColors.getSurface(context),
          foregroundColor: AppColors.getHeading(context),
          elevation: 0.5,
        ),
        body: _isLoading
            ? const EnayaSkeletonList(itemCount: 4, showKpiHeader: true)
            : _errorMessage != null
                ? EnayaEmptyState.networkError(
                    title: 'تعذر تحميل سجل الرعاية العائلية',
                    message: _errorMessage!,
                    onRetry: _loadCareLog,
                  )
                : RefreshIndicator(
                    onRefresh: _loadCareLog,
                    child: ListView(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      children: [
            // 1. Doorstep OTP Card
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.headingPetrol,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'أكواد التحقق عند باب المنزل — ${widget.patientName}',
                    style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'أعطِ كود البدء للممارس عند وصوله، وكود الإغلاق بعد انتهاء الزيارة لضمان التوثيق الدقيق.',
                    style: TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(child: _buildOtpChip('كود بدء الزيارة', _checkinOtp)),
                      const SizedBox(width: 10),
                      Expanded(child: _buildOtpChip('كود إغلاق الزيارة', _checkoutOtp)),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppSpacing.md),

            // 1.5 Digital Staff & Driver ID before opening the door
            const DigitalStaffIdCard(),

            const SizedBox(height: AppSpacing.md),

            // 2. Package Balance & 1-Tap Renewal Card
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
                  Row(
                    children: [
                      const Icon(Icons.inventory_2_rounded, color: AppColors.primaryTeal),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _packageName,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: AppColors.getHeading(context),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 10,
                      backgroundColor: AppColors.primaryTeal.withValues(alpha: 0.12),
                      valueColor: AlwaysStoppedAnimation<Color>(
                        _remainingSessions <= 2 ? AppColors.headingPetrol : AppColors.accentEmerald,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'المتبقي: $_remainingSessions من $_totalSessions زيارة',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppColors.getHeading(context),
                        ),
                      ),
                      Text(
                        '${_packagePrice.toStringAsFixed(0)} ر.س',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primaryTeal,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _isRenewing ? null : _renewPackage,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.accentEmerald,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      icon: const Icon(Icons.autorenew_rounded, size: 18),
                      label: Text(
                        _isRenewing ? 'جاري التجديد...' : 'تجديد الباقة الآن بضغطة واحدة',
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppSpacing.md),

            // 3. Latest Visit Clinical Summary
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
                  Text(
                    'ملخص آخر زيارة منزلية',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.getHeading(context),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'الممارس: $_latestStaff',
                    style: TextStyle(fontSize: 12, color: AppColors.getTextSecondary(context)),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.primaryTeal.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      _latestVitals,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppColors.headingPetrol,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    _latestNotes,
                    style: TextStyle(fontSize: 13, color: AppColors.getTextPrimary(context), height: 1.5),
                  ),
                  const Divider(height: 24),
                  Text(
                    'تقييم الأسرة للزيارة:',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: AppColors.getHeading(context),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(5, (i) {
                      final star = i + 1;
                      return IconButton(
                        onPressed: () => _submitRating(star),
                        icon: Icon(
                          star <= _selectedRating ? Icons.star_rounded : Icons.star_outline_rounded,
                          color: AppColors.primaryTeal,
                          size: 30,
                        ),
                      );
                    }),
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppSpacing.md),

            // 4. Elderly Home Medication Adherence Schedule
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
                  const Row(
                    children: [
                      Icon(Icons.medication_liquid_rounded, color: AppColors.primaryTeal, size: 20),
                      SizedBox(width: 8),
                      Text(
                        'جدول أدوية اليوم (التزام كبار السن)',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.headingPetrol),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ..._medSchedule.map((med) {
                    final given = med['given'] == true;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          Icon(
                            given ? Icons.check_circle_rounded : Icons.schedule_rounded,
                            color: given ? AppColors.accentEmerald : AppColors.primaryTeal,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  med['name'].toString(),
                                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.headingPetrol),
                                ),
                                Text(
                                  '${med['time']} • ${med['dose']}',
                                  style: TextStyle(fontSize: 12, color: AppColors.getTextSecondary(context)),
                                ),
                              ],
                            ),
                          ),
                          OutlinedButton(
                            onPressed: given
                                ? null
                                : () async {
                                    try {
                                      await _apiClient.postJson(
                                        ApiEndpoints.homeCareMedsMarkGiven,
                                        body: {'med_id': med['id'], 'given_by': 'الأسرة'},
                                      );
                                      if (!mounted) return;
                                      setState(() => med['given'] = true);
                                      if (!context.mounted) return;
                                      ScaffoldMessenger.of(context)
                                        ..hideCurrentSnackBar()
                                        ..showSnackBar(
                                          SnackBar(
                                            content: Text('تم توثيق إعطاء جرعة (${med['name']}) بنجاح'),
                                            backgroundColor: AppColors.accentEmerald,
                                          ),
                                        );
                                    } on ApiException catch (e) {
                                      if (!context.mounted) return;
                                      ScaffoldMessenger.of(context)
                                        ..hideCurrentSnackBar()
                                        ..showSnackBar(
                                          SnackBar(
                                            content: Text(e.message),
                                            backgroundColor: AppColors.vitalCritical,
                                          ),
                                        );
                                    }
                                  },
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.accentEmerald,
                              side: const BorderSide(color: AppColors.accentEmerald),
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              minimumSize: Size.zero,
                            ),
                            child: Text(given ? 'تم الإعطاء' : 'تم إعطاء الجرعة', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),

            const SizedBox(height: AppSpacing.md),

            // 5. ZATCA Tax Invoice Quick Link
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => ZatcaInvoiceScreen(patientName: widget.patientName)),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.headingPetrol,
                  side: const BorderSide(color: AppColors.headingPetrol),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                icon: const Icon(Icons.qr_code_2_rounded, size: 18),
                label: const Text('عرض الفاتورة الضريبية (ZATCA QR)', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
        ),
      ),
    );
  }

  Widget _buildOtpChip(String label, String code) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white30),
      ),
      child: Column(
        children: [
          Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
          const SizedBox(height: 4),
          Text(
            code,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
              letterSpacing: 4,
            ),
          ),
        ],
      ),
    );
  }
}
