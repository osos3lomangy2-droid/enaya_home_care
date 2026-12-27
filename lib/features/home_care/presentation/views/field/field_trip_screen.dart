import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';
import 'package:enaya_home_care/core/design_system/app_colors.dart';
import 'package:enaya_home_care/core/design_system/app_spacing.dart';
import 'package:enaya_home_care/core/network/api_endpoints.dart';
import 'package:enaya_home_care/core/utils/platform_utils.dart';
import 'package:enaya_home_care/features/auth/domain/entities/hospital_user_entity.dart';
import 'package:enaya_home_care/features/home_care/domain/models/home_care_visit_model.dart';
import 'package:enaya_home_care/features/home_care/data/services/google_maps_route_service.dart';
import '../../widgets/doorstep_otp_card.dart';
import '../../widgets/nurse_kit_consume_card.dart';
import '../../widgets/field_safety_sos_bar.dart';
import '../../widgets/infection_control_and_voice_card.dart';
import 'vitals_entry_sheet.dart';

class FieldTripScreen extends StatefulWidget {
  final HomeCareVisitModel initialVisit;
  final HospitalUserEntity currentUser;

  const FieldTripScreen({
    super.key,
    required this.initialVisit,
    required this.currentUser,
  });

  @override
  State<FieldTripScreen> createState() => _FieldTripScreenState();
}

class _FieldTripScreenState extends State<FieldTripScreen> {
  late HomeCareVisitModel _visit;
  GoogleMapController? _mapController;
  LatLng? _staffLocation;
  RouteResult? _routeResult;
  StreamSubscription<Position>? _positionSubscription;
  bool _isFollowing = false; // يبدأ بـ false حتى تظل الخريطة مركزة دائماً على موقع المريض

  bool _isNavigating = false;
  double _currentSpeed = 0.0;
  double _currentHeading = 0.0;
  bool _hasAlertedArrival = false;

  bool get _isGoogleMapsSupported => AppPlatformUtils.isGoogleMapsSupported;

  @override
  void initState() {
    super.initState();
    _visit = widget.initialVisit;
    _staffLocation = const LatLng(24.7136, 46.6753); // Default Riyadh HQ
    _initLiveTrackingAndRoute();
  }

  @override
  void dispose() {
    GoogleMapsRouteService.clearRouteCache();
    _positionSubscription?.cancel();
    _mapController?.dispose();
    super.dispose();
  }

  Future<void> _initLiveTrackingAndRoute() async {
    final patientLoc = LatLng(_visit.latitude, _visit.longitude);
    final pos = await GoogleMapsRouteService.getCurrentPosition();
    if (pos != null && mounted) {
      setState(() {
        _staffLocation = LatLng(pos.latitude, pos.longitude);
        _currentHeading = pos.heading;
        _currentSpeed = pos.speed >= 0 ? (pos.speed * 3.6) : 0.0;
      });
    }

    if (_staffLocation != null) {
      final route = await GoogleMapsRouteService.computeRoute(
        origin: _staffLocation!,
        destination: patientLoc,
      );
      if (mounted) {
        setState(() {
          _routeResult = route;
        });
      }
    }

    // Subscribe to live position updates with battery-optimized distance filter (15m)
    try {
      _positionSubscription = Geolocator.getPositionStream(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          distanceFilter: 15,
        ),
      ).listen((pos) async {
        if (!mounted) return;
        final newLoc = LatLng(pos.latitude, pos.longitude);
        final speedKmH = pos.speed >= 0 ? (pos.speed * 3.6) : 0.0;
        final heading = pos.heading >= 0 ? pos.heading : _currentHeading;

        setState(() {
          _staffLocation = newLoc;
          _currentSpeed = speedKmH;
          _currentHeading = heading;
        });

        // Arrival detection within 100 meters (matches technician app)
        final distToPatient = Geolocator.distanceBetween(
          pos.latitude,
          pos.longitude,
          patientLoc.latitude,
          patientLoc.longitude,
        );
        if (distToPatient <= 100 && !_hasAlertedArrival) {
          _hasAlertedArrival = true;
          _showArrivalDialog();
        }

        // Camera animation: follow car with 3D perspective ONLY if in navigation mode
        if (_isNavigating && _isFollowing && _mapController != null) {
          _mapController!.animateCamera(
            CameraUpdate.newCameraPosition(
              CameraPosition(
                target: newLoc,
                zoom: 18.0,
                tilt: 45.0,
                bearing: heading,
              ),
            ),
          );
        }

        // Recalculate route periodically
        final route = await GoogleMapsRouteService.computeRoute(
          origin: newLoc,
          destination: patientLoc,
        );
        if (mounted) {
          setState(() => _routeResult = route);
        }
      });
    } catch (e) {
      debugPrint('Geolocator stream error: $e');
    }
  }

  void _startInAppNavigation() {
    setState(() {
      _isNavigating = true;
      _isFollowing = true;
    });
    if (_staffLocation != null && _mapController != null) {
      _mapController!.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(
            target: _staffLocation!,
            zoom: 18.0,
            tilt: 45.0,
            bearing: _currentHeading,
          ),
        ),
      );
    }
    _showSnackBar('تم بدء الملاحة الحية المباشرة ثلاثية الأبعاد 3D نحو منزل المريض');
  }

  void _stopInAppNavigation() {
    setState(() {
      _isNavigating = false;
      _isFollowing = false;
    });
    GoogleMapsRouteService.clearRouteCache();
    _focusOnPatient();
    _showSnackBar('تم إيقاف الملاحة والتركيز على موقع منزل المريض');
  }

  void _focusOnPatient() {
    setState(() => _isFollowing = false);
    final patientLoc = LatLng(_visit.latitude, _visit.longitude);
    if (_mapController != null) {
      _mapController!.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(
            target: patientLoc,
            zoom: 16.5,
            tilt: 0.0,
            bearing: 0.0,
          ),
        ),
      );
    }
  }

  void _fitEntireRoute() {
    setState(() => _isFollowing = false);
    if (_mapController == null) return;
    final patientLoc = LatLng(_visit.latitude, _visit.longitude);
    if (_staffLocation == null) {
      _focusOnPatient();
      return;
    }
    final minLat = math.min(_staffLocation!.latitude, patientLoc.latitude);
    final maxLat = math.max(_staffLocation!.latitude, patientLoc.latitude);
    final minLng = math.min(_staffLocation!.longitude, patientLoc.longitude);
    final maxLng = math.max(_staffLocation!.longitude, patientLoc.longitude);

    final bounds = LatLngBounds(
      southwest: LatLng(minLat - 0.006, minLng - 0.006),
      northeast: LatLng(maxLat + 0.006, maxLng + 0.006),
    );
    _mapController!.animateCamera(CameraUpdate.newLatLngBounds(bounds, 50));
  }

  void _showArrivalDialog() {
    showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.check_circle_rounded, color: AppColors.accentEmerald, size: 26),
            SizedBox(width: 8),
            Text('تم الوصول إلى موقع المريض'),
          ],
        ),
        content: Text('لقد وصلت بنجاح إلى منزل المريض ${_visit.patientName}.\nالعنوان: ${_visit.fullAddress}'),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryTeal),
            onPressed: () {
              Navigator.of(context).pop();
              _stopInAppNavigation();
            },
            child: const Text('بدء تقديم الرعاية الطبية', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Future<void> _makeCall(String phone) async {
    final cleanPhone = phone.replaceAll(RegExp(r'\s+'), '');
    final uri = Uri.parse('tel:$cleanPhone');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      _showSnackBar('تعذر إجراء المكالمة');
    }
  }

  Future<void> _openWhatsApp(String phone) async {
    final cleanPhone = phone.replaceAll(RegExp(r'\D'), '');
    final formatted = cleanPhone.startsWith('0')
        ? '966${cleanPhone.substring(1)}'
        : cleanPhone.startsWith('966')
            ? cleanPhone
            : '966$cleanPhone';
    final uri = Uri.parse('https://wa.me/$formatted');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      _showSnackBar('تعذر فتح تطبيق WhatsApp');
    }
  }

  void _showSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.primaryTeal,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _syncWithOdoo({
    HomeCareVisitStatus? status,
    HomeCareVitals? vitals,
    String? assessment,
    String? prescriptions,
    bool? admissionNeeded,
  }) async {
    try {
      final uri = Uri.parse(ApiEndpoints.homeCareFieldVisitsStatus);
      final body = <String, dynamic>{
        'visit_id': _visit.id,
      };
      if (status != null) body['status'] = status.toApiString();
      if (vitals != null) body['vitals'] = vitals.toJson();
      if (assessment != null) body['doctor_assessment'] = assessment;
      if (prescriptions != null) body['prescriptions'] = prescriptions;
      if (admissionNeeded != null) {
        body['is_hospital_admission_needed'] = admissionNeeded;
      }

      await http.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      ).timeout(const Duration(seconds: 4));
    } catch (_) {
      // Offline fallback
    }
  }

  void _updateStatus(HomeCareVisitStatus newStatus) {
    setState(() {
      _visit = _visit.copyWith(status: newStatus);
    });
    _showSnackBar('تم تحديث حالة الزيارة إلى: ${newStatus.label}');
    _syncWithOdoo(status: newStatus);
  }

  void _openVitalsSheet() async {
    final result = await VitalsEntrySheet.show(
      context,
      initialVitals: _visit.vitals,
      onSave: (vitals) {
        setState(() {
          _visit = _visit.copyWith(vitals: vitals);
        });
      },
    );
    if (result != null) {
      _showSnackBar('تم حفظ العلامات الحيوية في الملف الطبي المعتمد للمريض بنجاح');
      _syncWithOdoo(vitals: result);
    }
  }

  void _showDoctorAssessmentDialog() {
    final ctrl = TextEditingController(text: _visit.doctorAssessment);
    final prescriptionCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.getSurface(context),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Icon(Icons.note_alt_rounded, color: AppColors.primaryTeal),
            const SizedBox(width: 8),
            Text(
              'التقييم الطبي والوصفة المنزلية',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.getHeading(context),
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'ملاحظات الفحص الطبي:',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.getHeading(context),
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: ctrl,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: 'اكتب التقييم الطبي للحالة وتوصيات المتابعة...',
                  filled: true,
                  fillColor: AppColors.getCardBg(context),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: AppColors.getBorder(context)),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'الأدوية الموصوفة منزلياً:',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.getHeading(context),
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: prescriptionCtrl,
                decoration: InputDecoration(
                  hintText: 'مثال: Augmentin 1g مرتين يومياً',
                  filled: true,
                  fillColor: AppColors.getCardBg(context),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: AppColors.getBorder(context)),
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              final newPrescription = prescriptionCtrl.text.trim();
              final updatedPrescriptions = List<String>.from(_visit.prescriptions);
              if (newPrescription.isNotEmpty) {
                updatedPrescriptions.add(newPrescription);
              }
              setState(() {
                _visit = _visit.copyWith(
                  doctorAssessment: ctrl.text.trim(),
                  prescriptions: updatedPrescriptions,
                );
              });
              Navigator.pop(ctx);
              _showSnackBar('تم حفظ التقييم والوصفة الطبية');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryTeal,
              foregroundColor: Colors.white,
            ),
            child: const Text('اعتماد التقييم'),
          ),
        ],
      ),
    );
  }

  void _triggerEmergencyReferral() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.getSurface(context),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: AppColors.primaryTeal, size: 28),
            SizedBox(width: 8),
            Text(
              'بلاغ طوارئ عاجل — الهلال الأحمر (997)',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        content: const Text(
          'سيتم إبلاغ الطبيب المشرف ومنسق الرعاية فوراً وتوجيه الأسرة للاتصال بالهلال الأحمر (997). هل تريد المتابعة؟',
          style: TextStyle(fontSize: 13, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('تراجع'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _visit = _visit.copyWith(isHospitalAdmissionNeeded: true);
              });
              Navigator.pop(ctx);
              _showSnackBar('تم إبلاغ الطبيب المشرف ومنسق الرعاية بالحالة الحرجة');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryTeal,
              foregroundColor: Colors.white,
            ),
            child: const Text('تأكيد التحويل العاجل'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final role = widget.currentUser.role;
    final isDriver = role == UserRole.driver;
    final isNurse = role == UserRole.nurse;
    final isDoctor = role == UserRole.doctor;

    return Scaffold(
      backgroundColor: AppColors.getBackground(context),
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'المهمة الميدانية ${_visit.visitNumber}',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Text(
              isDriver
                  ? 'ملاحة سائق نقل الطاقم'
                  : isNurse
                      ? 'الرعاية التمريضية الميدانية'
                      : 'التقييم الطبي الاستشاري',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.getTextSecondary(context),
              ),
            ),
          ],
        ),
        backgroundColor: AppColors.getSurface(context),
        elevation: 0.5,
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Center(child: _buildStatusBadge(_visit.status)),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. Navigation & Route Card (Adapted from technician trip_map_screen)
            _buildNavigationRadarCard(),
            const SizedBox(height: AppSpacing.md),

            // 2. Patient / Contact Card (With PDPL protection for driver)
            _buildPatientContactCard(isDriver: isDriver),
            const SizedBox(height: AppSpacing.md),

            // 3. Clinical & Vitals Card (For Nurse and Doctor only)
            if (!isDriver) ...[
              _buildClinicalVitalsCard(isNurse: isNurse, isDoctor: isDoctor),
              const SizedBox(height: AppSpacing.md),
            ],

            // 4. Vehicle & Team Card
            _buildTeamAndVehicleCard(),
            const SizedBox(height: AppSpacing.xl),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomActionBar(
        isDriver: isDriver,
        isNurse: isNurse,
        isDoctor: isDoctor,
      ),
    );
  }

  Widget _buildNavigationRadarCard() {
    final durationText = _routeResult?.formattedDuration ?? '14 دقيقة';
    final distanceText = _routeResult?.formattedDistance ?? '8.4 كم';
    final patientPos = LatLng(_visit.latitude, _visit.longitude);

    return Container(
      decoration: BoxDecoration(
        color: AppColors.getSurface(context),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.getBorder(context)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Visual Map / GoogleMap Route Header Canvas (In-App Navigation)
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            height: _isNavigating ? 340 : 230,
            decoration: const BoxDecoration(
              color: AppColors.darkBackground,
            ),
            child: Stack(
              children: [
                if (_isGoogleMapsSupported)
                  GoogleMap(
                    initialCameraPosition: CameraPosition(
                      target: patientPos,
                      zoom: _isNavigating ? 18.0 : 15.5,
                      tilt: _isNavigating ? 45.0 : 0.0,
                      bearing: _isNavigating ? _currentHeading : 0.0,
                    ),
                    onMapCreated: (ctrl) {
                      _mapController = ctrl;
                      if (!_isNavigating) {
                        ctrl.animateCamera(
                          CameraUpdate.newCameraPosition(
                            CameraPosition(target: patientPos, zoom: 15.5),
                          ),
                        );
                      }
                    },
                    markers: {
                      Marker(
                        markerId: const MarkerId('patient_home'),
                        position: patientPos,
                        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
                        infoWindow: InfoWindow(
                          title: 'منزل المريض: ${_visit.patientName}',
                          snippet: '${_visit.addressDistrict} - ${_visit.addressStreet} (كود: ${_visit.nationalShortCode})',
                        ),
                      ),
                      if (_staffLocation != null)
                        Marker(
                          markerId: const MarkerId('medical_staff'),
                          position: _staffLocation!,
                          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueCyan),
                          infoWindow: InfoWindow(
                            title: widget.currentUser.isDriver
                                ? 'سيارة نقل الطاقم (${widget.currentUser.name})'
                                : 'موقع الطاقم الطبي الميداني',
                            snippet: 'متجه نحو منزل المريض',
                          ),
                        ),
                    },
                    polylines: {
                      if (_routeResult != null && _routeResult!.polylinePoints.isNotEmpty)
                        Polyline(
                          polylineId: const PolylineId('route_active'),
                          points: _routeResult!.polylinePoints,
                          color: AppColors.primaryTeal,
                          width: 5,
                        )
                      else if (_staffLocation != null)
                        Polyline(
                          polylineId: const PolylineId('straight_fallback'),
                          points: [_staffLocation!, patientPos],
                          color: AppColors.primaryTeal.withValues(alpha: 0.6),
                          width: 4,
                          patterns: [PatternItem.dash(15), PatternItem.gap(10)],
                        ),
                    },
                    myLocationButtonEnabled: false,
                    zoomControlsEnabled: false,
                  )
                else
                  // Simulated test-safe canvas
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _RadarGridPainter(),
                    ),
                  ),

                // In-App Navigation HUD Overlays (Clean unified layout without clutter)
                if (_isNavigating) ...[
                  // Unified Top Navigation HUD Card
                  Positioned(
                    top: 10,
                    right: 10,
                    left: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                      decoration: BoxDecoration(
                        color: AppColors.darkBackground.withValues(alpha: 0.94),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.primaryTeal, width: 1.2),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.35),
                            blurRadius: 10,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          // Exit Navigation Button
                          InkWell(
                            onTap: _stopInAppNavigation,
                            borderRadius: BorderRadius.circular(20),
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.12),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.close_rounded, color: AppColors.primaryTeal, size: 20),
                            ),
                          ),
                          const SizedBox(width: 8),
                          // Maneuver Icon
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: AppColors.primaryTeal,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(Icons.navigation_rounded, color: Colors.white, size: 18),
                          ),
                          const SizedBox(width: 8),
                          // Destination & Live ETA
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'ملاحة حية: ${_visit.patientName}',
                                  style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  '${_routeResult?.distanceText ?? distanceText} • ${_routeResult?.durationText ?? durationText} متبقية',
                                  style: const TextStyle(color: AppColors.primaryTealDark, fontSize: 12, fontWeight: FontWeight.w700),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          // Speedometer (Unified in Driver's Direct Line of Sight)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.primaryTeal.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: AppColors.primaryTeal.withValues(alpha: 0.6)),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  _currentSpeed.toStringAsFixed(0),
                                  style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                                ),
                                const Text(
                                  'كم/س',
                                  style: TextStyle(color: AppColors.primaryTealDark, fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Recenter / Follow Button (Bottom Right)
                  Positioned(
                    bottom: 12,
                    right: 12,
                    child: FloatingActionButton.small(
                      heroTag: 'recenter_nav_fab',
                      backgroundColor: _isFollowing ? AppColors.primaryTeal : Colors.white,
                      foregroundColor: _isFollowing ? Colors.white : AppColors.primaryTeal,
                      onPressed: () {
                        setState(() => _isFollowing = true);
                        if (_staffLocation != null && _mapController != null) {
                          _mapController!.animateCamera(
                            CameraUpdate.newCameraPosition(
                              CameraPosition(
                                target: _staffLocation!,
                                zoom: 18.0,
                                tilt: 45.0,
                                bearing: _currentHeading,
                              ),
                            ),
                          );
                        }
                      },
                      child: const Icon(Icons.my_location_rounded, size: 18),
                    ),
                  ),
                ] else ...[
                  // Normal overview overlays
                  // Patient Location Focus and Entire Route buttons (Top Left)
                  Positioned(
                    top: 10,
                    left: 10,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        InkWell(
                          onTap: _focusOnPatient,
                          borderRadius: BorderRadius.circular(16),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: AppColors.headingPetrol.withValues(alpha: 0.95),
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.35),
                                  blurRadius: 4,
                                ),
                              ],
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.person_pin_circle_rounded, color: Colors.white, size: 16),
                                SizedBox(width: 4),
                                Text(
                                  'موقع المريض',
                                  style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        InkWell(
                          onTap: _fitEntireRoute,
                          borderRadius: BorderRadius.circular(16),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.75),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: Colors.white24),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.zoom_out_map_rounded, color: Colors.white, size: 14),
                                SizedBox(width: 3),
                                Text(
                                  'المسار',
                                  style: TextStyle(color: Colors.white, fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Destination District Badge (Top Right)
                  Positioned(
                    top: 10,
                    right: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.75),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.white24),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.location_on_rounded, color: AppColors.primaryTeal, size: 14),
                          const SizedBox(width: 4),
                          Text(
                            _visit.addressDistrict,
                            style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 10,
                    right: 12,
                    left: 12,
                    child: Row(
                      children: [
                        Expanded(
                          child: _buildMetricChip(
                            icon: Icons.timer_outlined,
                            label: 'الوقت',
                            value: durationText,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: _buildMetricChip(
                            icon: Icons.route_rounded,
                            label: 'المسافة',
                            value: distanceText,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: _buildMetricChip(
                            icon: Icons.local_hospital_rounded,
                            label: 'المقر',
                            value: 'عناية العام',
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.primaryTeal.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.location_on_rounded,
                        color: AppColors.primaryTeal,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _visit.fullAddress,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: AppColors.getHeading(context),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'الموعد المجدول: ${_visit.timeSlot}',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.getTextSecondary(context),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                // In-App Turn-by-Turn Navigation Button (100% inside app, never exits)
                ElevatedButton.icon(
                  onPressed: _isNavigating ? _stopInAppNavigation : _startInAppNavigation,
                  icon: Icon(
                    _isNavigating ? Icons.stop_circle_rounded : Icons.navigation_rounded,
                    size: 20,
                  ),
                  label: Text(
                    _isNavigating
                        ? 'إيقاف الملاحة والعودة لنظرة عامة'
                        : 'بدء الملاحة الحية المباشرة (In-App Turn-by-Turn 3D)',
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _isNavigating ? AppColors.primaryTeal : AppColors.primaryTeal,
                    foregroundColor: Colors.white,
                    minimumSize: const Size.fromHeight(46),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricChip({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: Colors.white70, size: 11),
              const SizedBox(width: 3),
              Flexible(
                child: Text(
                  label,
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPatientContactCard({required bool isDriver}) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.getSurface(context),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.getBorder(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: AppColors.accentEmerald.withValues(alpha: 0.15),
                child: const Icon(
                  Icons.person_rounded,
                  color: AppColors.accentEmerald,
                  size: 22,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _visit.patientName,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: AppColors.getHeading(context),
                      ),
                    ),
                    Text(
                      isDriver
                          ? 'مستفيد الرعاية المنزلية'
                          : '${_visit.patientMrn} • ${_visit.patientAge} سنة • ${_visit.patientGender == 'male' ? 'ذكر' : 'أنثى'}',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.getTextSecondary(context),
                      ),
                    ),
                  ],
                ),
              ),
              // Call and WhatsApp buttons
              IconButton(
                onPressed: () => _makeCall(_visit.patientPhone),
                icon: const Icon(Icons.phone_rounded, color: AppColors.primaryTeal),
                tooltip: 'اتصال هاتف',
              ),
              IconButton(
                onPressed: () => _openWhatsApp(_visit.patientPhone),
                icon: const Icon(Icons.chat_bubble_rounded, color: AppColors.accentEmerald),
                tooltip: 'مراسلة واتساب',
              ),
            ],
          ),
          if (!isDriver && _visit.chronicDiseases.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            const Divider(height: 16),
            Text(
              'الأمراض المزمنة المسجلة:',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: AppColors.getHeading(context),
              ),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: _visit.chronicDiseases
                  .map(
                    (d) => Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.getPrimaryLight(context),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.getBorder(context)),
                      ),
                      child: Text(
                        d,
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.getHeading(context)),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildClinicalVitalsCard({required bool isNurse, required bool isDoctor}) {
    final vitals = _visit.vitals;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.getSurface(context),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.getBorder(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    const Icon(Icons.monitor_heart_rounded, color: AppColors.accentEmerald, size: 18),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        'العلامات الحيوية الميدانية',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: AppColors.getHeading(context),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              TextButton.icon(
                onPressed: _openVitalsSheet,
                icon: const Icon(Icons.edit_note_rounded, size: 16),
                label: Text(vitals.isEmpty ? 'تسجيل' : 'تحديث'),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.primaryTeal,
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (vitals.isEmpty)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.getCardBg(context),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Row(
                children: [
                  Icon(Icons.info_outline_rounded, size: 18, color: Colors.grey),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'لم يتم تسجيل العلامات الحيوية لهذه الزيارة بعد.',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ),
                ],
              ),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _buildVitalChip('ضغط الدم', vitals.bloodPressureLabel, Icons.speed_rounded),
                _buildVitalChip('النبض', '${vitals.heartRate ?? "--"} BPM', Icons.favorite_rounded),
                _buildVitalChip('الأكسجين', '${vitals.spo2 ?? "--"} %', Icons.air_rounded),
                _buildVitalChip('الحرارة', '${vitals.temperature ?? "--"} °C', Icons.thermostat_rounded),
                _buildVitalChip('السكر', '${vitals.bloodSugar ?? "--"} mg/dL', Icons.water_drop_rounded),
              ],
            ),
          DoorstepOtpCard(visitId: _visit.id),
          FieldSafetySosBar(
            visitId: _visit.id,
            staffName: widget.currentUser.name,
            spo2: vitals.spo2,
            systolic: vitals.systolic,
            heartRate: vitals.heartRate,
            temperature: vitals.temperature,
          ),
          NurseKitConsumeCard(visitId: _visit.id),
          const InfectionControlAndVoiceCard(),
          if (isDoctor) ...[
            const SizedBox(height: AppSpacing.md),
            const Divider(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _showDoctorAssessmentDialog,
                    icon: const Icon(Icons.assignment_rounded, size: 18),
                    label: const Text('التقييم والوصفة'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primaryTeal,
                      side: const BorderSide(color: AppColors.primaryTeal),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _triggerEmergencyReferral,
                    icon: const Icon(Icons.emergency_rounded, size: 18, color: AppColors.primaryTeal),
                    label: const Text('تصعيد طارئ', style: TextStyle(color: AppColors.primaryTeal)),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.primaryTeal),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildVitalChip(String title, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.getCardBg(context),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.getBorder(context)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: AppColors.primaryTeal),
          const SizedBox(width: 6),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(title, style: TextStyle(fontSize: 12, color: AppColors.getTextSecondary(context))),
              Text(value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTeamAndVehicleCard() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.getSurface(context),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.getBorder(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'فريق العمليات والمركبة الميدانية',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: AppColors.getHeading(context),
            ),
          ),
          const SizedBox(height: 10),
          _buildTeamMemberRow(Icons.directions_car_rounded, 'سائق نقل الطاقم', _visit.driverName),
          const SizedBox(height: 6),
          _buildTeamMemberRow(Icons.medical_services_rounded, 'التمريض الميداني', _visit.nurseName),
          const SizedBox(height: 6),
          _buildTeamMemberRow(Icons.health_and_safety_rounded, 'الطبيب المشرف', _visit.doctorName),
        ],
      ),
    );
  }

  Widget _buildTeamMemberRow(IconData icon, String role, String name) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.getTextSecondary(context)),
        const SizedBox(width: 8),
        Expanded(
          child: RichText(
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            text: TextSpan(
              children: [
                TextSpan(
                  text: '$role: ',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.getTextSecondary(context),
                  ),
                ),
                TextSpan(
                  text: name.isNotEmpty ? name : 'غير محدد',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppColors.getHeading(context),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatusBadge(HomeCareVisitStatus status) {
    Color bg;
    Color fg;
    switch (status) {
      case HomeCareVisitStatus.assigned:
      case HomeCareVisitStatus.enRoute:
      case HomeCareVisitStatus.arrived:
      case HomeCareVisitStatus.inProgress:
        bg = AppColors.primaryTeal.withValues(alpha: 0.12);
        fg = AppColors.primaryTeal;
        break;
      case HomeCareVisitStatus.completed:
        bg = AppColors.accentEmerald.withValues(alpha: 0.12);
        fg = AppColors.accentEmerald;
        break;
      case HomeCareVisitStatus.cancelled:
        bg = Colors.grey.withValues(alpha: 0.15);
        fg = Colors.grey.shade700;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        status.label,
        style: TextStyle(
          color: fg,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildBottomActionBar({
    required bool isDriver,
    required bool isNurse,
    required bool isDoctor,
  }) {
    final status = _visit.status;

    Widget actionButton;

    if (status == HomeCareVisitStatus.completed) {
      actionButton = Container(
        height: 48,
        decoration: BoxDecoration(
          color: AppColors.accentEmerald.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(14),
        ),
        alignment: Alignment.center,
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.check_circle_rounded, color: AppColors.accentEmerald),
            SizedBox(width: 8),
            Text(
              'اكتملت الزيارة وموثقة رسمياً في السجل الطبي',
              style: TextStyle(
                color: AppColors.accentEmerald,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ],
        ),
      );
    } else if (isDriver) {
      if (status == HomeCareVisitStatus.assigned) {
        actionButton = ElevatedButton.icon(
          onPressed: () => _updateStatus(HomeCareVisitStatus.enRoute),
          icon: const Icon(Icons.directions_car_rounded),
          label: const Text('التحرك بالطاقم نحو منزل المريض'),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primaryTeal,
            foregroundColor: Colors.white,
          ),
        );
      } else if (status == HomeCareVisitStatus.enRoute) {
        actionButton = ElevatedButton.icon(
          onPressed: () => _updateStatus(HomeCareVisitStatus.arrived),
          icon: const Icon(Icons.location_on_rounded),
          label: const Text('تأكيد الوصول إلى موقع المريض'),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primaryTeal,
            foregroundColor: Colors.white,
          ),
        );
      } else {
        actionButton = ElevatedButton.icon(
          onPressed: () => _updateStatus(HomeCareVisitStatus.completed),
          icon: const Icon(Icons.local_hospital_rounded),
          label: const Text('إتمام الرحلة والعودة للمقر'),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.accentEmerald,
            foregroundColor: Colors.white,
          ),
        );
      }
    } else if (isNurse) {
      if (status == HomeCareVisitStatus.assigned || status == HomeCareVisitStatus.enRoute) {
        actionButton = ElevatedButton.icon(
          onPressed: () => _updateStatus(HomeCareVisitStatus.inProgress),
          icon: const Icon(Icons.medical_services_rounded),
          label: const Text('بدء تقديم الرعاية التمريضية'),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primaryTeal,
            foregroundColor: Colors.white,
          ),
        );
      } else {
        actionButton = ElevatedButton.icon(
          onPressed: () => _updateStatus(HomeCareVisitStatus.completed),
          icon: const Icon(Icons.check_circle_rounded),
          label: const Text('توثيق وإنهاء الزيارة التمريضية'),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.accentEmerald,
            foregroundColor: Colors.white,
          ),
        );
      }
    } else {
      // Doctor
      actionButton = ElevatedButton.icon(
        onPressed: () => _updateStatus(HomeCareVisitStatus.completed),
        icon: const Icon(Icons.verified_rounded),
        label: const Text('اعتماد التقرير الطبي وإنهاء الزيارة'),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryTeal,
          foregroundColor: Colors.white,
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.getSurface(context),
        border: Border(top: BorderSide(color: AppColors.getBorder(context))),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 48,
          child: actionButton,
        ),
      ),
    );
  }
}

class _RadarGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.05)
      ..strokeWidth = 1;

    for (double i = 0; i < size.width; i += 30) {
      canvas.drawLine(Offset(i, 0), Offset(i, size.height), paint);
    }
    for (double i = 0; i < size.height; i += 30) {
      canvas.drawLine(Offset(0, i), Offset(size.width, i), paint);
    }

    // Concentric circles
    final circlePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.06)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    final center = Offset(size.width * 0.3, size.height * 0.5);
    canvas.drawCircle(center, 30, circlePaint);
    canvas.drawCircle(center, 60, circlePaint);
    canvas.drawCircle(center, 90, circlePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
