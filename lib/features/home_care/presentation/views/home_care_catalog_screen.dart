import 'package:enaya_home_care/core/design_system/widgets/enaya_loaders.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/design_system/app_colors.dart';
import '../../../../core/design_system/app_spacing.dart';
import '../../../../core/design_system/app_typography.dart';
import '../../../../core/design_system/widgets/enaya_shimmer.dart';
import '../../../../core/design_system/widgets/enaya_state_view.dart';
import '../../../../core/design_system/widgets/enaya_status_badge.dart';
import '../../../../core/design_system/widgets/responsive_content.dart';
import '../../../../core/logging/app_logger.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../data/home_care_catalog_service.dart';
import '../../domain/home_care_category_meta.dart';
import '../../domain/models/family_member_model.dart';
import '../../domain/models/home_care_service_model.dart';
import '../../../auth/presentation/screens/login_screen.dart';
import 'home_care_booking_screen.dart';

/// Unified live Home Care Services & Subscription Packages Catalog.
/// Pulls ONLY active services & packages directly from Odoo (:8079).
/// Paused categories (such as caregiver when inactive in Odoo) stay hidden automatically.
class HomeCareCatalogScreen extends StatefulWidget {
  final int patientId;
  final String patientName;
  final String patientPhone;
  final String patientMrn;
  final String initialCategory; // 'all', 'nursing', 'doctor', 'physio', 'lab', 'radiology', 'vaccination', 'iv_therapy'
  final int initialTab; // 0 = services, 1 = packages
  final bool isEmbedded;
  final List<FamilyMember>? familyMembers;

  const HomeCareCatalogScreen({
    super.key,
    required this.patientId,
    required this.patientName,
    required this.patientPhone,
    required this.patientMrn,
    this.initialCategory = 'all',
    this.initialTab = 0,
    this.isEmbedded = false,
    this.familyMembers,
  });

  static const Map<String, String> categoryLabels = {
    'nursing': 'التمريض المنزلي',
    'doctor': 'الطبيب المنزلي',
    'physio': 'العلاج الطبيعي',
    'lab': 'التحاليل المخبرية',
    'radiology': 'الأشعة المنزلية',
    'vaccination': 'التطعيمات المنزلية',
    'iv_therapy': 'الفيتامينات الوريدية',
    'caregiver': 'المرافق الصحي',
  };

  static const List<String> ptContractTerms = [
    'مدة الجلسة الواحدة 45 دقيقة، ويُنفذها أخصائي/ة مرخّص/ة من الهيئة السعودية للتخصصات الصحية.',
    'الإلغاء أو التأجيل يتطلب إشعاراً مسبقاً قبل 24 ساعة وبحد أقصى مرتين خلال مدة الباقة.',
    'إلغاء العقد قبل أول جلسة يُخصم منه 10% رسوم إدارية؛ وبعد البدء تُحتسب الجلسات المنفذة + 25% من المتبقي.',
    'تأخر العميل 30 دقيقة دون إشعار يُحتسب كجلسة منفذة؛ وتأخر الأخصائي 30 دقيقة يتيح إعادة الجدولة مجاناً.',
    'الاسترداد خلال 14 يوم عمل لنفس الحساب بعد خصم المستحقات، ولا يجوز تجميد الباقة بعد بدء الجلسات.',
    'ساعات العمل الرسمية: 08:00 ص – 10:00 م، والبيانات محفوظة وفق نظام حماية البيانات الشخصية (PDPL).',
  ];

  @override
  State<HomeCareCatalogScreen> createState() => _HomeCareCatalogScreenState();
}

class _HomeCareCatalogScreenState extends State<HomeCareCatalogScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isLoading = true;
  String? _errorMessage;
  String _selectedCategory = 'all';
  String _selectedVacSub = 'all'; // 'all', 'kids', 'hajj', 'flu'
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();
  List<Map<String, dynamic>> _services = [];
  List<Map<String, dynamic>> _packages = [];

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.initialCategory;
    _tabController = TabController(
      length: 2,
      vsync: this,
      initialIndex: widget.initialTab.clamp(0, 1),
    );
    _loadCatalog();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadCatalog({bool forceRefresh = false}) async {
    final cached = HomeCareCatalogService.instance.cachedData;
    if (!forceRefresh && cached != null && HomeCareCatalogService.instance.hasFreshCache) {
      if (mounted) {
        setState(() {
          _services = cached.services;
          _packages = cached.packages;
          _isLoading = false;
          _errorMessage = null;
        });
      }
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final catalog = await HomeCareCatalogService.instance.getCatalog(
        forceRefresh: forceRefresh,
      );
      if (mounted) {
        setState(() {
          _services = catalog.services;
          _packages = catalog.packages;
          _isLoading = false;
        });
      }
    } catch (e) {
      AppLogger.warn('HomeCareCatalogScreen', 'Catalog load failed', e);
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = e is ApiException
              ? e.message
              : 'تحقق من اتصال الإنترنت ثم أعد المحاولة.';
        });
      }
    }
  }

  IconData _iconForCategory(String cat) => HomeCareCategoryMeta.iconFor(cat);

  HomeCareCategory _toLocalCategory(String cat) =>
      HomeCareCategoryMeta.of(cat).localCategory;

  bool get _isGuest =>
      widget.patientId <= 0 || widget.patientPhone.trim().isEmpty;

  void _navigateToLogin() {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (route) => false,
      );
    }
  }

  void _showGuestAuthGateSheet({
    required String title,
    required double price,
    bool isPackage = false,
  }) {
    final primary = AppColors.getPrimary(context);
    final heading = AppColors.getHeading(context);
    final secondary = AppColors.getTextSecondary(context);

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.getSurface(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.lg,
            AppSpacing.lg,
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
              const SizedBox(height: AppSpacing.md),
              Icon(Icons.lock_person_rounded, size: 36, color: primary),
              const SizedBox(height: AppSpacing.sm),
              Text(
                isPackage ? 'سجّل دخولك للاشتراك في الباقة' : 'سجّل دخولك لإتمام الحجز',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: heading,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '$title${price > 0 ? ' • ${price.toStringAsFixed(0)}\u00A0ر.س' : ''}',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: primary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'لحماية خصوصية ملفك الطبي وحفظ موعدك وعنوانك بشكل آمن، يرجى تسجيل الدخول برقم الجوال أولاً.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  color: secondary,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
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
                onPressed: () {
                  Navigator.pop(sheetCtx);
                  _navigateToLogin();
                },
                child: const Text(
                  'تسجيل الدخول برقم الجوال',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(height: 6),
              TextButton(
                onPressed: () => Navigator.pop(sheetCtx),
                child: Text(
                  'متابعة التصفح',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: secondary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGuestBanner(BuildContext context) {
    final primary = AppColors.getPrimary(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.getSurfaceHigh(context),
        border: Border(bottom: BorderSide(color: AppColors.getBorder(context))),
      ),
      child: Row(
        children: [
          Icon(Icons.visibility_rounded, size: 17, color: primary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'وضع التصفح كزائر — سجّل دخولك للحجز أو الاشتراك.',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.getTextPrimary(context),
              ),
            ),
          ),
          TextButton(
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            onPressed: _navigateToLogin,
            child: Text(
              'تسجيل الدخول',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: primary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _openBookingForService(Map<String, dynamic> item) {
    final price = (item['price'] is num)
        ? (item['price'] as num).toDouble()
        : double.tryParse('${item['price']}') ?? 0.0;
    final name = (item['name'] ?? '').toString();
    if (_isGuest) {
      _showGuestAuthGateSheet(title: name, price: price);
      return;
    }
    final cat = (item['category'] ?? 'nursing').toString();
    final mins = item['duration_minutes'] is int
        ? item['duration_minutes'] as int
        : int.tryParse('${item['duration_minutes']}') ?? 45;
    final title = (item['name'] ?? '').toString();
    final desc = (item['description'] ?? '').toString();

    final service = HomeCareService(
      id: (item['code'] ?? item['id']).toString(),
      title: title,
      description: desc.isNotEmpty
          ? desc
          : 'خدمة رعاية منزلية معتمدة — ${HomeCareCatalogScreen.categoryLabels[cat] ?? cat}',
      price: price,
      category: _toLocalCategory(cat),
      durationText: '$mins دقيقة',
      icon: _iconForCategory(cat),
      includedFeatures: [
        'تنفيذ بواسطة ممارس مرخّص من الهيئة السعودية للتخصصات الصحية',
        'السعر المعروض قبل ضريبة القيمة المضافة (0% للمواطن / 15% للمقيم)',
        if (cat == 'physio') 'خاضعة لشروط عقد العلاج الطبيعي (إلغاء قبل 24 ساعة / مهلة 30 دقيقة)',
      ],
    );

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => HomeCareBookingScreen(
          initialService: service,
          patientId: widget.patientId,
          patientName: widget.patientName,
          patientPhone: widget.patientPhone,
          patientMrn: widget.patientMrn,
          familyMembers: widget.familyMembers,
        ),
      ),
    );
  }

  void _openSubscribeSheet(Map<String, dynamic> pkg) {
    final price = (pkg['price'] is num)
        ? (pkg['price'] as num).toDouble()
        : double.tryParse('${pkg['price']}') ?? 0.0;
    if (_isGuest) {
      _showGuestAuthGateSheet(
        title: (pkg['name'] ?? 'باقة اشتراك').toString(),
        price: price,
        isPackage: true,
      );
      return;
    }
    bool acceptedContract = false;
    String idType = 'citizen';
    bool submitting = false;
    final sessions = pkg['total_sessions'] is int
        ? pkg['total_sessions'] as int
        : int.tryParse('${pkg['total_sessions']}') ?? 1;
    final validity = pkg['validity_days'] is int
        ? pkg['validity_days'] as int
        : int.tryParse('${pkg['validity_days']}') ?? 60;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          final vatAmount = idType == 'citizen' ? 0.0 : price * 0.15;
          final total = price + vatAmount;
          return Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.88,
            ),
            padding: EdgeInsets.fromLTRB(
              16,
              12,
              16,
              MediaQuery.of(context).viewInsets.bottom + 18,
            ),
            decoration: BoxDecoration(
              color: AppColors.getSurface(context),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(AppSpacing.radiusXl)),
            ),
            child: SingleChildScrollView(
              child: Column(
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
                  const SizedBox(height: 12),
                  Text(
                    (pkg['name'] ?? '').toString(),
                    style: TextStyle(
                      fontFamily: AppTypography.headingFont,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: AppColors.getHeading(context),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '$sessions جلسات × 45 دقيقة • صالحة لمدة $validity يوماً',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.getTextSecondary(context),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    children: [
                      ChoiceChip(
                        label: const Text('مواطن سعودي (0% ضريبة)'),
                        selected: idType == 'citizen',
                        selectedColor: AppColors.primaryTeal.withValues(alpha: 0.18),
                        onSelected: (_) => setSheetState(() => idType = 'citizen'),
                      ),
                      ChoiceChip(
                        label: const Text('مقيم / زائر (15% ضريبة)'),
                        selected: idType == 'resident',
                        selectedColor: AppColors.primaryTeal.withValues(alpha: 0.18),
                        onSelected: (_) => setSheetState(() => idType = 'resident'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.getBackground(context),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.getBorder(context)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'قواعد وشروط عقد الاشتراك:',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: AppColors.getHeading(context),
                          ),
                        ),
                        const SizedBox(height: 6),
                        ...HomeCareCatalogScreen.ptContractTerms.map(
                          (term) => Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('• ', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.primaryTeal)),
                                Expanded(child: Text(term, style: const TextStyle(fontSize: 12, height: 1.4))),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    activeColor: AppColors.primaryTeal,
                    value: acceptedContract,
                    onChanged: (v) => setSheetState(() => acceptedContract = v ?? false),
                    title: const Text(
                      'أقرّ بقراءة والموافقة على شروط عقد الرعاية المنزلية وسياسة الإلغاء والمواعيد.',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                    ),
                    controlAffinity: ListTileControlAffinity.leading,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('الإجمالي شامل الضريبة:', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                      Text(
                        '${total.toStringAsFixed(2)} ر.س',
                        style: TextStyle(
                          fontFamily: AppTypography.headingFont,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: AppColors.getPrimary(context),
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryTeal,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: (!acceptedContract || submitting)
                        ? null
                        : () async {
                            setSheetState(() => submitting = true);
                            try {
                              final decoded = await ApiClient().postJson(
                                ApiEndpoints.homeCarePackageSubscribe,
                                body: {
                                  'package_id': pkg['id'],
                                  'package_code': pkg['code'],
                                  'patient_name': widget.patientName,
                                  'phone': widget.patientPhone,
                                  'id_type': idType,
                                  'contract_accepted': true,
                                },
                              );
                              if (decoded['ok'] == true) {
                                if (!sheetCtx.mounted) return;
                                Navigator.pop(sheetCtx);
                                if (!mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('تم تفعيل اشتراكك بنجاح — رقم الاشتراك: ${decoded['subscription_ref']}'),
                                    backgroundColor: AppColors.accentEmerald,
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                                return;
                              }
                              throw Exception(decoded['error']?.toString() ?? 'فشل تفعيل الاشتراك');
                            } catch (e) {
                              AppLogger.warn('HomeCareCatalogScreen', 'Package subscribe failed', e);
                              if (mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      e is ApiException
                                          ? e.message
                                          : e.toString().replaceFirst('Exception: ', ''),
                                    ),
                                    backgroundColor: AppColors.vitalCritical,
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                              }
                            } finally {
                              if (sheetCtx.mounted) {
                                setSheetState(() => submitting = false);
                              }
                            }
                          },
                    child: submitting
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: EnayaInlineSpinner(size: 18, color: Colors.white),
                          )
                        : const Text('تأكيد الاشتراك وتفعيل الباقة', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final categoryCounts = <String, int>{};
    for (final s in _services) {
      final cat = (s['category'] ?? '').toString();
      if (cat.isNotEmpty) {
        categoryCounts[cat] = (categoryCounts[cat] ?? 0) + 1;
      }
    }
    const categoryOrder = [
      'nursing',
      'doctor',
      'physio',
      'lab',
      'radiology',
      'vaccination',
      'iv_therapy',
    ];
    final activeCategories = categoryCounts.keys.toList()
      ..sort((a, b) {
        final ia = categoryOrder.indexOf(a);
        final ib = categoryOrder.indexOf(b);
        return (ia == -1 ? 99 : ia).compareTo(ib == -1 ? 99 : ib);
      });

    final filteredServices = _services.where((item) {
      final cat = (item['category'] ?? '').toString();
      if (_selectedCategory != 'all' && cat != _selectedCategory) return false;
      if (_selectedCategory == 'vaccination' && _selectedVacSub != 'all') {
        final code = (item['code'] ?? '').toString().toUpperCase();
        final name = (item['name'] ?? '').toString();
        if (_selectedVacSub == 'hajj' && !code.startsWith('VACH') && !name.contains('الحج')) {
          return false;
        }
        if (_selectedVacSub == 'flu' &&
            !code.startsWith('VACF') &&
            !name.contains('أنفلونزا') &&
            !name.contains('انفلونزا')) {
          return false;
        }
        if (_selectedVacSub == 'kids' &&
            (code.startsWith('VACH') ||
                code.startsWith('VACF') ||
                name.contains('الحج') ||
                name.contains('أنفلونزا') ||
                name.contains('انفلونزا'))) {
          return false;
        }
      }
      if (_searchQuery.trim().isNotEmpty) {
        final q = _searchQuery.trim().toLowerCase();
        final name = (item['name'] ?? '').toString().toLowerCase();
        final desc = (item['description'] ?? '').toString().toLowerCase();
        return name.contains(q) || desc.contains(q);
      }
      return true;
    }).toList()
      ..sort((a, b) {
        final pa = (a['price'] is num)
            ? (a['price'] as num).toDouble()
            : double.tryParse('${a['price']}') ?? 0.0;
        final pb = (b['price'] is num)
            ? (b['price'] as num).toDouble()
            : double.tryParse('${b['price']}') ?? 0.0;
        // Paid services first so "متابعة مجانية (0 ر.س)" doesn't sit at the top
        if ((pa > 0) != (pb > 0)) return pa > 0 ? -1 : 1;
        return 0;
      });

    final primary = AppColors.getPrimary(context);
    final heading = AppColors.getHeading(context);
    final secondary = AppColors.getTextSecondary(context);

    final tabBarStrip = Container(
      decoration: BoxDecoration(
        color: AppColors.getSurface(context),
        border: Border(bottom: BorderSide(color: AppColors.getBorder(context))),
      ),
      child: TabBar(
        controller: _tabController,
        indicatorColor: primary,
        indicatorWeight: 3,
        labelColor: primary,
        unselectedLabelColor: secondary,
        labelStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
        unselectedLabelStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
        tabs: [
          Tab(
            text: (_isLoading || _errorMessage != null) && _services.isEmpty
                ? 'الخدمات'
                : 'الخدمات (${_services.length})',
          ),
          Tab(
            text: (_isLoading || _errorMessage != null) && _packages.isEmpty
                ? 'باقات الاشتراك'
                : 'باقات الاشتراك (${_packages.length})',
          ),
        ],
      ),
    );

    final bodyContent = ResponsiveContent(
        maxWidth: 820,
        child: _isLoading
          ? ListView.separated(
              padding: const EdgeInsets.all(AppSpacing.md),
              itemCount: 6,
              separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
              itemBuilder: (_, _) => EnayaShimmer.box(
                width: double.infinity,
                height: 76,
                radius: 14,
              ),
            )
          : _errorMessage != null
              ? EnayaStateView(
                  icon: Icons.cloud_off_rounded,
                  title: 'تعذر تحميل الخدمات',
                  message: _errorMessage,
                  actionLabel: 'إعادة المحاولة',
                  onAction: _loadCatalog,
                )
              : TabBarView(
                  controller: _tabController,
                  children: [
                    // Tab 1: Active Home Care Services
                    Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.md, AppSpacing.md, AppSpacing.sm),
                          child: TextField(
                            controller: _searchController,
                            decoration: InputDecoration(
                              hintText: 'ابحث عن خدمة أو تحليل...',
                              prefixIcon: const Icon(Icons.search_rounded),
                              suffixIcon: _searchQuery.isNotEmpty
                                  ? IconButton(
                                      icon: const Icon(Icons.close_rounded),
                                      tooltip: 'مسح البحث',
                                      onPressed: () {
                                        _searchController.clear();
                                        setState(() => _searchQuery = '');
                                      },
                                    )
                                  : null,
                              filled: true,
                              fillColor: AppColors.getSurface(context),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                                borderSide: BorderSide(color: AppColors.getBorder(context)),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                                borderSide: BorderSide(color: AppColors.getBorder(context)),
                              ),
                              contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.smd, vertical: AppSpacing.smd),
                            ),
                            onChanged: (v) => setState(() => _searchQuery = v),
                          ),
                        ),
                        SizedBox(
                          height: 52,
                          child: ListView(
                            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                            scrollDirection: Axis.horizontal,
                            children: [
                              Padding(
                                padding: const EdgeInsetsDirectional.only(end: 8),
                                child: ChoiceChip(
                                  label: Text('الكل (${_services.length})', style: const TextStyle(fontSize: 12)),
                                  selected: _selectedCategory == 'all',
                                  selectedColor: primary.withValues(alpha: 0.14),
                                  labelStyle: TextStyle(
                                    color: _selectedCategory == 'all' ? primary : secondary,
                                    fontWeight: _selectedCategory == 'all' ? FontWeight.bold : FontWeight.w500,
                                  ),
                                  side: BorderSide(color: _selectedCategory == 'all' ? primary : AppColors.getBorder(context)),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSpacing.radiusFull)),
                                  onSelected: (_) => setState(() {
                                    _selectedCategory = 'all';
                                    _selectedVacSub = 'all';
                                  }),
                                ),
                              ),
                              ...activeCategories.map((cat) {
                                final isSelected = _selectedCategory == cat;
                                final count = categoryCounts[cat] ?? 0;
                                return Padding(
                                  padding: const EdgeInsetsDirectional.only(end: 8),
                                  child: ChoiceChip(
                                    label: Text(
                                      '${HomeCareCatalogScreen.categoryLabels[cat] ?? cat} ($count)',
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                    selected: isSelected,
                                    selectedColor: primary.withValues(alpha: 0.14),
                                    labelStyle: TextStyle(
                                      color: isSelected ? primary : secondary,
                                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                                    ),
                                    side: BorderSide(color: isSelected ? primary : AppColors.getBorder(context)),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSpacing.radiusFull)),
                                    onSelected: (_) {
                                      HapticFeedback.selectionClick();
                                      setState(() {
                                        _selectedCategory = cat;
                                        if (cat != 'vaccination') _selectedVacSub = 'all';
                                      });
                                    },
                                  ),
                                );
                              }),
                            ],
                          ),
                        ),
                        if (_selectedCategory == 'all' && _searchQuery.isEmpty)
                          SizedBox(
                            height: 44,
                            child: ListView(
                              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                              scrollDirection: Axis.horizontal,
                              children: [
                                Center(
                                  child: Padding(
                                    padding: const EdgeInsetsDirectional.only(end: 8),
                                    child: Text(
                                      'الأكثر طلباً:',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: secondary,
                                      ),
                                    ),
                                  ),
                                ),
                                for (final quick in const [
                                  'تغيير ضماد',
                                  'تحليل شامل',
                                  'علاج طبيعي',
                                  'زيارة طبيب',
                                ])
                                  Padding(
                                    padding: const EdgeInsetsDirectional.only(end: 6),
                                    child: ActionChip(
                                      label: Text(quick, style: const TextStyle(fontSize: 12)),
                                      backgroundColor: AppColors.getSurface(context),
                                      side: BorderSide(color: AppColors.getBorder(context)),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
                                      ),
                                      onPressed: () {
                                        HapticFeedback.selectionClick();
                                        _searchController.text = quick;
                                        setState(() => _searchQuery = quick);
                                      },
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        if (_selectedCategory == 'vaccination')
                          SizedBox(
                            height: 44,
                            child: ListView(
                              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                              scrollDirection: Axis.horizontal,
                              children: [
                                for (final entry in const [
                                  ('all', 'الكل'),
                                  ('kids', 'تطعيمات الأطفال'),
                                  ('hajj', 'تطعيمات الحج'),
                                  ('flu', 'لقاح الأنفلونزا'),
                                ])
                                  Padding(
                                    padding: const EdgeInsetsDirectional.only(end: 8),
                                    child: ChoiceChip(
                                      label: Text(entry.$2, style: const TextStyle(fontSize: 12)),
                                      selected: _selectedVacSub == entry.$1,
                                      selectedColor: primary.withValues(alpha: 0.14),
                                      labelStyle: TextStyle(
                                        color: _selectedVacSub == entry.$1 ? primary : secondary,
                                        fontWeight: _selectedVacSub == entry.$1 ? FontWeight.bold : FontWeight.w500,
                                      ),
                                      side: BorderSide(
                                        color: _selectedVacSub == entry.$1 ? primary : AppColors.getBorder(context),
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
                                      ),
                                      onSelected: (_) => setState(() => _selectedVacSub = entry.$1),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(AppSpacing.md, 6, AppSpacing.md, 10),
                          child: Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: Text(
                              'الأسعار قبل الضريبة: 0% للمواطن السعودي • 15% للمقيم/الزائر',
                              style: TextStyle(fontSize: 12, color: secondary),
                            ),
                          ),
                        ),
                        Expanded(
                          child: filteredServices.isEmpty
                              ? Center(
                                  child: Padding(
                                    padding: const EdgeInsets.all(AppSpacing.lg),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(Icons.search_off_rounded, size: 44, color: secondary),
                                        const SizedBox(height: AppSpacing.sm),
                                        const Text('لا توجد خدمات مطابقة لبحثك', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                                        const SizedBox(height: AppSpacing.smd),
                                        OutlinedButton(
                                          onPressed: () {
                                            _searchController.clear();
                                            setState(() {
                                              _searchQuery = '';
                                              _selectedCategory = 'all';
                                            });
                                          },
                                          child: const Text('عرض كل الخدمات'),
                                        ),
                                      ],
                                    ),
                                  ),
                                )
                              : ListView.separated(
                                  padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.xl),
                                  itemCount: filteredServices.length,
                                  separatorBuilder: (_, _) => Divider(
                                    height: 1,
                                    indent: 60,
                                    color: AppColors.getDivider(context),
                                  ),
                                  itemBuilder: (_, idx) {
                                    final item = filteredServices[idx];
                                    final cat = (item['category'] ?? 'nursing').toString();
                                    final price = (item['price'] is num)
                                        ? (item['price'] as num).toDouble()
                                        : double.tryParse('${item['price']}') ?? 0.0;
                                    final mins = item['duration_minutes'] is int
                                        ? item['duration_minutes'] as int
                                        : int.tryParse('${item['duration_minutes']}') ?? 45;
                                    return Material(
                                      color: AppColors.getSurface(context),
                                      borderRadius: idx == 0
                                          ? const BorderRadius.vertical(top: Radius.circular(18))
                                          : idx == filteredServices.length - 1
                                              ? const BorderRadius.vertical(bottom: Radius.circular(18))
                                              : BorderRadius.zero,
                                      child: InkWell(
                                        onTap: () => _openBookingForService(item),
                                        borderRadius: idx == 0
                                            ? const BorderRadius.vertical(top: Radius.circular(18))
                                            : idx == filteredServices.length - 1
                                                ? const BorderRadius.vertical(bottom: Radius.circular(18))
                                                : BorderRadius.zero,
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: AppSpacing.md,
                                            vertical: 14,
                                          ),
                                          child: Row(
                                            children: [
                                              Container(
                                                width: 40,
                                                height: 40,
                                                decoration: BoxDecoration(
                                                  color: AppColors.getSurfaceHigh(context),
                                                  borderRadius: BorderRadius.circular(12),
                                                ),
                                                child: Icon(
                                                  _iconForCategory(cat),
                                                  size: 20,
                                                  color: AppColors.getPrimary(context),
                                                ),
                                              ),
                                              const SizedBox(width: AppSpacing.smd),
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      (item['name'] ?? '').toString(),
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
                                                      '${HomeCareCatalogScreen.categoryLabels[cat] ?? cat} • $mins دقيقة',
                                                      style: TextStyle(
                                                        fontSize: 12,
                                                        color: AppColors.getTextSecondary(context),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              const SizedBox(width: AppSpacing.sm),
                                              Column(
                                                crossAxisAlignment: CrossAxisAlignment.end,
                                                children: [
                                                  Text(
                                                    price <= 0 ? 'مجاناً' : '${price.toStringAsFixed(0)}\u00A0ر.س',
                                                    style: TextStyle(
                                                      fontSize: 15,
                                                      fontWeight: FontWeight.w700,
                                                      color: AppColors.getTextPrimary(context),
                                                      fontFeatures: const [FontFeature.tabularFigures()],
                                                    ),
                                                  ),
                                                  const SizedBox(height: 2),
                                                  Text(
                                                    'احجز',
                                                    style: TextStyle(
                                                      fontSize: 12,
                                                      fontWeight: FontWeight.w700,
                                                      color: AppColors.getPrimary(context),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                        ),
                      ],
                    ),

                    // Tab 2: Live Subscription Packages
                    _packages.isEmpty
                        ? const Center(child: Text('لا توجد باقات مفعّلة حالياً'))
                        : ListView.separated(
                            padding: const EdgeInsets.all(AppSpacing.md),
                            itemCount: _packages.length,
                            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.smd),
                            itemBuilder: (_, idx) {
                              final pkg = _packages[idx];
                              final price = (pkg['price'] is num)
                                  ? (pkg['price'] as num).toDouble()
                                  : double.tryParse('${pkg['price']}') ?? 0.0;
                              final sessions = pkg['total_sessions'] is int
                                  ? pkg['total_sessions'] as int
                                  : int.tryParse('${pkg['total_sessions']}') ?? 1;
                              final validity = pkg['validity_days'] is int
                                  ? pkg['validity_days'] as int
                                  : int.tryParse('${pkg['validity_days']}') ?? 60;
                              final perSession = sessions > 0 ? price / sessions : price;
                              final isAdult = !(pkg['name'] ?? '').toString().contains('أطفال');
                              final singleRef = isAdult ? 300.0 : 350.0;
                              final savingPct = singleRef > 0
                                  ? (((singleRef - perSession) / singleRef) * 100).round().clamp(0, 80)
                                  : 0;
                              final savingSar = singleRef > 0
                                  ? ((singleRef - perSession) * sessions).round().clamp(0, 100000)
                                  : 0;
                              final isPopular = sessions == 6 || sessions == 8;
                              return Container(
                                padding: const EdgeInsets.all(AppSpacing.md),
                                decoration: BoxDecoration(
                                  color: AppColors.getSurface(context),
                                  borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                                  border: Border.all(
                                    color: isPopular ? primary : AppColors.getBorder(context),
                                    width: isPopular ? 1.2 : 0.8,
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Wrap(
                                                spacing: 6,
                                                runSpacing: 4,
                                                children: [
                                                  if (isPopular)
                                                    const EnayaStatusBadge(
                                                      label: 'الأكثر اختياراً',
                                                      tone: EnayaBadgeTone.info,
                                                    ),
                                                  if (savingSar > 0)
                                                    EnayaStatusBadge(
                                                      label: 'وفّر $savingSar ر.س ($savingPct%)',
                                                      tone: EnayaBadgeTone.success,
                                                    ),
                                                  EnayaStatusBadge(
                                                    label: '${perSession.toStringAsFixed(0)} ر.س / جلسة',
                                                    tone: EnayaBadgeTone.info,
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(height: 6),
                                              Text(
                                                (pkg['name'] ?? '').toString(),
                                                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: heading, height: 1.35),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(width: AppSpacing.sm),
                                        Column(
                                          crossAxisAlignment: CrossAxisAlignment.end,
                                          children: [
                                            Text(
                                              '${price.toStringAsFixed(0)} ر.س',
                                              style: TextStyle(
                                                fontSize: 18,
                                                fontWeight: FontWeight.bold,
                                                color: heading,
                                                fontFeatures: const [FontFeature.tabularFigures()],
                                              ),
                                            ),
                                            Text('قبل الضريبة', style: TextStyle(fontSize: 12, color: secondary)),
                                          ],
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: AppSpacing.sm),
                                    Text(
                                      '$sessions جلسات × 45 دقيقة • صالحة $validity يوماً • ${perSession.toStringAsFixed(0)} ر.س للجلسة',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: secondary,
                                        fontFeatures: const [FontFeature.tabularFigures()],
                                      ),
                                    ),
                                    const SizedBox(height: AppSpacing.smd),
                                    ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: AppColors.primaryTeal,
                                        foregroundColor: Colors.white,
                                        minimumSize: const Size.fromHeight(48),
                                        elevation: 0,
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSpacing.radiusMd)),
                                      ),
                                      onPressed: () => _openSubscribeSheet(pkg),
                                      child: const Text('عرض الشروط والاشتراك', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                  ],
                ),
      );

    if (widget.isEmbedded) {
      return Column(
        children: [
          tabBarStrip,
          Expanded(child: bodyContent),
        ],
      );
    }

    final isFocusedCategory =
        !widget.isEmbedded && widget.initialCategory != 'all' && widget.initialTab == 0;
    final isFocusedPackages = !widget.isEmbedded && widget.initialTab == 1;
    final appBarTitle = isFocusedPackages
        ? 'باقات الاشتراك'
        : isFocusedCategory
            ? (HomeCareCatalogScreen.categoryLabels[widget.initialCategory] ??
                'خدمات الرعاية المنزلية')
            : 'خدمات وباقات الرعاية المنزلية';

    return Scaffold(
      backgroundColor: AppColors.getBackground(context),
      appBar: AppBar(
        backgroundColor: AppColors.getSurface(context),
        surfaceTintColor: Colors.transparent,
        title: Text(appBarTitle),
        bottom: (isFocusedCategory || isFocusedPackages)
            ? null
            : PreferredSize(
                preferredSize: const Size.fromHeight(48),
                child: tabBarStrip,
              ),
      ),
      body: Column(
        children: [
          if (_isGuest) _buildGuestBanner(context),
          Expanded(child: bodyContent),
        ],
      ),
    );
  }
}
