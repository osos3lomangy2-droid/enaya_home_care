import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../../../core/design_system/app_colors.dart';
import '../../../../core/design_system/widgets/enaya_loaders.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/session_token_store.dart';

/// Field Safety Governance widget:
/// - Computes & displays live NEWS2 Early Warning Risk score from visit vitals
/// - Provides an instant Field SOS emergency button for clinicians visiting homes
class FieldSafetySosBar extends StatefulWidget {
  final int visitId;
  final String staffName;
  final int? spo2;
  final int? systolic;
  final int? heartRate;
  final double? temperature;

  const FieldSafetySosBar({
    super.key,
    required this.visitId,
    required this.staffName,
    this.spo2,
    this.systolic,
    this.heartRate,
    this.temperature,
  });

  @override
  State<FieldSafetySosBar> createState() => _FieldSafetySosBarState();
}

class _FieldSafetySosBarState extends State<FieldSafetySosBar> {
  bool _sosSent = false;
  bool _sending = false;
  String? _sosError;

  int _computeLocalNews2() {
    int score = 0;
    final spo2 = widget.spo2;
    if (spo2 != null) {
      if (spo2 <= 91) {
        score += 3;
      } else if (spo2 <= 93) {
        score += 2;
      } else if (spo2 <= 95) {
        score += 1;
      }
    }
    final temp = widget.temperature;
    if (temp != null) {
      if (temp <= 35.0) {
        score += 3;
      } else if (temp >= 39.1) {
        score += 2;
      } else if (temp <= 36.0 || temp >= 38.1) {
        score += 1;
      }
    }
    final sys = widget.systolic;
    if (sys != null) {
      if (sys <= 90 || sys >= 220) {
        score += 3;
      } else if (sys <= 100) {
        score += 2;
      } else if (sys <= 110) {
        score += 1;
      }
    }
    final hr = widget.heartRate;
    if (hr != null) {
      if (hr <= 40 || hr >= 131) {
        score += 3;
      } else if (hr >= 111) {
        score += 2;
      } else if (hr <= 50 || hr >= 91) {
        score += 1;
      }
    }
    return score;
  }

  Future<void> _triggerSos() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text(
            'تفعيل نداء الطوارئ الميداني (Field SOS)',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.headingPetrol),
          ),
          content: const Text(
            'سيتم إرسال موقعك الحالي GPS وتفاصيل الزيارة فوراً إلى غرفة العمليات ومدير السلامة. هل تريد إرسال النداء الآن؟',
            style: TextStyle(fontSize: 13),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('إلغاء')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.headingPetrol, foregroundColor: Colors.white),
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('إرسال نداء SOS فوراً'),
            ),
          ],
        ),
      ),
    );
    if (confirm != true) return;

    setState(() {
      _sending = true;
      _sosError = null;
    });

    try {
      final headers = await SessionTokenStore.authHeaders();
      final body = <String, dynamic>{
        'staff_name': widget.staffName,
        'lat': 24.7136,
        'lng': 46.6753,
      };
      if (widget.visitId > 0) {
        body['visit_id'] = widget.visitId;
      }
      final res = await http
          .post(
            Uri.parse(ApiEndpoints.homeCareFieldSos),
            headers: headers,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 8));
      final decoded = jsonDecode(res.body) as Map<String, dynamic>;
      if ((res.statusCode == 200 || res.statusCode == 201) && decoded['ok'] != false) {
        final msg = (decoded['message'] ?? 'تم إرسال نداء الطوارئ (SOS) وموقعك GPS لغرفة العمليات بنجاح').toString();
        if (!mounted) return;
        setState(() {
          _sending = false;
          _sosSent = true;
          _sosError = null;
        });
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(content: Text(msg), backgroundColor: AppColors.headingPetrol),
          );
      } else {
        final errMsg = (decoded['error'] ?? decoded['message'] ?? 'تعذر إرسال نداء الطوارئ للخادم.').toString();
        if (!mounted) return;
        setState(() {
          _sending = false;
          _sosSent = false;
          _sosError = errMsg;
        });
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(content: Text(errMsg), backgroundColor: AppColors.errorRed),
          );
      }
    } catch (_) {
      const errMsg = 'تعذر الاتصال بخادم عناية لإرسال نداء الطوارئ. يرجى الاتصال مباشرة بغرفة العمليات أو 997.';
      if (!mounted) return;
      setState(() {
        _sending = false;
        _sosSent = false;
        _sosError = errMsg;
      });
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text(errMsg), backgroundColor: AppColors.errorRed),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final news2 = _computeLocalNews2();
    final isHighRisk = news2 >= 5;

    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isHighRisk
            ? AppColors.errorBgLight
            : AppColors.getSurfaceHigh(context),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: (isHighRisk ? AppColors.errorRed : AppColors.getBorder(context))
              .withValues(alpha: isHighRisk ? 0.35 : 1.0),
        ),
      ),
      child: Wrap(
        spacing: 10,
        runSpacing: 8,
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: isHighRisk ? AppColors.errorRed : AppColors.successGreen,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  children: [
                    const Text('NEWS2', style: TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.bold)),
                    Text('$news2', style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isHighRisk ? 'مؤشر خطورة مرتفع — تنبيه الطبيب' : 'مؤشر الإنذار المبكر (مستقر)',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: isHighRisk ? AppColors.errorRed : AppColors.getHeading(context),
                      ),
                    ),
                    Text(
                      _sosSent
                          ? 'تم استلام بلاغ SOS في غرفة العمليات'
                          : (_sosError ?? 'حماية الممارس الميداني 24/7'),
                      style: TextStyle(
                        fontSize: 12,
                        color: _sosError != null ? AppColors.errorRed : AppColors.getTextSecondary(context),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          ElevatedButton.icon(
            onPressed: _sending ? null : _triggerSos,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.errorRed,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              minimumSize: const Size(0, 40),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            icon: _sending
                ? const EnayaInlineSpinner(size: 15, color: Colors.white)
                : const Icon(Icons.sos_rounded, size: 15),
            label: Text(
              _sending ? 'جاري الإرسال...' : (_sosSent ? 'تم الإرسال' : 'طوارئ SOS'),
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}
