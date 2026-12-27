import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../../../core/design_system/app_colors.dart';
import '../../../../core/design_system/app_spacing.dart';
import '../../../../core/utils/platform_utils.dart';
import '../../data/services/google_maps_route_service.dart';
import '../../domain/models/home_care_address_model.dart';

class LocationPickerSheet extends StatefulWidget {
  final HomeCareAddress? initialAddress;

  const LocationPickerSheet({
    super.key,
    this.initialAddress,
  });

  static Future<HomeCareAddress?> show(
    BuildContext context, {
    HomeCareAddress? initialAddress,
  }) {
    return showModalBottomSheet<HomeCareAddress>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => LocationPickerSheet(initialAddress: initialAddress),
    );
  }

  @override
  State<LocationPickerSheet> createState() => _LocationPickerSheetState();
}

class _LocationPickerSheetState extends State<LocationPickerSheet> {
  late TextEditingController _titleCtrl;
  late TextEditingController _districtCtrl;
  late TextEditingController _streetCtrl;
  late TextEditingController _buildingCtrl;
  late TextEditingController _shortCodeCtrl;

  late double _latitude;
  late double _longitude;
  bool _isLocating = false;
  GoogleMapController? _mapController;

  bool get _isGoogleMapsSupported => AppPlatformUtils.isGoogleMapsSupported;

  final List<Map<String, dynamic>> _quickDistricts = [
    {
      'name': 'حي الملقا',
      'lat': 24.7958,
      'lng': 46.6190,
      'code': 'RNAD4129',
    },
    {
      'name': 'حي الياسمين',
      'lat': 24.8194,
      'lng': 46.6341,
      'code': 'RYDH-3491',
    },
    {
      'name': 'حي النرجس',
      'lat': 24.8320,
      'lng': 46.6610,
      'code': 'RYDH-8820',
    },
    {
      'name': 'حي الصحافة',
      'lat': 24.7820,
      'lng': 46.6430,
      'code': 'SHFA-2104',
    },
    {
      'name': 'حي حطين',
      'lat': 24.7700,
      'lng': 46.6100,
      'code': 'HTTN-5521',
    },
    {
      'name': 'حي العليا',
      'lat': 24.7000,
      'lng': 46.6800,
      'code': 'OLYA-1022',
    },
  ];

  @override
  void initState() {
    super.initState();
    final init = widget.initialAddress;
    _titleCtrl = TextEditingController(text: init?.title ?? '');
    _districtCtrl = TextEditingController(text: init?.district ?? '');
    _streetCtrl = TextEditingController(text: init?.street ?? '');
    _buildingCtrl = TextEditingController(text: init?.buildingNumber ?? '');
    _shortCodeCtrl = TextEditingController(text: init?.nationalAddressShortCode ?? '');
    _latitude = init?.latitude ?? 24.7136;
    _longitude = init?.longitude ?? 46.6753;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _districtCtrl.dispose();
    _streetCtrl.dispose();
    _buildingCtrl.dispose();
    _shortCodeCtrl.dispose();
    _mapController?.dispose();
    super.dispose();
  }

  Future<void> _updateLocation(double lat, double lng) async {
    setState(() {
      _latitude = lat;
      _longitude = lng;
    });

    _mapController?.animateCamera(
      CameraUpdate.newLatLng(LatLng(lat, lng)),
    );

    // Reverse geocode to get street / district
    final geo = await GoogleMapsRouteService.reverseGeocode(LatLng(lat, lng));
    if (mounted) {
      if (geo['district']?.isNotEmpty == true) {
        _districtCtrl.text = geo['district']!;
      }
      if (geo['street']?.isNotEmpty == true) {
        _streetCtrl.text = geo['street']!;
      }
    }
  }

  Future<void> _detectCurrentLocation() async {
    setState(() => _isLocating = true);
    final pos = await GoogleMapsRouteService.getCurrentPosition();
    if (mounted) {
      if (pos != null) {
        await _updateLocation(pos.latitude, pos.longitude);
        _mapController?.animateCamera(
          CameraUpdate.newCameraPosition(
            CameraPosition(
              target: LatLng(pos.latitude, pos.longitude),
              zoom: 16,
            ),
          ),
        );
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('تم تحديد موقعك بدقة عبر GPS'),
              backgroundColor: AppColors.primaryTeal,
              duration: Duration(seconds: 2),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('تعذر تحديد الموقع تلقائياً. يرجى تفعيل خدمة الموقع أو اختيار الموقع من الخريطة.'),
              backgroundColor: AppColors.headingPetrol,
              duration: Duration(seconds: 3),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
      setState(() => _isLocating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final surfaceColor = AppColors.getSurface(context);

    return Container(
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(bottom: bottomInset),
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.90,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle
          Center(
            child: Container(
              margin: const EdgeInsets.only(top: 12, bottom: 8),
              width: 44,
              height: 5,
              decoration: BoxDecoration(
                color: Colors.grey.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),

          // Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 4),
            child: Row(
              children: [
                const Icon(Icons.pin_drop_rounded, color: AppColors.primaryTeal, size: 24),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'تحديد موقع المنزل على الخريطة',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          const Divider(height: 1),

          // Body
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Map Canvas / GoogleMap
                  _buildMapContainer(),
                  const SizedBox(height: AppSpacing.md),

                  // Quick districts
                  const Text(
                    'اختيار سريع من أحياء الرياض الشائعة:',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _quickDistricts.map((d) {
                      final isSelected = _districtCtrl.text == d['name'];
                      return ChoiceChip(
                        label: Text(
                          d['name'] as String,
                          style: TextStyle(
                            fontSize: 12,
                            color: isSelected ? Colors.white : AppColors.getTextPrimary(context),
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                        selected: isSelected,
                        selectedColor: AppColors.primaryTeal,
                        onSelected: (val) {
                          if (val) {
                            _districtCtrl.text = d['name'] as String;
                            _shortCodeCtrl.text = d['code'] as String;
                            _updateLocation(d['lat'] as double, d['lng'] as double);
                          }
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // Form Fields
                  _buildTextField(
                    controller: _titleCtrl,
                    label: 'مسمى العنوان (مثال: فيلا العائلة، منزل الوالد)',
                    icon: Icons.bookmark_outline_rounded,
                  ),
                  const SizedBox(height: 10),

                  Row(
                    children: [
                      Expanded(
                        child: _buildTextField(
                          controller: _districtCtrl,
                          label: 'الحي',
                          icon: Icons.location_city_rounded,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _buildTextField(
                          controller: _shortCodeCtrl,
                          label: 'الرمز الوطني المختصر',
                          icon: Icons.qr_code_rounded,
                          hint: 'مثال: RNAD4129',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  Row(
                    children: [
                      Expanded(
                        child: _buildTextField(
                          controller: _streetCtrl,
                          label: 'الشارع',
                          icon: Icons.signpost_outlined,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _buildTextField(
                          controller: _buildingCtrl,
                          label: 'المبنى / الفيلا',
                          icon: Icons.home_outlined,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // Confirm Button
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryTeal,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      elevation: 2,
                    ),
                    onPressed: () {
                      final newAddress = HomeCareAddress(
                        id: 'ADDR-${DateTime.now().millisecondsSinceEpoch}',
                        title: _titleCtrl.text.trim().isNotEmpty
                            ? _titleCtrl.text.trim()
                            : 'عنوان المنزل',
                        district: _districtCtrl.text.trim().isNotEmpty
                            ? _districtCtrl.text.trim()
                            : 'الرياض',
                        street: _streetCtrl.text.trim().isNotEmpty
                            ? _streetCtrl.text.trim()
                            : 'شارع رئيسي',
                        buildingNumber: _buildingCtrl.text.trim().isNotEmpty
                            ? _buildingCtrl.text.trim()
                            : 'مبنى 1',
                        fullAddress:
                            'الرياض - ${_districtCtrl.text.trim()} - ${_streetCtrl.text.trim()} - ${_buildingCtrl.text.trim()}',
                        latitude: _latitude,
                        longitude: _longitude,
                        nationalAddressShortCode: _shortCodeCtrl.text.trim().isNotEmpty
                            ? _shortCodeCtrl.text.trim().toUpperCase()
                            : null,
                        isDefault: false,
                      );
                      Navigator.pop(context, newAddress);
                    },
                    icon: const Icon(Icons.check_circle_rounded),
                    label: const Text(
                      'تأكيد وحفظ العنوان لطلب الخدمة',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMapContainer() {
    return Container(
      height: 220,
      decoration: BoxDecoration(
        color: AppColors.lightBorder,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.getBorder(context)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          if (_isGoogleMapsSupported)
            GoogleMap(
              initialCameraPosition: CameraPosition(
                target: LatLng(_latitude, _longitude),
                zoom: 15,
              ),
              onMapCreated: (ctrl) => _mapController = ctrl,
              onTap: (latLng) => _updateLocation(latLng.latitude, latLng.longitude),
              markers: {
                Marker(
                  markerId: const MarkerId('picked_location'),
                  position: LatLng(_latitude, _longitude),
                  draggable: true,
                  onDragEnd: (pos) => _updateLocation(pos.latitude, pos.longitude),
                  infoWindow: InfoWindow(title: _titleCtrl.text),
                ),
              },
              myLocationButtonEnabled: false,
              zoomControlsEnabled: false,
            )
          else
            // Test / Windows desktop safe preview canvas
            Container(
              color: AppColors.darkSurface,
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.map_rounded, color: AppColors.primaryTeal, size: 40),
                    const SizedBox(height: 6),
                    Text(
                      'Google Maps (${_latitude.toStringAsFixed(4)}, ${_longitude.toStringAsFixed(4)})',
                      style: const TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),

          // Real-time Coordinates overlay badge
          Positioned(
            top: 10,
            left: 10,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.65),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                'Lat: ${_latitude.toStringAsFixed(4)} | Lng: ${_longitude.toStringAsFixed(4)}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),

          // Locate Me GPS button
          Positioned(
            bottom: 12,
            right: 12,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: AppColors.primaryTeal,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                elevation: 4,
              ),
              onPressed: _isLocating ? null : _detectCurrentLocation,
              icon: _isLocating
                  ? const SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.my_location_rounded, size: 16),
              label: const Text(
                'موقعي الحالي',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    String? hint,
  }) {
    return TextFormField(
      controller: controller,
      style: const TextStyle(fontSize: 13),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        labelStyle: TextStyle(
          fontSize: 12,
          color: AppColors.getTextSecondary(context),
        ),
        prefixIcon: Icon(icon, color: AppColors.primaryTeal, size: 20),
        filled: true,
        fillColor: AppColors.getPrimaryLight(context).withValues(alpha: 0.3),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.getBorder(context)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.getBorder(context)),
        ),
        focusedBorder: const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
          borderSide: BorderSide(color: AppColors.primaryTeal, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      ),
    );
  }
}
