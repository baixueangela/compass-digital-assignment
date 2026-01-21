import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:geolocator/geolocator.dart';
import '../data/repositories/location_repository.dart';

class CityCubit extends Cubit<String> {
  static const String _cityKey = 'selectedCity';
  static const String _useCurrentLocationKey = 'useCurrentLocation';
  final LocationRepository _locationRepository;
  Position? _currentPosition;

  CityCubit(this._locationRepository) : super('') {
    _loadCity();
  }

  Position? get currentPosition => _currentPosition;

  Future<void> _loadCity() async {
    final prefs = await SharedPreferences.getInstance();
    final useCurrentLocation = prefs.getBool(_useCurrentLocationKey) ?? false;

    if (useCurrentLocation) {
      await _loadCityFromLocation();
    } else {
      final savedCity = prefs.getString(_cityKey);
      if (savedCity != null && savedCity.isNotEmpty) {
        emit(savedCity);
      } else {
        // Get city from current location
        await _loadCityFromLocation();
      }
    }
  }

  Future<void> _loadCityFromLocation() async {
    try {
      final position = await _locationRepository.getCurrentPosition();
      if (position != null) {
        _currentPosition = position;
        final address = await _locationRepository.getAddressFromPosition(
          position,
        );
        if (address != null && address.isNotEmpty) {
          final city = _locationRepository.extractCity(address);
          emit(city);
        } else {
          // Fallback if reverse geocoding fails
          emit('New York');
          _currentPosition = null;
        }
      } else {
        emit('New York');
        _currentPosition = null;
      }
    } catch (_) {
      emit('New York');
      _currentPosition = null;
    }
  }

  Future<void> setCity(String city) async {
    if (city.trim().isEmpty) return;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_cityKey, city);
    await prefs.setBool(_useCurrentLocationKey, false);
    _currentPosition = null;
    emit(city);
  }

  Future<void> resetToCurrentLocation() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_cityKey);
    await prefs.setBool(_useCurrentLocationKey, true);
    await _loadCityFromLocation();
  }

  bool isUsingCurrentLocation() {
    return _currentPosition != null;
  }
}
