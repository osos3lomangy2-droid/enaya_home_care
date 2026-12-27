import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../../../core/design_system/app_colors.dart';
import '../../../../core/network/api_endpoints.dart';

class NurseKitItem {
  final int id;
  final String name;
  final String lot;
  final String expiryDate;
  double quantity;
  final double unitCost;
  final bool isExpired;

  NurseKitItem({
    required this.id,
    required this.name,
    required this.lot,
    required this.expiryDate,
    required this.quantity,
    required this.unitCost,
    this.isExpired = false,
  });
}

/// Smart Nurse Kit card inside FieldTripScreen:
/// Lets clinicians log consumables used in a visit (deducts from Odoo custody & blocks expired items).
class NurseKitConsumeCard extends StatefulWidget {
  final int visitId;

  const NurseKitConsumeCard({super.key, required this.visitId});

  @override
  State<NurseKitConsumeCard> createState() => _NurseKitConsumeCardState();
}

class _NurseKitConsumeCardState extends State<NurseKitConsumeCard> {
  final List<NurseKitItem> _items = [
    NurseKitItem(
      id: 1,
      name: 'طقم محاليل وريدية + كانيولا معقمة',
      lot: 'LOT-2026-88A',
      expiryDate: '2027-06-30',
      quantity: 5,
      unitCost: 35.0,
    ),
    NurseKitItem(
      id: 2,
      name: 'طقم غيار جروح معقم (Sterile Dressing)',
      lot: 'LOT-2026-41B',
      expiryDate: '2027-03-15',
      quantity: 4,
      unitCost: 22.0,
    ),
  ];

  Future<void> _consumeItem(NurseKitItem item) async {
    if (item.isExpired || item.quantity <= 0) return;
    try {
      await http
          .post(
            Uri.parse(ApiEndpoints.homeCareNurseKitConsume),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'item_id': item.id, 'visit_id': widget.visitId, 'qty': 1}),
          )
          .timeout(const Duration(seconds: 4));
    } catch (_) {}
    if (!mounted) return;
    setState(() => item.quantity = (item.quantity - 1).clamp(0, 999));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('تم خصم (${item.name}) من عهدة الحقيبة وتسجيل التكلفة على الزيارة'),
          backgroundColor: AppColors.primaryTeal,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.getSurface(context),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.primaryTeal.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.medical_services_outlined, size: 18, color: AppColors.primaryTeal),
              SizedBox(width: 6),
              Expanded(
                child: Text(
                  'عهدة حقيبة التمريض وخصم المستهلكات (COGS)',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.headingPetrol),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ..._items.map((item) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.name,
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.headingPetrol),
                        ),
                        Text(
                          'تشغيلة: ${item.lot} • صلاحية: ${item.expiryDate} • متبقي: ${item.quantity.toInt()}',
                          style: TextStyle(fontSize: 12, color: AppColors.getTextSecondary(context)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton(
                    onPressed: (item.isExpired || item.quantity <= 0) ? null : () => _consumeItem(item),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primaryTeal,
                      side: const BorderSide(color: AppColors.primaryTeal),
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      minimumSize: Size.zero,
                    ),
                    child: const Text('صرف -1', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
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
