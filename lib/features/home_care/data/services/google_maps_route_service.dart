import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;

class RouteResult {
  final List<LatLng> polylinePoints;
  final double distanceMeters;
  final String formattedDistance;
  final int durationSeconds;
  final String formattedDuration;

  const RouteResult({
    required this.polylinePoints,
    required this.distanceMeters,
    required this.formattedDistance,
    required this.durationSeconds,
    required this.formattedDuration,
  });

  String get distanceText => formattedDistance;
  String get durationText => formattedDuration;
}

class GoogleMapsRouteService {
  static String get mapsApiKey => dotenv.isInitialized
      ? (dotenv.env['GOOGLE_MAPS_API_KEY'] ?? '')
      : '';

  static String get routesApiKey => dotenv.isInitialized
      ? (dotenv.env['Google_Maps_Routes_API_KEY'] ??
          dotenv.env['GOOGLE_MAPS_API_KEY'] ??
          '')
      : '';

  static RouteResult? _cachedRoute;
  static LatLng? _cachedOrigin;
  static LatLng? _cachedDestination;
  static DateTime? _cachedTime;

  /// Clears the active route cache (called when trip finishes or navigation stops)
  static void clearRouteCache() {
    _cachedRoute = null;
    _cachedOrigin = null;
    _cachedDestination = null;
    _cachedTime = null;
  }

  /// Computes driving route using Google Routes API v2 with intelligent caching
  static Future<RouteResult?> computeRoute({
    required LatLng origin,
    required LatLng destination,
    bool forceRefresh = false,
  }) async {
    // Intelligent cache check: reuse route if destination is the same, origin moved < 120m, and cache < 45s
    if (!forceRefresh &&
        _cachedRoute != null &&
        _cachedOrigin != null &&
        _cachedDestination != null &&
        _cachedTime != null) {
      final destDelta = Geolocator.distanceBetween(
        destination.latitude,
        destination.longitude,
        _cachedDestination!.latitude,
        _cachedDestination!.longitude,
      );
      final originDelta = Geolocator.distanceBetween(
        origin.latitude,
        origin.longitude,
        _cachedOrigin!.latitude,
        _cachedOrigin!.longitude,
      );
      final ageSeconds = DateTime.now().difference(_cachedTime!).inSeconds;

      if (destDelta < 30 && originDelta < 120 && ageSeconds < 45) {
        return _cachedRoute;
      }
    }

    final key = routesApiKey;

    if (key.isEmpty) {
      final d = Geolocator.distanceBetween(
        origin.latitude,
        origin.longitude,
        destination.latitude,
        destination.longitude,
      );
      final mins = ((d / 1000) / 40 * 60).round(); // ~40km/h avg
      final fallbackResult = RouteResult(
        polylinePoints: [origin, destination],
        distanceMeters: d,
        formattedDistance: _formatDistance(d),
        durationSeconds: mins * 60,
        formattedDuration: _formatDuration(mins * 60),
      );
      _cachedRoute = fallbackResult;
      _cachedOrigin = origin;
      _cachedDestination = destination;
      _cachedTime = DateTime.now();
      return fallbackResult;
    }

    final url = Uri.parse('https://routes.googleapis.com/directions/v2:computeRoutes');
    final body = jsonEncode({
      'origin': {
        'location': {
          'latLng': {'latitude': origin.latitude, 'longitude': origin.longitude}
        }
      },
      'destination': {
        'location': {
          'latLng': {'latitude': destination.latitude, 'longitude': destination.longitude}
        }
      },
      'travelMode': 'DRIVE',
    });

    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'X-Goog-Api-Key': key,
          'X-Goog-FieldMask': 'routes.duration,routes.distanceMeters,routes.polyline.encodedPolyline',
        },
        body: body,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final routes = data['routes'] as List<dynamic>?;
        if (routes != null && routes.isNotEmpty) {
          final route = routes[0] as Map<String, dynamic>;
          final encoded = route['polyline']?['encodedPolyline'] as String?;
          final points = encoded != null ? decodePolyline(encoded) : <LatLng>[origin, destination];
          final distanceMeters = (route['distanceMeters'] as num?)?.toDouble() ??
              Geolocator.distanceBetween(
                origin.latitude,
                origin.longitude,
                destination.latitude,
                destination.longitude,
              );

          int durationSec = 0;
          final durationStr = route['duration'] as String?;
          if (durationStr != null && durationStr.endsWith('s')) {
            durationSec = int.tryParse(durationStr.substring(0, durationStr.length - 1)) ?? 0;
          }

          final result = RouteResult(
            polylinePoints: points,
            distanceMeters: distanceMeters,
            formattedDistance: _formatDistance(distanceMeters),
            durationSeconds: durationSec,
            formattedDuration: _formatDuration(durationSec),
          );
          _cachedRoute = result;
          _cachedOrigin = origin;
          _cachedDestination = destination;
          _cachedTime = DateTime.now();
          return result;
        }
      }
    } catch (e) {
      debugPrint('GoogleMapsRouteService.computeRoute error: $e');
    }

    // Fallback on error or API failure
    final d = Geolocator.distanceBetween(
      origin.latitude,
      origin.longitude,
      destination.latitude,
      destination.longitude,
    );
    final mins = ((d / 1000) / 40 * 60).round();
    final fallbackResult = RouteResult(
      polylinePoints: [origin, destination],
      distanceMeters: d,
      formattedDistance: _formatDistance(d),
      durationSeconds: mins * 60,
      formattedDuration: _formatDuration(mins * 60),
    );
    _cachedRoute = fallbackResult;
    _cachedOrigin = origin;
    _cachedDestination = destination;
    _cachedTime = DateTime.now();
    return fallbackResult;
  }

  /// Decodes Google Maps Encoded Polyline into LatLng points
  static List<LatLng> decodePolyline(String encoded) {
    final points = <LatLng>[];
    int index = 0, len = encoded.length, lat = 0, lng = 0;
    while (index < len) {
      int b, shift = 0, result = 0;
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1F) << shift;
        shift += 5;
      } while (b >= 0x20);
      lat += (result & 1) != 0 ? ~(result >> 1) : (result >> 1);
      shift = 0;
      result = 0;
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1F) << shift;
        shift += 5;
      } while (b >= 0x20);
      lng += (result & 1) != 0 ? ~(result >> 1) : (result >> 1);
      points.add(LatLng(lat / 1e5, lng / 1e5));
    }
    return points;
  }

  /// Reverse geocode coordinates to street / district / city
  static Future<Map<String, String>> reverseGeocode(LatLng location) async {
    try {
      final Geocoding geocoding = Geocoding();
      final placemarks = await geocoding.placemarkFromCoordinates(
        location.latitude,
        location.longitude,
      );
      if (placemarks.isNotEmpty) {
        final p = placemarks[0];
        final district = p.subLocality?.isNotEmpty == true
            ? p.subLocality!
            : (p.locality ?? '');
        final street = p.street ?? '';
        final city = p.administrativeArea ?? 'الرياض';
        return {
          'district': district,
          'street': street,
          'city': city,
          'fullAddress': '$district - $street - $city'.replaceAll(RegExp(r'^[ -]+|[ -]+$'), ''),
        };
      }
    } catch (e) {
      debugPrint('reverseGeocode error: $e');
    }
    return {
      'district': 'الرياض',
      'street': '',
      'city': 'الرياض',
      'fullAddress': 'الرياض (${location.latitude.toStringAsFixed(4)}, ${location.longitude.toStringAsFixed(4)})',
    };
  }

  /// Get current GPS location with permission handling
  static Future<Position?> getCurrentPosition() async {
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          return null;
        }
      }
      if (permission == LocationPermission.deniedForever) {
        return null;
      }
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 7),
        ),
      );
    } catch (e) {
      debugPrint('getCurrentPosition error: $e');
      return null;
    }
  }

  static String _formatDistance(double meters) {
    if (meters >= 1000) {
      return '${(meters / 1000).toStringAsFixed(1)} كم';
    }
    return '${meters.round()} م';
  }

  static String _formatDuration(int seconds) {
    final mins = (seconds / 60).round();
    if (mins >= 60) {
      final hours = mins ~/ 60;
      final remMins = mins % 60;
      return '$hours ساعة و $remMins دقيقة';
    }
    return '$mins دقيقة';
  }
}
