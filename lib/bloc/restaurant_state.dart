import '../data/models/restaurant_model.dart';

abstract class RestaurantState {}

class RestaurantInitial extends RestaurantState {}

class RestaurantLoading extends RestaurantState {}

class RestaurantLoaded extends RestaurantState {
  final List<Restaurant> restaurants;
  final String location;
  final bool hasMore;
  final int currentOffset;
  final bool isLoadingMore;
  RestaurantLoaded(
    this.restaurants, {
    this.location = 'Unknown Location',
    this.hasMore = true,
    this.currentOffset = 0,
    this.isLoadingMore = false,
  });
}

class RestaurantError extends RestaurantState {
  final String message;
  RestaurantError(this.message);
}

class BusinessDetailsLoading extends RestaurantState {}

class BusinessDetailsLoaded extends RestaurantState {
  final Restaurant restaurant;
  BusinessDetailsLoaded(this.restaurant);
}

class BusinessDetailsError extends RestaurantState {
  final String message;
  BusinessDetailsError(this.message);
}
