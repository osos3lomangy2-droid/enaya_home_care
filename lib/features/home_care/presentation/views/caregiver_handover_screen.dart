import 'package:flutter/material.dart';
import '../../../../core/design_system/app_colors.dart';
import '../../../../core/design_system/app_spacing.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';

/// 12/24h Live-in Caregiver Shift Handover & Instant Backup Pool screen.
class CaregiverHandoverScreen extends StatefulWidget {
  final String patientName;
  final ApiClient? apiClient;

  const CaregiverHandoverScreen({
    super.key,
    required this.patientName,
    this.apiClient,
  });

  @override
  State<CaregiverHandoverScreen> createState() => _CaregiverHandoverScreenState();
}

class _CaregiverHandoverScreenState extends State<CaregiverHandoverScreen> {
  late final ApiClient _apiClient = widget.apiClient ?? ApiClient();
  String _shiftDuration = '12h';
  bool _nutrition = true;
  bool _repositioning = true;
  bool _hygiene = true;
  bool _meds = true;
  final TextEditingController _signerCtrl = TextEditingController();
  bool _isSubmitting = false;
  String _statusLabel = 'جاهز لتسليم الوردية';

  @override
  void dispose() {
    _signerCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit({bool requestBackup = false}) async {
    setState(() => _isSubmitting = true);
    try {
      await _apiClient.postJson(
        ApiEndpoints.homeCareCaregiverHandover,
        body: {
          'shift_duration': _shiftDuration,
          'nutrition_done': _nutrition,
          'repositioning_done': _repositioning,
          'hygiene_done': _hygiene,
          'meds_given': _meds,
          'family_signer_name': _signerCtrl.text.trim().isNotEmpty ? _signerCtrl.text.trim() : 'ولي أمر المريض',
          'request_backup': requestBackup,
        },
      );
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _statusLabel = requestBackup
            ? 'تم إرسال طلب مرافق بديل فوري لغرفة العمليات'
            : 'تم اعتماد تسليم الوردية بتوقيع الأسرة بنجاح';
      });
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(_statusLabel),
            backgroundColor: requestBackup ? AppColors.headingPetrol : AppColors.accentEmerald,
          ),
        );
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(e.message), backgroundColor: AppColors.vitalCritical),
        );
    } catch (_) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('تعذر إرسال بيانات تسليم الوردية. تحقق من الاتصال وحاول مرة أخرى.'),
            backgroundColor: AppColors.vitalCritical,
          ),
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
          title: const Text('تسليم وردية المرافق المنزلي'),
          backgroundColor: AppColors.getSurface(context),
          foregroundColor: AppColors.getHeading(context),
          elevation: 0.5,
        ),
        body: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            Material(
              color: AppColors.getSurface(context),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: AppColors.primaryTeal.withValues(alpha: 0.25)),
              ),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'المريض: ${widget.patientName}',
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.headingPetrol),
                  ),
                  const SizedBox(height: 4),
                  Text(_statusLabel, style: const TextStyle(fontSize: 12, color: AppColors.primaryTeal, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      ChoiceChip(
                        label: const Text('وردية 12 ساعة'),
                        selected: _shiftDuration == '12h',
                        selectedColor: AppColors.primaryTeal,
                        labelStyle: TextStyle(color: _shiftDuration == '12h' ? Colors.white : AppColors.headingPetrol),
                        onSelected: (_) => setState(() => _shiftDuration = '12h'),
                      ),
                      const SizedBox(width: 8),
                      ChoiceChip(
                        label: const Text('إقامة 24 ساعة'),
                        selected: _shiftDuration == '24h',
                        selectedColor: AppColors.primaryTeal,
                        labelStyle: TextStyle(color: _shiftDuration == '24h' ? Colors.white : AppColors.headingPetrol),
                        onSelected: (_) => setState(() => _shiftDuration = '24h'),
                      ),
                    ],
                  ),
                  const Divider(height: 20),
                  CheckboxListTile(
                    value: _nutrition,
                    activeColor: AppColors.primaryTeal,
                    title: const Text('الوجبات والتغذية المنتظمة', style: TextStyle(fontSize: 13)),
                    onChanged: (v) => setState(() => _nutrition = v ?? true),
                    contentPadding: EdgeInsets.zero,
                  ),
                  CheckboxListTile(
                    value: _repositioning,
                    activeColor: AppColors.primaryTeal,
                    title: const Text('التقليب كل ساعتين (تفادي قرح الفراش)', style: TextStyle(fontSize: 13)),
                    onChanged: (v) => setState(() => _repositioning = v ?? true),
                    contentPadding: EdgeInsets.zero,
                  ),
                  CheckboxListTile(
                    value: _hygiene,
                    activeColor: AppColors.primaryTeal,
                    title: const Text('النظافة الشخصية والعناية اليومية', style: TextStyle(fontSize: 13)),
                    onChanged: (v) => setState(() => _hygiene = v ?? true),
                    contentPadding: EdgeInsets.zero,
                  ),
                  CheckboxListTile(
                    value: _meds,
                    activeColor: AppColors.primaryTeal,
                    title: const Text('إعطاء جميع الجرعات الدوائية بموعدها', style: TextStyle(fontSize: 13)),
                    onChanged: (v) => setState(() => _meds = v ?? true),
                    contentPadding: EdgeInsets.zero,
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _signerCtrl,
                    decoration: InputDecoration(
                      labelText: 'اسم المتابع من الأسرة (للتوقيع الإلكتروني)',
                      hintText: 'مثال: أ. فهد الراجحي',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _isSubmitting ? null : () => _submit(requestBackup: false),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.accentEmerald,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      icon: const Icon(Icons.verified_rounded, size: 18),
                      label: const Text('اعتماد تسليم الوردية بتوقيع الأسرة', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: _isSubmitting ? null : () => _submit(requestBackup: true),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.headingPetrol,
                        side: const BorderSide(color: AppColors.headingPetrol),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      icon: const Icon(Icons.swap_horiz_rounded, size: 18),
                      label: const Text('طلب مرافق بديل فوري (Backup Pool)', style: TextStyle(fontWeight: FontWeight.bold)),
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
  }
}
