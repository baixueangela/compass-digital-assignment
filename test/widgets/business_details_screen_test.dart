import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mocktail/mocktail.dart';
import 'package:compass_digital_assignment/screens/business_details_screen.dart';
import 'package:compass_digital_assignment/bloc/restaurant_bloc.dart';
import 'package:compass_digital_assignment/bloc/restaurant_state.dart';
import 'package:compass_digital_assignment/data/models/restaurant_model.dart';

class MockRestaurantBloc extends Mock implements RestaurantBloc {}

void main() {
  late MockRestaurantBloc mockRestaurantBloc;

  setUp(() {
    mockRestaurantBloc = MockRestaurantBloc();
  });

  Widget createWidgetUnderTest() {
    return MaterialApp(
      home: BlocProvider<RestaurantBloc>.value(
        value: mockRestaurantBloc,
        child: const BusinessDetailsScreen(
          restaurantId: 'test-id-123',
          restaurantName: 'Test Restaurant',
        ),
      ),
    );
  }

  Restaurant createTestRestaurant() {
    return Restaurant(
      id: 'test-id-123',
      name: 'Test Restaurant',
      imageUrl: 'https://example.com/image.jpg',
      rating: 4.5,
      address: '123 Main St, New York, NY',
      phone: '123-456-7890',
      categories: ['Italian', 'Pizza'],
      hours: ['Mon-Fri: 11:00 AM - 10:00 PM', 'Sat-Sun: 12:00 PM - 11:00 PM'],
      transactions: ['delivery', 'pickup'],
      price: '\$\$',
    );
  }

  group('BusinessDetailsScreen', () {
    group('State Handling', () {
      testWidgets(
        'displays loading indicator when state is BusinessDetailsLoading',
        (WidgetTester tester) async {
          when(
            () => mockRestaurantBloc.state,
          ).thenReturn(BusinessDetailsLoading());
          when(
            () => mockRestaurantBloc.stream,
          ).thenAnswer((_) => Stream.value(BusinessDetailsLoading()));

          await tester.pumpWidget(createWidgetUnderTest());
          await tester.pump();

          expect(find.byType(CircularProgressIndicator), findsOneWidget);
        },
      );

      testWidgets(
        'displays restaurant details when state is BusinessDetailsLoaded',
        (WidgetTester tester) async {
          final restaurant = createTestRestaurant();

          when(
            () => mockRestaurantBloc.state,
          ).thenReturn(BusinessDetailsLoaded(restaurant));
          when(
            () => mockRestaurantBloc.stream,
          ).thenAnswer((_) => Stream.value(BusinessDetailsLoaded(restaurant)));

          await tester.pumpWidget(createWidgetUnderTest());
          await tester.pump();

          expect(find.text('Test Restaurant'), findsAtLeast(1));
          expect(find.text('4.5 stars'), findsOneWidget);
          expect(find.text('123 Main St, New York, NY'), findsOneWidget);
        },
      );

      testWidgets('displays error message when state is BusinessDetailsError', (
        WidgetTester tester,
      ) async {
        when(
          () => mockRestaurantBloc.state,
        ).thenReturn(BusinessDetailsError('Failed to load details'));
        when(() => mockRestaurantBloc.stream).thenAnswer(
          (_) => Stream.value(BusinessDetailsError('Failed to load details')),
        );

        await tester.pumpWidget(createWidgetUnderTest());
        await tester.pump();

        expect(find.text('Failed to load details'), findsOneWidget);
        expect(find.byIcon(Icons.error_outline), findsOneWidget);
      });
    });

    group('UI Elements', () {
      testWidgets('displays restaurant name in app bar', (
        WidgetTester tester,
      ) async {
        when(
          () => mockRestaurantBloc.state,
        ).thenReturn(BusinessDetailsLoading());
        when(
          () => mockRestaurantBloc.stream,
        ).thenAnswer((_) => Stream.value(BusinessDetailsLoading()));

        await tester.pumpWidget(createWidgetUnderTest());
        await tester.pump();

        expect(find.widgetWithText(AppBar, 'Test Restaurant'), findsOneWidget);
      });

      testWidgets('has RefreshIndicator widget', (WidgetTester tester) async {
        when(
          () => mockRestaurantBloc.state,
        ).thenReturn(BusinessDetailsLoading());
        when(
          () => mockRestaurantBloc.stream,
        ).thenAnswer((_) => Stream.value(BusinessDetailsLoading()));

        await tester.pumpWidget(createWidgetUnderTest());
        await tester.pump();

        expect(find.byType(RefreshIndicator), findsOneWidget);
      });
    });

    group('Restaurant Details Display', () {
      testWidgets('displays star icon with rating', (
        WidgetTester tester,
      ) async {
        final restaurant = createTestRestaurant();

        when(
          () => mockRestaurantBloc.state,
        ).thenReturn(BusinessDetailsLoaded(restaurant));
        when(
          () => mockRestaurantBloc.stream,
        ).thenAnswer((_) => Stream.value(BusinessDetailsLoaded(restaurant)));

        await tester.pumpWidget(createWidgetUnderTest());
        await tester.pump();

        expect(find.byIcon(Icons.star), findsOneWidget);
        expect(find.text('4.5 stars'), findsOneWidget);
      });

      testWidgets('displays location icon with address', (
        WidgetTester tester,
      ) async {
        final restaurant = createTestRestaurant();

        when(
          () => mockRestaurantBloc.state,
        ).thenReturn(BusinessDetailsLoaded(restaurant));
        when(
          () => mockRestaurantBloc.stream,
        ).thenAnswer((_) => Stream.value(BusinessDetailsLoaded(restaurant)));

        await tester.pumpWidget(createWidgetUnderTest());
        await tester.pump();

        expect(find.byIcon(Icons.location_on), findsOneWidget);
        expect(find.text('123 Main St, New York, NY'), findsOneWidget);
      });

      testWidgets('displays categories when available', (
        WidgetTester tester,
      ) async {
        final restaurant = createTestRestaurant();

        when(
          () => mockRestaurantBloc.state,
        ).thenReturn(BusinessDetailsLoaded(restaurant));
        when(
          () => mockRestaurantBloc.stream,
        ).thenAnswer((_) => Stream.value(BusinessDetailsLoaded(restaurant)));

        await tester.pumpWidget(createWidgetUnderTest());
        await tester.pump();

        expect(find.byIcon(Icons.category), findsOneWidget);
        expect(find.text('Italian, Pizza'), findsOneWidget);
      });

      testWidgets('displays hours when available', (WidgetTester tester) async {
        final restaurant = createTestRestaurant();

        when(
          () => mockRestaurantBloc.state,
        ).thenReturn(BusinessDetailsLoaded(restaurant));
        when(
          () => mockRestaurantBloc.stream,
        ).thenAnswer((_) => Stream.value(BusinessDetailsLoaded(restaurant)));

        await tester.pumpWidget(createWidgetUnderTest());
        await tester.pump();

        expect(find.text('Hours'), findsOneWidget);
        expect(find.text('Mon-Fri: 11:00 AM - 10:00 PM'), findsOneWidget);
        expect(find.text('Sat-Sun: 12:00 PM - 11:00 PM'), findsOneWidget);
      });
    });

    group('Conditional Rendering', () {
      testWidgets('does not display hours section when empty', (
        WidgetTester tester,
      ) async {
        final restaurant = Restaurant(
          id: 'test-id-123',
          name: 'Test Restaurant',
          imageUrl: '',
          rating: 4.0,
          address: '123 Main St',
          phone: '',
          categories: [],
          hours: [],
          transactions: [],
          price: '\$\$',
        );

        when(
          () => mockRestaurantBloc.state,
        ).thenReturn(BusinessDetailsLoaded(restaurant));
        when(
          () => mockRestaurantBloc.stream,
        ).thenAnswer((_) => Stream.value(BusinessDetailsLoaded(restaurant)));

        await tester.pumpWidget(createWidgetUnderTest());
        await tester.pump();

        expect(find.text('Hours'), findsNothing);
      });
    });
  });
}
