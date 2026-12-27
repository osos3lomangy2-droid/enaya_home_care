import '../../domain/entities/appointment_entity.dart';

class PrescriptionItemModel extends PrescriptionItemEntity {
  const PrescriptionItemModel({
    required super.medicine,
    required super.dosage,
    required super.frequency,
    required super.duration,
    required super.instructions,
  });

  factory PrescriptionItemModel.fromJson(Map<String, dynamic> json) {
    return PrescriptionItemModel(
      medicine: json['medicine'] ?? '',
      dosage: json['dosage'] ?? '',
      frequency: json['frequency'] ?? '',
      duration: json['duration'] ?? '',
      instructions: json['instructions'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'medicine': medicine,
      'dosage': dosage,
      'frequency': frequency,
      'duration': duration,
      'instructions': instructions,
    };
  }
}

class AppointmentModel extends AppointmentEntity {
  const AppointmentModel({
    required super.id,
    required super.name,
    required super.doctorName,
    required super.specialization,
    required super.appointmentDate,
    required super.state,
    required super.stateLabel,
    required super.fee,
    required super.diagnosis,
    required super.prescriptions,
  });

  factory AppointmentModel.fromJson(Map<String, dynamic> json) {
    var rawList = json['prescriptions'] as List? ?? [];
    List<PrescriptionItemModel> items =
        rawList.map((e) => PrescriptionItemModel.fromJson(e)).toList();

    return AppointmentModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      doctorName: json['doctor_name'] ?? '',
      specialization: json['specialization'] ?? '',
      appointmentDate: json['appointment_date'] ?? '',
      state: json['state'] ?? '',
      stateLabel: json['state_label'] ?? '',
      fee: (json['fee'] as num?)?.toDouble() ?? 0.0,
      diagnosis: json['diagnosis'] ?? '',
      prescriptions: items,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'doctor_name': doctorName,
      'specialization': specialization,
      'appointment_date': appointmentDate,
      'state': state,
      'state_label': stateLabel,
      'fee': fee,
      'diagnosis': diagnosis,
      'prescriptions': prescriptions
          .map((p) => (p as PrescriptionItemModel).toJson())
          .toList(),
    };
  }
}
