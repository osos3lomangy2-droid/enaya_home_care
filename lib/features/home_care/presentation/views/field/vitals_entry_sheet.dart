import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:enaya_home_care/core/design_system/app_colors.dart';
import 'package:enaya_home_care/core/design_system/app_spacing.dart';
import 'package:enaya_home_care/features/home_care/domain/models/home_care_visit_model.dart';

class VitalsEntrySheet extends StatefulWidget {
  final HomeCareVitals initialVitals;
  final ValueChanged<HomeCareVitals> onSave;

  const VitalsEntrySheet({
    super.key,
    required this.initialVitals,
    required this.onSave,
  });

  static Future<HomeCareVitals?> show(
    BuildContext context, {
    required HomeCareVitals initialVitals,
    required ValueChanged<HomeCareVitals> onSave,
  }) {
    return showModalBottomSheet<HomeCareVitals>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.getSurface(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => VitalsEntrySheet(
        initialVitals: initialVitals,
        onSave: onSave,
      ),
    );
  }

  @override
  State<VitalsEntrySheet> createState() => _VitalsEntrySheetState();
}

class _VitalsEntrySheetState extends State<VitalsEntrySheet> {
  late TextEditingController _systolicCtrl;
  late TextEditingController _diastolicCtrl;
  late TextEditingController _hrCtrl;
  late TextEditingController _spo2Ctrl;
  late TextEditingController _tempCtrl;
  late TextEditingController _glucoseCtrl;

  @override
  void initState() {
    super.initState();
    _systolicCtrl = TextEditingController(
      text: widget.initialVitals.systolic?.toString() ?? '',
    );
    _diastolicCtrl = TextEditingController(
      text: widget.initialVitals.diastolic?.toString() ?? '',
    );
    _hrCtrl = TextEditingController(
      text: widget.initialVitals.heartRate?.toString() ?? '',
    );
    _spo2Ctrl = TextEditingController(
      text: widget.initialVitals.spo2?.toString() ?? '',
    );
    _tempCtrl = TextEditingController(
      text: widget.initialVitals.temperature?.toString() ?? '',
    );
    _glucoseCtrl = TextEditingController(
      text: widget.initialVitals.bloodSugar?.toString() ?? '',
    );
  }

  @override
  void dispose() {
    _systolicCtrl.dispose();
    _diastolicCtrl.dispose();
    _hrCtrl.dispose();
    _spo2Ctrl.dispose();
    _tempCtrl.dispose();
    _glucoseCtrl.dispose();
    super.dispose();
  }

  void _save() {
    final vitals = HomeCareVitals(
      systolic: int.tryParse(_systolicCtrl.text.trim()),
      diastolic: int.tryParse(_diastolicCtrl.text.trim()),
      heartRate: int.tryParse(_hrCtrl.text.trim()),
      spo2: int.tryParse(_spo2Ctrl.text.trim()),
      temperature: double.tryParse(_tempCtrl.text.trim()),
      bloodSugar: int.tryParse(_glucoseCtrl.text.trim()),
    );
    widget.onSave(vitals);
    Navigator.of(context).pop(vitals);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.md,
          AppSpacing.lg,
          AppSpacing.lg + bottomInset,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.getBorder(context),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.accentEmerald.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.monitor_heart_rounded,
                      color: AppColors.accentEmerald,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'تسجيل وتحديث العلامات الحيوية',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.getHeading(context),
                          ),
                        ),
                        Text(
                          'يتم التوثيق الفوري في السجل الطبي المعتمد للمريض',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.getTextSecondary(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              // Blood pressure row
              Text(
                'ضغط الدم (Blood Pressure)',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.getHeading(context),
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: _buildInputField(
                      controller: _systolicCtrl,
                      hint: 'الانقباضي (120)',
                      unit: 'SYS',
                      icon: Icons.speed_rounded,
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8),
                    child: Text('/', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  ),
                  Expanded(
                    child: _buildInputField(
                      controller: _diastolicCtrl,
                      hint: 'الانبساطي (80)',
                      unit: 'DIA',
                      icon: Icons.speed_rounded,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'النبض (Heart Rate)',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.getHeading(context),
                          ),
                        ),
                        const SizedBox(height: 6),
                        _buildInputField(
                          controller: _hrCtrl,
                          hint: '75',
                          unit: 'BPM',
                          icon: Icons.favorite_rounded,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'الأكسجين (SpO2)',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.getHeading(context),
                          ),
                        ),
                        const SizedBox(height: 6),
                        _buildInputField(
                          controller: _spo2Ctrl,
                          hint: '98',
                          unit: '%',
                          icon: Icons.air_rounded,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'الحرارة (Temp)',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.getHeading(context),
                          ),
                        ),
                        const SizedBox(height: 6),
                        _buildInputField(
                          controller: _tempCtrl,
                          hint: '37.0',
                          unit: '°C',
                          icon: Icons.thermostat_rounded,
                          isDecimal: true,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'سكر الدم (Glucose)',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.getHeading(context),
                          ),
                        ),
                        const SizedBox(height: 6),
                        _buildInputField(
                          controller: _glucoseCtrl,
                          hint: '110',
                          unit: 'mg/dL',
                          icon: Icons.water_drop_rounded,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),
              ElevatedButton.icon(
                onPressed: _save,
                icon: const Icon(Icons.check_circle_outline_rounded),
                label: const Text('حفظ القياسات الحيوية'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.accentEmerald,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  textStyle: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String hint,
    required String unit,
    required IconData icon,
    bool isDecimal = false,
  }) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.numberWithOptions(decimal: isDecimal),
      inputFormatters: [
        if (!isDecimal) FilteringTextInputFormatter.digitsOnly,
      ],
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(
          color: AppColors.getTextSecondary(context).withValues(alpha: 0.6),
          fontSize: 13,
        ),
        prefixIcon: Icon(icon, size: 18, color: AppColors.primaryTeal),
        suffixText: unit,
        suffixStyle: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: AppColors.getTextSecondary(context),
        ),
        filled: true,
        fillColor: AppColors.getCardBg(context),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.getBorder(context)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.getBorder(context)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primaryTeal, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      ),
    );
  }
}
