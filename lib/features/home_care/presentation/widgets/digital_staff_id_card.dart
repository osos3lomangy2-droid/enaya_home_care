import 'package:flutter/material.dart';
import '../../../../core/design_system/app_colors.dart';

/// Phase D Trust Card: Staff & Driver Digital ID Badge shown to families before opening the door.
class DigitalStaffIdCard extends StatelessWidget {
  final String staffName;
  final String staffRole;
  final String scfhsLicense;
  final String driverName;
  final String vehiclePlate;

  const DigitalStaffIdCard({
    super.key,
    this.staffName = 'أ. سارة العتيبي',
    this.staffRole = 'أخصائية تمريض منزلي',
    this.scfhsLicense = 'SCFHS-RN-99412',
    this.driverName = 'أحمد العنزي (سائق نقل الطاقم)',
    this.vehiclePlate = 'أ ب ج 4821 — فان الطاقم 01',
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.getSurface(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.accentEmerald.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.badge_rounded, color: AppColors.accentEmerald, size: 20),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'بطاقة هوية الممارس والسائق (التحقق قبل فتح الباب)',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.headingPetrol),
                ),
              ),
            ],
          ),
          const Divider(height: 16),
          Text('الممارس: $staffName — $staffRole', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.headingPetrol)),
          const SizedBox(height: 3),
          Row(
            children: [
              const Icon(Icons.verified_rounded, size: 15, color: AppColors.accentEmerald),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  'ترخيص الهيئة الساري: $scfhsLicense',
                  style: const TextStyle(fontSize: 12, color: AppColors.accentEmerald, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text('السائق: $driverName', style: TextStyle(fontSize: 12, color: AppColors.getTextSecondary(context))),
          Text('المركبة: $vehiclePlate', style: TextStyle(fontSize: 12, color: AppColors.getTextSecondary(context))),
        ],
      ),
    );
  }
}
