import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

class LocationService {
  Future<Position?> getCurrentPosition() async {
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return null;
      }

      return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
    } catch (e) {
      return null;
    }
  }

  Future<String?> getAddressFromPosition(Position position) async {
    try {
      // Add timeout to prevent hanging
      final placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      ).timeout(const Duration(seconds: 5), onTimeout: () => <Placemark>[]);

      if (placemarks.isNotEmpty) {
        final placemark = placemarks.first;

        // Format as: "locality, administrativeArea"
        // e.g., "Cupertino, CA" or "San Francisco, CA"
        final parts = <String>[];

        // Try locality first (city name)
        if (placemark.locality != null && placemark.locality!.isNotEmpty) {
          parts.add(placemark.locality!);
        }
        // Fallback to subAdministrativeArea (county) if locality is missing
        else if (placemark.subAdministrativeArea != null &&
            placemark.subAdministrativeArea!.isNotEmpty) {
          parts.add(placemark.subAdministrativeArea!);
        }

        // Add state/administrative area
        if (placemark.administrativeArea != null &&
            placemark.administrativeArea!.isNotEmpty) {
          parts.add(placemark.administrativeArea!);
        }

        return parts.isNotEmpty ? parts.join(', ') : null;
      }
      return null;
    } catch (e) {
      return null;
    }
  }
}
