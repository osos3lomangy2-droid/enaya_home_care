import 'package:flutter/material.dart';
import 'package:enaya_home_care/core/design_system/widgets/enaya_loaders.dart';
import 'package:flutter/services.dart';
import 'package:lottie/lottie.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:enaya_home_care/core/logging/app_logger.dart';
import 'package:enaya_home_care/core/network/api_client.dart';
import 'package:enaya_home_care/core/network/api_endpoints.dart';
import 'package:enaya_home_care/core/design_system/app_colors.dart';
import 'package:enaya_home_care/core/design_system/app_spacing.dart';
import 'package:enaya_home_care/core/design_system/app_typography.dart';
import 'package:enaya_home_care/core/design_system/widgets/enaya_card.dart';
import 'package:enaya_home_care/features/home_care/data/booking_preferences_store.dart';
import 'package:enaya_home_care/features/home_care/data/home_care_catalog_service.dart';
import 'package:enaya_home_care/features/home_care/domain/home_care_category_meta.dart';
import 'package:enaya_home_care/features/home_care/domain/models/family_member_model.dart';
import 'package:enaya_home_care/features/home_care/domain/models/home_care_address_model.dart';
import 'package:enaya_home_care/features/home_care/domain/models/home_care_service_model.dart';
import 'package:enaya_home_care/features/home_care/domain/models/home_care_visit_model.dart';
import 'home_care_catalog_screen.dart';
import 'home_care_datetime_sheet.dart';
import 'location_picker_sheet.dart';
import 'patient_field_tracking_dialog.dart';
import 'package:enaya_home_care/features/maps/presentation/widgets/location_map_dialog.dart';

class HomeCareBookingScreen extends StatefulWidget {
  final HomeCareService? initialService;
  final int patientId;
  final String patientName;
  final String patientPhone;
  final String patientMrn;
  final List<FamilyMember>? familyMembers;
  final ApiClient? apiClient;

  const HomeCareBookingScreen({
    super.key,
    this.initialService,
    required this.patientId,
    required this.patientName,
    required this.patientPhone,
    required this.patientMrn,
    this.familyMembers,
    this.apiClient,
  });

  @override
  State<HomeCareBookingScreen> createState() => _HomeCareBookingScreenState();
}

class _HomeCareBookingScreenState extends State<HomeCareBookingScreen> {
  late HomeCareService _selectedService;
  late FamilyMember _selectedBeneficiary;
  HomeCareAddress? _selectedAddress;

  DateTime _selectedDate = DateTime.now().add(const Duration(days: 1));
  String _selectedDateLabel = 'غداً (10:00 ص - 11:30 ص)';
  String _selectedTimeSlot = '10:00 ص - 11:30 ص';
  String _selectedGender = 'female';
  String _selectedGenderLabel = 'طبيبة / ممرضة (كادر نسائي)';

  String _paymentMethod = 'pos_on_arrival'; // 'pos_on_arrival', 'family_wallet', 'apple_pay'
  String _idType = 'citizen'; // 'citizen' (0%), 'resident' (15%), 'visitor' (15%)
  String _selectedCity = 'riyadh'; // 'riyadh', 'jeddah', 'eastern'
  bool _isUrgent = false;
  bool _isNightShift = false;
  bool _isRecurring = false;
  bool _noCameraPrivacy = true;
  final TextEditingController _notesController = TextEditingController();
  final TextEditingController _insurancePolicyController = TextEditingController();
  final TextEditingController _promoCodeController = TextEditingController();
  final TextEditingController _splCodeController = TextEditingController();
  bool _isSubmitting = false;
  bool _bookingCompleted = false;
  int _currentStep = 0;
  double _promoDiscountRate = 0.0;
  String? _promoFeedback;

  late List<FamilyMember> _familyMembers;
  late List<HomeCareAddress> _addresses;
  List<Map<String, dynamic>> _liveCatalog = [];
  String? _selectedOdooCategoryOverride;
  bool _loadingCatalog = false;

  static const Map<String, String> _categoryLabelsAr = {
    'nursing': 'التمريض المنزلي',
    'doctor': 'الطبيب المنزلي',
    'physio': 'العلاج الطبيعي',
    'lab': 'التحاليل المخبرية',
    'radiology': 'الأشعة المنزلية',
    'vaccination': 'التطعيمات المنزلية',
    'iv_therapy': 'الفيتامينات الوريدية',
    'caregiver': 'المرافق الصحي',
  };

  late final ApiClient _apiClient;

  bool get _isGuest => widget.patientId <= 0;

  @override
  void initState() {
    super.initState();
    _apiClient = widget.apiClient ?? ApiClient();
    _selectedService = widget.initialService ?? HomeCareService.defaultServices.first;
    final selfMember = FamilyMember(
      id: 'self',
      name: widget.patientName.trim().isNotEmpty ? widget.patientName.trim() : 'أنا',
      relationship: 'self',
      relationshipLabel: 'ملفي الشخصي',
      age: 35,
      gender: 'male',
      mrn: widget.patientMrn,
    );
    if (widget.familyMembers != null && widget.familyMembers!.isNotEmpty) {
      _familyMembers = List<FamilyMember>.from(widget.familyMembers!);
    } else {
      _familyMembers = [selfMember];
    }
    _selectedBeneficiary = _familyMembers.first;
    _addresses = <HomeCareAddress>[];
    _selectedAddress = null;
    _restoreBookingPreferences();
    _fetchLiveCatalog();
  }

  Future<void> _restoreBookingPreferences() async {
    final prefs = await BookingPreferencesStore.load();
    if (!mounted) return;
    setState(() {
      if (const {'riyadh', 'jeddah', 'eastern'}.contains(prefs.cityKey)) {
        _selectedCity = prefs.cityKey;
      }
      if (const {'citizen', 'resident', 'visitor'}.contains(prefs.idType)) {
        _idType = prefs.idType;
      }
      if (const {'pos_on_arrival', 'family_wallet', 'apple_pay'}.contains(prefs.paymentMethod)) {
        _paymentMethod = prefs.paymentMethod;
      }
      if (prefs.address.isNotEmpty) {
        final match = _addresses.where((a) => a.fullAddress == prefs.address);
        if (match.isNotEmpty) {
          _selectedAddress = match.first;
        }
      }
    });
  }

  Future<void> _fetchLiveCatalog() async {
    final cached = HomeCareCatalogService.instance.cachedData;
    if (cached != null && HomeCareCatalogService.instance.hasFreshCache) {
      if (mounted) {
        setState(() {
          _liveCatalog = cached.services;
          _loadingCatalog = false;
        });
      }
      return;
    }

    setState(() => _loadingCatalog = true);
    try {
      final catalog = await HomeCareCatalogService.instance.getCatalog();
      if (mounted) {
        setState(() {
          _liveCatalog = catalog.services;
        });
      }
    } catch (e) {
      AppLogger.warn('HomeCareBookingScreen', 'Live catalog unavailable, using fallback', e);
    } finally {
      if (mounted) setState(() => _loadingCatalog = false);
    }
  }

  HomeCareCategory _mapOdooToLocalCategory(String cat) =>
      HomeCareCategoryMeta.of(cat).localCategory;

  IconData _iconForOdooCategory(String cat) => HomeCareCategoryMeta.iconFor(cat);

  void _openLiveCatalogPicker() {
    // Dynamically derive ONLY categories that have active services in Odoo
    // (paused categories like caregiver stay hidden automatically until enabled)
    final activeCats = <String>{
      for (final s in _liveCatalog)
        if ((s['category'] ?? '').toString().isNotEmpty) s['category'].toString(),
    }.toList()
      ..sort();

    String activeCatFilter = 'all';
    String query = '';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          final filtered = _liveCatalog.where((item) {
            final cat = (item['category'] ?? '').toString();
            if (activeCatFilter != 'all' && cat != activeCatFilter) return false;
            if (query.trim().isNotEmpty) {
              final q = query.trim().toLowerCase();
              final name = (item['name'] ?? '').toString().toLowerCase();
              final desc = (item['description'] ?? '').toString().toLowerCase();
              return name.contains(q) || desc.contains(q);
            }
            return true;
          }).toList();

          return DraggableScrollableSheet(
            initialChildSize: 0.85,
            minChildSize: 0.5,
            maxChildSize: 0.95,
            builder: (_, scrollCtrl) => Container(
              decoration: BoxDecoration(
                color: AppColors.getSurface(context),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
              ),
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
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
                    'خدمات الرعاية المنزلية المفعّلة (${filtered.length})',
                    style: TextStyle(
                      fontFamily: AppTypography.headingFont,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.getHeading(context),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    decoration: InputDecoration(
                      hintText: 'ابحث باسم الخدمة (تمريض، طبيب، تحليل، أشعة، تطعيم...)',
                      prefixIcon: const Icon(Icons.search_rounded),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    ),
                    onChanged: (val) => setSheetState(() => query = val),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 36,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        Padding(
                          padding: const EdgeInsetsDirectional.only(end: 6),
                          child: ChoiceChip(
                            label: const Text('الكل', style: TextStyle(fontSize: 12)),
                            selected: activeCatFilter == 'all',
                            selectedColor: AppColors.primaryTeal.withValues(alpha: 0.2),
                            onSelected: (_) => setSheetState(() => activeCatFilter = 'all'),
                          ),
                        ),
                        ...activeCats.map((cat) => Padding(
                              padding: const EdgeInsetsDirectional.only(end: 6),
                              child: ChoiceChip(
                                label: Text(
                                  _categoryLabelsAr[cat] ?? cat,
                                  style: const TextStyle(fontSize: 12),
                                ),
                                selected: activeCatFilter == cat,
                                selectedColor: AppColors.primaryTeal.withValues(alpha: 0.2),
                                onSelected: (_) => setSheetState(() => activeCatFilter = cat),
                              ),
                            )),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Expanded(
                    child: filtered.isEmpty
                        ? Center(
                            child: Text(
                              'لا توجد خدمات مطابقة للبحث حالياً',
                              style: TextStyle(color: AppColors.getTextSecondary(context)),
                            ),
                          )
                        : ListView.separated(
                            controller: scrollCtrl,
                            itemCount: filtered.length,
                            separatorBuilder: (_, _) => const Divider(height: 1),
                            itemBuilder: (_, idx) {
                              final item = filtered[idx];
                              final cat = (item['category'] ?? 'nursing').toString();
                              final price = (item['price'] is num)
                                  ? (item['price'] as num).toDouble()
                                  : double.tryParse('${item['price']}') ?? 0.0;
                              final mins = item['duration_minutes'] is int
                                  ? item['duration_minutes'] as int
                                  : int.tryParse('${item['duration_minutes']}') ?? 45;
                              final title = (item['name'] ?? '').toString();
                              final desc = (item['description'] ?? '').toString();
                              return ListTile(
                                contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                                leading: CircleAvatar(
                                  backgroundColor: AppColors.primaryTeal.withValues(alpha: 0.1),
                                  child: Icon(_iconForOdooCategory(cat), color: AppColors.primaryTeal, size: 20),
                                ),
                                title: Text(
                                  title,
                                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                                ),
                                subtitle: Text(
                                  '${_categoryLabelsAr[cat] ?? cat} • $mins دقيقة${desc.isNotEmpty ? ' • $desc' : ''}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 12),
                                ),
                                trailing: Text(
                                  '${price.toStringAsFixed(0)} ر.س',
                                  style: const TextStyle(
                                    fontFamily: AppTypography.headingFont,
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.primaryTeal,
                                  ),
                                ),
                                onTap: () {
                                  setState(() {
                                    _selectedOdooCategoryOverride = cat;
                                    _selectedService = HomeCareService(
                                      id: (item['code'] ?? item['id']).toString(),
                                      title: title,
                                      description: desc.isNotEmpty
                                          ? desc
                                          : 'خدمة رعاية منزلية معتمدة — ${_categoryLabelsAr[cat] ?? cat}',
                                      price: price,
                                      category: _mapOdooToLocalCategory(cat),
                                      durationText: '$mins دقيقة',
                                      icon: _iconForOdooCategory(cat),
                                      includedFeatures: const [
                                        'تنفيذ بواسطة ممارس مرخّص من الهيئة السعودية للتخصصات الصحية',
                                        'السعر المعروض قبل الضريبة (0% تتحملها الدولة للمواطن على الخدمات الطبية المؤهلة / 15% للمقيمين وللخدمات غير الطبية)',
                                      ],
                                    );
                                  });
                                  Navigator.pop(sheetCtx);
                                },
                              );
                            },
                          ),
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
  void dispose() {
    if (!_bookingCompleted && _currentStep >= 1) {
      _captureAbandonedAppLead();
    }
    _notesController.dispose();
    _insurancePolicyController.dispose();
    _promoCodeController.dispose();
    _splCodeController.dispose();
    super.dispose();
  }

  String _odooServiceCategory(HomeCareCategory cat) {
    if (_selectedOdooCategoryOverride != null &&
        _selectedOdooCategoryOverride!.isNotEmpty) {
      return _selectedOdooCategoryOverride!;
    }
    switch (cat) {
      case HomeCareCategory.physiotherapy:
        return 'physio';
      case HomeCareCategory.elderlyCare:
        return 'caregiver';
      case HomeCareCategory.labSampling:
        return 'lab';
      case HomeCareCategory.postSurgical:
      case HomeCareCategory.nursing:
        return 'nursing';
    }
  }

  void _captureAbandonedAppLead() {
    if (_isGuest) return;
    final body = {
      'patient_name': widget.patientName,
      'phone': widget.patientPhone,
      'service_category': _odooServiceCategory(_selectedService.category),
      'source_channel': 'app_abandoned',
      'is_abandoned_app_lead': true,
      'promo_code': _promoCodeController.text.trim(),
      'estimated_value': _totalAmount,
      'notes': 'عميل بدأ طلب ${_selectedService.title} في خطوة ${_currentStep + 1} ولم يكمل الدفع.',
    };
    _apiClient
        .postJson(
          ApiEndpoints.homeCareLeadsCapture,
          body: body,
          timeout: const Duration(seconds: 3),
        )
        .catchError((Object e) {
          AppLogger.warn('HomeCareBookingScreen', 'Abandoned lead capture skipped', e);
          return <String, dynamic>{};
        });
  }

  double get _surchargeAmount => (_isUrgent ? 75.0 : 0.0) + (_isNightShift ? 50.0 : 0.0);
  double get _discountAmount => (_selectedService.price + _surchargeAmount) * _promoDiscountRate;
  double get _taxableBase => (_selectedService.price + _surchargeAmount - _discountAmount).clamp(0.0, double.infinity);
  double get _vatAmount => _idType == 'citizen' ? 0.0 : _taxableBase * 0.15;
  double get _totalAmount => _taxableBase + _vatAmount;

  void _applyPromoCode() {
    final code = _promoCodeController.text.trim().toUpperCase();
    setState(() {
      if (code == 'ENAYA15') {
        _promoDiscountRate = 0.15;
        _promoFeedback = 'تم تطبيق خصم 15% بنجاح';
      } else if (code == 'HOME10') {
        _promoDiscountRate = 0.10;
        _promoFeedback = 'تم تطبيق خصم 10% بنجاح';
      } else if (code.isEmpty) {
        _promoDiscountRate = 0.0;
        _promoFeedback = null;
      } else {
        _promoDiscountRate = 0.0;
        _promoFeedback = 'كود الخصم غير صالح';
      }
    });
  }

  String _paymentLabel(String code) {
    switch (code) {
      case 'pos_on_arrival':
        return 'بطاقة (فيزا/مدى) أو كاش قبل بدء الخدمة';
      case 'family_wallet':
        return 'محفظة العائلة المشتركة';
      case 'apple_pay':
      default:
        return 'دفع إلكتروني (فيزا / مدى / Apple Pay)';
    }
  }

  Future<void> _submitBooking() async {
    if (_isGuest) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('يرجى تسجيل الدخول برقم الجوال لإتمام الحجز.'),
          backgroundColor: AppColors.errorRed,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    final address = _selectedAddress;
    if (address == null) {
      setState(() => _currentStep = 1);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('يرجى تحديد موقع المنزل أو إضافة عنوان تفصيلي أولاً.'),
          backgroundColor: AppColors.warningAmber,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    setState(() => _isSubmitting = true);

    try {
      final body = {
        'patient_id': widget.patientId,
        'patient_name': widget.patientName,
        'phone': widget.patientPhone,
        'patient_phone': widget.patientPhone,
        'patient_mrn': widget.patientMrn,
        'beneficiary_name': _selectedBeneficiary.name,
        'beneficiary_relationship': _selectedBeneficiary.relationship,
        'service_id': _selectedService.id,
        'service_category': _odooServiceCategory(_selectedService.category),
        'service_title': _selectedService.title,
        'price': _taxableBase,
        'total_amount': _totalAmount,
        'city': _selectedCity,
        'is_urgent': _isUrgent,
        'is_night_shift': _isNightShift,
        'is_recurring': _isRecurring,
        'promo_code': _promoCodeController.text.trim(),
        'address_title': address.title,
        'address_notes': address.fullAddress,
        'address_full': address.fullAddress,
        'district': address.district,
        'latitude': address.latitude,
        'longitude': address.longitude,
        'national_short_code': _splCodeController.text.trim().isNotEmpty
            ? _splCodeController.text.trim().toUpperCase()
            : (address.nationalAddressShortCode ?? ''),
        'id_type': _idType,
        'no_camera_privacy': _noCameraPrivacy,
        'gender_preference': _selectedGender == 'male' || _selectedGender == 'female' ? _selectedGender : 'any',
        'idempotency_key': '${widget.patientId}-${_selectedService.id}-${DateTime.now().millisecondsSinceEpoch ~/ 30000}',
        'appointment_date': _selectedDate.toIso8601String(),
        'time_slot': _selectedTimeSlot,
        'staff_gender_preference': _selectedGender,
        'payment_method': _paymentMethod,
        'clinical_notes': _notesController.text.trim(),
      };

      // Send to standalone Home Care Odoo API via unified ApiClient
      final decoded = await _apiClient.postJson(
        ApiEndpoints.homeCareBookings,
        body: body,
        timeout: const Duration(seconds: 6),
      );

      String? serverVisitNumber;
      final rawVisitNum = (decoded['visit_number'] ?? decoded['name'] ?? '').toString();
      if (rawVisitNum.isNotEmpty) {
        serverVisitNumber = rawVisitNum;
      }

      if (_isRecurring) {
        try {
          await _apiClient.postJson(
            ApiEndpoints.homeCareRecurringVisits,
            body: {'weeks': 4, 'interval_days': 2},
            timeout: const Duration(seconds: 4),
          );
        } catch (e) {
          AppLogger.warn('HomeCareBookingScreen', 'Recurring visits request failed', e);
        }
      }

      // Persist returning-customer preferences for faster next booking
      await BookingPreferencesStore.save(
        cityKey: _selectedCity,
        idType: _idType,
        address: address.fullAddress,
        paymentMethod: _paymentMethod,
      );

      _bookingCompleted = true;
      if (!mounted) return;

      _showSuccessDialog(visitNumberOverride: serverVisitNumber);
    } on ApiException catch (e) {
      AppLogger.warn('HomeCareBookingScreen', 'Booking API error', e);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.message),
          backgroundColor: AppColors.errorRed,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      AppLogger.warn('HomeCareBookingScreen', 'Booking unexpected error', e);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تعذر تأكيد الحجز — تحقق من اتصال الإنترنت وأعد المحاولة.'),
          backgroundColor: AppColors.errorRed,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  void _showSuccessDialog({String? visitNumberOverride}) {
    HapticFeedback.mediumImpact();
    final visitNumber = visitNumberOverride ??
        'HC-${DateTime.now().year}-${(1000 + (DateTime.now().millisecondsSinceEpoch % 9000))}';
    final addr = _selectedAddress;
    final visit = HomeCareVisitModel(
      id: DateTime.now().millisecondsSinceEpoch % 100000,
      visitNumber: visitNumber,
      serviceTitle: _selectedService.title,
      serviceCategory: 'رعاية صحية منزلية',
      patientName: _selectedBeneficiary.name,
      patientPhone: widget.patientPhone,
      patientMrn: widget.patientMrn,
      patientAge: _selectedBeneficiary.age,
      patientGender: _selectedBeneficiary.gender,
      addressDistrict: addr?.district ?? '',
      addressStreet: addr?.fullAddress ?? '',
      nationalShortCode: addr?.nationalAddressShortCode ?? '',
      latitude: addr?.latitude ?? 24.7136,
      longitude: addr?.longitude ?? 46.6753,
      status: HomeCareVisitStatus.enRoute,
      scheduledTime: _selectedDate,
      timeSlot: _selectedTimeSlot,
      nurseName: _selectedGender == 'female' ? 'سارة الشمري (أخصائية تمريض)' : 'محمد العتيبي (أخصائي تمريض)',
      doctorName: 'د. خالد المنصور (طبيب رعاية منزلية)',
      driverName: 'عبدالله السبيعي (فريق التوصيل الميداني)',
      clinicalNotes: _notesController.text.trim(),
      vitals: const HomeCareVitals(),
    );

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      isDismissible: false,
      enableDrag: false,
      builder: (ctx) => Container(
        padding: EdgeInsetsDirectional.only(
          top: AppSpacing.lg,
          start: AppSpacing.lg,
          end: AppSpacing.lg,
          bottom: MediaQuery.of(context).viewInsets.bottom + AppSpacing.xl,
        ),
        decoration: BoxDecoration(
          color: AppColors.getSurface(context),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.getBorder(context),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.accentEmerald.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: SizedBox(
                  width: 64,
                  height: 64,
                  child: Lottie.asset(
                    'assets/lottie/success_check.json',
                    repeat: false,
                    errorBuilder: (_, _, _) => const Icon(
                      Icons.check_circle_rounded,
                      color: AppColors.accentEmerald,
                      size: 48,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                decoration: BoxDecoration(
                  color: AppColors.primaryTeal.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'رقم الحجز: $visitNumber',
                  style: const TextStyle(
                    fontFamily: AppTypography.headingFont,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryTeal,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'تم تأكيد حجز الزيارة المنزلية بنجاح!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: AppTypography.headingFont,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.getHeading(context),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'تم تسجيل طلبك وجدولته في نظام عناية للرعاية المنزلية الطبي. يمكنك الآن متابعة وصول الفريق الطبي مباشرة.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: AppTypography.bodyFont,
                  fontSize: 12,
                  color: AppColors.getTextSecondary(context),
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.accentEmerald.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.accentEmerald.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: AppColors.accentEmerald,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'الحالة: تم إسناد الزيارة للكادر التمريضي وجاري التحرك',
                        style: TextStyle(
                          fontFamily: AppTypography.bodyFont,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppColors.accentEmerald,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.getPrimaryLight(context),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.primaryTeal.withValues(alpha: 0.15)),
                ),
                child: Column(
                  children: [
                    _dialogRow('الخدمة المطلوبة:', _selectedService.title),
                    const Divider(height: 14),
                    _dialogRow('المستفيد:', '${_selectedBeneficiary.name} (${_selectedBeneficiary.relationshipLabel})'),
                    const Divider(height: 14),
                    _dialogRow('الموعد:', _selectedDateLabel),
                    const Divider(height: 14),
                    _dialogRow('موقع الزيارة:', addr != null ? '${addr.title} - ${addr.district}' : 'غير محدد'),
                    const Divider(height: 14),
                    _dialogRow(
                      'وسيلة السداد:',
                      _paymentLabel(_paymentMethod),
                    ),
                    const Divider(height: 14),
                    _dialogRow(
                      'الإجمالي:',
                      _paymentMethod == 'insurance'
                          ? '0.00 ر.س (مغطى ضمن باقة الاشتراك)'
                          : '${_totalAmount.toStringAsFixed(2)} ر.س',
                      isBoldHighlight: true,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryTeal,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 2,
                  ),
                  icon: const Icon(Icons.navigation_rounded, size: 20),
                  label: const Text(
                    'تتبع الكادر الميداني مباشرة على الخريطة',
                    style: TextStyle(
                      fontFamily: AppTypography.headingFont,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  onPressed: () {
                    Navigator.pop(ctx);
                    PatientFieldTrackingDialog.show(context, visit);
                  },
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.accentEmerald,
                    side: BorderSide(color: AppColors.accentEmerald.withValues(alpha: 0.45)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  icon: const Icon(Icons.share_rounded, size: 18),
                  label: const Text(
                    'مشاركة تفاصيل الموعد مع العائلة (واتساب)',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                  ),
                  onPressed: () async {
                    HapticFeedback.selectionClick();
                    final msg = [
                      'تم حجز زيارة رعاية منزلية من عناية للرعاية المنزلية:',
                      '• رقم الحجز: $visitNumber',
                      '• الخدمة: ${_selectedService.title}',
                      '• المستفيد: ${_selectedBeneficiary.name}',
                      '• الموعد: $_selectedDateLabel',
                      '• العنوان: ${addr != null ? '${addr.title} - ${addr.district}' : 'غير محدد'}',
                    ].join('\n');
                    final uri = Uri.parse('https://wa.me/?text=${Uri.encodeComponent(msg)}');
                    try {
                      await launchUrl(uri, mode: LaunchMode.externalApplication);
                    } catch (e) {
                      AppLogger.warn('HomeCareBookingScreen', 'WhatsApp share unavailable', e);
                    }
                  },
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: AppColors.getBorder(context)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () {
                    Navigator.pop(ctx);
                    Navigator.pop(context); // back to dashboard
                  },
                  child: Text(
                    'العودة للرئيسية',
                    style: TextStyle(
                      fontFamily: AppTypography.bodyFont,
                      fontWeight: FontWeight.bold,
                      color: AppColors.getTextSecondary(context),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAddFamilyMemberDialog() {
    final nameCtrl = TextEditingController();
    final ageCtrl = TextEditingController();
    String selectedRel = 'child';
    String selectedGender = 'male';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.getPrimaryLight(context),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.person_add_alt_1_rounded, color: AppColors.primaryTeal, size: 20),
              ),
              const SizedBox(width: 8),
              const Text(
                'إضافة فرد عائلة جديد',
                style: TextStyle(
                  fontFamily: AppTypography.headingFont,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: InputDecoration(
                    labelText: 'الاسم ثلاثي',
                    hintText: 'مثال: ناصر فهد الدوسري',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: DropdownButtonFormField<String>(
                        initialValue: selectedRel,
                        decoration: InputDecoration(
                          labelText: 'صلة القرابة',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                        ),
                        items: const [
                          DropdownMenuItem(value: 'child', child: Text('ابن / ابنة', style: TextStyle(fontSize: 13))),
                          DropdownMenuItem(value: 'spouse', child: Text('زوج / زوجة', style: TextStyle(fontSize: 13))),
                          DropdownMenuItem(value: 'sibling', child: Text('أخ / أخت', style: TextStyle(fontSize: 13))),
                          DropdownMenuItem(value: 'other', child: Text('قريب آخر', style: TextStyle(fontSize: 13))),
                        ],
                        onChanged: (val) {
                          if (val != null) setDialogState(() => selectedRel = val);
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 1,
                      child: TextField(
                        controller: ageCtrl,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: 'العمر',
                          hintText: '30',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Text('الجنس:', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                    const SizedBox(width: 12),
                    ChoiceChip(
                      label: const Text('ذكر'),
                      selected: selectedGender == 'male',
                      onSelected: (val) => setDialogState(() => selectedGender = 'male'),
                    ),
                    const SizedBox(width: 8),
                    ChoiceChip(
                      label: const Text('أنثى'),
                      selected: selectedGender == 'female',
                      onSelected: (val) => setDialogState(() => selectedGender = 'female'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryTeal,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              onPressed: () {
                final name = nameCtrl.text.trim();
                final age = int.tryParse(ageCtrl.text.trim()) ?? 25;
                if (name.isNotEmpty) {
                  final relLabels = {
                    'child': 'ابن/ابنة',
                    'spouse': 'الزوج/الزوجة',
                    'sibling': 'الأخ/الأخت',
                    'other': 'قريب',
                  };
                  final newMember = FamilyMember(
                    id: 'mem_${DateTime.now().millisecondsSinceEpoch}',
                    name: name,
                    relationship: selectedRel,
                    relationshipLabel: relLabels[selectedRel] ?? 'قريب',
                    age: age,
                    gender: selectedGender,
                  );
                  setState(() {
                    _familyMembers.add(newMember);
                    _selectedBeneficiary = newMember;
                  });
                  Navigator.pop(ctx);
                }
              },
              child: const Text('إضافة وتحديد'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _dialogRow(String label, String value, {bool isBoldHighlight = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontFamily: AppTypography.bodyFont,
            fontSize: 12,
            fontWeight: isBoldHighlight ? FontWeight.bold : FontWeight.w500,
            color: AppColors.getTextSecondary(context),
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: TextStyle(
              fontFamily: isBoldHighlight ? AppTypography.headingFont : AppTypography.bodyFont,
              fontSize: isBoldHighlight ? 14 : 12.5,
              fontWeight: FontWeight.bold,
              color: isBoldHighlight ? AppColors.primaryTeal : AppColors.getTextPrimary(context),
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final headingColor = AppColors.getHeading(context);
    final cardBg = AppColors.getSurface(context);

    return Scaffold(
      backgroundColor: AppColors.getBackground(context),
      appBar: AppBar(
        title: const Text('طلب رعاية صحية منزلية', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        elevation: 0,
      ),
      body: Column(
        children: [
          _buildWizardStepBar(context),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_currentStep == 0) ...[
            // 1. Service Card — compact confirmation header when pre-selected from Home/Catalog
            if (widget.initialService != null) ...[
              EnayaCard(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.getPrimaryLight(context),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(_selectedService.icon, color: AppColors.primaryTeal, size: 22),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _selectedService.title,
                            style: TextStyle(
                              fontFamily: AppTypography.headingFont,
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: headingColor,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${_selectedService.price > 0 ? '${_selectedService.price.toStringAsFixed(0)} ر.س' : 'مجاناً'} • ${_selectedService.durationText}',
                            style: TextStyle(
                              fontFamily: AppTypography.bodyFont,
                              fontSize: 12,
                              color: AppColors.getTextSecondary(context),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (_liveCatalog.isNotEmpty)
                      TextButton(
                        onPressed: _openLiveCatalogPicker,
                        child: const Text(
                          'تغيير',
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                        ),
                      ),
                  ],
                ),
              ),
            ] else ...[
              _buildSectionHeader(
                stepNumber: 1,
                title: 'الخدمة الطبية المطلوبة:',
                icon: Icons.medical_services_rounded,
              ),
              EnayaCard(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.getPrimaryLight(context),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(_selectedService.icon, color: AppColors.primaryTeal, size: 24),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _selectedService.title,
                                style: TextStyle(
                                  fontFamily: AppTypography.headingFont,
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  color: headingColor,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'المدة التقريبية: ${_selectedService.durationText}',
                                style: TextStyle(
                                  fontFamily: AppTypography.bodyFont,
                                  fontSize: 12,
                                  color: AppColors.getTextSecondary(context),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '${_selectedService.price.toStringAsFixed(0)} ر.س',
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
                    const SizedBox(height: 10),
                    Text(
                      _selectedService.description,
                      style: TextStyle(
                        fontFamily: AppTypography.bodyFont,
                        fontSize: 12,
                        color: AppColors.getTextPrimary(context),
                      ),
                    ),
                    const Divider(height: 20),
                    ..._selectedService.includedFeatures.map((feat) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Padding(
                              padding: EdgeInsets.only(top: 2),
                              child: Icon(Icons.check_circle_rounded,
                                  size: 14, color: AppColors.accentEmerald),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                feat,
                                style: const TextStyle(
                                  fontFamily: AppTypography.bodyFont,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),

              if (_liveCatalog.isNotEmpty || _loadingCatalog) ...[
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: _liveCatalog.isEmpty ? null : _openLiveCatalogPicker,
                  icon: _loadingCatalog
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.list_alt_rounded, size: 18),
                  label: Text(
                    _liveCatalog.isNotEmpty
                        ? 'تغيير الخدمة من الكتالوج المفعّل (${_liveCatalog.length} خدمة)'
                        : 'جاري تحميل كتالوج الخدمات المفعّلة...',
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primaryTeal,
                    side: const BorderSide(color: AppColors.primaryTeal),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
                  ),
                ),
              ],
            ],

            if (_selectedService.category == HomeCareCategory.physiotherapy) ...[
              const SizedBox(height: 10),
              InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => HomeCareCatalogScreen(
                        patientId: widget.patientId,
                        patientName: widget.patientName,
                        patientPhone: widget.patientPhone,
                        patientMrn: widget.patientMrn,
                        initialTab: 1,
                        familyMembers: _familyMembers,
                      ),
                    ),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.accentEmerald.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.accentEmerald.withValues(alpha: 0.25),
                    ),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.local_offer_outlined, size: 18, color: AppColors.accentEmerald),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'وفّر حتى 25% مع باقة 6 جلسات علاج طبيعي',
                          style: TextStyle(
                            fontFamily: AppTypography.bodyFont,
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: AppColors.accentEmerald,
                          ),
                        ),
                      ),
                      Text(
                        'الباقات',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppColors.accentEmerald,
                        ),
                      ),
                      SizedBox(width: 2),
                      Icon(Icons.chevron_left_rounded, size: 18, color: AppColors.accentEmerald),
                    ],
                  ),
                ),
              ),
            ],

            const SizedBox(height: AppSpacing.lg),

            // 2. Beneficiary (من يحتاج الرعاية؟)
            _buildSectionHeader(
              stepNumber: 2,
              title: 'من يحتاج الرعاية الطبية؟ (الملف العائلي):',
              icon: Icons.people_alt_rounded,
            ),
            SizedBox(
              height: 88,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _familyMembers.length + 1,
                separatorBuilder: (context, index) => const SizedBox(width: 8),
                itemBuilder: (context, idx) {
                  if (idx == _familyMembers.length) {
                    return InkWell(
                      onTap: _showAddFamilyMemberDialog,
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        width: 140,
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        decoration: BoxDecoration(
                          color: cardBg,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.primaryTeal.withValues(alpha: 0.5),
                            width: 1,
                          ),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.person_add_alt_1_rounded, size: 20, color: AppColors.primaryTeal),
                            SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                'إضافة فرد عائلة',
                                style: TextStyle(
                                  fontFamily: AppTypography.headingFont,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primaryTeal,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }
                  final member = _familyMembers[idx];
                  final isSelected = _selectedBeneficiary.id == member.id;
                  return InkWell(
                    onTap: () => setState(() => _selectedBeneficiary = member),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      width: 150,
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.getPrimaryLight(context) : cardBg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected ? AppColors.primaryTeal : AppColors.getBorder(context),
                          width: isSelected ? 1.5 : 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            member.relationship == 'self'
                                ? Icons.person_rounded
                                : (member.gender == 'female'
                                    ? Icons.elderly_woman_rounded
                                    : Icons.elderly_rounded),
                            color: isSelected
                                ? AppColors.primaryTeal
                                : AppColors.getTextSecondary(context),
                            size: 22,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: AlignmentDirectional.centerStart,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    member.name,
                                    style: TextStyle(
                                      fontFamily: AppTypography.headingFont,
                                      fontSize: 12,
                                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                                      color: isSelected
                                          ? AppColors.primaryTeal
                                          : AppColors.getTextPrimary(context),
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Text(
                                    'العمر: ${member.age} سنة',
                                    style: TextStyle(
                                      fontFamily: AppTypography.bodyFont,
                                      fontSize: 12,
                                      color: AppColors.getTextSecondary(context),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: AppSpacing.lg),
                  ],
                  if (_currentStep == 1) ...[

            // 3. Location & Address Selection
            _buildSectionHeader(
              stepNumber: 3,
              title: 'موقع المنزل (العناوين المحفوظة):',
              icon: Icons.location_on_rounded,
            ),
            if (_addresses.isEmpty)
              Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.getBorder(context)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.location_searching_rounded, size: 22, color: AppColors.getPrimary(context)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'لا يوجد عنوان محفوظ بعد — حدّد موقع المنزل من الخريطة أو أضف عنواناً تفصيلياً.',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.getTextSecondary(context),
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ..._addresses.map((addr) {
              final isSelected = _selectedAddress?.id == addr.id;
              return Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: InkWell(
                  onTap: () => setState(() => _selectedAddress = addr),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.getPrimaryLight(context) : cardBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected ? AppColors.primaryTeal : AppColors.getBorder(context),
                        width: isSelected ? 1.5 : 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.location_on_rounded,
                          color: isSelected ? AppColors.primaryTeal : AppColors.getTextSecondary(context),
                          size: 24,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Wrap(
                                crossAxisAlignment: WrapCrossAlignment.center,
                                spacing: 6,
                                runSpacing: 4,
                                children: [
                                  Text(
                                    addr.title,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                      color: isSelected ? AppColors.primaryTeal : headingColor,
                                    ),
                                  ),
                                  if (addr.nationalAddressShortCode != null) ...[
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                                      decoration: BoxDecoration(
                                        color: AppColors.primaryTeal.withValues(alpha: 0.1),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        addr.nationalAddressShortCode!,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.primaryTeal,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              const SizedBox(height: 3),
                              Text(
                                addr.fullAddress,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.getTextSecondary(context),
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          _selectedAddress?.id == addr.id
                              ? Icons.radio_button_checked_rounded
                              : Icons.radio_button_off_rounded,
                          color: _selectedAddress?.id == addr.id
                              ? AppColors.primaryTeal
                              : AppColors.getTextSecondary(context),
                          size: 22,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      final picked = await LocationMapDialog.show(context);
                      if (picked != null) {
                        final newAddr = HomeCareAddress(
                          id: 'ADDR-${DateTime.now().millisecondsSinceEpoch}',
                          title: 'موقع من الخريطة',
                          district: picked.address.split('-').first.trim(),
                          street: picked.address,
                          buildingNumber: 'موقع محدد',
                          fullAddress: picked.address,
                          latitude: picked.location.latitude,
                          longitude: picked.location.longitude,
                          isDefault: false,
                        );
                        setState(() {
                          _addresses.add(newAddr);
                          _selectedAddress = newAddr;
                        });
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('تم تحديد العنوان من الخريطة: ${picked.address}'),
                              backgroundColor: AppColors.primaryTeal,
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        }
                      }
                    },
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: AppColors.primaryTeal.withValues(alpha: 0.6)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    icon: const Icon(Icons.map_rounded, size: 18, color: AppColors.primaryTeal),
                    label: const FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        'خريطة Google Maps',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primaryTeal,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      final newAddr = await LocationPickerSheet.show(context);
                      if (newAddr != null) {
                        setState(() {
                          _addresses.add(newAddr);
                          _selectedAddress = newAddr;
                        });
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('تمت إضافة العنوان "${newAddr.title}" وتحديده بنجاح'),
                              backgroundColor: AppColors.primaryTeal,
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        }
                      }
                    },
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: AppColors.primaryTeal.withValues(alpha: 0.6)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    icon: const Icon(Icons.add_location_alt_rounded, size: 18, color: AppColors.primaryTeal),
                    label: const FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        'إضافة عنوان تفصيلي',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primaryTeal,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: AppSpacing.md),

            // Saudi SPL National Address & Home Privacy Governance
            TextField(
              controller: _splCodeController,
              textCapitalization: TextCapitalization.characters,
              decoration: InputDecoration(
                labelText: 'العنوان الوطني المختصر (SPL - مثال: RRRD2929)',
                prefixIcon: const Icon(Icons.pin_drop_outlined, color: AppColors.primaryTeal),
                filled: true,
                fillColor: AppColors.getSurface(context),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: AppColors.getBorder(context)),
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              ),
            ),
            const SizedBox(height: 8),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              activeTrackColor: AppColors.primaryTeal,
              title: const Text(
                'منع التصوير داخل المنزل',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
              ),
              value: _noCameraPrivacy,
              onChanged: (val) => setState(() => _noCameraPrivacy = val),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                ChoiceChip(
                  label: const Text('الرياض', style: TextStyle(fontSize: 12)),
                  selected: _selectedCity == 'riyadh',
                  selectedColor: AppColors.primaryTeal.withValues(alpha: 0.2),
                  onSelected: (_) => setState(() => _selectedCity = 'riyadh'),
                ),
                ChoiceChip(
                  label: const Text('جدة', style: TextStyle(fontSize: 12)),
                  selected: _selectedCity == 'jeddah',
                  selectedColor: AppColors.primaryTeal.withValues(alpha: 0.2),
                  onSelected: (_) => setState(() => _selectedCity = 'jeddah'),
                ),
                ChoiceChip(
                  label: const Text('الشرقية', style: TextStyle(fontSize: 12)),
                  selected: _selectedCity == 'eastern',
                  selectedColor: AppColors.primaryTeal.withValues(alpha: 0.2),
                  onSelected: (_) => setState(() => _selectedCity = 'eastern'),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'ساعات العمل: 08:00 ص – 10:00 م • الحد الأدنى للحجز المسبق ساعتان • يُمنع تعارض المواعيد لنفس المريض.',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.getTextSecondary(context),
                height: 1.4,
              ),
            ),
            const SizedBox(height: 8),
            Material(
              color: cardBg,
              clipBehavior: Clip.antiAlias,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: AppColors.getBorder(context)),
              ),
              child: Theme(
                data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                child: ExpansionTile(
                  tilePadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                  childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                  leading: const Icon(Icons.tune_rounded, size: 18, color: AppColors.primaryTeal),
                  title: Text(
                    'خيارات إضافية (اختياري)',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: headingColor,
                    ),
                  ),
                  subtitle: Text(
                    (_isUrgent || _isNightShift || _isRecurring)
                        ? [
                            if (_isUrgent) 'زيارة عاجلة',
                            if (_isNightShift) 'وردية ليلية',
                            if (_isRecurring) 'جدولة متكررة',
                          ].join(' • ')
                        : 'زيارة عاجلة، وردية ليلية، أو جدولة شهرية متكررة',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.getTextSecondary(context),
                    ),
                  ),
                  children: [
                    SwitchListTile.adaptive(
                      contentPadding: EdgeInsets.zero,
                      activeTrackColor: AppColors.primaryTeal,
                      title: const Text(
                        'زيارة عاجلة خلال ساعتين (+75 ر.س)',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                      ),
                      value: _isUrgent,
                      onChanged: (val) => setState(() => _isUrgent = val),
                    ),
                    SwitchListTile.adaptive(
                      contentPadding: EdgeInsets.zero,
                      activeTrackColor: AppColors.primaryTeal,
                      title: const Text(
                        'وردية ليلية بعد 10 مساءً (+50 ر.س)',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                      ),
                      value: _isNightShift,
                      onChanged: (val) => setState(() => _isNightShift = val),
                    ),
                    SwitchListTile.adaptive(
                      contentPadding: EdgeInsets.zero,
                      activeTrackColor: AppColors.accentEmerald,
                      title: const Text(
                        'جدولة متكررة ذكية (تثبيت نفس الممارس لمدة شهر)',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                      ),
                      value: _isRecurring,
                      onChanged: (val) => setState(() => _isRecurring = val),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: AppSpacing.lg),

            // 4. Schedule & Staff Preference Card
            _buildSectionHeader(
              stepNumber: 4,
              title: 'الموعد وتفضيل الكادر الطبي:',
              icon: Icons.calendar_month_rounded,
            ),
            InkWell(
              onTap: () async {
                final result = await HomeCareDatetimeSheet.show(
                  context,
                  initialDate: _selectedDate,
                  initialTimeSlot: _selectedTimeSlot,
                  initialGender: _selectedGender,
                );
                if (result != null) {
                  setState(() {
                    _selectedDate = result.date;
                    _selectedDateLabel = '${result.dateLabel} - ${result.timeSlot}';
                    _selectedTimeSlot = result.timeSlot;
                    _selectedGender = result.genderPreference;
                    _selectedGenderLabel = result.genderPreferenceLabel;
                  });
                }
              },
              borderRadius: BorderRadius.circular(12),
              child: EnayaCard(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.getPrimaryLight(context),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.calendar_month_rounded,
                          color: AppColors.primaryTeal, size: 22),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _selectedDateLabel,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: headingColor,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            'الكادر: $_selectedGenderLabel',
                            style: TextStyle(
                              fontSize: 13,
                              color: AppColors.getTextSecondary(context),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.edit_calendar_rounded,
                        color: AppColors.primaryTeal, size: 20),
                  ],
                ),
              ),
            ),

            const SizedBox(height: AppSpacing.lg),
                  ],
                  if (_currentStep == 2) ...[

            // 5. Clinical Notes (collapsible optional section to keep checkout calm)
            Material(
              color: cardBg,
              clipBehavior: Clip.antiAlias,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: AppColors.getBorder(context)),
              ),
              child: Theme(
                data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                child: ExpansionTile(
                  tilePadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                  childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                  leading: const Icon(Icons.edit_note_rounded, size: 20, color: AppColors.primaryTeal),
                  title: Text(
                    'ملاحظات طبية للكادر (اختياري)',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: headingColor,
                    ),
                  ),
                  subtitle: Text(
                    _notesController.text.trim().isNotEmpty
                        ? _notesController.text.trim()
                        : 'أعراض، مواعيد أدوية، أو تعليمات خاصة للزيارة',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.getTextSecondary(context),
                    ),
                  ),
                  children: [
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          _buildQuickSymptomChip(Icons.healing_rounded, 'تغيير ضماد جراحي'),
                          _buildQuickSymptomChip(Icons.monitor_heart_rounded, 'قياس سكر وضغط'),
                          _buildQuickSymptomChip(Icons.bloodtype_rounded, 'سحب عينات دم'),
                          _buildQuickSymptomChip(Icons.accessibility_new_rounded, 'علاج طبيعي وتأهيل'),
                          _buildQuickSymptomChip(Icons.medication_rounded, 'حقن ومحاليل وريدية'),
                          _buildQuickSymptomChip(Icons.water_drop_rounded, 'قسطرة وتغذية أنبوبية'),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _notesController,
                      maxLines: 2,
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        hintText: 'أو اكتب هنا أي تفاصيل أو مواعيد أدوية أو توصيات خاصة...',
                        hintStyle: TextStyle(fontSize: 12, color: AppColors.getTextSecondary(context)),
                        filled: true,
                        fillColor: AppColors.getBackground(context),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: AppColors.getBorder(context)),
                        ),
                        contentPadding: const EdgeInsets.all(12),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: AppSpacing.md),

            // 6. Payment Selection
            _buildSectionHeader(
              stepNumber: 6,
              title: 'وسيلة الدفع (قبل بدء الخدمة):',
              icon: Icons.payments_rounded,
            ),
            Row(
              children: [
                Expanded(
                  child: _buildPaymentOption(
                    code: 'pos_on_arrival',
                    title: 'فيزا / مدى / كاش',
                    icon: Icons.point_of_sale_rounded,
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: _buildPaymentOption(
                    code: 'family_wallet',
                    title: 'محفظة العائلة',
                    icon: Icons.account_balance_wallet_rounded,
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: _buildPaymentOption(
                    code: 'apple_pay',
                    title: 'Apple Pay / مدى',
                    icon: Icons.credit_card_rounded,
                  ),
                ),
              ],
            ),

            if (_paymentMethod == 'family_wallet') ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.primaryTeal.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.primaryTeal.withValues(alpha: 0.2)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.account_balance_wallet_rounded, color: AppColors.primaryTeal, size: 18),
                        SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'الدفع عبر محفظة العائلة المشتركة:',
                            style: TextStyle(
                              fontFamily: AppTypography.headingFont,
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primaryTeal,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'يُخصم مبلغ الزيارة تلقائياً من رصيد الأبناء المشترك مع إرسال ملخص الزيارة والفاتورة الضريبية للجميع.',
                      style: TextStyle(
                        fontFamily: AppTypography.bodyFont,
                        fontSize: 12,
                        color: AppColors.getTextSecondary(context),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: AppSpacing.md),

            // Saudi Citizen (0%) vs Resident/Visitor (15%) VAT Rule
            Text(
              'تصنيف الهوية (تطبيق الضريبة السعودية):',
              style: TextStyle(
                fontFamily: AppTypography.headingFont,
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: AppColors.getHeading(context),
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                ChoiceChip(
                  label: const Text('مواطن سعودي (0% طبية مؤهلة)'),
                  selected: _idType == 'citizen',
                  onSelected: (_) => setState(() => _idType = 'citizen'),
                ),
                ChoiceChip(
                  label: const Text('مقيم (15% ضريبة)'),
                  selected: _idType == 'resident',
                  onSelected: (_) => setState(() => _idType = 'resident'),
                ),
                ChoiceChip(
                  label: const Text('زائر / معتمر (15% ضريبة)'),
                  selected: _idType == 'visitor',
                  onSelected: (_) => setState(() => _idType = 'visitor'),
                ),
              ],
            ),

            const SizedBox(height: AppSpacing.md),

            // Promo Code / Campaign Attribution
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _promoCodeController,
                    textCapitalization: TextCapitalization.characters,
                    decoration: InputDecoration(
                      labelText: 'كود الخصم / الحملة (مثال: ENAYA15)',
                      prefixIcon: const Icon(Icons.local_offer_outlined, color: AppColors.primaryTeal),
                      filled: true,
                      fillColor: AppColors.getSurface(context),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: AppColors.getBorder(context)),
                      ),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryTeal,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    minimumSize: const Size(74, 48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: _applyPromoCode,
                  child: const Text('تطبيق', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                ),
              ],
            ),
            if (_promoFeedback != null) ...[
              const SizedBox(height: 6),
              Text(
                _promoFeedback!,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: _promoDiscountRate > 0 ? AppColors.successGreen : AppColors.errorRed,
                ),
              ),
            ],

            const SizedBox(height: AppSpacing.lg),

            // Invoice Summary Box
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.getPrimaryLight(context),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.primaryTeal.withValues(alpha: 0.3)),
              ),
              child: Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      runSpacing: 4,
                      children: [
                        Text(
                          'سعر الخدمة:',
                          style: TextStyle(
                            fontFamily: AppTypography.bodyFont,
                            fontSize: 13,
                            color: AppColors.getTextPrimary(context),
                          ),
                        ),
                        Text(
                          '${_selectedService.price.toStringAsFixed(2)} ر.س',
                          style: const TextStyle(
                            fontFamily: AppTypography.headingFont,
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (_isUrgent) ...[
                    const SizedBox(height: 6),
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('رسوم الزيارة العاجلة (خلال ساعتين):', style: TextStyle(fontSize: 12)),
                        Text('+75.00 ر.س', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, fontFeatures: [FontFeature.tabularFigures()])),
                      ],
                    ),
                  ],
                  if (_isNightShift) ...[
                    const SizedBox(height: 6),
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('رسوم الوردية الليلية (بعد 10 م):', style: TextStyle(fontSize: 12)),
                        Text('+50.00 ر.س', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, fontFeatures: [FontFeature.tabularFigures()])),
                      ],
                    ),
                  ],
                  if (_promoDiscountRate > 0) ...[
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'خصم الكود (${(_promoDiscountRate * 100).round()}%):',
                          style: const TextStyle(fontSize: 12, color: AppColors.successGreen, fontWeight: FontWeight.w700),
                        ),
                        Text(
                          '-${_discountAmount.toStringAsFixed(2)} ر.س',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.successGreen,
                            fontWeight: FontWeight.bold,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 6),
                  SizedBox(
                    width: double.infinity,
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      runSpacing: 4,
                      children: [
                        Text(
                          _idType == 'citizen'
                              ? 'ضريبة القيمة المضافة (0% تتحملها الدولة للخدمات الطبية المؤهلة):'
                              : 'ضريبة القيمة المضافة (15% للمقيمين وللخدمات غير الطبية):',
                          style: TextStyle(
                            fontFamily: AppTypography.bodyFont,
                            fontSize: 12,
                            color: AppColors.getTextSecondary(context),
                          ),
                        ),
                        Text(
                          '${_vatAmount.toStringAsFixed(2)} ر.س',
                          style: TextStyle(
                            fontFamily: AppTypography.headingFont,
                            fontSize: 12,
                            color: AppColors.getTextSecondary(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (_paymentMethod == 'insurance') ...[
                    const SizedBox(height: 6),
                    SizedBox(
                      width: double.infinity,
                      child: Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        runSpacing: 4,
                        children: [
                          const Text(
                            'مغطى ضمن باقة الاشتراك:',
                            style: TextStyle(
                              fontFamily: AppTypography.bodyFont,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: AppColors.accentEmerald,
                            ),
                          ),
                          Text(
                            '-${_totalAmount.toStringAsFixed(2)} ر.س',
                            style: const TextStyle(
                              fontFamily: AppTypography.headingFont,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: AppColors.accentEmerald,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const Divider(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      runSpacing: 4,
                      children: [
                        Text(
                          'الإجمالي قبل بدء الزيارة:',
                          style: TextStyle(
                            fontFamily: AppTypography.headingFont,
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: AppColors.getHeading(context),
                          ),
                        ),
                        Text(
                          _paymentMethod == 'insurance'
                              ? '0.00 ر.س (مغطى بالكامل)'
                              : '${_totalAmount.toStringAsFixed(2)} ر.س',
                          style: const TextStyle(
                            fontFamily: AppTypography.headingFont,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primaryTeal,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

                  const SizedBox(height: 16),
                  ],
                ],
              ),
            ),
          ),
          _buildWizardBottomBar(context),
        ],
      ),
    );
  }

  Widget _buildWizardStepBar(BuildContext context) {
    const steps = ['الخدمة والمريض', 'الموقع والموعد', 'المراجعة والدفع'];
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.getSurface(context),
        border: Border(bottom: BorderSide(color: AppColors.getBorder(context))),
      ),
      child: Row(
        children: List.generate(steps.length, (index) {
          final isActive = index == _currentStep;
          final isDone = index < _currentStep;
          final color = isActive || isDone
              ? AppColors.getPrimary(context)
              : AppColors.getTextSecondary(context);
          return Expanded(
            child: InkWell(
              onTap: index <= _currentStep ? () => setState(() => _currentStep = index) : null,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircleAvatar(
                        radius: 11,
                        backgroundColor: isActive || isDone
                            ? AppColors.getPrimary(context)
                            : AppColors.getBorder(context),
                        child: isDone
                            ? const Icon(Icons.check, size: 13, color: Colors.white)
                            : Text(
                                '${index + 1}',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: isActive ? Colors.white : AppColors.getTextSecondary(context),
                                ),
                              ),
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          steps[index],
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
                            color: color,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildWizardBottomBar(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(AppSpacing.md, 10, AppSpacing.md, AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.getSurface(context),
          border: Border(top: BorderSide(color: AppColors.getBorder(context))),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_currentStep == 2) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.verified_user_outlined, size: 14, color: AppColors.accentEmerald),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      'كادر مرخّص (SCFHS) • تعديل مجاني قبل 24 ساعة',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: AppColors.getTextSecondary(context),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
            ],
            Row(
              children: [
            if (_currentStep > 0) ...[
              Expanded(
                flex: 1,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () {
                    HapticFeedback.selectionClick();
                    setState(() => _currentStep--);
                  },
                  child: const Text('السابق', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(width: 10),
            ],
            Expanded(
              flex: 2,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryTeal,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: _currentStep < 2
                    ? () {
                        HapticFeedback.selectionClick();
                        setState(() => _currentStep++);
                      }
                    : (_isSubmitting ? null : _submitBooking),
                child: _currentStep < 2
                    ? Text(
                        'التالي (${_totalAmount.toStringAsFixed(0)} ر.س)',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      )
                : (_isSubmitting
                    ? const EnayaInlineSpinner(size: 18, color: Colors.white)
                    : Text(
                        'تأكيد ودفع ${_totalAmount.toStringAsFixed(0)} ر.س',
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                      )),
              ),
            ),
            ],
          ),
        ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader({
    required int stepNumber,
    required String title,
    required IconData icon,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10.0, top: 12.0),
      child: Row(
        children: [
          Container(
            width: 26,
            height: 26,
            decoration: BoxDecoration(
              color: AppColors.primaryTeal.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: AppColors.primaryTeal.withValues(alpha: 0.3),
                width: 1,
              ),
            ),
            alignment: Alignment.center,
            child: Text(
              '$stepNumber',
              style: const TextStyle(
                fontFamily: AppTypography.headingFont,
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: AppColors.primaryTeal,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Icon(icon, size: 18, color: AppColors.primaryTeal),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontFamily: AppTypography.headingFont,
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: AppColors.getHeading(context),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentOption({
    required String code,
    required String title,
    required IconData icon,
    bool isComingSoon = false,
  }) {
    final isSelected = _paymentMethod == code;
    return InkWell(
      onTap: isComingSoon
          ? () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'الدفع الإلكتروني المباشر قيد التفعيل. يمكنك الآن اختيار البطاقة (فيزا/مدى) أو الدفع نقداً قبل بدء الخدمة.',
                  ),
                  behavior: SnackBarBehavior.floating,
                  duration: Duration(seconds: 3),
                ),
              );
            }
          : () => setState(() => _paymentMethod = code),
      borderRadius: BorderRadius.circular(10),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
            decoration: BoxDecoration(
              color: isSelected
                  ? AppColors.getPrimaryLight(context)
                  : AppColors.getSurface(context),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: isSelected ? AppColors.primaryTeal : AppColors.getBorder(context),
                width: isSelected ? 1.5 : 1,
              ),
            ),
            child: Column(
              children: [
                Icon(
                  icon,
                  size: 22,
                  color: isComingSoon
                      ? AppColors.getTextSecondary(context).withValues(alpha: 0.5)
                      : (isSelected ? AppColors.primaryTeal : AppColors.getTextSecondary(context)),
                ),
                const SizedBox(height: 6),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    title,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: AppTypography.headingFont,
                      fontSize: 12,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w700,
                      color: isComingSoon
                          ? AppColors.getTextSecondary(context)
                          : (isSelected ? AppColors.primaryTeal : AppColors.getTextPrimary(context)),
                    ),
                    maxLines: 2,
                  ),
                ),
              ],
            ),
          ),
          if (isComingSoon)
            Positioned(
              top: -6,
              left: 4,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                decoration: BoxDecoration(
                  color: AppColors.primaryTeal,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                ),
                child: const Text(
                  'قريباً',
                  style: TextStyle(
                    fontFamily: AppTypography.headingFont,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildQuickSymptomChip(IconData icon, String label) {
    final isSelected = _notesController.text.contains(label);
    return InkWell(
      onTap: () {
        setState(() {
          final currentText = _notesController.text.trim();
          if (isSelected) {
            final updated = currentText
                .replaceAll(label, '')
                .replaceAll(' -  - ', ' - ')
                .replaceAll(RegExp(r'^\s*[-،,\s]+'), '')
                .replaceAll(RegExp(r'[-،,\s]+$'), '')
                .trim();
            _notesController.text = updated;
          } else {
            if (currentText.isEmpty) {
              _notesController.text = label;
            } else {
              _notesController.text = '$currentText - $label';
            }
          }
        });
      },
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.getPrimaryLight(context)
              : AppColors.getSurface(context),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppColors.primaryTeal : AppColors.getBorder(context),
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 15,
              color: isSelected ? AppColors.primaryTeal : AppColors.getTextSecondary(context),
            ),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                label,
                style: TextStyle(
                  fontFamily: AppTypography.bodyFont,
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  color: isSelected ? AppColors.primaryTeal : AppColors.getTextPrimary(context),
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
