import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../../../core/design_system/app_colors.dart';
import '../../../../core/design_system/app_spacing.dart';
import '../../../../core/network/api_endpoints.dart';

class ShuttleStopItem {
  final int id;
  final String staffName;
  final String staffRole;
  final String patientName;
  final String zoneName;
  final String addressNotes;
  String state; // pending, dropped_off, picked_up

  ShuttleStopItem({
    required this.id,
    required this.staffName,
    required this.staffRole,
    required this.patientName,
    required this.zoneName,
    required this.addressNotes,
    required this.state,
  });
}

/// Multi-Stop Crew Shuttle widget for Staff Transport Drivers.
/// Allows dropping off multiple clinicians at patient homes and picking them up after visits.
class CrewShuttleSection extends StatefulWidget {
  const CrewShuttleSection({super.key});

  @override
  State<CrewShuttleSection> createState() => _CrewShuttleSectionState();
}

class _CrewShuttleSectionState extends State<CrewShuttleSection> {
  String _tripRef = 'SH/2026/0001';
  String _vehiclePlate = 'أ ب ج 4821 — فان الطاقم 01';
  bool _isUpdating = false;
  List<ShuttleStopItem> _stops = [
    ShuttleStopItem(
      id: 1,
      staffName: 'أ. سارة العتيبي',
      staffRole: 'تمريض منزلي',
      patientName: 'سليمان بن فهد الراجحي',
      zoneName: 'حي النرجس — شمال الرياض',
      addressNotes: 'فيلا 14 — شارع أنس بن مالك',
      state: 'dropped_off',
    ),
    ShuttleStopItem(
      id: 2,
      staffName: 'أ. نورة القحطاني',
      staffRole: 'علاج طبيعي منزلي',
      patientName: 'أمينة بنت سالم الشهري',
      zoneName: 'حي الملقا — شمال الرياض',
      addressNotes: 'مجمع الياسمين السكني — بوابة 2',
      state: 'pending',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _loadShuttleFromOdoo();
  }

  Future<void> _loadShuttleFromOdoo() async {
    try {
      final res = await http
          .get(Uri.parse(ApiEndpoints.homeCareShuttleTrips))
          .timeout(const Duration(seconds: 4));
      if (res.statusCode == 200) {
        final decoded = jsonDecode(res.body) as Map<String, dynamic>;
        final trips = decoded['trips'] as List<dynamic>? ?? [];
        if (trips.isNotEmpty && mounted) {
          final first = trips.first as Map<String, dynamic>;
          final rawStops = first['stops'] as List<dynamic>? ?? [];
          if (rawStops.isNotEmpty) {
            setState(() {
              _tripRef = (first['ref'] ?? _tripRef).toString();
              _vehiclePlate = (first['vehicle_plate'] ?? _vehiclePlate).toString();
              _stops = rawStops.map((s) {
                final m = s as Map<String, dynamic>;
                return ShuttleStopItem(
                  id: (m['id'] as num?)?.toInt() ?? 0,
                  staffName: (m['staff_name'] ?? 'ممارس ميداني').toString(),
                  staffRole: (m['staff_role_label'] ?? 'تمريض منزلي').toString(),
                  patientName: (m['patient_name'] ?? 'مريض').toString(),
                  zoneName: (m['zone_name'] ?? 'الرياض').toString(),
                  addressNotes: (m['address_notes'] ?? '').toString(),
                  state: (m['state'] ?? 'pending').toString(),
                );
              }).toList();
            });
          }
        }
      }
    } catch (_) {
      // Keep local fallback stops when offline
    }
  }

  Future<void> _triggerStopAction(ShuttleStopItem stop, String action) async {
    setState(() => _isUpdating = true);
    try {
      await http
          .post(
            Uri.parse(ApiEndpoints.homeCareShuttleStopAction),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'stop_id': stop.id, 'action': action}),
          )
          .timeout(const Duration(seconds: 4));
    } catch (_) {
      // Update optimistically in offline mode
    }
    if (!mounted) return;
    setState(() {
      stop.state = action == 'dropoff' ? 'dropped_off' : 'picked_up';
      _isUpdating = false;
    });
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
      SnackBar(
        content: Text(
          action == 'dropoff'
              ? 'تم توثيق إنزال ${stop.staffName} عند منزل المريض بنجاح'
              : 'تم توثيق استلام ${stop.staffName} للعودة للمقر بنجاح',
        ),
        backgroundColor: AppColors.primaryTeal,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final droppedCount = _stops.where((s) => s.state != 'pending').length;
    final pickedCount = _stops.where((s) => s.state == 'picked_up').length;

    return Container(
      margin: const EdgeInsets.only(top: AppSpacing.md),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.getSurface(context),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.primaryTeal.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primaryTeal.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.commute_rounded, color: AppColors.primaryTeal, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'رحلة نقل الطاقم متعددة المحطات ($_tripRef)',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: AppColors.getHeading(context),
                      ),
                    ),
                    Text(
                      '$_vehiclePlate • إنزال: $droppedCount/${_stops.length} • عودة: $pickedCount/${_stops.length}',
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
          const SizedBox(height: 12),
          ..._stops.asMap().entries.map((entry) {
            final idx = entry.key + 1;
            final stop = entry.value;
            final isPending = stop.state == 'pending';
            final isDropped = stop.state == 'dropped_off';
            final isPicked = stop.state == 'picked_up';

            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.getBackground(context),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isPicked
                      ? AppColors.accentEmerald.withValues(alpha: 0.4)
                      : AppColors.getBorder(context),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 12,
                        backgroundColor: isPicked ? AppColors.accentEmerald : AppColors.primaryTeal,
                        child: Text(
                          '$idx',
                          style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '${stop.staffName} (${stop.staffRole})',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: AppColors.getHeading(context),
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: (isPicked ? AppColors.accentEmerald : AppColors.primaryTeal).withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          isPending ? 'بالمركبة' : (isDropped ? 'بالموقع' : 'تمت العودة'),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: isPicked ? AppColors.accentEmerald : AppColors.primaryTeal,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'المريض: ${stop.patientName} • ${stop.zoneName}',
                    style: TextStyle(fontSize: 12, color: AppColors.getTextSecondary(context)),
                  ),
                  if (stop.addressNotes.isNotEmpty)
                    Text(
                      stop.addressNotes,
                      style: TextStyle(fontSize: 12, color: AppColors.getTextSecondary(context)),
                    ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: (_isUpdating || !isPending)
                              ? null
                              : () => _triggerStopAction(stop, 'dropoff'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryTeal,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                          icon: const Icon(Icons.person_pin_circle_rounded, size: 16),
                          label: const Text('تم إنزال الطاقم', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: (_isUpdating || !isDropped)
                              ? null
                              : () => _triggerStopAction(stop, 'pickup'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.accentEmerald,
                            side: const BorderSide(color: AppColors.accentEmerald),
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                          icon: const Icon(Icons.assignment_turned_in_rounded, size: 16),
                          label: const Text('تم استلام الطاقم للعودة', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
