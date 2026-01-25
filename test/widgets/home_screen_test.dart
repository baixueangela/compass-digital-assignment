import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mocktail/mocktail.dart';
import 'package:compass_digital_assignment/screens/home_screen.dart';
import 'package:compass_digital_assignment/bloc/restaurant_bloc.dart';
import 'package:compass_digital_assignment/bloc/restaurant_state.dart';
import 'package:compass_digital_assignment/bloc/city_cubit.dart';
import 'package:compass_digital_assignment/data/models/restaurant_model.dart';

// Mock classes
class MockRestaurantBloc extends Mock implements RestaurantBloc {}

class MockCityCubit extends Mock implements CityCubit {}

void main() {
  late MockRestaurantBloc mockRestaurantBloc;
  late MockCityCubit mockCityCubit;

  setUp(() {
    mockRestaurantBloc = MockRestaurantBloc();
    mockCityCubit = MockCityCubit();

    // Default stubs
    when(() => mockCityCubit.state).thenReturn('New York');
    when(
      () => mockCityCubit.stream,
    ).thenAnswer((_) => Stream.value('New York'));
    when(
      () => mockRestaurantBloc.stream,
    ).thenAnswer((_) => Stream.value(RestaurantInitial()));
    when(() => mockRestaurantBloc.state).thenReturn(RestaurantInitial());
  });

  Widget createWidgetUnderTest() {
    return MaterialApp(
      home: MultiBlocProvider(
        providers: [
          BlocProvider<RestaurantBloc>.value(value: mockRestaurantBloc),
          BlocProvider<CityCubit>.value(value: mockCityCubit),
        ],
        child: const HomeScreen(),
      ),
    );
  }

  group('HomeScreen Widget Tests', () {
    testWidgets('displays loading indicator when state is RestaurantLoading', (
      WidgetTester tester,
    ) async {
      when(() => mockRestaurantBloc.state).thenReturn(RestaurantLoading());
      when(
        () => mockRestaurantBloc.stream,
      ).thenAnswer((_) => Stream.value(RestaurantLoading()));

      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('displays city name in app bar', (WidgetTester tester) async {
      when(() => mockCityCubit.state).thenReturn('San Francisco');
      when(
        () => mockCityCubit.stream,
      ).thenAnswer((_) => Stream.value('San Francisco'));

      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pump();

      expect(find.text('San Francisco'), findsOneWidget);
    });

    testWidgets('displays sort menu button', (WidgetTester tester) async {
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pump();

      expect(find.byIcon(Icons.sort), findsOneWidget);
    });

    testWidgets('displays error message when state is RestaurantError', (
      WidgetTester tester,
    ) async {
      when(
        () => mockRestaurantBloc.state,
      ).thenReturn(RestaurantError('Failed to load'));
      when(
        () => mockRestaurantBloc.stream,
      ).thenAnswer((_) => Stream.value(RestaurantError('Failed to load')));

      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pump();

      expect(find.text('Failed to load'), findsOneWidget);
    });

    testWidgets('displays restaurant list when state is RestaurantLoaded', (
      WidgetTester tester,
    ) async {
      final mockRestaurants = [
        Restaurant(
          id: '1',
          name: 'Test Restaurant',
          imageUrl: '',
          rating: 4.5,
          address: '123 Test St',
          phone: '',
          categories: [],
          hours: [],
          transactions: [],
          price: '\$\$',
        ),
      ];

      when(() => mockRestaurantBloc.state).thenReturn(
        RestaurantLoaded(
          mockRestaurants,
          location: 'New York',
          hasMore: false,
          currentOffset: 1,
          isLoadingMore: false,
        ),
      );
      when(() => mockRestaurantBloc.stream).thenAnswer(
        (_) => Stream.value(
          RestaurantLoaded(
            mockRestaurants,
            location: 'New York',
            hasMore: false,
            currentOffset: 1,
            isLoadingMore: false,
          ),
        ),
      );

      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      expect(find.text('Test Restaurant'), findsOneWidget);
      expect(find.text('123 Test St'), findsOneWidget);
      expect(find.text('4.5'), findsOneWidget);
    });

    testWidgets('displays View More button when hasMore is true', (
      WidgetTester tester,
    ) async {
      final mockRestaurants = [
        Restaurant(
          id: '1',
          name: 'Test Restaurant',
          imageUrl: '',
          rating: 4.5,
          address: '123 Test St',
          phone: '',
          categories: [],
          hours: [],
          transactions: [],
          price: '\$\$',
        ),
      ];

      when(() => mockRestaurantBloc.state).thenReturn(
        RestaurantLoaded(
          mockRestaurants,
          location: 'New York',
          hasMore: true,
          currentOffset: 1,
          isLoadingMore: false,
        ),
      );
      when(() => mockRestaurantBloc.stream).thenAnswer(
        (_) => Stream.value(
          RestaurantLoaded(
            mockRestaurants,
            location: 'New York',
            hasMore: true,
            currentOffset: 1,
            isLoadingMore: false,
          ),
        ),
      );

      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      expect(find.text('View More'), findsOneWidget);
    });
  });
}
