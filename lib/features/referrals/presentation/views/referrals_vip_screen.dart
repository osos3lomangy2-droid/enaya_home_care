import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/design_system/app_spacing.dart';
import '../../../../core/design_system/app_typography.dart';
import '../../../../core/di/injection_container.dart';
import '../../domain/entities/referral_profile_entity.dart';
import '../cubit/referrals_cubit.dart';
import '../cubit/referrals_state.dart';

/// Strict 3-color brand palette for Alalameya Home Care:
/// #0C505B (Deep Petrol), #137A87 (Primary Teal), #3E6B2A (Calm Green)
class ReferralsVipScreen extends StatelessWidget {
  final int patientId;
  final String patientPhone;
  final ReferralsCubit? cubitOverride;

  const ReferralsVipScreen({
    super.key,
    required this.patientId,
    this.patientPhone = '0500000000',
    this.cubitOverride,
  });

  @override
  Widget build(BuildContext context) {
    if (cubitOverride != null) {
      return BlocProvider.value(
        value: cubitOverride!..loadProfile(patientId),
        child: _ReferralsVipBody(patientPhone: patientPhone),
      );
    }
    return BlocProvider(
      create: (_) => sl<ReferralsCubit>()..loadProfile(patientId),
      child: _ReferralsVipBody(patientPhone: patientPhone),
    );
  }
}

class _ReferralsVipBody extends StatefulWidget {
  final String patientPhone;

  const _ReferralsVipBody({required this.patientPhone});

  @override
  State<_ReferralsVipBody> createState() => _ReferralsVipBodyState();
}

class _ReferralsVipBodyState extends State<_ReferralsVipBody> {
  static const Color _deepPetrol = Color(0xFF0C505B);
  static const Color _primaryTeal = Color(0xFF137A87);
  static const Color _calmGreen = Color(0xFF3E6B2A);

  final TextEditingController _codeController = TextEditingController();

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  void _copyCode(String code) {
    Clipboard.setData(ClipboardData(text: code));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'تم نسخ كود الإحالة: $code',
          style: const TextStyle(fontFamily: AppTypography.fontFamilyCairo),
        ),
        backgroundColor: _calmGreen,
      ),
    );
  }

  void _shareWhatsapp(ReferralProfileEntity profile) {
    final link = profile.shareLink.isNotEmpty
        ? profile.shareLink
        : 'https://wa.me/?text=${Uri.encodeComponent('استخدم كود الإحالة ${profile.referralCode} لدى العالمية للرعاية المنزلية للحصول على خصم 100 ر.س')}';
    Clipboard.setData(ClipboardData(text: link));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'تم تجهيز ونسخ رابط المشاركة عبر واتساب',
          style: TextStyle(fontFamily: AppTypography.fontFamilyCairo),
        ),
        backgroundColor: _primaryTeal,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: _deepPetrol,
          foregroundColor: Colors.white,
          title: const Text(
            'ادعُ واكسب & عضوية VIP',
            style: TextStyle(
              fontFamily: AppTypography.fontFamilyTajawal,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        body: BlocConsumer<ReferralsCubit, ReferralsState>(
          listener: (context, state) {
            if (state is ReferralsLoaded) {
              if (state.actionMessage != null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      state.actionMessage!,
                      style: const TextStyle(
                        fontFamily: AppTypography.fontFamilyCairo,
                      ),
                    ),
                    backgroundColor: _calmGreen,
                  ),
                );
                _codeController.clear();
              } else if (state.actionError != null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      state.actionError!,
                      style: const TextStyle(
                        fontFamily: AppTypography.fontFamilyCairo,
                      ),
                    ),
                    backgroundColor: _deepPetrol,
                  ),
                );
              }
            }
          },
          builder: (context, state) {
            if (state is ReferralsLoading || state is ReferralsInitial) {
              return const Center(
                child: CircularProgressIndicator(color: _primaryTeal),
              );
            }
            if (state is ReferralsError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Text(
                    state.message,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: AppTypography.fontFamilyCairo,
                      color: _deepPetrol,
                    ),
                  ),
                ),
              );
            }
            final loaded = state as ReferralsLoaded;
            final profile = loaded.profile;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildHeroCard(profile),
                  const SizedBox(height: AppSpacing.md),
                  _buildStatsRow(profile),
                  const SizedBox(height: AppSpacing.md),
                  _buildApplyCodeCard(context, loaded),
                  const SizedBox(height: AppSpacing.md),
                  _buildHistorySection(profile),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeroCard(ReferralProfileEntity profile) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [_deepPetrol, _primaryTeal],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'شارك الرعاية واكسب 100 ر.س',
                style: TextStyle(
                  fontFamily: AppTypography.fontFamilyTajawal,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  color: Colors.white,
                ),
              ),
              if (profile.isVip)
                Container(
                  key: const Key('vip_badge'),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: _calmGreen,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.workspace_premium,
                          color: Colors.white, size: 16),
                      SizedBox(width: 4),
                      Text(
                        'عضوية VIP',
                        style: TextStyle(
                          fontFamily: AppTypography.fontFamilyCairo,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'أرسل كود الإحالة الخاص بك لأقاربك وأصدقائك ليحصلوا على خصم فوري، ويُضاف رصيد مكافأتك فور إتمام أول زيارة مدفوعة.',
            style: TextStyle(
              fontFamily: AppTypography.fontFamilyCairo,
              fontSize: 13,
              color: Colors.white70,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white30),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  profile.referralCode,
                  key: const Key('referral_code_text'),
                  style: const TextStyle(
                    fontFamily: AppTypography.fontFamilyTajawal,
                    fontWeight: FontWeight.bold,
                    fontSize: 22,
                    letterSpacing: 1.5,
                    color: Colors.white,
                  ),
                ),
                Row(
                  children: [
                    IconButton(
                      key: const Key('copy_referral_code_button'),
                      onPressed: () => _copyCode(profile.referralCode),
                      icon: const Icon(Icons.copy_rounded, color: Colors.white),
                      tooltip: 'نسخ الكود',
                    ),
                    ElevatedButton.icon(
                      key: const Key('share_whatsapp_button'),
                      onPressed: () => _shareWhatsapp(profile),
                      icon: const Icon(Icons.share_rounded, size: 16),
                      label: const Text(
                        'مشاركة واتساب',
                        style: TextStyle(
                          fontFamily: AppTypography.fontFamilyCairo,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _calmGreen,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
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

  Widget _buildStatsRow(ReferralProfileEntity profile) {
    return Row(
      children: [
        Expanded(
          child: _buildStatTile(
            title: 'الإحالات الناجحة',
            value: '${profile.successfulReferralsCount}',
            icon: Icons.people_alt_rounded,
            accent: _primaryTeal,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatTile(
            title: 'رصيد المكافآت',
            value: '${profile.walletBalance.toStringAsFixed(0)} ر.س',
            icon: Icons.account_balance_wallet_rounded,
            accent: _calmGreen,
          ),
        ),
      ],
    );
  }

  Widget _buildStatTile({
    required String title,
    required String value,
    required IconData icon,
    required Color accent,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: accent.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: accent, size: 22),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontFamily: AppTypography.fontFamilyTajawal,
              fontWeight: FontWeight.bold,
              fontSize: 20,
              color: accent,
            ),
          ),
          Text(
            title,
            style: const TextStyle(
              fontFamily: AppTypography.fontFamilyCairo,
              fontSize: 12,
              color: _deepPetrol,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildApplyCodeCard(BuildContext context, ReferralsLoaded state) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: _primaryTeal.withValues(alpha: 0.25)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'لديك كود إحالة من صديق؟',
              style: TextStyle(
                fontFamily: AppTypography.fontFamilyTajawal,
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: _deepPetrol,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    key: const Key('apply_referral_code_field'),
                    controller: _codeController,
                    textDirection: TextDirection.ltr,
                    decoration: InputDecoration(
                      hintText: 'مثال: REF-1234',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  key: const Key('apply_referral_code_button'),
                  onPressed: state.isApplyingCode
                      ? null
                      : () => context.read<ReferralsCubit>().applyCode(
                            referralCode: _codeController.text,
                            phone: widget.patientPhone,
                            patientName: state.profile.patientName,
                          ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primaryTeal,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 14,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: state.isApplyingCode
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text(
                          'تطبيق الكود',
                          style: TextStyle(
                            fontFamily: AppTypography.fontFamilyCairo,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHistorySection(ReferralProfileEntity profile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'سجل الإحالات والمكافآت',
          style: TextStyle(
            fontFamily: AppTypography.fontFamilyTajawal,
            fontWeight: FontWeight.bold,
            fontSize: 16,
            color: _deepPetrol,
          ),
        ),
        const SizedBox(height: 8),
        if (profile.referrals.isEmpty)
          const Text(
            'لا توجد إحالات مسجلة بعد. شارك كودك للبدء!',
            style: TextStyle(
              fontFamily: AppTypography.fontFamilyCairo,
              color: _deepPetrol,
            ),
          )
        else
          ...profile.referrals.map((item) {
            final isRewarded = item.state == 'rewarded';
            return Card(
              elevation: 0,
              margin: const EdgeInsets.only(bottom: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: _primaryTeal.withValues(alpha: 0.2)),
              ),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: (isRewarded ? _calmGreen : _primaryTeal)
                      .withValues(alpha: 0.12),
                  child: Icon(
                    isRewarded ? Icons.check_circle : Icons.hourglass_bottom,
                    color: isRewarded ? _calmGreen : _primaryTeal,
                  ),
                ),
                title: Text(
                  item.name,
                  style: const TextStyle(
                    fontFamily: AppTypography.fontFamilyTajawal,
                    fontWeight: FontWeight.bold,
                    color: _deepPetrol,
                  ),
                ),
                subtitle: Text(
                  isRewarded ? 'تم صرف المكافأة' : 'بانتظار إتمام أول زيارة مدفوعة',
                  style: const TextStyle(
                    fontFamily: AppTypography.fontFamilyCairo,
                    fontSize: 12,
                  ),
                ),
                trailing: Text(
                  '+${item.rewardAmount.toStringAsFixed(0)} ر.س',
                  style: TextStyle(
                    fontFamily: AppTypography.fontFamilyTajawal,
                    fontWeight: FontWeight.bold,
                    color: isRewarded ? _calmGreen : _primaryTeal,
                  ),
                ),
              ),
            );
          }),
      ],
    );
  }
}
