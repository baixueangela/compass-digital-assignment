import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:compass_digital_assignment/bloc/restaurant_bloc.dart';
import 'package:compass_digital_assignment/bloc/restaurant_event.dart';
import 'package:compass_digital_assignment/bloc/restaurant_state.dart';
import 'package:compass_digital_assignment/data/repositories/yelp_repository.dart';
import 'package:compass_digital_assignment/data/repositories/location_repository.dart';
import 'package:compass_digital_assignment/data/models/restaurant_model.dart';

// Mock classes
class MockYelpRepository extends Mock implements YelpRepository {}

class MockLocationRepository extends Mock implements LocationRepository {}

// Helper function to create test restaurants
Restaurant createTestRestaurant({
  required String id,
  required String name,
  String imageUrl = '',
  double rating = 4.0,
  String address = 'Test Address',
  String phone = '',
}) {
  return Restaurant(
    id: id,
    name: name,
    imageUrl: imageUrl,
    rating: rating,
    address: address,
    phone: phone,
    categories: [],
    hours: [],
    transactions: [],
    price: '\$\$',
  );
}

void main() {
  group('RestaurantBloc', () {
    late MockYelpRepository mockYelpRepository;
    late MockLocationRepository mockLocationRepository;
    late RestaurantBloc restaurantBloc;

    setUp(() {
      mockYelpRepository = MockYelpRepository();
      mockLocationRepository = MockLocationRepository();
      restaurantBloc = RestaurantBloc(
        yelpRepository: mockYelpRepository,
        locationRepository: mockLocationRepository,
      );
    });

    tearDown(() {
      restaurantBloc.close();
    });

    test('initial state is RestaurantInitial', () {
      expect(restaurantBloc.state, isA<RestaurantInitial>());
    });

    group('FetchRestaurants', () {
      final mockRestaurants = [
        createTestRestaurant(
          id: '1',
          name: 'Test Restaurant',
          imageUrl: 'http://example.com/image.jpg',
          rating: 4.5,
          address: '123 Test St',
          phone: '123-456-7890',
        ),
      ];

      final mockSearchResult = RestaurantSearchResult(
        restaurants: mockRestaurants,
        total: 50,
      );

      blocTest<RestaurantBloc, RestaurantState>(
        'emits [RestaurantLoading, RestaurantLoaded] when fetch succeeds with city',
        build: () {
          restaurantBloc.setCity('New York');
          when(
            () => mockYelpRepository.searchRestaurants(
              location: 'New York',
              offset: 0,
              limit: 10,
            ),
          ).thenAnswer((_) async => mockSearchResult);
          return restaurantBloc;
        },
        act: (bloc) => bloc.add(FetchRestaurants()),
        expect: () => [
          isA<RestaurantLoading>(),
          isA<RestaurantLoaded>()
              .having(
                (state) => state.restaurants.length,
                'restaurant count',
                1,
              )
              .having((state) => state.location, 'location', 'New York')
              .having((state) => state.hasMore, 'hasMore', true)
              .having((state) => state.currentOffset, 'currentOffset', 1),
        ],
        verify: (_) {
          verify(
            () => mockYelpRepository.searchRestaurants(
              location: 'New York',
              offset: 0,
              limit: 10,
            ),
          ).called(1);
        },
      );

      blocTest<RestaurantBloc, RestaurantState>(
        'emits [RestaurantLoading, RestaurantLoaded] when fetch succeeds with coordinates',
        build: () {
          restaurantBloc.setCurrentLocation(40.7128, -74.0060);
          when(
            () => mockLocationRepository.extractCity(any()),
          ).thenReturn('New York');
          when(
            () => mockYelpRepository.searchRestaurants(
              latitude: 40.7128,
              longitude: -74.0060,
              offset: 0,
              limit: 10,
            ),
          ).thenAnswer((_) async => mockSearchResult);
          return restaurantBloc;
        },
        act: (bloc) => bloc.add(FetchRestaurants()),
        expect: () => [
          isA<RestaurantLoading>(),
          isA<RestaurantLoaded>().having(
            (state) => state.restaurants.length,
            'restaurant count',
            1,
          ),
        ],
        verify: (_) {
          verify(
            () => mockYelpRepository.searchRestaurants(
              latitude: 40.7128,
              longitude: -74.0060,
              offset: 0,
              limit: 10,
            ),
          ).called(1);
          verify(() => mockLocationRepository.extractCity(any())).called(1);
        },
      );

      blocTest<RestaurantBloc, RestaurantState>(
        'emits [RestaurantLoading, RestaurantError] when fetch fails',
        build: () {
          restaurantBloc.setCity('New York');
          when(
            () => mockYelpRepository.searchRestaurants(
              location: 'New York',
              offset: 0,
              limit: 10,
            ),
          ).thenThrow(Exception('Network error'));
          return restaurantBloc;
        },
        act: (bloc) => bloc.add(FetchRestaurants()),
        expect: () => [
          isA<RestaurantLoading>(),
          isA<RestaurantError>().having(
            (state) => state.message,
            'message',
            contains('error'),
          ),
        ],
      );
    });

    group('FetchBusinessDetails', () {
      final mockRestaurant = createTestRestaurant(
        id: '1',
        name: 'Test Restaurant',
        imageUrl: 'http://example.com/image.jpg',
        rating: 4.5,
        address: '123 Test St',
        phone: '123-456-7890',
      );

      blocTest<RestaurantBloc, RestaurantState>(
        'emits [BusinessDetailsLoading, BusinessDetailsLoaded] when fetch succeeds',
        build: () {
          when(
            () => mockYelpRepository.getBusinessDetails('1'),
          ).thenAnswer((_) async => mockRestaurant);
          return restaurantBloc;
        },
        act: (bloc) => bloc.add(FetchBusinessDetails('1')),
        expect: () => [
          isA<BusinessDetailsLoading>(),
          isA<BusinessDetailsLoaded>()
              .having((state) => state.restaurant.id, 'id', '1')
              .having(
                (state) => state.restaurant.name,
                'name',
                'Test Restaurant',
              ),
        ],
        verify: (_) {
          verify(() => mockYelpRepository.getBusinessDetails('1')).called(1);
        },
      );

      blocTest<RestaurantBloc, RestaurantState>(
        'emits [BusinessDetailsLoading, BusinessDetailsError] when fetch fails',
        build: () {
          when(
            () => mockYelpRepository.getBusinessDetails('1'),
          ).thenThrow(Exception('Not found'));
          return restaurantBloc;
        },
        act: (bloc) => bloc.add(FetchBusinessDetails('1')),
        expect: () => [
          isA<BusinessDetailsLoading>(),
          isA<BusinessDetailsError>().having(
            (state) => state.message,
            'message',
            contains('Failed'),
          ),
        ],
      );
    });
  });
}
