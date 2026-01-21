import 'package:bloc/bloc.dart';
import 'restaurant_event.dart';
import 'restaurant_state.dart';
import '../data/models/restaurant_model.dart';
import '../data/repositories/yelp_repository.dart';
import '../data/repositories/location_repository.dart';

class RestaurantBloc extends Bloc<RestaurantEvent, RestaurantState> {
  final YelpRepository _yelpRepository;
  final LocationRepository _locationRepository;
  String? _selectedCity;
  double? _currentLatitude;
  double? _currentLongitude;

  static const int _pageSize = 10;
  static const int _maxItems = 25;

  RestaurantBloc({
    required YelpRepository yelpRepository,
    required LocationRepository locationRepository,
  }) : _yelpRepository = yelpRepository,
       _locationRepository = locationRepository,
       super(RestaurantInitial()) {
    on<FetchRestaurants>(onFetchRestaurants);
    on<FetchBusinessDetails>(onFetchBusinessDetails);
  }

  void setCity(String city) {
    _selectedCity = city;
    _currentLatitude = null;
    _currentLongitude = null;
  }

  void setCurrentLocation(double latitude, double longitude) {
    _currentLatitude = latitude;
    _currentLongitude = longitude;
    _selectedCity = null;
  }

  Future<void> onFetchRestaurants(
    FetchRestaurants event,
    Emitter<RestaurantState> emit,
  ) async {
    if (event.offset == 0) {
      emit(RestaurantLoading());
    } else if (state is RestaurantLoaded) {
      final currentState = state as RestaurantLoaded;
      emit(
        RestaurantLoaded(
          currentState.restaurants,
          location: currentState.location,
          hasMore: currentState.hasMore,
          currentOffset: currentState.currentOffset,
          isLoadingMore: true,
        ),
      );
    }

    List<Restaurant>? currentRestaurants;
    if (event.offset > 0 && state is RestaurantLoaded) {
      currentRestaurants = List.from((state as RestaurantLoaded).restaurants);
    }

    try {
      // Use coordinates if available (current location)
      if (_currentLatitude != null && _currentLongitude != null) {
        await _fetchRestaurantsWithLocation(
          emit,
          'Current Location',
          lat: _currentLatitude,
          lng: _currentLongitude,
          offset: event.offset,
          currentRestaurants: currentRestaurants,
        );
      }
      // Use selected city if available
      else if (_selectedCity != null && _selectedCity!.isNotEmpty) {
        await _fetchRestaurantsWithLocation(
          emit,
          _selectedCity!,
          offset: event.offset,
          currentRestaurants: currentRestaurants,
        );
      } else {
        // Default behavior: try to get current location
        final position = await _locationRepository.getCurrentPosition();

        if (position != null) {
          await _fetchRestaurantsWithLocation(
            emit,
            'Current Location',
            lat: position.latitude,
            lng: position.longitude,
            offset: event.offset,
            currentRestaurants: currentRestaurants,
          );
        } else {
          await _fetchRestaurantsWithLocation(
            emit,
            'New York',
            offset: event.offset,
            currentRestaurants: currentRestaurants,
          );
        }
      }
    } catch (_) {
      await _fetchRestaurantsWithLocation(
        emit,
        _selectedCity ?? 'New York',
        offset: event.offset,
        currentRestaurants: currentRestaurants,
      );
    }
  }

  Future<void> _fetchRestaurantsWithLocation(
    Emitter<RestaurantState> emit,
    String location, {
    double? lat,
    double? lng,
    int offset = 0,
    List<Restaurant>? currentRestaurants,
  }) async {
    try {
      final result = await _yelpRepository.searchRestaurants(
        limit: _pageSize,
        offset: offset,
        latitude: lat,
        longitude: lng,
        location: location,
      );

      List<Restaurant> finalRestaurants = currentRestaurants ?? [];
      finalRestaurants.addAll(result.restaurants);
      if (finalRestaurants.length > _maxItems) {
        finalRestaurants = finalRestaurants.sublist(0, _maxItems);
      }

      // Only extract city from address when using actual coordinates (Current Location)
      // Otherwise use the exact city name the user entered
      final displayLocation =
          lat != null && lng != null && result.restaurants.isNotEmpty
          ? _locationRepository.extractCity(result.restaurants.first.address)
          : (_selectedCity != null && _selectedCity != 'Current Location'
                ? _selectedCity!
                : location);

      final hasMoreFlag =
          finalRestaurants.length < _maxItems &&
          (offset + result.restaurants.length) < result.total;

      emit(
        RestaurantLoaded(
          finalRestaurants,
          location: displayLocation,
          hasMore: hasMoreFlag,
          currentOffset: offset + result.restaurants.length,
          isLoadingMore: false,
        ),
      );
    } catch (e) {
      emit(RestaurantError('Failed to load restaurants: $e'));
    }
  }

  Future<void> onFetchBusinessDetails(
    FetchBusinessDetails event,
    Emitter<RestaurantState> emit,
  ) async {
    emit(BusinessDetailsLoading());

    try {
      final restaurant = await _yelpRepository.getBusinessDetails(
        event.restaurantId,
      );
      emit(BusinessDetailsLoaded(restaurant));
    } catch (e) {
      emit(BusinessDetailsError('Failed to load business details: $e'));
    }
  }
}
