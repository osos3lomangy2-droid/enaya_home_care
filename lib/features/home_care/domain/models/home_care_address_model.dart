class HomeCareAddress {
  final String id;
  final String title; // 'المنزل الرئيسي', 'منزل الوالد', 'الاستراحة'
  final String district;
  final String street;
  final String buildingNumber;
  final String fullAddress;
  final String? nationalAddressShortCode;
  final double latitude;
  final double longitude;
  final bool isDefault;

  const HomeCareAddress({
    required this.id,
    required this.title,
    required this.district,
    required this.street,
    required this.buildingNumber,
    required this.fullAddress,
    this.nationalAddressShortCode,
    required this.latitude,
    required this.longitude,
    this.isDefault = false,
  });

  static const List<HomeCareAddress> defaultAddresses = [
    HomeCareAddress(
      id: 'addr_1',
      title: 'منزلي (الرياض - حي الياسمين)',
      district: 'حي الياسمين',
      street: 'شارع أنس بن مالك',
      buildingNumber: 'عمارة 24، شقة 5',
      fullAddress: 'الرياض - حي الياسمين - شارع أنس بن مالك - مبنى 24',
      nationalAddressShortCode: 'RYDH-3491',
      latitude: 24.8194,
      longitude: 46.6341,
      isDefault: true,
    ),
    HomeCareAddress(
      id: 'addr_2',
      title: 'منزل الوالد (الرياض - حي النرجس)',
      district: 'حي النرجس',
      street: 'شارع الأمير فيصل بن بندر',
      buildingNumber: 'فيلا رقم 12',
      fullAddress: 'الرياض - حي النرجس - شارع الأمير فيصل - فيلا 12',
      nationalAddressShortCode: 'RYDH-8820',
      latitude: 24.8320,
      longitude: 46.6610,
      isDefault: false,
    ),
  ];
}
