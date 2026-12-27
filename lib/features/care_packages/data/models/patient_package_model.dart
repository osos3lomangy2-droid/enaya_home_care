import '../../domain/entities/patient_package_entity.dart';

class PatientPackageModel extends PatientPackageEntity {
  const PatientPackageModel({
    required super.id,
    required super.name,
    required super.patientId,
    required super.patientName,
    required super.patientMrn,
    required super.packageId,
    required super.packageName,
    required super.category,
    required super.categoryLabel,
    required super.totalSessions,
    required super.consumedSessions,
    required super.remainingSessions,
    required super.startDate,
    required super.expiryDate,
    required super.state,
    required super.stateLabel,
  });

  factory PatientPackageModel.fromJson(Map<String, dynamic> json) {
    final rawState = (json['state'] ?? 'active').toString().toLowerCase();
    final state = switch (rawState) {
      'completed' => PatientPackageState.completed,
      'expired' => PatientPackageState.expired,
      'cancelled' => PatientPackageState.cancelled,
      _ => PatientPackageState.active,
    };

    final defaultStateLabel = switch (state) {
      PatientPackageState.active => 'سارية ونشطة',
      PatientPackageState.completed => 'مكتملة ومستنفذة',
      PatientPackageState.expired => 'منتهية',
      PatientPackageState.cancelled => 'ملغاة',
    };

    final total = json['total_sessions'] is int
        ? json['total_sessions'] as int
        : int.tryParse('${json['total_sessions']}') ?? 10;
    final consumed = json['consumed_sessions'] is int
        ? json['consumed_sessions'] as int
        : int.tryParse('${json['consumed_sessions']}') ?? 0;
    final remaining = json['remaining_sessions'] is int
        ? json['remaining_sessions'] as int
        : (total - consumed).clamp(0, total);

    return PatientPackageModel(
      id: json['id'] is int ? json['id'] as int : int.tryParse('${json['id']}') ?? 0,
      name: (json['name'] ?? '').toString(),
      patientId: json['patient_id'] is int
          ? json['patient_id'] as int
          : int.tryParse('${json['patient_id']}') ?? 101,
      patientName: (json['patient_name'] ?? 'عبدالرحمن الشهري').toString(),
      patientMrn: (json['patient_mrn'] ?? 'MRN-2026-9021').toString(),
      packageId: json['package_id'] is int
          ? json['package_id'] as int
          : int.tryParse('${json['package_id']}') ?? 0,
      packageName: (json['package_name'] ?? '').toString(),
      category: (json['category'] ?? 'physiotherapy').toString(),
      categoryLabel: (json['category_label'] ?? 'علاج طبيعي وتأهيل').toString(),
      totalSessions: total,
      consumedSessions: consumed,
      remainingSessions: remaining,
      startDate: (json['start_date'] ?? '').toString(),
      expiryDate: (json['expiry_date'] ?? '').toString(),
      state: state,
      stateLabel: (json['state_label'] ?? defaultStateLabel).toString(),
    );
  }
}

