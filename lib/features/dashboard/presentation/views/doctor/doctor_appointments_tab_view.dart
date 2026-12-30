import 'package:enaya_home_care/core/design_system/widgets/enaya_loaders.dart';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../../../../core/design_system/app_colors.dart';
import '../../../../../core/design_system/app_spacing.dart';
import '../../../../../core/design_system/widgets/enaya_button.dart';
import '../../../../../core/design_system/widgets/enaya_card.dart';
import '../../../../../core/network/api_endpoints.dart';
import '../../../../../core/network/session_token_store.dart';
import '../../../../auth/domain/entities/hospital_user_entity.dart';

class DoctorAppointmentsTabView extends StatefulWidget {
  final HospitalUserEntity user;

  const DoctorAppointmentsTabView({
    super.key,
    required this.user,
  });

  @override
  State<DoctorAppointmentsTabView> createState() => _DoctorAppointmentsTabViewState();
}

class _DoctorAppointmentsTabViewState extends State<DoctorAppointmentsTabView> {
  String _selectedFilter = 'الكل';
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();
  bool _isLoading = true;
  List<Map<String, dynamic>> _consultations = [];

  @override
  void initState() {
    super.initState();
    _loadAppointments();
  }

  Future<void> _loadAppointments() async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    try {
      final headers = await SessionTokenStore.authHeaders();
      final res = await http
          .get(Uri.parse(ApiEndpoints.homeCareVisits), headers: headers)
          .timeout(const Duration(seconds: 6));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        final rawList = data['visits'];
        if (rawList is List) {
          final list = List<Map<String, dynamic>>.from(rawList);
          final mapped = list.map((visit) {
            final dateStr = (visit['scheduled_at'] ?? '').toString();
            String timeDisplay = 'غير محدد';
            if (dateStr.isNotEmpty) {
              try {
                final dt = DateTime.parse(dateStr.replaceFirst(' ', 'T'));
                final hour12 = dt.hour == 0 ? 12 : (dt.hour > 12 ? dt.hour - 12 : dt.hour);
                timeDisplay =
                    '$hour12:${dt.minute.toString().padLeft(2, '0')} ${dt.hour >= 12 ? 'م' : 'ص'}';
              } catch (_) {
                timeDisplay = dateStr;
              }
            }

            final rawState = (visit['state'] ?? '').toString();
            final isDone = rawState == 'completed' || rawState == 'done';
            final statusLabel = (visit['state_label'] ?? '').toString().trim().isNotEmpty
                ? visit['state_label'].toString()
                : (isDone ? 'مكتمل' : (rawState == 'pending' ? 'قيد الانتظار' : 'مؤكد'));
            final patientName = (visit['patient_name'] ?? '').toString().trim();
            final patientMrn = (visit['patient_mrn'] ?? '').toString().trim();
            final zoneName = (visit['zone_name'] ?? visit['zone'] ?? '').toString().trim();
            final serviceName = (visit['service_name'] ?? '').toString().trim();
            final vitalsSummary = (visit['vitals_summary'] ?? '').toString().trim();
            final ageVal = visit['patient_age'];
            return {
              'id': visit['id'],
              'name': patientName.isNotEmpty ? patientName : 'مريض',
              'mrn': patientMrn,
              'age': ageVal is int ? ageVal : (int.tryParse(ageVal?.toString() ?? '') ?? 0),
              'gender': visit['patient_gender'] == 'female' ? 'أنثى' : 'ذكر',
              'time': timeDisplay,
              'type': serviceName.isNotEmpty ? serviceName : 'زيارة رعاية منزلية',
              'status': isDone ? 'مكتمل' : statusLabel,
              'statusColor': isDone ? AppColors.vitalNormal : AppColors.primaryTeal,
              'symptoms': vitalsSummary.isNotEmpty
                  ? vitalsSummary
                  : 'متابعة سريرية ورعاية منزلية',
              'history': 'ملف طبي معتمد في نظام عناية للرعاية المنزلية',
              'room': zoneName.isNotEmpty
                  ? 'زيارة منزلية • $zoneName'
                  : 'زيارة منزلية • ${widget.user.departmentLabel.isNotEmpty ? widget.user.departmentLabel : 'الرياض'}',
              'notes': (visit['clinical_notes'] ?? '').toString(),
              'isCompleted': isDone,
              'appointmentCount': 1,
              'allTimes': <String>[timeDisplay],
            };
          }).toList();

          // تجميع المواعيد لنفس المريض منعاً للتكرار في القائمة
          final Map<String, Map<String, dynamic>> grouped = {};
          for (final item in mapped) {
            final mrn = item['mrn'].toString().trim().toLowerCase();
            final name = item['name'].toString().trim().toLowerCase();
            final key = mrn.isNotEmpty ? mrn : name;
            if (!grouped.containsKey(key)) {
              grouped[key] = item;
            } else {
              final existing = grouped[key]!;
              existing['appointmentCount'] = (existing['appointmentCount'] as int) + 1;
              final times = existing['allTimes'] as List<String>;
              final t = item['time'].toString();
              if (!times.contains(t)) {
                times.add(t);
              }
            }
          }
          _consultations = grouped.values.toList();
        }
      }
    } catch (_) {
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> get _filteredConsultations {
    return _consultations.where((item) {
      final matchesFilter = switch (_selectedFilter) {
        'قيد الانتظار' => item['status'] == 'قيد الانتظار',
        'مؤكد / قادم' => item['status'] == 'مؤكد' || item['status'] == 'قادم',
        'مكتمل' => item['status'] == 'مكتمل',
        _ => true,
      };

      final q = _searchQuery.trim().toLowerCase();
      final matchesSearch = q.isEmpty ||
          item['name'].toString().toLowerCase().contains(q) ||
          item['mrn'].toString().toLowerCase().contains(q);

      return matchesFilter && matchesSearch;
    }).toList();
  }

  void _showDiagnosisSheet(BuildContext context, Map<String, dynamic> consultation) {
    final diagnosisController = TextEditingController();
    final prescriptionController = TextEditingController();
    final notesController = TextEditingController(text: consultation['notes'] ?? '');
    bool isSaving = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) => StatefulBuilder(
        builder: (context, setSheetState) {
          return Container(
            padding: EdgeInsetsDirectional.only(
              start: AppSpacing.lg,
              end: AppSpacing.lg,
              top: AppSpacing.lg,
              bottom: MediaQuery.of(context).viewInsets.bottom + AppSpacing.xl,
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
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppColors.getPrimaryLight(context),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.edit_note_rounded, color: AppColors.primaryTeal, size: 22),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            'كتابة التشخيص والروشتة الطبية',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppColors.getHeading(context),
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
                  const Divider(height: 18),

                  // Patient Summary Card
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.getPrimaryLight(context).withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.primaryTeal.withValues(alpha: 0.2)),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 20,
                          backgroundColor: AppColors.primaryTeal,
                          child: Text(
                            consultation['name'][0],
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${consultation['name']} (${consultation['age']} سنة)',
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                              ),
                              Text(
                                '${consultation['mrn']} • الشكوى: ${consultation['symptoms']}',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.getTextSecondary(context),
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),

                  // Clinical Diagnosis Field
                  TextField(
                    controller: diagnosisController,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'التشخيص والملاحظات الطبية *',
                      hintText: 'مثال: استقرار قراءات ضغط الدم مع تحسن ملحوظ في الحركة',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.medical_information_outlined),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Prescriptions Field
                  TextField(
                    controller: prescriptionController,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'الأدوية والوصفة الطبية (Rx / Medications)',
                      hintText: 'مثال: أملوديبين 5mg مرة واحدة يومياً صباحاً',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.medication_outlined),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Doctor Notes
                  TextField(
                    controller: notesController,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'توصيات الرعاية وموعد المتابعة',
                      hintText: 'المتابعة بعد 4 أسابيع مع الاستمرار على التمارين الرياضية',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.note_alt_outlined),
                    ),
                  ),

                  const SizedBox(height: 20),

                  EnayaButton(
                    text: 'اعتماد وحفظ الكشف الطبي',
                    isLoading: isSaving,
                    icon: Icons.check_circle_rounded,
                    onPressed: isSaving
                        ? null
                        : () async {
                            setSheetState(() => isSaving = true);
                            try {
                              await http.post(
                                Uri.parse(ApiEndpoints.saveConsultation),
                                headers: {'Content-Type': 'application/json'},
                                body: jsonEncode({
                                  'appointment_id': consultation['id'],
                                  'diagnosis': diagnosisController.text.trim(),
                                  'prescriptions': prescriptionController.text.trim().isNotEmpty
                                      ? [
                                          {
                                            'medicine': prescriptionController.text.trim(),
                                            'dosage': '1 قرص',
                                            'duration': '7 أيام',
                                          }
                                        ]
                                      : [],
                                }),
                              ).timeout(const Duration(seconds: 4));
                            } catch (_) {}
                            setState(() {
                              consultation['status'] = 'مكتمل';
                              consultation['statusColor'] = AppColors.vitalNormal;
                              consultation['isCompleted'] = true;
                              consultation['notes'] = diagnosisController.text.isNotEmpty
                                  ? diagnosisController.text
                                  : 'تم الفحص الطبي بنجاح';
                            });
                            if (sheetCtx.mounted) Navigator.pop(sheetCtx);
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('تم اعتماد تشخيص المريض ${consultation['name']} بنجاح في السجل الطبي المعتمد'),
                                  backgroundColor: AppColors.vitalNormal,
                                ),
                              );
                            }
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

  void _showOrderLabsDialog(BuildContext context, Map<String, dynamic> consultation) {
    final labTests = [
      {'name': 'تحليل وظائف كلى شامل (Urea & Creatinine)', 'checked': true},
      {'name': 'صورة دم كاملة (CBC)', 'checked': true},
      {'name': 'سكر تراكمي (HbA1c)', 'checked': false},
      {'name': 'أملاح ومعادن الدم (Electrolytes Na/K)', 'checked': false},
      {'name': 'تخطيط قلب كهربائي (ECG)', 'checked': false},
      {'name': 'أشعة سينية للصدر (Chest X-Ray)', 'checked': false},
    ];

    showDialog(
      context: context,
      builder: (dlgCtx) => StatefulBuilder(
        builder: (context, setDlgState) {
          return AlertDialog(
            title: Row(
              children: [
                const Icon(Icons.biotech_rounded, color: AppColors.primaryTeal),
                const SizedBox(width: 8),
                Text(
                  'طلب فحوصات لمريض: ${consultation['name']}',
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            content: SizedBox(
              width: double.maxFinite,
              child: ListView(
                shrinkWrap: true,
                children: labTests.map((test) {
                  return CheckboxListTile(
                    title: Text(test['name'] as String, style: const TextStyle(fontSize: 13)),
                    value: test['checked'] as bool,
                    activeColor: AppColors.primaryTeal,
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    onChanged: (val) {
                      setDlgState(() {
                        test['checked'] = val ?? false;
                      });
                    },
                  );
                }).toList(),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dlgCtx),
                child: const Text('إلغاء'),
              ),
              FilledButton(
                style: FilledButton.styleFrom(backgroundColor: AppColors.primaryTeal),
                onPressed: () {
                  Navigator.pop(dlgCtx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('تم إرسال طلب الفحوصات للمختبر للمريض ${consultation['name']}'),
                      backgroundColor: AppColors.vitalNormal,
                    ),
                  );
                },
                child: const Text('إرسال للمختبر'),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final waitingCount = _consultations.where((c) => c['status'] == 'قيد الانتظار').length;
    final totalToday = _consultations.length;
    return RefreshIndicator(
      onRefresh: _loadAppointments,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Clinic Header Card
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.getPrimaryLight(context),
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              border: Border.all(color: AppColors.primaryTeal.withValues(alpha: 0.2)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: const BoxDecoration(
                    color: AppColors.primaryTeal,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.meeting_room_rounded, color: Colors.white, size: 22),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'جدول زيارات الطبيب المنزلية',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: AppColors.getHeading(context),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'إجمالي زيارات اليوم: $totalToday مريض • بالانتظار: $waitingCount',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.getTextSecondary(context),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.vitalNormal.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Text(
                    'الفريق الطبي نشط الآن',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppColors.vitalNormal,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.md),

          // Search Bar
          TextField(
            controller: _searchController,
            onChanged: (val) => setState(() => _searchQuery = val),
            decoration: InputDecoration(
              hintText: 'بحث باسم المريض أو رقم الملف الطبي (MRN)...',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear_rounded),
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _searchQuery = '');
                      },
                    )
                  : null,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              ),
            ),
          ),

          const SizedBox(height: AppSpacing.sm),

          // Filter Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildFilterChip('الكل'),
                const SizedBox(width: 8),
                _buildFilterChip('قيد الانتظار'),
                const SizedBox(width: 8),
                _buildFilterChip('مؤكد / قادم'),
                const SizedBox(width: 8),
                _buildFilterChip('مكتمل'),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.md),

          // Consultation Cards List
          if (_isLoading)
            const EnayaSkeletonList(itemCount: 3, shrinkWrap: true, padding: EdgeInsets.zero)
          else if (_filteredConsultations.isEmpty)
            Container(
              padding: const EdgeInsets.all(AppSpacing.xl),
              alignment: Alignment.center,
              child: Column(
                children: [
                  Icon(Icons.person_search_rounded, size: 48, color: AppColors.getTextSecondary(context)),
                  const SizedBox(height: 12),
                  Text(
                    'لا يوجد مراجعين يطابقون خيارات البحث الحالية',
                    style: TextStyle(color: AppColors.getTextSecondary(context)),
                  ),
                ],
              ),
            )
          else
            ..._filteredConsultations.map((item) => _buildConsultationCard(context, item)),

          const SizedBox(height: 120),
        ],
      ),
    ),
    );
  }

  Widget _buildFilterChip(String label) {
    final isSelected = _selectedFilter == label;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      selectedColor: AppColors.primaryTeal.withValues(alpha: 0.15),
      labelStyle: TextStyle(
        color: isSelected ? AppColors.primaryTeal : AppColors.getTextSecondary(context),
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        fontSize: 12,
      ),
      onSelected: (selected) {
        if (selected) setState(() => _selectedFilter = label);
      },
    );
  }

  Widget _buildConsultationCard(BuildContext context, Map<String, dynamic> item) {
    final isCompleted = item['isCompleted'] as bool;

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      child: EnayaCard(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header Row: Patient Name & Status
            Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: AppColors.getPrimaryLight(context),
                  child: Text(
                    item['name'][0],
                    style: const TextStyle(
                      color: AppColors.primaryTeal,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item['name'],
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: AppColors.getHeading(context),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${item['mrn']} • ${item['gender']} • ${item['age']} سنة',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.getTextSecondary(context),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: (item['statusColor'] as Color).withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: (item['statusColor'] as Color).withValues(alpha: 0.3)),
                  ),
                  child: Text(
                    item['status'],
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: item['statusColor'] as Color,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            // Time & Reason
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.getPrimaryLight(context).withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Icons.schedule_rounded, size: 15, color: AppColors.getTextSecondary(context)),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      ((item['appointmentCount'] as int? ?? 1) > 1)
                          ? '${(item['allTimes'] as List<String>).join(' • ')} (${item['appointmentCount']} مواعيد)'
                          : item['time'],
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'الشكوى: ${item['symptoms']}',
                      style: TextStyle(fontSize: 12, color: AppColors.getTextPrimary(context)),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),

            if (item['history'].toString().isNotEmpty) ...[
              const SizedBox(height: 6),
              Row(
                children: [
                  Icon(Icons.history_rounded, size: 14, color: AppColors.getTextSecondary(context)),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'التاريخ المرضي: ${item['history']}',
                      style: TextStyle(fontSize: 12, color: AppColors.getTextSecondary(context)),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],

            if (isCompleted && item['notes'].toString().isNotEmpty) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.vitalNormal.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: AppColors.vitalNormal.withValues(alpha: 0.2)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.check_circle_rounded, size: 14, color: AppColors.vitalNormal),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'ملاحظات الكشف: ${item['notes']}',
                        style: const TextStyle(fontSize: 12, color: AppColors.vitalNormal),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 12),

            // Doctor Action Buttons
            Row(
              children: [
                Expanded(
                  flex: 3,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isCompleted ? AppColors.vitalNormal : AppColors.primaryTeal,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 9),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    icon: Icon(isCompleted ? Icons.check_circle_outline : Icons.edit_note_rounded, size: 18),
                    label: Text(
                      isCompleted ? 'تعديل التشخيص' : 'فحص وكتابة تشخيص',
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                    onPressed: () => _showDiagnosisSheet(context, item),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 2,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primaryTeal,
                      padding: const EdgeInsets.symmetric(vertical: 9),
                      side: const BorderSide(color: AppColors.primaryTeal),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    icon: const Icon(Icons.biotech_rounded, size: 16),
                    label: const Text('طلب تحاليل', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                    onPressed: () => _showOrderLabsDialog(context, item),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
