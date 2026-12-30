import 'package:enaya_home_care/core/design_system/widgets/enaya_loaders.dart';
import 'package:flutter/material.dart';
import '../../../../core/auth/role_permissions.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/design_system/app_colors.dart';
import '../../../../core/design_system/app_spacing.dart';
import '../../../../core/design_system/widgets/enaya_animations.dart';
import '../../../../core/design_system/widgets/enaya_card.dart';
import '../../../../core/design_system/widgets/responsive_content.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/logging/app_logger.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../auth/domain/entities/hospital_user_entity.dart';
import '../../../auth/domain/entities/patient_entity.dart';
import '../../../home_care/data/home_care_catalog_service.dart';
import '../../../home_care/domain/home_care_category_meta.dart';
import '../../../home_care/domain/models/family_member_model.dart';
import '../../../home_care/domain/models/home_care_service_model.dart';
import '../../../home_care/presentation/views/home_care_booking_screen.dart';
import '../../../home_care/presentation/views/home_care_catalog_screen.dart';
import '../../../home_care/presentation/views/family_care_log_screen.dart';
import 'executive_mobile_view.dart';
import '../../../patient_tickets/presentation/screens/patient_tickets_screen.dart';
import '../../../referrals/presentation/views/referrals_vip_screen.dart';

/// الواجهة الرئيسية المبسّطة — بدون تكرار مع باقي التبويبات:
/// 1. ترحيب هادئ + مبدّل المستفيد + طوارئ 997.
/// 2. شبكة 2×4 متساوية لأقسام الرعاية المفعّلة + باقات الاشتراك.
/// 3. زيارتك القادمة (تنتقل مباشرة إلى تبويب «مواعيدي»).
/// 4. بطاقة مساعدة واحدة (اتصال منسق الرعاية / الدعم والتقييم).
class OverviewTabView extends StatelessWidget {
  final PatientEntity patient;
  final ValueChanged<int> onNavigateToTab;
  final UserRole userRole;
  final List<FamilyMember> familyMembers;
  final FamilyMember? activeFamilyMember;
  final ValueChanged<String>? onSelectFamilyMember;
  final ValueChanged<FamilyMember>? onAddFamilyMember;

  const OverviewTabView({
    super.key,
    required this.patient,
    required this.onNavigateToTab,
    this.userRole = UserRole.patient,
    this.familyMembers = const [],
    this.activeFamilyMember,
    this.onSelectFamilyMember,
    this.onAddFamilyMember,
  });

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async {},
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.sm,
          AppSpacing.md,
          104,
        ),
        child: ResponsiveContent(
          child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            EnayaFadeSlide(child: _buildCalmHeroCard(context)),
            const SizedBox(height: AppSpacing.lg),
            EnayaFadeSlide(
              delay: const Duration(milliseconds: 60),
              child: _buildQuickServicesSection(context),
            ),
            const SizedBox(height: AppSpacing.lg),
            EnayaFadeSlide(
              delay: const Duration(milliseconds: 120),
              child: _buildOrganizedServicesDirectory(context),
            ),
          ],
        ),
        ),
      ),
    );
  }

  // ==================== 1. ترحيب هادئ على الكانفس مباشرة (بدون صندوق ثقيل) ====================
  Widget _buildCalmHeroCard(BuildContext context) {
    final activeMember = activeFamilyMember;
    final hasFamilySwitcher =
        familyMembers.isNotEmpty && onSelectFamilyMember != null;
    final hour = DateTime.now().hour;
    final greeting = hour < 12
        ? AppStrings.tr('صباح الخير', 'Good morning')
        : AppStrings.tr('مساء الخير', 'Good evening');

    final heading = AppColors.getHeading(context);
    final secondary = AppColors.getTextSecondary(context);
    final primary = AppColors.getPrimary(context);

    return EnayaCard(
      padding: const EdgeInsets.all(AppSpacing.mlg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  greeting,
                  maxLines: 2,
                  softWrap: true,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: secondary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                onTap: () => AppConfig.triggerEmergencyCall(context),
                borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
                child: Container(
                  constraints: const BoxConstraints(minHeight: 36),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.isDark(context)
                        ? AppColors.errorBgDark
                        : AppColors.errorBgLight,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
                    border: Border.all(
                      color: AppColors.errorRed.withValues(alpha: 0.25),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.phone_in_talk_rounded,
                        size: 14,
                        color: AppColors.errorRed,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        AppStrings.tr('طوارئ 997', '997'),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.errorRed,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            patient.name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: heading,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            AppStrings.tr(
              'نهتم بك وبأحبابك في راحة منزلك',
              'Caring for you and your loved ones at home',
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w400,
              color: secondary,
              height: 1.45,
            ),
          ),
          if (hasFamilySwitcher) ...[
            const SizedBox(height: 12),
            InkWell(
              onTap: () => _showFamilySwitcherSheet(context),
              borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.getSurfaceHigh(context),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
                  border: Border.all(color: AppColors.getBorder(context), width: 1),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.person_outline_rounded,
                      size: 16,
                      color: primary,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        activeMember == null || activeMember.isSelf
                            ? AppStrings.tr('ملفي الشخصي', 'My Profile')
                            : activeMember.name,
                        maxLines: 2,
                        softWrap: true,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: heading,
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: 16,
                      color: secondary,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _showFamilySwitcherSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.getSurface(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.78,
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: AppColors.getBorder(context),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              Text(
                AppStrings.tr(
                  'اختيار الملف الطبي النشط',
                  'Select Active Family Profile',
                ),
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.getHeading(context),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                AppStrings.tr(
                  'بدّل بين ملفك الشخصي وملفات والديك وأبنائك بسهولة',
                  'Switch seamlessly between your profile and family members',
                ),
                style: TextStyle(
                  fontSize: 13,
                  color: AppColors.getTextSecondary(context),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              ...familyMembers.map((member) {
                final isSelected = activeFamilyMember?.id == member.id;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(
                        color: isSelected
                            ? AppColors.getPrimary(context)
                            : AppColors.getBorder(context),
                        width: isSelected ? 1.5 : 1,
                      ),
                    ),
                    tileColor: isSelected
                        ? AppColors.getPrimaryLight(context)
                        : AppColors.getSurface(context),
                    leading: CircleAvatar(
                      backgroundColor: AppColors.getPrimary(context)
                          .withValues(alpha: 0.12),
                      child: Icon(
                        member.isSelf
                            ? Icons.person_rounded
                            : Icons.family_restroom_rounded,
                        color: AppColors.getPrimary(context),
                      ),
                    ),
                    title: Text(
                      member.name,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppColors.getTextPrimary(context),
                      ),
                    ),
                    subtitle: Text(
                      '${member.relationshipLabel} • ${member.age} سنة',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.getTextSecondary(context),
                      ),
                    ),
                    trailing: isSelected
                        ? Icon(
                            Icons.check_circle_rounded,
                            color: AppColors.getPrimary(context),
                          )
                        : null,
                    onTap: () {
                      Navigator.pop(sheetCtx);
                      onSelectFamilyMember?.call(member.id);
                    },
                  ),
                );
              }),
            ],
          ),
          ),
        ),
      ),
    );
  }

  // ==================== 2. البحث السريع + شبكة أقسام متساوية ومنطقية ====================
  Widget _buildQuickServicesSection(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final categories = [
      _QuickServiceItem(
        title: AppStrings.tr('التمريض المنزلي', 'Nursing'),
        subtitle: AppStrings.tr('ضماد وحقن ومحاليل', 'Wounds & injections'),
        icon: Icons.healing_rounded,
        onTap: () => _openCatalog(context, category: 'nursing'),
      ),
      _QuickServiceItem(
        title: AppStrings.tr('طبيب منزلي', 'Home Doctor'),
        subtitle: AppStrings.tr('فحص واستشارة', 'Home consultation'),
        icon: Icons.medical_information_rounded,
        onTap: () => _openCatalog(context, category: 'doctor'),
      ),
      _QuickServiceItem(
        title: AppStrings.tr('العلاج الطبيعي', 'Physiotherapy'),
        subtitle: AppStrings.tr('جلسات وتأهيل', 'Rehab sessions'),
        icon: Icons.accessibility_new_rounded,
        onTap: () => _openCatalog(context, category: 'physio'),
      ),
      _QuickServiceItem(
        title: AppStrings.tr('التحاليل المنزلية', 'Home Lab'),
        subtitle: AppStrings.tr('سحب عينات بالمنزل', 'Blood & lab tests'),
        icon: Icons.biotech_rounded,
        onTap: () => _openCatalog(context, category: 'lab'),
      ),
      _QuickServiceItem(
        title: AppStrings.tr('الأشعة المنزلية', 'Radiology'),
        subtitle: AppStrings.tr('أشعة متنقلة', 'Mobile imaging'),
        icon: Icons.sensors_rounded,
        onTap: () => _openCatalog(context, category: 'radiology'),
      ),
      _QuickServiceItem(
        title: AppStrings.tr('التطعيمات المنزلية', 'Vaccinations'),
        subtitle: AppStrings.tr('أطفال وحج وموسمي', 'Kids, Hajj & flu'),
        icon: Icons.vaccines_rounded,
        onTap: () => _openCatalog(context, category: 'vaccination'),
      ),
      _QuickServiceItem(
        title: AppStrings.tr('الفيتامينات الوريدية', 'IV Vitamins'),
        subtitle: AppStrings.tr('مناعة ونشاط', 'IV drip wellness'),
        icon: Icons.water_drop_rounded,
        onTap: () => _openCatalog(context, category: 'iv_therapy'),
      ),
      _QuickServiceItem(
        title: AppStrings.tr('باقات الاشتراك', 'Packages'),
        subtitle: AppStrings.tr('وفّر حتى 25%', 'Save up to 25%'),
        icon: Icons.card_membership_rounded,
        onTap: () => _openCatalog(context, initialTab: 1),
      ),
    ];

    final textScale = MediaQuery.textScalerOf(context).scale(1);
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isCompactPhone = screenWidth < 380;
    final cardExtent = textScale > 1.25
        ? 152.0
        : (isCompactPhone ? 116.0 : 108.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // عنوان القسم (البحث الكامل في تبويب «الخدمات» بدون تكرار)
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 2),
          child: Text(
            AppStrings.tr('أقسام الرعاية المنزلية', 'Home Care Services'),
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.getTextPrimary(context),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.smd),

        // شبكة 2×4 تحريرية نظيفة بمساحات مرنة تمنع قص النص العربي على شاشات 360px
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: categories.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: isCompactPhone ? 8 : 12,
            mainAxisSpacing: 12,
            mainAxisExtent: cardExtent,
          ),
          itemBuilder: (context, idx) {
            final item = categories[idx];
            final isPackage = idx == categories.length - 1;
            final iconColor = isPackage
                ? (isDark ? AppColors.successGreenDark : AppColors.successGreen)
                : AppColors.getPrimary(context);
            return EnayaScaleTap(
              onTap: item.onTap,
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: isCompactPhone ? 10 : 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: isPackage
                      ? (isDark
                          ? AppColors.successBgDark
                          : AppColors.successBgLight)
                      : AppColors.getSurface(context),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                  border: Border.all(
                    color: isPackage
                        ? AppColors.accentEmerald.withValues(alpha: 0.30)
                        : AppColors.getBorder(context),
                    width: 1.0,
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      width: isCompactPhone ? 34 : 38,
                      height: isCompactPhone ? 34 : 38,
                      decoration: BoxDecoration(
                        color: iconColor.withValues(alpha: isDark ? 0.16 : 0.10),
                        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                      ),
                      child: Icon(
                        item.icon,
                        size: isCompactPhone ? 18 : 20,
                        color: iconColor,
                      ),
                    ),
                    SizedBox(width: isCompactPhone ? 8 : 10),
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.title,
                            maxLines: 2,
                            softWrap: true,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: isCompactPhone ? 12.5 : 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.getTextPrimary(context),
                              height: 1.3,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            item.subtitle,
                            maxLines: 2,
                            softWrap: true,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w400,
                              color: isPackage
                                  ? iconColor
                                  : AppColors.getTextSecondary(context),
                              height: 1.3,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
        const SizedBox(height: AppSpacing.md),

        // الأكثر طلباً في بيتك — شريط مختار بعناية يختصر البحث بضغطة واحدة
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 2, bottom: AppSpacing.xs),
          child: Text(
            AppStrings.tr('الأكثر طلباً في بيتك', 'Most Requested at Home'),
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.getTextPrimary(context),
            ),
          ),
        ),
        SizedBox(
          height: textScale > 1.25 ? 140 : 106,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              _buildCuratedTile(
                context,
                title: AppStrings.tr('باقات العلاج الطبيعي', 'Physio Packages'),
                meta: AppStrings.tr('وفّر حتى 25% • 6 و8 جلسات', 'Save up to 25%'),
                accentGreen: true,
                onTap: () => _openCatalog(context, initialTab: 1),
              ),
              const SizedBox(width: 10),
              _buildCuratedTile(
                context,
                title: AppStrings.tr('التحاليل المنزلية', 'Home Lab Tests'),
                meta: AppStrings.tr('سحب عينات من المنزل', 'Home sample pickup'),
                accentGreen: false,
                onTap: () => _openCatalog(context, category: 'lab'),
              ),
              const SizedBox(width: 10),
              _buildCuratedTile(
                context,
                title: AppStrings.tr('زيارة طبيب منزلي', 'Home Doctor Visit'),
                meta: AppStrings.tr('فحص وتقييم شامل', 'Full home checkup'),
                accentGreen: false,
                onTap: () => _openCatalog(context, category: 'doctor'),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.smd),

        // شريط توضيحي هادئ يبيّن سياسة الدفع الواضحة للعميل
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.verified_outlined,
              size: 15,
              color: AppColors.getTextMuted(context),
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                AppStrings.tr(
                  'الدفع مسبقاً بالبطاقة (مدى/فيزا) أو نقداً قبل بدء الخدمة',
                  'Pay upfront by card or cash before the visit starts',
                ),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.getTextSecondary(context),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _openCatalog(
    BuildContext context, {
    String category = 'all',
    int initialTab = 0,
  }) {
    if (initialTab == 0 && category != 'all') {
      _showQuickCategorySheet(context, category: category);
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => HomeCareCatalogScreen(
          patientId: patient.id,
          patientName: patient.name,
          patientPhone: patient.phone,
          patientMrn: patient.mrn,
          initialCategory: category,
          initialTab: initialTab,
        ),
      ),
    );
  }

  void _showQuickCategorySheet(
    BuildContext context, {
    required String category,
  }) {
    final title = HomeCareCatalogScreen.categoryLabels[category] ?? category;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.getSurface(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppSpacing.radiusXl)),
      ),
      builder: (sheetCtx) => _QuickCategoryPreviewSheet(
        category: category,
        title: title,
        patient: patient,
        onViewAll: () {
          Navigator.pop(sheetCtx);
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => HomeCareCatalogScreen(
                patientId: patient.id,
                patientName: patient.name,
                patientPhone: patient.phone,
                patientMrn: patient.mrn,
                initialCategory: category,
              ),
            ),
          );
        },
        onRequestCallback: () {
          Navigator.pop(sheetCtx);
          _requestCallback(context);
        },
      ),
    );
  }

  Future<void> _requestCallback(BuildContext context) async {
    try {
      await ApiClient().postJson(
        ApiEndpoints.homeCareCallbackRequest,
        body: {
          'patient_name': patient.name,
          'phone': patient.phone,
          'notes': 'طلب مكالمة من منسق الرعاية من الشاشة الرئيسية',
        },
      );
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppStrings.tr(
              'تم استلام طلبك — سيتواصل معك منسق الرعاية خلال دقائق.',
              'Request sent — a care coordinator will call you shortly.',
            ),
          ),
          backgroundColor: AppColors.successGreen,
        ),
      );
    } catch (e) {
      AppLogger.warn('OverviewTabView', 'Callback request failed', e);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e is ApiException
                ? e.message
                : 'تعذر الاتصال بالخادم. تأكد من الإنترنت وحاول مجدداً.',
          ),
          backgroundColor: AppColors.errorRed,
        ),
      );
    }
  }

  // ==================== 5. المساعدة والدعم فقط (المدفوعات في حسابي والتقارير في سجلي الطبي) ====================
  Widget _buildOrganizedServicesDirectory(BuildContext context) {
    final dividerColor = AppColors.getDivider(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 4),
          child: Text(
            AppStrings.tr('تحتاج مساعدة؟', 'Need help?'),
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.getTextSecondary(context),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: AppColors.getSurface(context),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            children: [
              _buildCategoryRow(
                context,
                title: AppStrings.tr('اطلب اتصال منسق الرعاية', 'Request Coordinator Call'),
                subtitle: AppStrings.tr('نساعدك في اختيار الخدمة الأنسب', 'We help you pick the right care'),
                icon: Icons.phone_callback_rounded,
                onTap: () => _requestCallback(context),
              ),
              if (patient.id > 0) ...[
                Divider(height: 1, indent: 60, color: dividerColor),
                _buildCategoryRow(
                  context,
                  title: AppStrings.tr('برنامج الإحالة وعضوية VIP', 'Referrals & VIP Program'),
                  subtitle: AppStrings.tr('شارك كودك واحصل على رصيد فوري في محفظتك', 'Share your code and earn wallet rewards'),
                  icon: Icons.card_giftcard_rounded,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ReferralsVipScreen(
                        patientId: patient.id,
                        patientPhone: patient.phone,
                      ),
                    ),
                  ),
                ),
              ],
              Divider(height: 1, indent: 60, color: dividerColor),
              _buildCategoryRow(
                context,
                title: AppStrings.tr('الدعم وتقييم الزيارة', 'Support & Feedback'),
                subtitle: AppStrings.tr('بلاغات، استفسارات، وتقييم الخدمة', 'Tickets & feedback'),
                icon: Icons.support_agent_rounded,
                onTap: () => _openCategorySheet(
                  context,
                  title: AppStrings.tr('الدعم وخدمة العملاء', 'Support & Help'),
                  items: [
                    _ServiceLink(
                      'إرسال استفسار أو بلاغ',
                      Icons.confirmation_number_rounded,
                      () => PatientTicketsScreen(
                        patientId: patient.id,
                        patientName: patient.name,
                        patientMrn: patient.mrn,
                      ),
                    ),
                    _ServiceLink(
                      'سجل رعاية الوالدين ورموز الزيارة',
                      Icons.verified_user_rounded,
                      () => FamilyCareLogScreen(
                        patientName: patient.name,
                        patientPhone: patient.phone,
                      ),
                    ),
                  ],
                ),
              ),
              if (RolePermissions.canViewExecutiveKpis(userRole)) ...[
                Divider(height: 1, indent: 60, color: dividerColor),
                _buildCategoryRow(
                  context,
                  title: AppStrings.tr('أدوات الإدارة والطاقم', 'Management & Staff'),
                  subtitle: AppStrings.tr('للمختصين والإدارة فقط', 'Staff & executives only'),
                  icon: Icons.admin_panel_settings_outlined,
                  onTap: () => _openCategorySheet(
                    context,
                    title: AppStrings.tr('أدوات الإدارة والطاقم', 'Management & Staff'),
                    items: [
                      _ServiceLink(
                        'لوحة المؤشرات التنفيذية',
                        Icons.dashboard_customize_rounded,
                        () => const ExecutiveMobileView(),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryRow(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: 14,
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: AppColors.getSurfaceHigh(context),
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              ),
              child: Icon(icon, color: AppColors.getPrimary(context), size: 20),
            ),
            const SizedBox(width: AppSpacing.smd),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.getTextPrimary(context),
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.getTextSecondary(context),
                      height: 1.35,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_left_rounded,
              size: 20,
              color: AppColors.getTextMuted(context),
            ),
          ],
        ),
      ),
    );
  }

  void _openCategorySheet(
    BuildContext context, {
    required String title,
    required List<_ServiceLink> items,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.getSurface(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.6,
        maxChildSize: 0.85,
        minChildSize: 0.4,
        builder: (_, controller) => SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.md,
                  AppSpacing.lg,
                  AppSpacing.sm,
                ),
                child: Column(
                  children: [
                    Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.getBorder(context),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.getHeading(context),
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: ListView.separated(
                  controller: controller,
                  padding: const EdgeInsets.all(AppSpacing.md),
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (_, index) {
                    final item = items[index];
                    return ListTile(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(color: AppColors.getBorder(context)),
                      ),
                      leading: Icon(
                        item.icon,
                        color: AppColors.getPrimary(context),
                      ),
                      title: Text(
                        item.title,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.getTextPrimary(context),
                        ),
                      ),
                      trailing: Icon(
                        Icons.chevron_left_rounded,
                        color: AppColors.getTextSecondary(context),
                      ),
                      onTap: () {
                        Navigator.pop(sheetCtx);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => item.screenBuilder(),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  Widget _buildCuratedTile(
    BuildContext context, {
    required String title,
    required String meta,
    required bool accentGreen,
    required VoidCallback onTap,
  }) {
    final isDark = AppColors.isDark(context);
    final accent = accentGreen
        ? (isDark ? AppColors.successGreenDark : AppColors.successGreen)
        : AppColors.getPrimary(context);
    return EnayaScaleTap(
      onTap: onTap,
      child: Container(
        width: 196,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.getSurface(context),
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          border: Border.all(
            color: accentGreen
                ? AppColors.accentEmerald.withValues(alpha: 0.30)
                : AppColors.getBorder(context),
            width: 1.0,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              maxLines: 2,
              softWrap: true,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.getTextPrimary(context),
                height: 1.35,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              meta,
              maxLines: 2,
              softWrap: true,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                fontWeight: accentGreen ? FontWeight.w600 : FontWeight.w400,
                color: accentGreen ? accent : AppColors.getTextSecondary(context),
                height: 1.35,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickServiceItem {
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  const _QuickServiceItem({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });
}

class _ServiceLink {
  final String title;
  final IconData icon;
  final Widget Function() screenBuilder;

  const _ServiceLink(this.title, this.icon, this.screenBuilder);
}

/// نافذة معاينة سريعة فوق الرئيسية: تعرض أشهر 4 خدمات من أودو مع الحجز المباشر
/// أو الانتقال للقسم الكامل أو طلب اتصال منسق الرعاية.
class _QuickCategoryPreviewSheet extends StatefulWidget {
  final String category;
  final String title;
  final PatientEntity patient;
  final VoidCallback onViewAll;
  final VoidCallback onRequestCallback;

  const _QuickCategoryPreviewSheet({
    required this.category,
    required this.title,
    required this.patient,
    required this.onViewAll,
    required this.onRequestCallback,
  });

  @override
  State<_QuickCategoryPreviewSheet> createState() =>
      _QuickCategoryPreviewSheetState();
}

class _QuickCategoryPreviewSheetState
    extends State<_QuickCategoryPreviewSheet> {
  bool _loading = true;
  bool _failed = false;
  int _totalInCategory = 0;
  List<Map<String, dynamic>> _topServices = [];

  @override
  void initState() {
    super.initState();
    _loadTop();
  }

  Future<void> _loadTop() async {
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      final catalog = await HomeCareCatalogService.instance.getCatalog();
      final all = catalog.servicesForCategory(widget.category);
      if (mounted) {
        setState(() {
          _totalInCategory = all.length;
          _topServices = all.take(4).toList();
          _loading = false;
        });
      }
    } catch (e) {
      AppLogger.warn('QuickCategoryPreviewSheet', 'Catalog preview failed', e);
      if (mounted) {
        setState(() {
          _loading = false;
          _failed = true;
        });
      }
    }
  }

  HomeCareCategory _localCat(String c) =>
      HomeCareCategoryMeta.of(c).localCategory;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.smd,
          AppSpacing.md,
          AppSpacing.md,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.getBorder(context),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.smd),
            Row(
              children: [
                Expanded(
                  child: Text(
                    widget.title,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.getTextPrimary(context),
                    ),
                  ),
                ),
                if (_totalInCategory > 0)
                  Text(
                    '$_totalInCategory خدمة',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.getTextSecondary(context),
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            if (_loading)
              const EnayaSkeletonList(itemCount: 3, shrinkWrap: true, padding: EdgeInsets.zero)
            else if (_failed || _topServices.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Text(
                  _failed
                      ? 'تعذر تحميل الخدمات الآن — تحقق من الاتصال أو اضغط عرض الكل.'
                      : 'لا توجد خدمات مفعّلة في هذا القسم حالياً.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.getTextSecondary(context),
                  ),
                ),
              )
            else
              Container(
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: AppColors.getBackground(context),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                ),
                child: Column(
                  children: [
                    for (int i = 0; i < _topServices.length; i++) ...[
                      if (i > 0)
                        Divider(height: 1, color: AppColors.getDivider(context)),
                      Builder(
                        builder: (_) {
                          final s = _topServices[i];
                          final name = (s['name'] ?? '').toString();
                          final price = (s['price'] is num)
                              ? (s['price'] as num).toDouble()
                              : double.tryParse('${s['price']}') ?? 0.0;
                          final mins = s['duration_minutes'] is int
                              ? s['duration_minutes'] as int
                              : int.tryParse('${s['duration_minutes']}') ?? 45;
                          return ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.md,
                              vertical: 2,
                            ),
                            title: Text(
                              name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: AppColors.getTextPrimary(context),
                              ),
                            ),
                            subtitle: Text(
                              '$mins دقيقة • قبل الضريبة',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.getTextSecondary(context),
                              ),
                            ),
                            trailing: Text(
                              price <= 0
                                  ? 'مجاناً'
                                  : '${price.toStringAsFixed(0)}\u00A0ر.س',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: AppColors.getPrimary(context),
                                fontFeatures: const [FontFeature.tabularFigures()],
                              ),
                            ),
                            onTap: () {
                              Navigator.pop(context);
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => HomeCareBookingScreen(
                                    initialService: HomeCareService(
                                      id: (s['code'] ?? s['id']).toString(),
                                      title: name,
                                      description: (s['description'] ?? '').toString(),
                                      price: price,
                                      category: _localCat(widget.category),
                                      durationText: '$mins دقيقة',
                                      icon: Icons.medical_services_rounded,
                                      includedFeatures: const [
                                        'تنفيذ بواسطة ممارس مرخّص',
                                        'الدفع مسبقاً بالبطاقة أو نقداً قبل بدء الخدمة',
                                      ],
                                    ),
                                    patientId: widget.patient.id,
                                    patientName: widget.patient.name,
                                    patientPhone: widget.patient.phone,
                                    patientMrn: widget.patient.mrn,
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ],
                  ],
                ),
              ),
            const SizedBox(height: AppSpacing.smd),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryTeal,
                foregroundColor: Colors.white,
                elevation: 0,
                minimumSize: const Size.fromHeight(48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                ),
              ),
              onPressed: widget.onViewAll,
              child: Text(
                _totalInCategory > 0
                    ? 'عرض كل خدمات القسم ($_totalInCategory)'
                    : 'عرض كل خدمات القسم',
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(height: 4),
            TextButton.icon(
              style: TextButton.styleFrom(
                foregroundColor: AppColors.getPrimary(context),
                minimumSize: const Size.fromHeight(44),
              ),
              onPressed: widget.onRequestCallback,
              icon: const Icon(Icons.phone_callback_rounded, size: 17),
              label: const Text(
                'محتار؟ اطلب اتصال منسق الرعاية',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
