import 'package:geolocator/geolocator.dart';
import '../datasources/location_service.dart';

class LocationRepository {
  final LocationService service;

  LocationRepository(this.service);

  Future<Position?> getCurrentPosition() async {
    return await service.getCurrentPosition();
  }

  Future<String?> getAddressFromPosition(Position position) async {
    return await service.getAddressFromPosition(position);
  }

  String extractCity(String address) {
    final parts = address.split(', ');
    if (parts.length >= 2) {
      return parts[parts.length - 2];
    }
    return address;
  }
}
