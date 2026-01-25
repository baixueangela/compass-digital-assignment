import 'package:flutter_test/flutter_test.dart';
import 'package:compass_digital_assignment/bloc/restaurant_state.dart';
import 'package:compass_digital_assignment/data/models/restaurant_model.dart';

void main() {
  group('RestaurantState', () {
    group('RestaurantLoaded', () {
      final mockRestaurants = [
        Restaurant(
          id: '1',
          name: 'Test Restaurant',
          imageUrl: 'http://example.com/image.jpg',
          rating: 4.5,
          address: '123 Test St',
          phone: '123-456-7890',
          categories: [],
          hours: [],
          transactions: [],
          price: '\$\$',
        ),
      ];

      test('creates state with required parameters', () {
        final state = RestaurantLoaded(mockRestaurants);
        expect(state.restaurants, mockRestaurants);
        expect(state.location, 'Unknown Location');
        expect(state.hasMore, true);
        expect(state.currentOffset, 0);
        expect(state.isLoadingMore, false);
      });

      test('creates state with custom location', () {
        final state = RestaurantLoaded(
          mockRestaurants,
          location: 'New York',
        );
        expect(state.location, 'New York');
      });

      test('creates state with hasMore false', () {
        final state = RestaurantLoaded(
          mockRestaurants,
          hasMore: false,
        );
        expect(state.hasMore, false);
      });

      test('creates state with isLoadingMore true', () {
        final state = RestaurantLoaded(
          mockRestaurants,
          isLoadingMore: true,
        );
        expect(state.isLoadingMore, true);
      });
    });

    group('RestaurantError', () {
      test('creates state with error message', () {
        final state = RestaurantError('Network error');
        expect(state.message, 'Network error');
      });
    });

    group('BusinessDetailsLoaded', () {
      final mockRestaurant = Restaurant(
        id: '1',
        name: 'Test Restaurant',
        imageUrl: 'http://example.com/image.jpg',
        rating: 4.5,
        address: '123 Test St',
        phone: '123-456-7890',
        categories: [],
        hours: [],
        transactions: [],
        price: '\$\$',
      );

      test('creates state with restaurant', () {
        final state = BusinessDetailsLoaded(mockRestaurant);
        expect(state.restaurant, mockRestaurant);
      });
    });

    group('BusinessDetailsError', () {
      test('creates state with error message', () {
        final state = BusinessDetailsError('Failed to load');
        expect(state.message, 'Failed to load');
      });
    });
  });
}
