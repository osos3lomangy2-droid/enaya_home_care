import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/design_system/app_colors.dart';
import '../../../../core/design_system/app_spacing.dart';
import '../../../../core/utils/platform_utils.dart';
import '../../data/services/google_maps_route_service.dart';
import '../../domain/models/home_care_visit_model.dart';

class PatientFieldTrackingDialog extends StatefulWidget {
  final HomeCareVisitModel visit;

  const PatientFieldTrackingDialog({
    super.key,
    required this.visit,
  });

  static Future<void> show(BuildContext context, HomeCareVisitModel visit) {
    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (_) => PatientFieldTrackingDialog(visit: visit),
    );
  }

  @override
  State<PatientFieldTrackingDialog> createState() => _PatientFieldTrackingDialogState();
}

class _PatientFieldTrackingDialogState extends State<PatientFieldTrackingDialog> {
  GoogleMapController? _mapController;
  RouteResult? _routeResult;
  late LatLng _patientPos;
  late LatLng _ambulancePos;

  bool get _isGoogleMapsSupported => AppPlatformUtils.isGoogleMapsSupported;

  @override
  void initState() {
    super.initState();
    _patientPos = LatLng(widget.visit.latitude, widget.visit.longitude);
    // Ambulance starting location (offset ~4km south-east or HQ)
    _ambulancePos = LatLng(
      widget.visit.latitude - 0.035,
      widget.visit.longitude + 0.025,
    );
    _loadRoute();
  }

  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }

  Future<void> _loadRoute() async {
    final result = await GoogleMapsRouteService.computeRoute(
      origin: _ambulancePos,
      destination: _patientPos,
    );
    if (mounted) {
      setState(() {
        _routeResult = result;
      });
    }
  }

  Future<void> _makeCall(String phone) async {
    final uri = Uri.parse('tel:${phone.replaceAll(RegExp(r'\s+'), '')}');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  Future<void> _openWhatsApp(String phone) async {
    final clean = phone.replaceAll(RegExp(r'\D'), '');
    final uri = Uri.parse('https://wa.me/966$clean');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final surface = AppColors.getSurface(context);

    final duration = _routeResult?.formattedDuration ?? '12 دقيقة';
    final distance = _routeResult?.formattedDistance ?? '4.8 كم';

    return Dialog.fullscreen(
      child: Scaffold(
        backgroundColor: surface,
        appBar: AppBar(
          backgroundColor: surface,
          elevation: 1,
          leading: IconButton(
            icon: const Icon(Icons.close_rounded),
            onPressed: () => Navigator.pop(context),
          ),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'تتبع وصول الطاقم الطبي',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              Text(
                'رقم الزيارة: ${widget.visit.visitNumber}',
                style: TextStyle(fontSize: 12, color: AppColors.getTextSecondary(context)),
              ),
            ],
          ),
        ),
        body: Column(
          children: [
            // Map Canvas
            Expanded(
              child: Stack(
                children: [
                  if (_isGoogleMapsSupported)
                    GoogleMap(
                      initialCameraPosition: CameraPosition(
                        target: _patientPos,
                        zoom: 13,
                      ),
                      onMapCreated: (ctrl) => _mapController = ctrl,
                      markers: {
                        Marker(
                          markerId: const MarkerId('patient_destination'),
                          position: _patientPos,
                          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
                          infoWindow: InfoWindow(
                            title: 'موقع منزلك',
                            snippet: widget.visit.fullAddress,
                          ),
                        ),
                        Marker(
                          markerId: const MarkerId('ambulance_car'),
                          position: _ambulancePos,
                          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
                          infoWindow: const InfoWindow(
                            title: 'سيارة الرعاية الطبية',
                            snippet: 'في الطريق إليك',
                          ),
                        ),
                      },
                      polylines: {
                        if (_routeResult != null && _routeResult!.polylinePoints.isNotEmpty)
                          Polyline(
                            polylineId: const PolylineId('patient_tracking_route'),
                            points: _routeResult!.polylinePoints,
                            color: AppColors.primaryTeal,
                            width: 5,
                          ),
                      },
                      myLocationButtonEnabled: false,
                      zoomControlsEnabled: false,
                    )
                  else
                    Container(
                      color: AppColors.darkBackground,
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.near_me_rounded, color: AppColors.primaryTeal, size: 48),
                            const SizedBox(height: 8),
                            Text(
                              'تتبع مباشر لمسار الزيارة: $distance ($duration)',
                              style: const TextStyle(color: Colors.white, fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                    ),

                  // Top Status Float Card
                  Positioned(
                    top: 16,
                    left: 16,
                    right: 16,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: surface.withValues(alpha: 0.95),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.getBorder(context)),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.08),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppColors.primaryTeal.withValues(alpha: 0.1),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.directions_car_filled_rounded,
                              color: AppColors.primaryTeal,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'الفريق في الطريق إلى منزلك',
                                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'الوقت المقدر للوصول: $duration ($distance)',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppColors.primaryTeal,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.accentEmerald.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text(
                              'جاري التنقل',
                              style: TextStyle(fontSize: 12, color: AppColors.accentEmerald, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Bottom Staff & Actions Sheet
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: surface,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -3),
                  ),
                ],
              ),
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 24,
                          backgroundColor: AppColors.primaryTeal.withValues(alpha: 0.15),
                          child: const Icon(Icons.person_rounded, color: AppColors.primaryTeal, size: 28),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.visit.nurseName.isNotEmpty
                                    ? widget.visit.nurseName
                                    : 'فريق الرعاية المنزلية',
                                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'الخدمة: ${widget.visit.serviceTitle}',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.getTextSecondary(context),
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Call button
                        IconButton.filledTonal(
                          style: IconButton.styleFrom(
                            backgroundColor: AppColors.accentEmerald.withValues(alpha: 0.15),
                            foregroundColor: AppColors.accentEmerald,
                          ),
                          icon: const Icon(Icons.phone_rounded, size: 20),
                          onPressed: () => _makeCall(widget.visit.patientPhone),
                        ),
                        const SizedBox(width: 6),
                        // WhatsApp button
                        IconButton.filledTonal(
                          style: IconButton.styleFrom(
                            backgroundColor: AppColors.primaryTeal.withValues(alpha: 0.15),
                            foregroundColor: AppColors.primaryTeal,
                          ),
                          icon: const Icon(Icons.chat_bubble_outline_rounded, size: 20),
                          onPressed: () => _openWhatsApp(widget.visit.patientPhone),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'العنوان: ${widget.visit.fullAddress}',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.getTextSecondary(context),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
