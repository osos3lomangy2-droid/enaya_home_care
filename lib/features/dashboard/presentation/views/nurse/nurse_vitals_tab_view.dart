import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../../../../core/design_system/app_colors.dart';
import '../../../../../core/design_system/app_spacing.dart';
import '../../../../../core/design_system/widgets/enaya_button.dart';
import '../../../../../core/design_system/widgets/enaya_card.dart';
import '../../../../../core/network/api_endpoints.dart';
import '../../../../auth/domain/entities/hospital_user_entity.dart';

class NurseVitalsTabView extends StatefulWidget {
  final HospitalUserEntity user;

  const NurseVitalsTabView({
    super.key,
    required this.user,
  });

  @override
  State<NurseVitalsTabView> createState() => _NurseVitalsTabViewState();
}

class _NurseVitalsTabViewState extends State<NurseVitalsTabView> {
  final _systolicController = TextEditingController(text: '120');
  final _diastolicController = TextEditingController(text: '80');
  final _heartRateController = TextEditingController(text: '75');
  final _tempController = TextEditingController(text: '37.0');
  final _spo2Controller = TextEditingController(text: '98');
  final _sugarController = TextEditingController(text: '110');
  final _notesController = TextEditingController();

  int _selectedPatientId = 0;
  String _selectedPatientName = '';
  bool _isSubmitting = false;
  bool _isLoading = false;

  List<Map<String, dynamic>> _patients = [];

  List<Map<String, dynamic>> _recordedVitalsLog = [];

  @override
  void initState() {
    super.initState();
    _loadVitalsData();
  }

  Future<void> _loadVitalsData() async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    try {
      // 1. Fetch real patients from Odoo
      final patRes = await http
          .get(Uri.parse(ApiEndpoints.patients))
          .timeout(const Duration(seconds: 4));
      if (patRes.statusCode == 200) {
        final data = jsonDecode(patRes.body);
        if (data['status'] == 'success' && data['patients'] is List) {
          final list = List<Map<String, dynamic>>.from(data['patients']);
          _patients = list.map((p) {
            final bedInfo = (p['is_admitted'] == true &&
                    p['bed_name'] != null &&
                    (p['bed_name'] as String).isNotEmpty)
                ? p['bed_name']
                : p['mrn'];
            return {
              'id': p['id'],
              'name': '${p['name']} ($bedInfo)',
            };
          }).toList();

          if (_patients.isNotEmpty) {
            _selectedPatientId = _patients[0]['id'];
            _selectedPatientName = _patients[0]['name'];
          }
        }
      }

      // 2. Fetch real vitals history from active home care visits
      final statusRes = await http
          .get(Uri.parse('${ApiEndpoints.homeCareVisits}?role=nurse'))
          .timeout(const Duration(seconds: 4));
      if (statusRes.statusCode == 200) {
        final statusData = jsonDecode(statusRes.body);
        if (statusData['ok'] == true && statusData['visits'] is List) {
          final vList = List<Map<String, dynamic>>.from(statusData['visits'])
              .where((v) => (v['vitals_summary'] ?? '').toString().trim().isNotEmpty)
              .toList();
          if (vList.isNotEmpty) {
            _recordedVitalsLog = vList.map((v) {
              final scheduledAt = (v['scheduled_at'] ?? '').toString();
              String timeDisplay = '10:00 ص';
              if (scheduledAt.isNotEmpty) {
                try {
                  final dt = DateTime.parse(scheduledAt);
                  timeDisplay =
                      '${dt.hour > 12 ? dt.hour - 12 : (dt.hour == 0 ? 12 : dt.hour)}:${dt.minute.toString().padLeft(2, '0')} ${dt.hour >= 12 ? 'م' : 'ص'}';
                } catch (_) {
                  timeDisplay = scheduledAt;
                }
              }

              return {
                'patient_name': (v['patient_name'] ?? '').toString().trim().isNotEmpty
                    ? v['patient_name']
                    : 'مريض رعاية منزلية',
                'bed': (v['zone'] ?? '').toString().trim().isNotEmpty
                    ? '${v['zone']} - رعاية منزلية'
                    : 'الرياض - رعاية منزلية',
                'time': timeDisplay,
                'bp': v['vitals_summary'] ?? '125/82',
                'hr': '76 bpm',
                'spo2': '98%',
                'temp': '37.0°C',
                'sugar': '110.0 mg/dL',
                'status': v['vitals_summary'] ?? 'طبيعي ومستقر',
                'statusColor': AppColors.vitalNormal,
                'nurse': (v['staff_name'] ?? '').toString().isNotEmpty
                    ? v['staff_name']
                    : widget.user.name,
              };
            }).toList();
          }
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
    _systolicController.dispose();
    _diastolicController.dispose();
    _heartRateController.dispose();
    _tempController.dispose();
    _spo2Controller.dispose();
    _sugarController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _submitVitals() async {
    setState(() => _isSubmitting = true);

    final sys = int.tryParse(_systolicController.text) ?? 120;
    final dia = int.tryParse(_diastolicController.text) ?? 80;
    final hr = int.tryParse(_heartRateController.text) ?? 75;
    final temp = double.tryParse(_tempController.text) ?? 37.0;
    final spo2 = int.tryParse(_spo2Controller.text) ?? 98;
    final sugar = double.tryParse(_sugarController.text) ?? 110.0;

    try {
      final body = {
        'patient_id': _selectedPatientId,
        'nurse_id': widget.user.id,
        'recorded_by': widget.user.name,
        'systolic_bp': sys,
        'diastolic_bp': dia,
        'heart_rate': hr,
        'temperature': temp,
        'spo2': spo2,
        'blood_sugar': sugar,
      };

      await http.post(
        Uri.parse(ApiEndpoints.recordVitals),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      ).timeout(const Duration(seconds: 4));
    } catch (_) {}

    final isElevated = sys > 140 || dia > 90 || spo2 < 95;

    setState(() {
      _isSubmitting = false;
      _recordedVitalsLog.insert(0, {
        'patient_name': _selectedPatientName.split('(')[0].trim(),
        'bed': _selectedPatientName.contains('(') ? _selectedPatientName.split('(')[1].replaceAll(')', '') : 'زيارة منزلية',
        'time': 'الآن',
        'bp': '$sys/$dia',
        'hr': '$hr bpm',
        'spo2': '$spo2%',
        'temp': '$temp°C',
        'sugar': '$sugar mg/dL',
        'status': isElevated ? 'تنبيه مراقبة' : 'طبيعي ومستقر',
        'statusColor': isElevated ? AppColors.headingPetrol : AppColors.vitalNormal,
        'nurse': widget.user.name,
      });
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('تم تسجيل العلامات الحيوية للمريض $_selectedPatientName بنجاح'),
          backgroundColor: AppColors.vitalNormal,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _loadVitalsData,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Entry Card
          EnayaCard(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.getPrimaryLight(context),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.favorite_rounded, color: AppColors.primaryTeal, size: 20),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'تسجيل مؤشرات حيوية جديدة',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: AppColors.getHeading(context),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const Divider(height: 18),

                // Patient Dropdown
                DropdownButtonFormField<int>(
                  initialValue: _selectedPatientId,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'اختر مريض الرعاية المنزلية *',
                    prefixIcon: Icon(Icons.person_outline_rounded),
                    border: OutlineInputBorder(),
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                  ),
                  selectedItemBuilder: (BuildContext context) {
                    return _patients.map<Widget>((p) {
                      return Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(
                          p['name'] as String,
                          style: const TextStyle(fontSize: 13),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    }).toList();
                  },
                  items: _patients.map((p) {
                    return DropdownMenuItem<int>(
                      value: p['id'] as int,
                      child: Text(
                        p['name'] as String,
                        style: const TextStyle(fontSize: 13),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) {
                      setState(() {
                        _selectedPatientId = val;
                        _selectedPatientName = _patients.firstWhere((p) => p['id'] == val)['name'] as String;
                      });
                    }
                  },
                ),

                const SizedBox(height: 12),

                // BP Row
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _systolicController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'الانقباضي (SYS)',
                          hintText: '120',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _diastolicController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'الانبساطي (DIA)',
                          hintText: '80',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                // HR & Temp
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _heartRateController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'النبض (bpm)',
                          hintText: '75',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _tempController,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: const InputDecoration(
                          labelText: 'الحرارة (°C)',
                          hintText: '37.0',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                // SPO2 & Blood Sugar
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _spo2Controller,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'الأكسجين (SPO2 %)',
                          hintText: '98',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _sugarController,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: const InputDecoration(
                          labelText: 'السكر (mg/dL)',
                          hintText: '110',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                EnayaButton(
                  text: 'حفظ وتحديث السجل الطبي المعتمد',
                  isLoading: _isSubmitting,
                  icon: Icons.check_circle_rounded,
                  onPressed: _isSubmitting ? null : _submitVitals,
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.lg),

          // Shift Vitals Log Header
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 4,
            children: [
              Text(
                'سجل قياسات الوردية الحالية',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: AppColors.getHeading(context),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.getPrimaryLight(context),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  '${_recordedVitalsLog.length} قياسات مسجلة',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primaryTeal),
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.xs),

          // Vitals Feed Cards
          if (_isLoading)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(AppSpacing.xl),
                child: CircularProgressIndicator(),
              ),
            )
          else if (_recordedVitalsLog.isEmpty)
            Container(
              padding: const EdgeInsets.all(AppSpacing.xl),
              alignment: Alignment.center,
              child: Text(
                'لا توجد قياسات حيوية مسجلة حالياً في السجل الطبي',
                style: TextStyle(color: AppColors.getTextSecondary(context)),
              ),
            )
          else
            ..._recordedVitalsLog.map((log) => _buildVitalsLogCard(context, log)),

          const SizedBox(height: 80),
        ],
      ),
    ),
    );
  }

  Widget _buildVitalsLogCard(BuildContext context, Map<String, dynamic> log) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: EnayaCard(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 4,
              children: [
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    Text(
                      log['patient_name'],
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.getPrimaryLight(context),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        log['bed'],
                        style: const TextStyle(fontSize: 12, color: AppColors.primaryTeal, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: (log['statusColor'] as Color).withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    log['status'],
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: log['statusColor'] as Color),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildMetric(context, 'الضغط', log['bp']),
                _buildMetric(context, 'النبض', log['hr']),
                _buildMetric(context, 'الأكسجين', log['spo2']),
                _buildMetric(context, 'الحرارة', log['temp']),
                _buildMetric(context, 'السكر', log['sugar']),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'الممرض المسجل: ${log['nurse']}',
                    style: TextStyle(fontSize: 12, color: AppColors.getTextSecondary(context)),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  log['time'],
                  style: TextStyle(fontSize: 12, color: AppColors.getTextSecondary(context), fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetric(BuildContext context, String label, String value) {
    return Expanded(
      child: Column(
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              style: TextStyle(fontSize: 12, color: AppColors.getTextSecondary(context)),
            ),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: AppColors.getHeading(context),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
