import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import '../../../../core/design_system/app_colors.dart';
import '../../../../core/utils/platform_utils.dart';
import '../../domain/models/location_address_model.dart';

class LocationMapDialog extends StatefulWidget {
  final double? initialLatitude;
  final double? initialLongitude;

  const LocationMapDialog({
    super.key,
    this.initialLatitude,
    this.initialLongitude,
  });

  static Future<LocationAddressModel?> show(
    BuildContext context, {
    double? initialLatitude,
    double? initialLongitude,
  }) {
    return showDialog<LocationAddressModel>(
      context: context,
      barrierDismissible: true,
      builder: (_) => LocationMapDialog(
        initialLatitude: initialLatitude,
        initialLongitude: initialLongitude,
      ),
    );
  }

  @override
  State<LocationMapDialog> createState() => _LocationMapDialogState();
}

class _LocationMapDialogState extends State<LocationMapDialog> {
  GoogleMapController? _mapController;
  LatLng? selectedLocation;
  Marker? marker;
  String? selectedAddress;
  bool isLoading = false;
  bool isLocating = false;

  final LatLng _defaultRiyadh = const LatLng(24.7958, 46.6190);

  @override
  void initState() {
    super.initState();
    if (widget.initialLatitude != null && widget.initialLongitude != null) {
      final pos = LatLng(widget.initialLatitude!, widget.initialLongitude!);
      selectedLocation = pos;
      marker = Marker(
        markerId: const MarkerId('initial_pin'),
        position: pos,
      );
      _getAddressFromCoordinates(pos);
    } else {
      selectedLocation = _defaultRiyadh;
      marker = Marker(
        markerId: const MarkerId('default_pin'),
        position: _defaultRiyadh,
      );
      _getAddressFromCoordinates(_defaultRiyadh);
    }
  }

  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }

  Future<void> _getAddressFromCoordinates(LatLng location) async {
    setState(() {
      isLoading = true;
      selectedAddress = null;
    });

    try {
      final Geocoding geocoding = Geocoding();
      final placemarks = await geocoding.placemarkFromCoordinates(
        location.latitude,
        location.longitude,
      );

      if (placemarks.isNotEmpty) {
        final place = placemarks[0];
        final parts = <String>[];

        if (place.subLocality?.isNotEmpty == true) {
          parts.add(place.subLocality!);
        } else if (place.locality?.isNotEmpty == true) {
          parts.add(place.locality!);
        }
        if (place.street?.isNotEmpty == true) {
          parts.add(place.street!);
        }
        if (place.administrativeArea?.isNotEmpty == true) {
          parts.add(place.administrativeArea!);
        }

        final address = parts.isNotEmpty
            ? parts.join(' - ')
            : 'الرياض (${location.latitude.toStringAsFixed(4)}, ${location.longitude.toStringAsFixed(4)})';

        if (mounted) {
          setState(() {
            selectedAddress = address;
            isLoading = false;
          });
        }
      } else {
        if (mounted) {
          setState(() {
            selectedAddress = 'الرياض (${location.latitude.toStringAsFixed(4)}, ${location.longitude.toStringAsFixed(4)})';
            isLoading = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          selectedAddress = 'الرياض (${location.latitude.toStringAsFixed(4)}, ${location.longitude.toStringAsFixed(4)})';
          isLoading = false;
        });
      }
    }
  }

  Future<void> _locateCurrentPosition() async {
    setState(() => isLocating = true);
    try {
      LocationPermission perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.always || perm == LocationPermission.whileInUse) {
        final pos = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
            timeLimit: Duration(seconds: 7),
          ),
        );
        final target = LatLng(pos.latitude, pos.longitude);
        setState(() {
          selectedLocation = target;
          marker = Marker(
            markerId: const MarkerId('gps_pin'),
            position: target,
          );
        });
        _mapController?.animateCamera(
          CameraUpdate.newCameraPosition(
            CameraPosition(target: target, zoom: 16),
          ),
        );
        await _getAddressFromCoordinates(target);
      }
    } catch (_) {}
    if (mounted) {
      setState(() => isLocating = false);
    }
  }

  void _onMapTapped(LatLng pos) {
    setState(() {
      selectedLocation = pos;
      marker = Marker(
        markerId: const MarkerId('selected_pin'),
        position: pos,
      );
    });
    _getAddressFromCoordinates(pos);
  }

  @override
  Widget build(BuildContext context) {
    final surface = AppColors.getSurface(context);
    final border = AppColors.getBorder(context);

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        width: MediaQuery.of(context).size.width,
        height: MediaQuery.of(context).size.height * 0.85,
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              color: AppColors.primaryTeal,
              child: Row(
                children: [
                  const Icon(Icons.location_on, color: Colors.white, size: 22),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'تحديد موقع المنزل على الخريطة',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded, color: Colors.white),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),

            // Address display card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: border),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.pin_drop_rounded, color: AppColors.primaryTeal, size: 18),
                      SizedBox(width: 6),
                      Text(
                        'العنوان المحدد:',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  if (isLoading)
                    Row(
                      children: [
                        const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primaryTeal),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          'جاري جلب بيانات العنوان من الخريطة...',
                          style: TextStyle(fontSize: 12, color: AppColors.getTextSecondary(context)),
                        ),
                      ],
                    )
                  else
                    Row(
                      children: [
                        const Icon(Icons.check_circle_rounded, color: AppColors.accentEmerald, size: 18),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            selectedAddress ?? 'انقر على الخريطة لتحديد الموقع بدقة',
                            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),

            // Interactive Map View
            Expanded(
              child: Stack(
                children: [
                  if (AppPlatformUtils.isGoogleMapsSupported)
                    GoogleMap(
                      mapType: MapType.normal,
                      zoomGesturesEnabled: true,
                      scrollGesturesEnabled: true,
                      rotateGesturesEnabled: true,
                      tiltGesturesEnabled: true,
                      initialCameraPosition: CameraPosition(
                        target: selectedLocation ?? _defaultRiyadh,
                        zoom: 15,
                      ),
                      onMapCreated: (ctrl) => _mapController = ctrl,
                      markers: marker != null ? {marker!} : {},
                      onTap: _onMapTapped,
                      myLocationEnabled: true,
                      myLocationButtonEnabled: false,
                      zoomControlsEnabled: false,
                    )
                  else
                    _buildDesktopCanvas(),

                  // GPS locate button
                  Positioned(
                    bottom: 16,
                    right: 16,
                    child: FloatingActionButton.small(
                      heroTag: 'map_gps_locate_btn',
                      backgroundColor: AppColors.getSurface(context),
                      foregroundColor: AppColors.primaryTeal,
                      onPressed: isLocating ? null : _locateCurrentPosition,
                      child: isLocating
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primaryTeal),
                            )
                          : const Icon(Icons.my_location_rounded),
                    ),
                  ),

                  // Hint badge
                  Positioned(
                    top: 10,
                    left: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.75),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.touch_app_rounded, color: Colors.white, size: 14),
                          const SizedBox(width: 4),
                          Text(
                            AppPlatformUtils.isGoogleMapsSupported
                                ? 'انقر على أي نقطة لتغيير الموقع'
                                : 'معاينة الخريطة التفاعلية (Windows/Desktop)',
                            style: const TextStyle(color: Colors.white, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Footer actions
            Container(
              padding: const EdgeInsets.all(14),
              color: surface,
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('إلغاء'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryTeal,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      onPressed: (isLoading || selectedLocation == null)
                          ? null
                          : () {
                              final result = LocationAddressModel(
                                location: selectedLocation!,
                                address: selectedAddress ?? 'الرياض',
                              );
                              Navigator.of(context).pop(result);
                            },
                      icon: const Icon(Icons.check_rounded, size: 18),
                      label: const Text(
                        'تأكيد واختيار الموقع',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDesktopCanvas() {
    return LayoutBuilder(
      builder: (context, constraints) {
        return GestureDetector(
          onTapDown: (details) {
            final dx = (details.localPosition.dx / constraints.maxWidth) - 0.5;
            final dy = (details.localPosition.dy / constraints.maxHeight) - 0.5;
            final newLat = 24.7958 - (dy * 0.08);
            final newLng = 46.6190 + (dx * 0.08);
            _onMapTapped(LatLng(newLat, newLng));
          },
          child: Container(
            color: AppColors.darkBackground,
            child: Stack(
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: _DesktopMapGridPainter(),
                  ),
                ),
                Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.black87,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.primaryTeal),
                        ),
                        child: Text(
                          selectedLocation != null
                              ? '${selectedLocation!.latitude.toStringAsFixed(4)}, ${selectedLocation!.longitude.toStringAsFixed(4)}'
                              : 'الرياض',
                          style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Icon(
                        Icons.location_pin,
                        color: AppColors.primaryTeal,
                        size: 42,
                      ),
                    ],
                  ),
                ),
                Positioned(
                  bottom: 16,
                  left: 16,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.7),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text(
                      'محاكي الخريطة لبيئة Windows • انقر لتحديد الموقع',
                      style: TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _DesktopMapGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = AppColors.darkSurface
      ..strokeWidth = 1.0;

    final roadPaint = Paint()
      ..color = AppColors.darkBorder
      ..strokeWidth = 3.0;

    final highwayPaint = Paint()
      ..color = AppColors.lightTextSecondary
      ..strokeWidth = 5.0;

    for (double x = 0; x < size.width; x += 40) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (double y = 0; y < size.height; y += 40) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    canvas.drawLine(Offset(size.width * 0.2, 0), Offset(size.width * 0.8, size.height), highwayPaint);
    canvas.drawLine(Offset(0, size.height * 0.4), Offset(size.width, size.height * 0.6), highwayPaint);
    canvas.drawLine(Offset(size.width * 0.5, 0), Offset(size.width * 0.5, size.height), roadPaint);
    canvas.drawLine(Offset(0, size.height * 0.5), Offset(size.width, size.height * 0.5), roadPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
