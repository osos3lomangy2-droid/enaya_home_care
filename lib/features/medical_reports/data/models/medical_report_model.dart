import '../../domain/entities/medical_report_entity.dart';

class MedicalReportModel extends MedicalReportEntity {
  const MedicalReportModel({
    required super.id,
    required super.reportNumber,
    required super.title,
    required super.patientId,
    required super.patientName,
    required super.patientMrn,
    super.doctorId,
    required super.doctorName,
    required super.reportType,
    required super.reportTypeLabel,
    required super.date,
    required super.laboratoryName,
    required super.state,
    required super.resultValue,
    required super.normalRange,
    required super.statusFlag,
    required super.statusFlagLabel,
    required super.summary,
    required super.recommendations,
    required super.hasPdf,
    required super.downloadUrl,
  });

  factory MedicalReportModel.fromJson(Map<String, dynamic> json) {
    DateTime parsedDate;
    try {
      parsedDate = DateTime.parse(json['date'] ?? '');
    } catch (_) {
      parsedDate = DateTime.now();
    }

    final typeStr = json['report_type'] as String?;
    final reportType = MedicalReportType.fromString(typeStr);

    final statusStr = json['status_flag'] as String?;
    final statusFlag = MedicalReportStatus.fromString(statusStr);

    return MedicalReportModel(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      reportNumber: json['report_number'] ?? '',
      title: json['title'] ?? '',
      patientId: json['patient_id'] is int ? json['patient_id'] : int.tryParse(json['patient_id']?.toString() ?? '0') ?? 0,
      patientName: json['patient_name'] ?? 'عبدالرحمن الشهري',
      patientMrn: json['patient_mrn'] ?? 'MRN-2026-9021',
      doctorId: json['doctor_id'] is int ? json['doctor_id'] : null,
      doctorName: json['doctor_name'] ?? 'د. خالد عبد الرحمن',
      reportType: reportType,
      reportTypeLabel: json['report_type_label'] ?? reportType.labelAr,
      date: parsedDate,
      laboratoryName: json['laboratory_name'] ?? 'مختبر العالمية للرعاية المنزلية المركزي',
      state: json['state'] ?? 'confirmed',
      resultValue: json['result_value'] ?? '',
      normalRange: json['normal_range'] ?? '',
      statusFlag: statusFlag,
      statusFlagLabel: json['status_flag_label'] ?? statusFlag.labelAr,
      summary: json['summary'] ?? '',
      recommendations: json['recommendations'] ?? '',
      hasPdf: json['has_pdf'] is bool ? json['has_pdf'] : true,
      downloadUrl: json['download_url'] ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'report_number': reportNumber,
        'title': title,
        'patient_id': patientId,
        'patient_name': patientName,
        'patient_mrn': patientMrn,
        'doctor_id': doctorId,
        'doctor_name': doctorName,
        'report_type': reportType.name,
        'report_type_label': reportTypeLabel,
        'date': date.toIso8601String(),
        'laboratory_name': laboratoryName,
        'state': state,
        'result_value': resultValue,
        'normal_range': normalRange,
        'status_flag': statusFlag.name,
        'status_flag_label': statusFlagLabel,
        'summary': summary,
        'recommendations': recommendations,
        'has_pdf': hasPdf,
        'download_url': downloadUrl,
      };
}
