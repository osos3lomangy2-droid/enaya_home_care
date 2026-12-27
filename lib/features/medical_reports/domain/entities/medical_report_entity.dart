import 'package:equatable/equatable.dart';

enum MedicalReportType {
  lab,
  radiology,
  rehab,
  clinicalSummary;

  static MedicalReportType fromString(String? val) {
    switch (val?.toLowerCase()) {
      case 'radiology':
        return MedicalReportType.radiology;
      case 'rehab':
        return MedicalReportType.rehab;
      case 'clinical_summary':
        return MedicalReportType.clinicalSummary;
      case 'lab':
      default:
        return MedicalReportType.lab;
    }
  }

  String get labelAr {
    switch (this) {
      case MedicalReportType.lab:
        return 'تحاليل مخبرية';
      case MedicalReportType.radiology:
        return 'أشعة وتصوير';
      case MedicalReportType.rehab:
        return 'تقييم تأهيلي';
      case MedicalReportType.clinicalSummary:
        return 'تقرير سريري';
    }
  }
}

enum MedicalReportStatus {
  normal,
  abnormal,
  critical;

  static MedicalReportStatus fromString(String? val) {
    switch (val?.toLowerCase()) {
      case 'abnormal':
        return MedicalReportStatus.abnormal;
      case 'critical':
        return MedicalReportStatus.critical;
      case 'normal':
      default:
        return MedicalReportStatus.normal;
    }
  }

  String get labelAr {
    switch (this) {
      case MedicalReportStatus.normal:
        return 'طبيعي ومستقر';
      case MedicalReportStatus.abnormal:
        return 'يتطلب متابعة';
      case MedicalReportStatus.critical:
        return 'حرج وعاجل';
    }
  }
}

class MedicalReportEntity extends Equatable {
  final int id;
  final String reportNumber;
  final String title;
  final int patientId;
  final String patientName;
  final String patientMrn;
  final int? doctorId;
  final String doctorName;
  final MedicalReportType reportType;
  final String reportTypeLabel;
  final DateTime date;
  final String laboratoryName;
  final String state;
  final String resultValue;
  final String normalRange;
  final MedicalReportStatus statusFlag;
  final String statusFlagLabel;
  final String summary;
  final String recommendations;
  final bool hasPdf;
  final String downloadUrl;

  const MedicalReportEntity({
    required this.id,
    required this.reportNumber,
    required this.title,
    required this.patientId,
    required this.patientName,
    required this.patientMrn,
    this.doctorId,
    required this.doctorName,
    required this.reportType,
    required this.reportTypeLabel,
    required this.date,
    required this.laboratoryName,
    required this.state,
    required this.resultValue,
    required this.normalRange,
    required this.statusFlag,
    required this.statusFlagLabel,
    required this.summary,
    required this.recommendations,
    required this.hasPdf,
    required this.downloadUrl,
  });

  @override
  List<Object?> get props => [
        id,
        reportNumber,
        title,
        patientId,
        patientName,
        patientMrn,
        doctorId,
        doctorName,
        reportType,
        date,
        laboratoryName,
        state,
        resultValue,
        normalRange,
        statusFlag,
        summary,
        recommendations,
        hasPdf,
        downloadUrl,
      ];
}
