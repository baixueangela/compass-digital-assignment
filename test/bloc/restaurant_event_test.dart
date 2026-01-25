import 'package:flutter_test/flutter_test.dart';
import 'package:compass_digital_assignment/bloc/restaurant_event.dart';

void main() {
  group('RestaurantEvent', () {
    group('FetchRestaurants', () {
      test('creates event with default offset of 0', () {
        final event = FetchRestaurants();
        expect(event.offset, 0);
      });

      test('creates event with custom offset', () {
        final event = FetchRestaurants(offset: 10);
        expect(event.offset, 10);
      });

      test('is a subclass of RestaurantEvent', () {
        final event = FetchRestaurants();
        expect(event, isA<RestaurantEvent>());
      });
    });

    group('FetchBusinessDetails', () {
      test('creates event with restaurant id', () {
        final event = FetchBusinessDetails('restaurant-123');
        expect(event.restaurantId, 'restaurant-123');
      });

      test('is a subclass of RestaurantEvent', () {
        final event = FetchBusinessDetails('restaurant-123');
        expect(event, isA<RestaurantEvent>());
      });
    });
  });
}
