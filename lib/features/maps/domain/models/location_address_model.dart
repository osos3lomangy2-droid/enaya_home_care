import 'package:google_maps_flutter/google_maps_flutter.dart';

class LocationAddressModel {
  final LatLng location;
  final String address;
  final String? placeName;

  LocationAddressModel({
    required this.location,
    required this.address,
    this.placeName,
  });

  @override
  String toString() {
    return 'LocationAddressModel{location: $location, address: $address, placeName: $placeName}';
  }
}
