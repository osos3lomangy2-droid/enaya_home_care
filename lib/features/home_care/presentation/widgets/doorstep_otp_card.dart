import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../../../core/design_system/app_colors.dart';
import '../../../../core/network/api_endpoints.dart';

/// Doorstep Check-in / Check-out OTP verification card for field clinicians.
/// Prevents ghost visits and ensures accurate visit start/end timestamps.
class DoorstepOtpCard extends StatefulWidget {
  final int visitId;
  final String expectedCheckinOtp;
  final String expectedCheckoutOtp;

  const DoorstepOtpCard({
    super.key,
    required this.visitId,
    this.expectedCheckinOtp = '4821',
    this.expectedCheckoutOtp = '7392',
  });

  @override
  State<DoorstepOtpCard> createState() => _DoorstepOtpCardState();
}

class _DoorstepOtpCardState extends State<DoorstepOtpCard> {
  bool _checkinVerified = false;
  bool _checkoutVerified = false;

  Future<void> _openOtpDialog(String otpType) async {
    final ctrl = TextEditingController();
    final isCheckin = otpType == 'checkin';
    final expected = isCheckin ? widget.expectedCheckinOtp : widget.expectedCheckoutOtp;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: Text(
            isCheckin ? 'التحقق من كود بدء الزيارة (OTP)' : 'التحقق من كود إغلاق الزيارة (OTP)',
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.headingPetrol),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isCheckin
                    ? 'اطلب كود البدء (4 أرقام) من المريض أو ذويه عند باب المنزل لتأكيد بدء الزيارة.'
                    : 'اطلب كود الإغلاق (4 أرقام) من المريض بعد انتهاء الخدمة لتوثيق وقت المغادرة الفعلي.',
                style: const TextStyle(fontSize: 12),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: ctrl,
                keyboardType: TextInputType.number,
                maxLength: 4,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, letterSpacing: 6),
                decoration: InputDecoration(
                  hintText: '----',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('إلغاء')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryTeal, foregroundColor: Colors.white),
              onPressed: () async {
                final code = ctrl.text.trim();
                bool ok = code == expected;
                try {
                  final res = await http
                      .post(
                        Uri.parse(ApiEndpoints.homeCareDoorstepOtp),
                        headers: {'Content-Type': 'application/json'},
                        body: jsonEncode({
                          'visit_id': widget.visitId,
                          'otp_type': otpType,
                          'code': code,
                        }),
                      )
                      .timeout(const Duration(seconds: 4));
                  if (res.statusCode == 200) {
                    final decoded = jsonDecode(res.body) as Map<String, dynamic>;
                    ok = decoded['ok'] == true;
                  }
                } catch (_) {
                  // Offline fallback uses local expected OTP
                }
                if (ctx.mounted) {
                  if (ok) {
                    Navigator.pop(ctx, true);
                  } else {
                    ScaffoldMessenger.of(ctx).showSnackBar(
                      const SnackBar(
                        content: Text('الكود غير صحيح — تأكد من الرقم المعروض لدى المريض'),
                        backgroundColor: AppColors.headingPetrol,
                      ),
                    );
                  }
                }
              },
              child: const Text('تأكيد الكود'),
            ),
          ],
        ),
      ),
    );

    if (confirmed == true && mounted) {
      setState(() {
        if (isCheckin) {
          _checkinVerified = true;
        } else {
          _checkoutVerified = true;
        }
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isCheckin
                ? 'تم توثيق بدء الزيارة بكود المريض بنجاح'
                : 'تم توثيق إغلاق الزيارة واحتساب المدة الفعلية بنجاح',
          ),
          backgroundColor: AppColors.accentEmerald,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.primaryTeal.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.primaryTeal.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.verified_user_rounded, size: 18, color: AppColors.primaryTeal),
              SizedBox(width: 6),
              Expanded(
                child: Text(
                  'حوكمة التوثيق عند باب المنزل (Doorstep OTP)',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.headingPetrol),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _checkinVerified ? null : () => _openOtpDialog('checkin'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _checkinVerified ? AppColors.accentEmerald : AppColors.primaryTeal,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  icon: Icon(_checkinVerified ? Icons.check_circle_rounded : Icons.login_rounded, size: 16),
                  label: Text(
                    _checkinVerified ? 'تم تأكيد البدء' : 'كود بدء الزيارة',
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _checkoutVerified ? null : () => _openOtpDialog('checkout'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.accentEmerald,
                    side: const BorderSide(color: AppColors.accentEmerald),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  icon: Icon(_checkoutVerified ? Icons.check_circle_rounded : Icons.logout_rounded, size: 16),
                  label: Text(
                    _checkoutVerified ? 'تم تأكيد الإغلاق' : 'كود إغلاق الزيارة',
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
