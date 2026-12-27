class CaregiverAccess {
  final String id;
  final String name;
  final String phone;
  final String relationLabel;
  final bool canBook;
  final bool canViewRecords;
  final bool canPay;

  const CaregiverAccess({
    required this.id,
    required this.name,
    required this.phone,
    required this.relationLabel,
    this.canBook = true,
    this.canViewRecords = true,
    this.canPay = true,
  });
}

class FamilyMember {
  final String id;
  final int? patientId;
  final String name;
  final String relationship; // 'self', 'father', 'mother', 'child', 'other'
  final String relationshipLabel;
  final int age;
  final String gender; // 'male', 'female'
  final String? nationalId;
  final String? chronicDiseases;
  final String? mrn;

  const FamilyMember({
    required this.id,
    this.patientId,
    required this.name,
    required this.relationship,
    required this.relationshipLabel,
    required this.age,
    required this.gender,
    this.nationalId,
    this.chronicDiseases,
    this.mrn,
  });

  bool get isSelf => relationship == 'self';

  static const List<FamilyMember> defaultFamily = [
    FamilyMember(
      id: 'self',
      name: 'صاحب الحساب (أنا)',
      relationship: 'self',
      relationshipLabel: 'ملفي الشخصي',
      age: 32,
      gender: 'male',
      chronicDiseases: 'لا يوجد',
    ),
    FamilyMember(
      id: 'father',
      name: 'الوالد - فهد بن ناصر',
      relationship: 'father',
      relationshipLabel: 'الوالد',
      age: 68,
      gender: 'male',
      chronicDiseases: 'ضغط الدم، السكري، تأهيل حركي',
      mrn: 'EN-84921',
    ),
    FamilyMember(
      id: 'mother',
      name: 'الوالدة - حصة العتيبي',
      relationship: 'mother',
      relationshipLabel: 'الوالدة',
      age: 63,
      gender: 'female',
      chronicDiseases: 'خشونة مفاصل الركبة',
      mrn: 'EN-84922',
    ),
  ];

  static const List<CaregiverAccess> defaultCaregivers = [
    CaregiverAccess(
      id: 'cg_1',
      name: 'سلمان فهد',
      phone: '0551122334',
      relationLabel: 'الابن (مرافق مفوض)',
      canBook: true,
      canViewRecords: true,
      canPay: true,
    ),
  ];
}
