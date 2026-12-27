import 'package:equatable/equatable.dart';

enum HomeCareVisitStatus {
  assigned,
  enRoute,
  arrived,
  inProgress,
  completed,
  cancelled;

  String get label {
    switch (this) {
      case HomeCareVisitStatus.assigned:
        return 'تم التعيين';
      case HomeCareVisitStatus.enRoute:
        return 'في الطريق للمريض';
      case HomeCareVisitStatus.arrived:
        return 'تم الوصول للمنزل';
      case HomeCareVisitStatus.inProgress:
        return 'الخدمة جارية';
      case HomeCareVisitStatus.completed:
        return 'مكتملة وموثقة';
      case HomeCareVisitStatus.cancelled:
        return 'ملغاة';
    }
  }

  static HomeCareVisitStatus fromString(String? status) {
    switch (status?.toLowerCase()) {
      case 'en_route':
      case 'enroute':
        return HomeCareVisitStatus.enRoute;
      case 'arrived':
        return HomeCareVisitStatus.arrived;
      case 'in_progress':
      case 'inprogress':
        return HomeCareVisitStatus.inProgress;
      case 'completed':
      case 'closed':
        return HomeCareVisitStatus.completed;
      case 'cancelled':
        return HomeCareVisitStatus.cancelled;
      case 'assigned':
      default:
        return HomeCareVisitStatus.assigned;
    }
  }

  String toApiString() {
    switch (this) {
      case HomeCareVisitStatus.assigned:
        return 'assigned';
      case HomeCareVisitStatus.enRoute:
        return 'en_route';
      case HomeCareVisitStatus.arrived:
        return 'arrived';
      case HomeCareVisitStatus.inProgress:
        return 'in_progress';
      case HomeCareVisitStatus.completed:
        return 'completed';
      case HomeCareVisitStatus.cancelled:
        return 'cancelled';
    }
  }
}

class HomeCareVitals extends Equatable {
  final int? systolic;
  final int? diastolic;
  final int? heartRate;
  final int? spo2;
  final double? temperature;
  final int? bloodSugar;

  const HomeCareVitals({
    this.systolic,
    this.diastolic,
    this.heartRate,
    this.spo2,
    this.temperature,
    this.bloodSugar,
  });

  bool get isEmpty =>
      systolic == null &&
      diastolic == null &&
      heartRate == null &&
      spo2 == null &&
      temperature == null &&
      bloodSugar == null;

  String get bloodPressureLabel {
    if (systolic != null && diastolic != null) {
      return '$systolic / $diastolic ملم زئبق';
    }
    return '-- / --';
  }

  HomeCareVitals copyWith({
    int? systolic,
    int? diastolic,
    int? heartRate,
    int? spo2,
    double? temperature,
    int? bloodSugar,
  }) {
    return HomeCareVitals(
      systolic: systolic ?? this.systolic,
      diastolic: diastolic ?? this.diastolic,
      heartRate: heartRate ?? this.heartRate,
      spo2: spo2 ?? this.spo2,
      temperature: temperature ?? this.temperature,
      bloodSugar: bloodSugar ?? this.bloodSugar,
    );
  }

  Map<String, dynamic> toJson() => {
        'systolic': systolic,
        'diastolic': diastolic,
        'heart_rate': heartRate,
        'spo2': spo2,
        'temperature': temperature,
        'blood_sugar': bloodSugar,
      };

  factory HomeCareVitals.fromJson(Map<String, dynamic> json) {
    return HomeCareVitals(
      systolic: json['systolic'] as int?,
      diastolic: json['diastolic'] as int?,
      heartRate: json['heart_rate'] as int?,
      spo2: json['spo2'] as int?,
      temperature: (json['temperature'] as num?)?.toDouble(),
      bloodSugar: json['blood_sugar'] as int?,
    );
  }

  @override
  List<Object?> get props => [
        systolic,
        diastolic,
        heartRate,
        spo2,
        temperature,
        bloodSugar,
      ];
}

class HomeCareVisitModel extends Equatable {
  final int id;
  final String visitNumber;
  final String serviceTitle;
  final String serviceCategory;
  final String patientName;
  final String patientPhone;
  final String patientMrn;
  final int patientAge;
  final String patientGender;
  final List<String> chronicDiseases;
  final String addressDistrict;
  final String addressStreet;
  final String nationalShortCode;
  final double latitude;
  final double longitude;
  final HomeCareVisitStatus status;
  final DateTime scheduledTime;
  final String timeSlot;
  final String nurseName;
  final String doctorName;
  final String driverName;
  final String clinicalNotes;
  final HomeCareVitals vitals;
  final bool isUrgent;
  final List<String> consumables;
  final String doctorAssessment;
  final List<String> prescriptions;
  final bool isHospitalAdmissionNeeded;

  const HomeCareVisitModel({
    required this.id,
    required this.visitNumber,
    required this.serviceTitle,
    required this.serviceCategory,
    required this.patientName,
    required this.patientPhone,
    required this.patientMrn,
    required this.patientAge,
    required this.patientGender,
    this.chronicDiseases = const [],
    required this.addressDistrict,
    required this.addressStreet,
    this.nationalShortCode = '',
    required this.latitude,
    required this.longitude,
    required this.status,
    required this.scheduledTime,
    this.timeSlot = 'صباحي (10:00 ص - 12:00 م)',
    this.nurseName = '',
    this.doctorName = '',
    this.driverName = '',
    this.clinicalNotes = '',
    this.vitals = const HomeCareVitals(),
    this.isUrgent = false,
    this.consumables = const [],
    this.doctorAssessment = '',
    this.prescriptions = const [],
    this.isHospitalAdmissionNeeded = false,
  });

  String get fullAddress =>
      '$addressDistrict، $addressStreet ${nationalShortCode.isNotEmpty ? '($nationalShortCode)' : ''}';

  HomeCareVisitModel copyWith({
    int? id,
    String? visitNumber,
    String? serviceTitle,
    String? serviceCategory,
    String? patientName,
    String? patientPhone,
    String? patientMrn,
    int? patientAge,
    String? patientGender,
    List<String>? chronicDiseases,
    String? addressDistrict,
    String? addressStreet,
    String? nationalShortCode,
    double? latitude,
    double? longitude,
    HomeCareVisitStatus? status,
    DateTime? scheduledTime,
    String? timeSlot,
    String? nurseName,
    String? doctorName,
    String? driverName,
    String? clinicalNotes,
    HomeCareVitals? vitals,
    bool? isUrgent,
    List<String>? consumables,
    String? doctorAssessment,
    List<String>? prescriptions,
    bool? isHospitalAdmissionNeeded,
  }) {
    return HomeCareVisitModel(
      id: id ?? this.id,
      visitNumber: visitNumber ?? this.visitNumber,
      serviceTitle: serviceTitle ?? this.serviceTitle,
      serviceCategory: serviceCategory ?? this.serviceCategory,
      patientName: patientName ?? this.patientName,
      patientPhone: patientPhone ?? this.patientPhone,
      patientMrn: patientMrn ?? this.patientMrn,
      patientAge: patientAge ?? this.patientAge,
      patientGender: patientGender ?? this.patientGender,
      chronicDiseases: chronicDiseases ?? this.chronicDiseases,
      addressDistrict: addressDistrict ?? this.addressDistrict,
      addressStreet: addressStreet ?? this.addressStreet,
      nationalShortCode: nationalShortCode ?? this.nationalShortCode,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      status: status ?? this.status,
      scheduledTime: scheduledTime ?? this.scheduledTime,
      timeSlot: timeSlot ?? this.timeSlot,
      nurseName: nurseName ?? this.nurseName,
      doctorName: doctorName ?? this.doctorName,
      driverName: driverName ?? this.driverName,
      clinicalNotes: clinicalNotes ?? this.clinicalNotes,
      vitals: vitals ?? this.vitals,
      isUrgent: isUrgent ?? this.isUrgent,
      consumables: consumables ?? this.consumables,
      doctorAssessment: doctorAssessment ?? this.doctorAssessment,
      prescriptions: prescriptions ?? this.prescriptions,
      isHospitalAdmissionNeeded:
          isHospitalAdmissionNeeded ?? this.isHospitalAdmissionNeeded,
    );
  }

  factory HomeCareVisitModel.fromJson(Map<String, dynamic> json) {
    return HomeCareVisitModel(
      id: json['id'] as int? ?? 0,
      visitNumber: json['visit_number'] as String? ?? 'HC-2026-0000',
      serviceTitle: json['service_title'] as String? ?? 'خدمة رعاية منزلية',
      serviceCategory: json['service_category'] as String? ?? 'nursing',
      patientName: json['patient_name'] as String? ?? '',
      patientPhone: json['patient_phone'] as String? ?? '',
      patientMrn: json['patient_mrn'] as String? ?? '',
      patientAge: json['patient_age'] as int? ?? 0,
      patientGender: json['patient_gender'] as String? ?? 'male',
      chronicDiseases: (json['chronic_diseases'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      addressDistrict: json['district'] as String? ?? '',
      addressStreet: json['street'] as String? ?? '',
      nationalShortCode: json['national_short_code'] as String? ?? '',
      latitude: (json['latitude'] as num?)?.toDouble() ?? 24.7958,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 46.6190,
      status: HomeCareVisitStatus.fromString(json['status'] as String?),
      scheduledTime: json['scheduled_time'] != null &&
              json['scheduled_time'].toString().isNotEmpty
          ? DateTime.tryParse(json['scheduled_time'].toString()) ??
              DateTime.now()
          : DateTime.now(),
      timeSlot: json['time_slot'] as String? ?? 'صباحي (10:00 ص - 12:00 م)',
      nurseName: json['nurse_name'] as String? ?? '',
      doctorName: json['doctor_name'] as String? ?? '',
      driverName: json['driver_name'] as String? ?? '',
      clinicalNotes: json['clinical_notes'] as String? ?? '',
      vitals: json['vitals'] != null && json['vitals'] is Map<String, dynamic>
          ? HomeCareVitals.fromJson(json['vitals'] as Map<String, dynamic>)
          : const HomeCareVitals(),
      isUrgent: json['is_urgent'] as bool? ?? false,
      consumables: const ['شاش فضي معقم', 'محلول ملحي نورمال سالين', 'شريط فحص سكر'],
      doctorAssessment: json['doctor_assessment'] as String? ?? '',
      prescriptions: (json['prescriptions'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      isHospitalAdmissionNeeded:
          json['is_hospital_admission_needed'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'visit_number': visitNumber,
        'service_title': serviceTitle,
        'service_category': serviceCategory,
        'patient_name': patientName,
        'patient_phone': patientPhone,
        'patient_mrn': patientMrn,
        'patient_age': patientAge,
        'patient_gender': patientGender,
        'chronic_diseases': chronicDiseases,
        'district': addressDistrict,
        'street': addressStreet,
        'national_short_code': nationalShortCode,
        'latitude': latitude,
        'longitude': longitude,
        'status': status.toApiString(),
        'scheduled_time': scheduledTime.toIso8601String(),
        'time_slot': timeSlot,
        'nurse_name': nurseName,
        'doctor_name': doctorName,
        'driver_name': driverName,
        'clinical_notes': clinicalNotes,
        'vitals': vitals.toJson(),
        'is_urgent': isUrgent,
        'doctor_assessment': doctorAssessment,
        'prescriptions': prescriptions,
        'is_hospital_admission_needed': isHospitalAdmissionNeeded,
      };

  static List<HomeCareVisitModel> sampleVisits() {
    return [
      HomeCareVisitModel(
        id: 101,
        visitNumber: 'HC-2026-0412',
        serviceTitle: 'زيارة تمريضية وغيار جروح سكرية متقدمة',
        serviceCategory: 'nursing',
        patientName: 'عبدالرحمن الشهري',
        patientPhone: '0570108550',
        patientMrn: 'MRN-2026-9021',
        patientAge: 68,
        patientGender: 'male',
        chronicDiseases: const ['السكري من النوع الثاني', 'ارتفاع ضغط الدم'],
        addressDistrict: 'حي الملقا',
        addressStreet: 'طريق أنس بن مالك، فيلا 14',
        nationalShortCode: 'RNAD4129',
        latitude: 24.7958,
        longitude: 46.6190,
        status: HomeCareVisitStatus.enRoute,
        scheduledTime: DateTime.now().add(const Duration(hours: 1)),
        timeSlot: 'صباحي (10:00 ص - 12:00 م)',
        nurseName: 'أ. مريم السالم',
        doctorName: 'د. خالد القحطاني',
        driverName: 'أحمد العنزي (سائق نقل الطاقم)',
        clinicalNotes: 'المريض يعاني من قرحة قدم سكرية بالقدم اليمنى تتطلب غيار معقم وفحص السكر.',
        vitals: const HomeCareVitals(
          systolic: 135,
          diastolic: 85,
          heartRate: 74,
          spo2: 98,
          temperature: 36.8,
          bloodSugar: 142,
        ),
        consumables: const ['شاش فضي معقم', 'محلول ملحي نورمال سالين', 'شريط فحص سكر'],
      ),
      HomeCareVisitModel(
        id: 102,
        visitNumber: 'HC-2026-0415',
        serviceTitle: 'تقييم طبي استشاري منزلي ومتابعة ما بعد العمليات',
        serviceCategory: 'doctor',
        patientName: 'نورة بنت عبدالله السبيعي',
        patientPhone: '0559988776',
        patientMrn: 'MRN-44912',
        patientAge: 74,
        patientGender: 'female',
        chronicDiseases: const ['قصور عضلة القلب', 'هشاشة العظام'],
        addressDistrict: 'حي الياسمين',
        addressStreet: 'شارع القادسية، عمارة الأمل شقة 6',
        nationalShortCode: 'YASM8821',
        latitude: 24.8210,
        longitude: 46.6450,
        status: HomeCareVisitStatus.assigned,
        scheduledTime: DateTime.now().add(const Duration(hours: 3)),
        timeSlot: 'مسائي (01:00 م - 03:00 م)',
        nurseName: 'أ. مريم السالم',
        doctorName: 'د. خالد القحطاني',
        driverName: 'فهد المطيري (سائق نقل الطاقم)',
        clinicalNotes: 'متابعة انتظام أدوية القلب وضبط جرعات مدرات البول وفحص الوذمة المحيطية.',
      ),
      HomeCareVisitModel(
        id: 103,
        visitNumber: 'HC-2026-0420',
        serviceTitle: 'سحب عينات مخبرية منزلية',
        serviceCategory: 'lab',
        patientName: 'سلطان فهد القحطاني',
        patientPhone: '0543322110',
        patientMrn: 'MRN-90231',
        patientAge: 52,
        patientGender: 'male',
        chronicDiseases: const ['ربو شعبي حاد'],
        addressDistrict: 'حي النرجس',
        addressStreet: 'شارع رقم 42، مبنى 9',
        nationalShortCode: 'NRGS3310',
        latitude: 24.8450,
        longitude: 46.6620,
        status: HomeCareVisitStatus.assigned,
        scheduledTime: DateTime.now().add(const Duration(hours: 4)),
        timeSlot: 'مسائي (04:00 م - 06:00 م)',
        driverName: 'أحمد العنزي (سائق نقل الطاقم)',
        isUrgent: true,
        clinicalNotes: 'توصية بالتوجه لأقرب طوارئ (997) عند استمرار انخفاض تشبع الأكسجين.',
      ),
    ];
  }

  @override
  List<Object?> get props => [
        id,
        visitNumber,
        serviceTitle,
        serviceCategory,
        patientName,
        patientPhone,
        patientMrn,
        patientAge,
        patientGender,
        chronicDiseases,
        addressDistrict,
        addressStreet,
        nationalShortCode,
        latitude,
        longitude,
        status,
        scheduledTime,
        timeSlot,
        nurseName,
        doctorName,
        driverName,
        clinicalNotes,
        vitals,
        isUrgent,
        consumables,
        doctorAssessment,
        prescriptions,
        isHospitalAdmissionNeeded,
      ];
}
