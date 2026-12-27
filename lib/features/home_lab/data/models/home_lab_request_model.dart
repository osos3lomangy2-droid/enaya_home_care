import '../../domain/entities/home_lab_request_entity.dart';

class HomeLabRequestModel extends HomeLabRequestEntity {
  const HomeLabRequestModel({
    required super.id,
    required super.name,
    required super.patientId,
    required super.patientName,
    required super.patientMrn,
    required super.testPanel,
    required super.testPanelName,
    required super.phlebotomistName,
    required super.scheduledDate,
    required super.sampleBarcode,
    required super.fastingHoursRequired,
    required super.preparationInstructions,
    required super.resultsSummary,
    required super.totalPrice,
    required super.state,
    required super.stateName,
    required super.notes,
  });

  factory HomeLabRequestModel.fromJson(Map<String, dynamic> json) {
    return HomeLabRequestModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: (json['name'] ?? '').toString(),
      patientId: (json['patient_id'] as num?)?.toInt() ?? 101,
      patientName: (json['patient_name'] ?? 'عبدالرحمن الشهري').toString(),
      patientMrn: (json['patient_mrn'] ?? 'MRN-2026-9021').toString(),
      testPanel: (json['test_panel'] ?? 'cbc_chem').toString(),
      testPanelName: (json['test_panel_name'] ??
              'صورة دم كاملة ووظائف الكلى والكبد')
          .toString(),
      phlebotomistName:
          (json['phlebotomist_name'] ?? 'أ. ياسر الحربي').toString(),
      scheduledDate: (json['scheduled_date'] ?? '').toString(),
      sampleBarcode: (json['sample_barcode'] ?? 'BC-LAB-9021-X').toString(),
      fastingHoursRequired:
          (json['fasting_hours_required'] as num?)?.toInt() ?? 8,
      preparationInstructions:
          (json['preparation_instructions'] ?? '').toString(),
      resultsSummary: (json['results_summary'] ?? '').toString(),
      totalPrice: (json['total_price'] as num?)?.toDouble() ?? 280.0,
      state: (json['state'] ?? 'sample_collected').toString(),
      stateName: (json['state_name'] ?? 'تم سحب ونقل العينة').toString(),
      notes: (json['notes'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'patient_id': patientId,
      'patient_name': patientName,
      'patient_mrn': patientMrn,
      'test_panel': testPanel,
      'test_panel_name': testPanelName,
      'phlebotomist_name': phlebotomistName,
      'scheduled_date': scheduledDate,
      'sample_barcode': sampleBarcode,
      'fasting_hours_required': fastingHoursRequired,
      'preparation_instructions': preparationInstructions,
      'results_summary': resultsSummary,
      'total_price': totalPrice,
      'state': state,
      'state_name': stateName,
      'notes': notes,
    };
  }
}

