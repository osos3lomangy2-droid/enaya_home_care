import 'package:enaya_home_care/core/design_system/widgets/enaya_loaders.dart';
import 'package:flutter/material.dart';
import '../../../../core/design_system/app_colors.dart';
import '../../../../core/design_system/app_spacing.dart';
import '../../../../core/design_system/widgets/enaya_empty_state.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';

/// Shared Family Wallet, Preferred/Do-Not-Assign Clinician, Package Freeze, and Family Referral screen.
class FamilyWalletAndReferralScreen extends StatefulWidget {
  final String patientName;
  final ApiClient? apiClient;

  const FamilyWalletAndReferralScreen({
    super.key,
    required this.patientName,
    this.apiClient,
  });

  @override
  State<FamilyWalletAndReferralScreen> createState() => _FamilyWalletAndReferralScreenState();
}

class _FamilyWalletAndReferralScreenState extends State<FamilyWalletAndReferralScreen> {
  late final ApiClient _apiClient = widget.apiClient ?? ApiClient();
  bool _isLoading = true;
  String? _errorMessage;
  double _walletBalance = 0.0;
  String _shareLinkCode = '';
  String _referralCode = '';
  bool _isFrozen = false;
  String _staffPrefStatus = 'لم يتم تحديد ممارس مفضل بعد';

  @override
  void initState() {
    super.initState();
    _loadWallet();
  }

  Future<void> _loadWallet() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final data = await _apiClient.getJson(ApiEndpoints.homeCareFamilyWallet);
      if (!mounted) return;
      setState(() {
        _walletBalance = (data['balance'] ?? data['wallet_balance'] as num?)?.toDouble() ?? 0.0;
        _shareLinkCode = (data['share_code'] ?? data['share_link_code'] ?? '').toString();
        _referralCode = (data['referral_code'] ?? '').toString();
        _isFrozen = data['is_frozen'] == true;
        final pref = (data['staff_preference'] ?? '').toString();
        if (pref.isNotEmpty) _staffPrefStatus = pref;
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
        _errorMessage = 'تعذر تحميل بيانات محفظة العائلة. تحقق من الاتصال وحاول مرة أخرى.';
      });
    }
  }

  Future<void> _topUpWallet(double amount) async {
    try {
      final res = await _apiClient.postJson(
        ApiEndpoints.homeCareFamilyWallet,
        body: {'amount': amount, 'contributor_name': 'مساهمة أحد الأبناء'},
      );
      if (!mounted) return;
      setState(() {
        _walletBalance = (res['balance'] as num?)?.toDouble() ?? (_walletBalance + amount);
      });
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('تم شحن محفظة العائلة بمبلغ ${amount.toStringAsFixed(0)} ر.س بنجاح'),
            backgroundColor: AppColors.accentEmerald,
          ),
        );
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(e.message), backgroundColor: AppColors.vitalCritical),
        );
    }
  }

  Future<void> _toggleFreeze() async {
    final nextFreeze = !_isFrozen;
    try {
      await _apiClient.postJson(
        ApiEndpoints.homeCarePackageFreeze,
        body: {'action': nextFreeze ? 'freeze' : 'resume'},
      );
      if (!mounted) return;
      setState(() => _isFrozen = nextFreeze);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(_isFrozen ? 'تم تجميد الباقة مؤقتاً وحفظ رصيد الزيارات' : 'تم استئناف الباقة بنجاح'),
            backgroundColor: AppColors.primaryTeal,
          ),
        );
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(e.message), backgroundColor: AppColors.vitalCritical),
        );
    }
  }

  Future<void> _claimReferralBonus() async {
    try {
      final res = await _apiClient.postJson(
        ApiEndpoints.homeCareReferralApply,
        body: {'referral_code': _referralCode},
      );
      if (!mounted) return;
      setState(() {
        _walletBalance = (res['balance'] as num?)?.toDouble() ?? (_walletBalance + 100.0);
      });
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text((res['message'] ?? 'تمت إضافة مكافأة الإحالة العائلية إلى محفظة العائلة').toString()),
            backgroundColor: AppColors.accentEmerald,
          ),
        );
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(e.message), backgroundColor: AppColors.vitalCritical),
        );
    }
  }

  Future<void> _setStaffPref(String type) async {
    try {
      await _apiClient.postJson(
        ApiEndpoints.homeCareStaffPreference,
        body: {'preference_type': type},
      );
      if (!mounted) return;
      setState(() {
        _staffPrefStatus = type == 'preferred'
            ? 'تم تثبيت الممارس المفضل لجميع الزيارات القادمة'
            : 'تم تسجيل طلب عدم الإسناد بصمت في حوكمة التشغيل';
      });
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(_staffPrefStatus), backgroundColor: AppColors.headingPetrol),
        );
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(e.message), backgroundColor: AppColors.vitalCritical),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.getBackground(context),
        appBar: AppBar(
          title: const Text('محفظة العائلة والإحالة والتفضيلات'),
          backgroundColor: AppColors.getSurface(context),
          foregroundColor: AppColors.getHeading(context),
          elevation: 0.5,
        ),
        body: _isLoading
            ? const EnayaSkeletonList(itemCount: 3, showKpiHeader: true)
            : _errorMessage != null
                ? EnayaEmptyState.networkError(
                    title: 'تعذر تحميل محفظة العائلة',
                    message: _errorMessage!,
                    onRetry: _loadWallet,
                  )
                : ListView(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    children: [
            // 1. Shared Family Wallet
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
                    'محفظة أسرة ${widget.patientName}',
                    style: TextStyle(color: AppColors.getTextSecondary(context), fontSize: 12),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${_walletBalance.toStringAsFixed(0)} ر.س',
                    style: TextStyle(
                      color: AppColors.getHeading(context),
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'كود المساهمة المشتركة بين الأبناء: $_shareLinkCode',
                    style: TextStyle(color: AppColors.getTextSecondary(context), fontSize: 12),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => _topUpWallet(250),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryTeal,
                            foregroundColor: Colors.white,
                            elevation: 0,
                          ),
                          icon: const Icon(Icons.add_card_rounded, size: 16),
                          label: const Text('مساهمة +250 ر.س', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _toggleFreeze,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.getHeading(context),
                            side: BorderSide(color: AppColors.getBorder(context)),
                          ),
                          icon: Icon(_isFrozen ? Icons.play_arrow_rounded : Icons.ac_unit_rounded, size: 16),
                          label: Text(_isFrozen ? 'استئناف الباقة' : 'تجميد الباقة', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppSpacing.md),

            // 2. Family Referral Program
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
                    'برنامج إحالة العائلات (100 ر.س لكل إحالة)',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.headingPetrol),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'شارك كودك ($_referralCode) مع قريب أو صديق واحصل على 100 ر.س رصيد في محفظة العائلة.',
                    style: TextStyle(fontSize: 12, color: AppColors.getTextSecondary(context)),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _claimReferralBonus,
                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.accentEmerald, foregroundColor: Colors.white),
                      icon: const Icon(Icons.card_giftcard_rounded, size: 18),
                      label: const Text('تفعيل مكافأة إحالة عائلية (+100 ر.س)', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppSpacing.md),

            // 3. Preferred / Do-Not-Assign Clinician Rules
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
                    'تفضيل الممارس الميداني (تثبيت / عدم إسناد)',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.headingPetrol),
                  ),
                  const SizedBox(height: 4),
                  Text(_staffPrefStatus, style: const TextStyle(fontSize: 12, color: AppColors.primaryTeal, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => _setStaffPref('preferred'),
                          style: OutlinedButton.styleFrom(foregroundColor: AppColors.primaryTeal, side: const BorderSide(color: AppColors.primaryTeal)),
                          child: const Text('تثبيت الممارس المفضل', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => _setStaffPref('do_not_assign'),
                          style: OutlinedButton.styleFrom(foregroundColor: AppColors.headingPetrol, side: const BorderSide(color: AppColors.headingPetrol)),
                          child: const Text('طلب تغيير بصمت', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
