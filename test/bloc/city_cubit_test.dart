import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:compass_digital_assignment/bloc/city_cubit.dart';
import 'package:compass_digital_assignment/data/repositories/location_repository.dart';

class MockLocationRepository extends Mock implements LocationRepository {}

class FakePosition extends Fake implements Position {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    registerFallbackValue(FakePosition());
  });

  group('CityCubit', () {
    late MockLocationRepository mockLocationRepository;
    late CityCubit cityCubit;

    setUp(() {
      mockLocationRepository = MockLocationRepository();
      SharedPreferences.setMockInitialValues({});
    });

    tearDown(() async {
      await cityCubit.close();
    });

    test('initial state is empty string', () {
      cityCubit = CityCubit(mockLocationRepository);
      expect(cityCubit.state, '');
    });

    blocTest<CityCubit, String>(
      'loads city from location when no saved city',
      build: () {
        SharedPreferences.setMockInitialValues({});
        when(() => mockLocationRepository.getCurrentPosition()).thenAnswer(
          (_) async => Position(
            latitude: 40.7128,
            longitude: -74.0060,
            timestamp: DateTime.now(),
            accuracy: 10.0,
            altitude: 0.0,
            altitudeAccuracy: 0.0,
            heading: 0.0,
            headingAccuracy: 0.0,
            speed: 0.0,
            speedAccuracy: 0.0,
          ),
        );
        when(
          () => mockLocationRepository.getAddressFromPosition(any()),
        ).thenAnswer((_) async => '123 Main St, New York, NY');
        when(
          () => mockLocationRepository.extractCity('123 Main St, New York, NY'),
        ).thenReturn('New York');
        return CityCubit(mockLocationRepository);
      },
      wait: const Duration(milliseconds: 100),
      expect: () => ['New York'],
    );

    blocTest<CityCubit, String>(
      'falls back to New York when location retrieval fails',
      build: () {
        SharedPreferences.setMockInitialValues({});
        when(
          () => mockLocationRepository.getCurrentPosition(),
        ).thenAnswer((_) async => null);
        return CityCubit(mockLocationRepository);
      },
      wait: const Duration(milliseconds: 100),
      expect: () => ['New York'],
    );

    blocTest<CityCubit, String>(
      'setCity ignores empty or whitespace-only city names',
      build: () {
        SharedPreferences.setMockInitialValues({'selectedCity': 'Boston'});
        return CityCubit(mockLocationRepository);
      },
      act: (cubit) async {
        await Future.delayed(const Duration(milliseconds: 100));
        await cubit.setCity('   ');
      },
      wait: const Duration(milliseconds: 100),
      expect: () => ['Boston'],
    );

    blocTest<CityCubit, String>(
      'resetToCurrentLocation loads city from location and sets flag',
      build: () {
        SharedPreferences.setMockInitialValues({'selectedCity': 'Boston'});
        when(() => mockLocationRepository.getCurrentPosition()).thenAnswer(
          (_) async => Position(
            latitude: 37.7749,
            longitude: -122.4194,
            timestamp: DateTime.now(),
            accuracy: 10.0,
            altitude: 0.0,
            altitudeAccuracy: 0.0,
            heading: 0.0,
            headingAccuracy: 0.0,
            speed: 0.0,
            speedAccuracy: 0.0,
          ),
        );
        when(
          () => mockLocationRepository.getAddressFromPosition(any()),
        ).thenAnswer((_) async => '123 Market St, San Francisco, CA');
        when(
          () => mockLocationRepository.extractCity(
            '123 Market St, San Francisco, CA',
          ),
        ).thenReturn('San Francisco');
        return CityCubit(mockLocationRepository);
      },
      act: (cubit) async {
        await Future.delayed(const Duration(milliseconds: 100));
        await cubit.resetToCurrentLocation();
      },
      wait: const Duration(milliseconds: 100),
      expect: () => ['Boston', 'San Francisco'],
      verify: (_) async {
        final prefs = await SharedPreferences.getInstance();
        expect(prefs.getString('selectedCity'), isNull);
        expect(prefs.getBool('useCurrentLocation'), true);
      },
    );

    blocTest<CityCubit, String>(
      'falls back to New York when address is null',
      build: () {
        SharedPreferences.setMockInitialValues({});
        when(() => mockLocationRepository.getCurrentPosition()).thenAnswer(
          (_) async => Position(
            latitude: 40.7128,
            longitude: -74.0060,
            timestamp: DateTime.now(),
            accuracy: 10.0,
            altitude: 0.0,
            altitudeAccuracy: 0.0,
            heading: 0.0,
            headingAccuracy: 0.0,
            speed: 0.0,
            speedAccuracy: 0.0,
          ),
        );
        when(
          () => mockLocationRepository.getAddressFromPosition(any()),
        ).thenAnswer((_) async => null);
        return CityCubit(mockLocationRepository);
      },
      wait: const Duration(milliseconds: 100),
      expect: () => ['New York'],
    );
  });
}
