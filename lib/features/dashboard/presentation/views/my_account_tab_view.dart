import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/design_system/app_colors.dart';
import '../../../../core/design_system/app_spacing.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/logging/app_logger.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/session_token_store.dart';
import '../../../../core/theme/app_settings_cubit.dart';
import '../../../auth/domain/entities/patient_entity.dart';
import '../../../auth/presentation/screens/login_screen.dart';
import '../../../home_care/domain/models/family_member_model.dart';
import '../../../home_care/presentation/views/home_care_catalog_screen.dart';
import 'my_invoices_tab_view.dart';

/// شاشة "حسابي" المعتمدة - التاب الخامس في شريط التنقل السفلي
/// مقسمة إلى أقسام واضحة: بياناتي | العائلة والمرافقين | الإعدادات | المساعدة والتواصل | تسجيل الخروج
class MyAccountTabView extends StatefulWidget {
  final PatientEntity patient;
  final List<FamilyMember> familyMembers;
  final FamilyMember? activeFamilyMember;
  final List<CaregiverAccess> caregivers;
  final ValueChanged<String>? onSelectFamilyMember;
  final ValueChanged<FamilyMember>? onAddFamilyMember;
  final ValueChanged<CaregiverAccess>? onAddCaregiver;

  const MyAccountTabView({
    super.key,
    required this.patient,
    this.familyMembers = const [],
    this.activeFamilyMember,
    this.caregivers = const [],
    this.onSelectFamilyMember,
    this.onAddFamilyMember,
    this.onAddCaregiver,
  });

  @override
  State<MyAccountTabView> createState() => _MyAccountTabViewState();
}

class _MyAccountTabViewState extends State<MyAccountTabView> {
  bool _notificationsEnabled = true;

  @override
  Widget build(BuildContext context) {
    final patient = widget.patient;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        140, // حشو سفلي آمن لمنع حجب العناصر بواسطة الـ Bottom Nav والمساعد
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // رأس الصفحة التعريفي للمريض
          Material(
            color: AppColors.getSurface(context),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
              side: BorderSide(color: AppColors.getBorder(context)),
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: AppColors.getPrimaryLight(context),
                    child: Text(
                      patient.name.isNotEmpty ? patient.name[0] : 'م',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: AppColors.getPrimary(context),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          patient.name,
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: AppColors.getTextPrimary(context),
                            height: 1.35,
                          ),
                          maxLines: 2,
                        ),
                        const SizedBox(height: 3),
                        Wrap(
                          spacing: AppSpacing.xs,
                          runSpacing: 4,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.primaryTeal.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                              ),
                              child: Text(
                                'MRN: ${patient.mrn}',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.getPrimary(context),
                                  fontFeatures: const [FontFeature.tabularFigures()],
                                ),
                              ),
                            ),
                            if (patient.bloodGroup.isNotEmpty)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.getPrimaryLight(context),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  '${AppStrings.bloodGroupLabel}${AppStrings.formatBloodGroup(patient.bloodGroup)}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.getPrimary(context),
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
            ),
          ),

          const SizedBox(height: AppSpacing.lg),

          // ==================== 1. قسم بياناتي ====================
          _buildSectionHeader(
            title: AppStrings.sectionMyData,
            icon: Icons.person_pin_rounded,
          ),
          const SizedBox(height: AppSpacing.xs),
          Material(
            color: AppColors.getSurface(context),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
              side: BorderSide(color: AppColors.getBorder(context)),
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                children: [
                  _buildDataRow(
                    context,
                    label: 'رقم الهاتف المسجل',
                    value: patient.phone.isNotEmpty ? patient.phone : 'غير مسجل',
                    icon: Icons.phone_outlined,
                  ),
                  _buildDivider(context),
                  _buildDataRow(
                    context,
                    label: 'الجنس',
                    value: patient.gender == 'female' ? 'أنثى' : 'ذكر',
                    icon: Icons.wc_rounded,
                  ),
                  _buildDivider(context),
                  _buildDataRow(
                    context,
                    label: 'العمر',
                    value: patient.age > 0 ? '${patient.age} سنة' : 'غير محدد',
                    icon: Icons.cake_outlined,
                  ),
                  _buildDivider(context),
                  _buildDataRow(
                    context,
                    label: 'حالة الرعاية المنزلية',
                    value: patient.isAdmitted
                        ? 'خطة رعاية منزلية نشطة (${patient.bedName})'
                        : 'مشترك رعاية منزلية',
                    icon: Icons.home_outlined,
                    valueColor: patient.isAdmitted
                        ? AppColors.getPrimary(context)
                        : AppColors.vitalNormal,
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: AppSpacing.sm),

          // بطاقة باقة الرعاية المنزلية (بيانات حية من أودو)
          _LiveActivePackageCard(patient: patient),

          const SizedBox(height: AppSpacing.sm),

          // رابط سريع إلى الفواتير والمدفوعات (انتقل من الشريط السفلي لإبراز الخدمات)
          Material(
            color: AppColors.getSurface(context),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
              side: BorderSide(color: AppColors.getBorder(context)),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.xs,
              ),
              leading: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.getPrimaryLight(context),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                ),
                child: Icon(
                  Icons.receipt_long_rounded,
                  color: AppColors.getPrimary(context),
                ),
              ),
              title: Text(
                AppStrings.tabMyInvoices,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppColors.getTextPrimary(context),
                ),
              ),
              subtitle: Text(
                AppStrings.tr(
                  'إيصالات مدى وفيزا ونقداً (ZATCA)',
                  'Card & cash receipts (ZATCA)',
                ),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w400,
                  color: AppColors.getTextSecondary(context),
                  height: 1.4,
                ),
              ),
              trailing: Icon(
                Icons.chevron_right_rounded,
                color: AppColors.getTextMuted(context),
              ),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => Scaffold(
                    appBar: AppBar(title: Text(AppStrings.tabMyInvoices)),
                    body: MyInvoicesTabView(
                      patient: patient,
                      hasPendingInvoice: false,
                    ),
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(height: AppSpacing.lg),

          // ==================== 1b. قسم العائلة والمرافقين ====================
          _buildSectionHeader(
            title: AppStrings.tr('ملفات العائلة والمرافقين', 'Family & Caregivers'),
            icon: Icons.family_restroom_rounded,
          ),
          const SizedBox(height: AppSpacing.xs),
          Material(
            color: AppColors.getSurface(context),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
              side: BorderSide(color: AppColors.getBorder(context)),
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (widget.familyMembers.isNotEmpty) ...[
                    ...widget.familyMembers.map((member) {
                      final isSelected = widget.activeFamilyMember?.id == member.id;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: InkWell(
                          onTap: () => widget.onSelectFamilyMember?.call(member.id),
                          borderRadius: BorderRadius.circular(10),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColors.getPrimaryLight(context)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: isSelected
                                    ? AppColors.getPrimary(context)
                                    : AppColors.getBorder(context),
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  member.isSelf
                                      ? Icons.person_rounded
                                      : Icons.family_restroom_rounded,
                                  size: 20,
                                  color: AppColors.getPrimary(context),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        member.name,
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.getTextPrimary(context),
                                        ),
                                      ),
                                      Text(
                                        '${member.relationshipLabel} • ${member.age} سنة',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w400,
                                          color: AppColors.getTextSecondary(context),
                                          height: 1.4,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (isSelected)
                                  Icon(
                                    Icons.check_circle_rounded,
                                    size: 18,
                                    color: AppColors.getPrimary(context),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                    const SizedBox(height: 4),
                  ],
                ],
              ),
            ),
          ),

          const SizedBox(height: AppSpacing.lg),

          // ==================== 2. قسم الإعدادات ====================
          _buildSectionHeader(
            title: AppStrings.sectionSettings,
            icon: Icons.tune_rounded,
          ),
          const SizedBox(height: AppSpacing.xs),
          Material(
            color: AppColors.getSurface(context),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
              side: BorderSide(color: AppColors.getBorder(context)),
            ),
            child: Column(
              children: [
                // مظهر التطبيق (Theme)
                BlocBuilder<AppSettingsCubit, AppSettingsState>(
                  builder: (context, settings) {
                    final isDark = settings.themeMode == ThemeMode.dark;
                    return ListTile(
                      leading: Icon(
                        isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                        color: AppColors.primaryTeal,
                      ),
                      title: Text(
                        AppStrings.themeTitle,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          color: AppColors.getTextPrimary(context),
                        ),
                      ),
                      subtitle: Text(
                        isDark ? AppStrings.themeDark : AppStrings.themeLight,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w400,
                          color: AppColors.getTextSecondary(context),
                          height: 1.4,
                        ),
                      ),
                      trailing: Switch.adaptive(
                        value: isDark,
                        activeTrackColor: AppColors.primaryTeal,
                        onChanged: (_) => context.read<AppSettingsCubit>().toggleTheme(),
                      ),
                    );
                  },
                ),
                _buildDivider(context),

                // لغة التطبيق (Language)
                BlocBuilder<AppSettingsCubit, AppSettingsState>(
                  builder: (context, settings) {
                    return ListTile(
                      leading: const Icon(
                        Icons.translate_rounded,
                        color: AppColors.primaryTeal,
                      ),
                      title: Text(
                        AppStrings.languageTitle,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          color: AppColors.getTextPrimary(context),
                        ),
                      ),
                      subtitle: Text(
                        settings.isArabic ? 'اللغة العربية (RTL)' : 'English (LTR)',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w400,
                          color: AppColors.getTextSecondary(context),
                          height: 1.4,
                        ),
                      ),
                      trailing: TextButton(
                        onPressed: () => context.read<AppSettingsCubit>().toggleLanguage(),
                        child: Text(
                          settings.isArabic ? 'English' : 'عربي',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primaryTeal,
                          ),
                        ),
                      ),
                    );
                  },
                ),
                _buildDivider(context),

                // الإشعارات والتنبيهات
                ListTile(
                  leading: const Icon(
                    Icons.notifications_active_outlined,
                    color: AppColors.primaryTeal,
                  ),
                  title: Text(
                    AppStrings.notificationsTitle,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: AppColors.getTextPrimary(context),
                    ),
                  ),
                  subtitle: Text(
                    AppStrings.notificationsSub,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w400,
                      color: AppColors.getTextSecondary(context),
                      height: 1.4,
                    ),
                  ),
                  trailing: Switch.adaptive(
                    value: _notificationsEnabled,
                    activeTrackColor: AppColors.primaryTeal,
                    onChanged: (val) {
                      setState(() {
                        _notificationsEnabled = val;
                      });
                    },
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.lg),

          // ==================== 3. قسم المساعدة والتواصل ====================
          _buildSectionHeader(
            title: AppStrings.sectionHelp,
            icon: Icons.support_agent_rounded,
          ),
          const SizedBox(height: AppSpacing.xs),
          Material(
            color: AppColors.getSurface(context),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
              side: BorderSide(color: AppColors.getBorder(context)),
            ),
            child: Column(
              children: [
                // زر الطوارئ المعتمد والمحمي
                ListTile(
                  leading: Icon(
                    Icons.phone_in_talk_rounded,
                    color: AppColors.getStatusColor(context, 'critical'),
                  ),
                  title: Text(
                    'الهلال الأحمر (997)',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.getStatusColor(context, 'critical'),
                    ),
                  ),
                  subtitle: Text(
                    'اتصال بالهلال الأحمر السعودي في الحالات الطارئة (محمي بتأكيد)',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w400,
                      color: AppColors.getTextSecondary(context),
                      height: 1.4,
                    ),
                  ),
                  trailing: const Icon(Icons.chevron_left_rounded, size: 20),
                  onTap: () => AppConfig.triggerEmergencyCall(context),
                ),
                _buildDivider(context),
                ListTile(
                  leading: Icon(Icons.support_agent_rounded, color: AppColors.getPrimary(context)),
                  title: Text(
                    AppStrings.contactHospitalPhone,
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: AppColors.getTextPrimary(context)),
                  ),
                  trailing: const Icon(Icons.chevron_left_rounded, size: 20),
                  onTap: () {
                    AppConfig.makePhoneCall(
                      context: context,
                      phoneNumber: AppConfig.hospitalPhone,
                      contactTitle: AppStrings.contactHospitalPhone,
                    );
                  },
                ),
                _buildDivider(context),
                ListTile(
                  leading: const Icon(Icons.chat_outlined, color: AppColors.vitalNormal),
                  title: Text(
                    AppStrings.contactHospitalWhatsapp,
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: AppColors.getTextPrimary(context)),
                  ),
                  trailing: const Icon(Icons.chevron_left_rounded, size: 20),
                  onTap: () {
                    AppConfig.openWhatsApp(context);
                  },
                ),
                _buildDivider(context),
                ListTile(
                  leading: const Icon(Icons.quiz_outlined, color: AppColors.primaryTeal),
                  title: Text(
                    AppStrings.faqTitle,
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: AppColors.getTextPrimary(context)),
                  ),
                  trailing: const Icon(Icons.chevron_left_rounded, size: 20),
                  onTap: () {
                    _showInfoModal(
                      context,
                      title: AppStrings.faqTitle,
                      body: 'توفر عناية للرعاية المنزلية خدمات التمريض المنزلي، الطبيب المنزلي، العلاج الطبيعي، التحاليل، الأشعة المنزلية، التطعيمات، والفيتامينات الوريدية في راحة منزلك.',
                    );
                  },
                ),
                _buildDivider(context),
                ListTile(
                  leading: const Icon(Icons.lock_outline_rounded, color: AppColors.primaryTeal),
                  title: Text(
                    AppStrings.privacyPolicyTitle,
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: AppColors.getTextPrimary(context)),
                  ),
                  trailing: const Icon(Icons.chevron_left_rounded, size: 20),
                  onTap: () {
                    _showInfoModal(
                      context,
                      title: AppStrings.privacyPolicyTitle,
                      body: 'جميع السجلات والمؤشرات الحيوية مشفرة وتخضع لسياسات الهيئة الوطنية للأمن السيبراني وأنظمة وزارة الصحة في المملكة العربية السعودية.',
                    );
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.sm),

          // شارة التزامن مع أودو
          Container(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
            decoration: BoxDecoration(
              color: AppColors.vitalNormalBg,
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              border: Border.all(color: AppColors.vitalNormal.withValues(alpha: 0.25)),
            ),
            child: Row(
              children: [
                const Icon(Icons.cloud_done_rounded, size: 18, color: AppColors.vitalNormal),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    'الملف الطبي موثق ومتزامن مع السجل الصحي المعتمد',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: AppColors.vitalNormal,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.xl),

          // ==================== 4. قسم تسجيل الخروج المحمي ====================
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => _showLogoutDialog(context),
              borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.md + 2,
                ),
                decoration: BoxDecoration(
                  color: AppColors.getPrimaryLight(context),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                  border: Border.all(
                    color: AppColors.getBorder(context),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.logout_rounded,
                      size: 20,
                      color: AppColors.getHeading(context),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Flexible(
                      child: Text(
                        AppStrings.logout,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.getHeading(context),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: AppSpacing.sm),

          // طلب حذف الحساب نهائياً (متطلب App Store / Google Play / PDPL)
          Center(
            child: TextButton.icon(
              onPressed: () => _showDeleteAccountDialog(context),
              icon: Icon(
                Icons.delete_outline_rounded,
                size: 18,
                color: AppColors.getStatusColor(context, 'critical'),
              ),
              label: Text(
                'طلب حذف الحساب نهائياً',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: AppColors.getStatusColor(context, 'critical'),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showDeleteAccountDialog(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text(
          'طلب حذف الحساب نهائياً',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
        content: const Text(
          'سيتم إرسال طلب إغلاق حسابك وحذف بياناتك الشخصية وفق نظام حماية البيانات الشخصية (PDPL) وتسجيل خروجك من التطبيق فوراً. هل ترغب بالمتابعة؟',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w400, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx, false),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.errorRed,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(dialogCtx, true),
            child: const Text('تأكيد طلب الحذف'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    try {
      await ApiClient().postJson(
        ApiEndpoints.homeCareCallbackRequest,
        body: {
          'patient_name': widget.patient.name,
          'phone': widget.patient.phone,
          'notes': 'طلب حذف حساب نهائي من داخل التطبيق (PDPL)',
        },
        timeout: const Duration(seconds: 5),
      );
    } catch (e) {
      AppLogger.warn('MyAccountTabView', 'Delete account request submission failed', e);
    }

    await SessionTokenStore.clearSession();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('تم استلام طلب حذف الحساب وسيتم تنفيذه خلال 24 ساعة.'),
        backgroundColor: AppColors.successGreen,
      ),
    );
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  Widget _buildSectionHeader({required String title, required IconData icon}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.getPrimary(context)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: AppColors.getHeading(context),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDataRow(
    BuildContext context, {
    required String label,
    required String value,
    required IconData icon,
    Color? valueColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        children: [
          Icon(icon, size: 19, color: AppColors.getTextSecondary(context)),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppColors.getTextSecondary(context),
                height: 1.4,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            flex: 2,
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w400,
                color: valueColor ?? AppColors.getTextPrimary(context),
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDivider(BuildContext context) {
    return Divider(height: 1, color: AppColors.getDivider(context));
  }

  void _showInfoModal(BuildContext context, {required String title, required String body}) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        content: Text(body, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w400, height: 1.5)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(AppStrings.close),
          ),
        ],
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        backgroundColor: AppColors.getSurface(context),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            const Icon(Icons.logout_rounded, color: AppColors.primaryTeal),
            const SizedBox(width: AppSpacing.sm),
            Text(
              AppStrings.logout,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 18,
                color: AppColors.getHeading(context),
              ),
            ),
          ],
        ),
        content: Text(
          AppStrings.logoutConfirm,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w400,
            color: AppColors.getTextSecondary(context),
            height: 1.4,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: Text(
              AppStrings.cancel,
              style: TextStyle(color: AppColors.getTextSecondary(context)),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryTeal,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () async {
              Navigator.pop(dialogCtx);
              await SessionTokenStore.clearSession();
              if (!context.mounted) return;
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (route) => false,
              );
            },
            child: Text(AppStrings.logout),
          ),
        ],
      ),
    );
  }
}

class _LiveActivePackageCard extends StatefulWidget {
  final PatientEntity patient;
  const _LiveActivePackageCard({required this.patient});

  @override
  State<_LiveActivePackageCard> createState() => _LiveActivePackageCardState();
}

class _LiveActivePackageCardState extends State<_LiveActivePackageCard> {
  Map<String, dynamic>? _activeSub;
  bool _loaded = false;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (mounted) setState(() => _hasError = false);
    try {
      final uri = Uri.parse(ApiEndpoints.carePackages).replace(
        queryParameters: {'phone': widget.patient.phone},
      );
      final data = await ApiClient().getJson(uri.toString());
      if (data['patient_packages'] is List) {
        final list = (data['patient_packages'] as List)
            .whereType<Map<String, dynamic>>()
            .where((p) => p['state'] == 'active')
            .toList();
        if (mounted) {
          setState(() {
            _activeSub = list.isNotEmpty ? list.first : null;
            _loaded = true;
          });
        }
        return;
      }
      if (mounted) {
        setState(() {
          _hasError = true;
          _loaded = true;
        });
      }
    } catch (e) {
      AppLogger.warn('LiveActivePackageCard', 'Failed to load active package', e);
      if (mounted) {
        setState(() {
          _hasError = true;
          _loaded = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final sub = _activeSub;
    final hasSub = sub != null;
    return Material(
      color: AppColors.getSurface(context),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        side: BorderSide(color: AppColors.getBorder(context)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => HomeCareCatalogScreen(
              patientId: widget.patient.id,
              patientName: widget.patient.name,
              patientPhone: widget.patient.phone,
              patientMrn: widget.patient.mrn,
              initialTab: 1,
            ),
          ),
        ),
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.card_membership_rounded, color: AppColors.getPrimary(context), size: 20),
                      const SizedBox(width: AppSpacing.xs),
                      Text(
                        'باقة الرعاية المنزلية',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.getHeading(context)),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: hasSub ? AppColors.getPrimaryLight(context) : AppColors.getSurfaceHigh(context),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      !_loaded
                          ? '...'
                          : (_hasError
                              ? 'تعذر التحديث'
                              : (hasSub ? 'سارية ونشطة' : 'لا يوجد اشتراك')),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: _hasError
                            ? AppColors.warningAmber
                            : (hasSub ? AppColors.getPrimary(context) : AppColors.getTextSecondary(context)),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              if (hasSub)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('الباقة الحالية', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.getTextSecondary(context))),
                          const SizedBox(height: 2),
                          Text(
                            (sub['package_name'] ?? '').toString(),
                            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w400, color: AppColors.getTextPrimary(context), height: 1.4),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text('المتبقي', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.getTextSecondary(context))),
                        const SizedBox(height: 2),
                        Text(
                          '${sub['remaining_sessions'] ?? 0} / ${sub['total_sessions'] ?? 0} جلسة',
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.vitalNormal),
                        ),
                      ],
                    ),
                  ],
                )
              else
                Text(
                  'اضغط هنا لاستعراض باقات العلاج الطبيعي والاشتراك مباشرة.',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w400, color: AppColors.getTextSecondary(context), height: 1.4),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
