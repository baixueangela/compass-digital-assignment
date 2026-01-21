abstract class RestaurantEvent {}

class FetchRestaurants extends RestaurantEvent {
  final int offset;
  FetchRestaurants({this.offset = 0});
}

class FetchBusinessDetails extends RestaurantEvent {
  final String restaurantId;
  FetchBusinessDetails(this.restaurantId);
}
