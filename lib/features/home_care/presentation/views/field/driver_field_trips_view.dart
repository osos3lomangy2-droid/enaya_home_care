import 'package:flutter/material.dart';
import 'package:enaya_home_care/core/design_system/widgets/enaya_loaders.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:enaya_home_care/core/design_system/app_colors.dart';
import 'package:enaya_home_care/core/design_system/app_spacing.dart';
import 'package:enaya_home_care/core/design_system/widgets/enaya_empty_state.dart';
import 'package:enaya_home_care/core/network/api_client.dart';
import 'package:enaya_home_care/core/network/api_endpoints.dart';
import 'package:enaya_home_care/core/utils/platform_utils.dart';
import 'package:enaya_home_care/features/auth/domain/entities/hospital_user_entity.dart';
import 'package:enaya_home_care/features/home_care/domain/models/home_care_visit_model.dart';
import '../../widgets/crew_shuttle_section.dart';
import 'field_trip_screen.dart';

class DriverFieldTripsView extends StatefulWidget {
  final HospitalUserEntity user;
  final bool isEmbedded;
  final ApiClient? apiClient;

  const DriverFieldTripsView({
    super.key,
    required this.user,
    this.isEmbedded = false,
    this.apiClient,
  });

  @override
  State<DriverFieldTripsView> createState() => _DriverFieldTripsViewState();
}

class _DriverFieldTripsViewState extends State<DriverFieldTripsView> {
  late final ApiClient _apiClient = widget.apiClient ?? ApiClient();
  List<HomeCareVisitModel> _visits = [];
  bool _isLoading = true;
  String? _errorMessage;
  bool _showPatientsMap = true;
  GoogleMapController? _patientsMapController;

  bool get _isGoogleMapsSupported => AppPlatformUtils.isGoogleMapsSupported;

  @override
  void initState() {
    super.initState();
    _fetchVisits();
  }

  @override
  void dispose() {
    _patientsMapController?.dispose();
    super.dispose();
  }

  Future<void> _fetchVisits() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final data = await _apiClient.getJson('${ApiEndpoints.homeCareFieldVisits}?role=driver');
      if ((data['ok'] == true || data['status'] == 'success') && data['visits'] is List) {
        final list = (data['visits'] as List)
            .whereType<Map<String, dynamic>>()
            .map(HomeCareVisitModel.fromJson)
            .toList();
        if (mounted) {
          setState(() {
            _visits = list;
            _isLoading = false;
          });
        }
        return;
      }
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'تعذر قراءة قائمة الرحلات من الخادم.';
        });
      }
    } on ApiException catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = e.message;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'تعذر الاتصال بالخادم لتحميل رحلات اليوم.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.getBackground(context),
      appBar: widget.isEmbedded
          ? null
          : AppBar(
              title: const Text(
                'رحلات نقل الطاقم اليوم',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              backgroundColor: AppColors.getSurface(context),
              elevation: 0.5,
            ),
      body: RefreshIndicator(
        onRefresh: _fetchVisits,
        color: AppColors.primaryTeal,
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.md,
            widget.isEmbedded ? 120 : AppSpacing.md,
          ),
          children: [
            _buildDriverStatsHeader(),
            if (_isLoading)
              const EnayaSkeletonList(itemCount: 3, shrinkWrap: true, padding: EdgeInsets.zero)
            else if (_errorMessage != null)
              EnayaEmptyState.networkError(
                title: 'تعذر تحميل رحلات اليوم',
                message: _errorMessage!,
                onRetry: _fetchVisits,
              )
            else ...[
              if (_visits.isNotEmpty) _buildPatientsLocationOverviewMap(),
              const SizedBox(height: AppSpacing.md),
              Text(
                'رحلات اليوم المجدولة (${_visits.length})',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: AppColors.getHeading(context),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              if (_visits.isEmpty)
                EnayaEmptyState(
                  icon: Icons.directions_car_outlined,
                  title: 'لا توجد رحلات مجدولة اليوم',
                  message: 'اسحب للأسفل لتحديث قائمة رحلات نقل الطاقم.',
                  actionLabel: 'تحديث',
                  onAction: _fetchVisits,
                )
              else
                ..._visits.map((visit) => _buildTripCard(visit)),
            ],
            const CrewShuttleSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildPatientsLocationOverviewMap() {
    return Container(
      margin: const EdgeInsets.only(top: AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.getSurface(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.getBorder(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: AppColors.getPrimaryLight(context),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(Icons.location_on_rounded, color: AppColors.getPrimary(context), size: 18),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'خريطة مواقع المرضى الميدانية',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: AppColors.getHeading(context),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              'تحديد منازل المستفيدين (${_visits.length} مواقع بالرياض)',
                              style: TextStyle(fontSize: 12, color: AppColors.getTextSecondary(context)),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                TextButton.icon(
                  onPressed: () => setState(() => _showPatientsMap = !_showPatientsMap),
                  icon: Icon(_showPatientsMap ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded, size: 18),
                  label: Text(_showPatientsMap ? 'تصغير' : 'عرض'),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ),
              ],
            ),
          ),
          if (_showPatientsMap) ...[
            ClipRRect(
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(16),
                bottomRight: Radius.circular(16),
              ),
              child: SizedBox(
                height: 180,
                child: _isGoogleMapsSupported
                    ? GoogleMap(
                        initialCameraPosition: const CameraPosition(
                          target: LatLng(24.8150, 46.6400),
                          zoom: 11.5,
                        ),
                        onMapCreated: (ctrl) => _patientsMapController = ctrl,
                        markers: _visits.map((v) {
                          return Marker(
                            markerId: MarkerId('patient_pin_${v.id}'),
                            position: LatLng(v.latitude, v.longitude),
                            icon: BitmapDescriptor.defaultMarkerWithHue(
                              v.isUrgent ? BitmapDescriptor.hueRose : BitmapDescriptor.hueRed,
                            ),
                            infoWindow: InfoWindow(
                              title: 'منزل: ${v.patientName}',
                              snippet: '${v.addressDistrict} - ${v.serviceTitle}',
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (ctx) => FieldTripScreen(
                                      initialVisit: v,
                                      currentUser: widget.user,
                                    ),
                                  ),
                                );
                              },
                            ),
                          );
                        }).toSet(),
                        myLocationButtonEnabled: false,
                        zoomControlsEnabled: false,
                      )
                    : Container(
                        color: AppColors.headingPetrol,
                        alignment: Alignment.center,
                        child: const Text(
                          'خريطة مواقع المرضى في الرياض',
                          style: TextStyle(color: Colors.white70, fontSize: 12),
                        ),
                      ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDriverStatsHeader() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.headingPetrol,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.directions_car_rounded, color: Colors.white, size: 24),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.user.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Text(
                      'سيارة نقل الطاقم 04 • جاهزة',
                      style: TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              _buildStatCol('مهام اليوم', '${_visits.length}'),
              _buildStatCol('قيد التنفيذ', '1'),
              _buildStatCol('حالات طارئة', '1'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatCol(String label, String value) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: [
            Text(value, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 2),
            Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
          ],
        ),
      ),
    );
  }

  Widget _buildTripCard(HomeCareVisitModel visit) {
    final isEnRoute = visit.status == HomeCareVisitStatus.enRoute;

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.getSurface(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isEnRoute ? AppColors.primaryTeal : AppColors.getBorder(context),
          width: isEnRoute ? 1.5 : 1.0,
        ),
      ),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (ctx) => FieldTripScreen(
                initialVisit: visit,
                currentUser: widget.user,
              ),
            ),
          );
        },
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.primaryTeal.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          visit.visitNumber,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primaryTeal,
                          ),
                        ),
                      ),
                      if (visit.isUrgent) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.getPrimaryLight(context),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Text(
                            'عاجل',
                            style: TextStyle(color: AppColors.primaryTeal, fontSize: 12, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ],
                  ),
                  Text(
                    visit.status.label,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: isEnRoute ? AppColors.getPrimary(context) : AppColors.getTextSecondary(context),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                visit.serviceTitle,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppColors.getHeading(context),
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.getPrimaryLight(context),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.getBorder(context)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.person_pin_circle_rounded, size: 20, color: AppColors.getPrimary(context)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'موقع المريض: ${visit.patientName}',
                                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.getHeading(context)),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: AppColors.getPrimaryLight(context),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  visit.nationalShortCode,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.getPrimary(context),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            visit.fullAddress,
                            style: TextStyle(fontSize: 12, color: AppColors.getTextSecondary(context)),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'المستفيد: ${visit.patientName}',
                    style: TextStyle(fontSize: 12, color: AppColors.getHeading(context)),
                  ),
                  Row(
                    children: [
                      Text(
                        'عرض تفاصيل الرحلة',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primaryTeal,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(Icons.chevron_left_rounded, size: 16, color: AppColors.primaryTeal),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
