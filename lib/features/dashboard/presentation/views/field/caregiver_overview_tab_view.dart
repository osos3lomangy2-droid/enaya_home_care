import 'package:enaya_home_care/core/design_system/widgets/enaya_loaders.dart';
import 'package:flutter/material.dart';
import '../../../../../core/design_system/app_colors.dart';
import '../../../../../core/design_system/app_spacing.dart';
import '../../../../../core/design_system/widgets/enaya_card.dart';
import '../../../../../core/network/api_client.dart';
import '../../../../../core/network/api_endpoints.dart';
import '../../../../auth/domain/entities/hospital_user_entity.dart';

/// لوحة متابعة المرافق المنزلي ونوبات رعاية كبار السن (مربوطة بـ Odoo 19 APIs)
class CaregiverOverviewTabView extends StatefulWidget {
  final HospitalUserEntity user;
  final ValueChanged<int> onNavigateToTab;
  final ApiClient? apiClient;

  const CaregiverOverviewTabView({
    super.key,
    required this.user,
    required this.onNavigateToTab,
    this.apiClient,
  });

  @override
  State<CaregiverOverviewTabView> createState() => _CaregiverOverviewTabViewState();
}

class _CaregiverOverviewTabViewState extends State<CaregiverOverviewTabView> {
  late final ApiClient _apiClient = widget.apiClient ?? ApiClient();
  bool _isSavingHandover = false;
  bool _isSendingSos = false;

  final Map<String, bool> _shiftChecklist = {
    'إعطاء الوجبات وشرب السوائل في موعدها': false,
    'التذكير بالأدوية الفموية المجدولة (دون حقن)': false,
    'تقليب المريض وتفادي قرح الفراش كل ساعتين': false,
    'مساعدة الحركة الآمنة والنظافة الشخصية': false,
  };

  Future<void> _submitHandover() async {
    setState(() => _isSavingHandover = true);
    try {
      final values = _shiftChecklist.values.toList();
      await _apiClient.postJson(
        ApiEndpoints.homeCareCaregiverHandover,
        body: {
          'staff_id': widget.user.id,
          'staff_name': widget.user.name,
          'shift_duration': widget.user.shift.isNotEmpty ? widget.user.shift : '12h',
          'nutrition_done': values[0],
          'meds_given': values[1],
          'repositioning_done': values[2],
          'hygiene_done': values[3],
        },
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('تم حفظ قائمة تسليم الوردية وتوثيقها في نظام الرعاية المنزلية بنجاح.'),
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
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('تعذر حفظ قائمة تسليم الوردية. تحقق من الاتصال وحاول مرة أخرى.'),
            backgroundColor: AppColors.vitalCritical,
          ),
        );
    } finally {
      if (mounted) setState(() => _isSavingHandover = false);
    }
  }

  Future<void> _sendSosAlert() async {
    setState(() => _isSendingSos = true);
    try {
      await _apiClient.postJson(
        ApiEndpoints.homeCareFieldSos,
        body: {
          'staff_id': widget.user.id,
          'staff_name': widget.user.name,
          'role': 'caregiver',
          'reason': 'تصعيد طبي عاجل / استغاثة من المرافق المنزلي',
        },
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('تم إرسال نداء الاستغاثة والتصعيد الطبي العاجل لغرفة العمليات بنجاح.'),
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
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('تعذر إرسال نداء الاستغاثة للخادم. يرجى الاتصال الفوري بغرفة العمليات أو 997.'),
            backgroundColor: AppColors.vitalCritical,
          ),
        );
    } finally {
      if (mounted) setState(() => _isSendingSos = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final completed = _shiftChecklist.values.where((v) => v).length;
    final shiftInfo = widget.user.shiftLabel.isNotEmpty
        ? widget.user.shiftLabel
        : (widget.user.departmentLabel.isNotEmpty
            ? widget.user.departmentLabel
            : 'قسم المرافق المنزلي');

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.md, AppSpacing.md, 108),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          EnayaCard(
            child: Row(
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor: AppColors.accentEmerald.withValues(alpha: 0.14),
                  child: const Icon(Icons.elderly_rounded, color: AppColors.accentEmerald, size: 28),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.user.name,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AppColors.getHeading(context),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        shiftInfo,
                        style: TextStyle(fontSize: 12, color: AppColors.getTextSecondary(context)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          EnayaCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        'قائمة تسليم وردية المرافق ($completed/${_shiftChecklist.length})',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppColors.getHeading(context),
                        ),
                      ),
                    ),
                    const Icon(Icons.verified_user_outlined, color: AppColors.primaryTeal, size: 20),
                  ],
                ),
                const SizedBox(height: 8),
                ..._shiftChecklist.entries.map((entry) {
                  return CheckboxListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    activeColor: AppColors.primaryTeal,
                    title: Text(entry.key, style: const TextStyle(fontSize: 13)),
                    value: entry.value,
                    onChanged: (val) => setState(() => _shiftChecklist[entry.key] = val ?? false),
                  );
                }),
                const SizedBox(height: AppSpacing.sm),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryTeal,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  onPressed: _isSavingHandover ? null : _submitHandover,
                  icon: _isSavingHandover
                      ? const EnayaInlineSpinner(size: 18, color: Colors.white)
                      : const Icon(Icons.save_outlined, size: 18),
                  label: Text(_isSavingHandover ? 'جاري حفظ الوردية...' : 'حفظ واعتماد تسليم الوردية'),
                ),
                const Divider(height: 20),
                Text(
                  'حوكمة الممارسة: دور المرافق يقتصر على الرعاية اليومية؛ يُمنع أي إجراء تمريضي أو حقن وريدي.',
                  style: TextStyle(fontSize: 12, color: AppColors.getTextSecondary(context)),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.vitalCritical,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            onPressed: _isSendingSos ? null : _sendSosAlert,
            icon: _isSendingSos
                ? const EnayaInlineSpinner(size: 18, color: Colors.white)
                : const Icon(Icons.sos_rounded),
            label: Text(
              _isSendingSos
                  ? 'جاري إرسال نداء الاستغاثة...'
                  : 'تصعيد طبي عاجل / استغاثة (Silent SOS)',
            ),
          ),
        ],
      ),
    );
  }
}
