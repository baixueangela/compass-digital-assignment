import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mocktail/mocktail.dart';
import 'package:compass_digital_assignment/screens/settings_screen.dart';
import 'package:compass_digital_assignment/bloc/theme_cubit.dart';
import 'package:compass_digital_assignment/bloc/city_cubit.dart';
import 'package:compass_digital_assignment/bloc/restaurant_bloc.dart';
import 'package:compass_digital_assignment/bloc/settings_cubit.dart';

class MockThemeCubit extends Mock implements ThemeCubit {}

class MockCityCubit extends Mock implements CityCubit {}

class MockRestaurantBloc extends Mock implements RestaurantBloc {}

class MockSettingsCubit extends Mock implements SettingsCubit {}

void main() {
  late MockThemeCubit mockThemeCubit;
  late MockCityCubit mockCityCubit;
  late MockRestaurantBloc mockRestaurantBloc;
  late MockSettingsCubit mockSettingsCubit;

  setUp(() {
    mockThemeCubit = MockThemeCubit();
    mockCityCubit = MockCityCubit();
    mockRestaurantBloc = MockRestaurantBloc();
    mockSettingsCubit = MockSettingsCubit();
  });

  Widget createWidgetUnderTest() {
    return MaterialApp(
      home: MultiBlocProvider(
        providers: [
          BlocProvider<ThemeCubit>.value(value: mockThemeCubit),
          BlocProvider<CityCubit>.value(value: mockCityCubit),
          BlocProvider<RestaurantBloc>.value(value: mockRestaurantBloc),
          BlocProvider<SettingsCubit>.value(value: mockSettingsCubit),
        ],
        child: const Scaffold(body: SettingsScreen()),
      ),
    );
  }

  group('SettingsScreen', () {
    group('Theme Toggle', () {
      testWidgets('displays dark theme switch when dark mode is enabled', (
        WidgetTester tester,
      ) async {
        when(() => mockThemeCubit.state).thenReturn(true);
        when(() => mockThemeCubit.stream).thenAnswer((_) => Stream.value(true));
        when(() => mockCityCubit.state).thenReturn('New York');
        when(
          () => mockCityCubit.stream,
        ).thenAnswer((_) => Stream.value('New York'));
        when(() => mockSettingsCubit.state).thenReturn(false);
        when(
          () => mockSettingsCubit.stream,
        ).thenAnswer((_) => Stream.value(false));

        await tester.pumpWidget(createWidgetUnderTest());

        expect(find.text('Dark Theme'), findsOneWidget);
        expect(find.text('Dark mode enabled'), findsOneWidget);
        expect(find.byIcon(Icons.dark_mode), findsOneWidget);
      });

      testWidgets('displays light theme switch when dark mode is disabled', (
        WidgetTester tester,
      ) async {
        when(() => mockThemeCubit.state).thenReturn(false);
        when(
          () => mockThemeCubit.stream,
        ).thenAnswer((_) => Stream.value(false));
        when(() => mockCityCubit.state).thenReturn('New York');
        when(
          () => mockCityCubit.stream,
        ).thenAnswer((_) => Stream.value('New York'));
        when(() => mockSettingsCubit.state).thenReturn(false);
        when(
          () => mockSettingsCubit.stream,
        ).thenAnswer((_) => Stream.value(false));

        await tester.pumpWidget(createWidgetUnderTest());

        expect(find.text('Dark Theme'), findsOneWidget);
        expect(find.text('Light mode enabled'), findsOneWidget);
        expect(find.byIcon(Icons.light_mode), findsOneWidget);
      });
    });

    group('City Selection', () {
      testWidgets('displays city name', (WidgetTester tester) async {
        when(() => mockThemeCubit.state).thenReturn(false);
        when(
          () => mockThemeCubit.stream,
        ).thenAnswer((_) => Stream.value(false));
        when(() => mockCityCubit.state).thenReturn('San Francisco');
        when(
          () => mockCityCubit.stream,
        ).thenAnswer((_) => Stream.value('San Francisco'));
        when(() => mockSettingsCubit.state).thenReturn(false);
        when(
          () => mockSettingsCubit.stream,
        ).thenAnswer((_) => Stream.value(false));

        await tester.pumpWidget(createWidgetUnderTest());

        expect(find.text('City'), findsOneWidget);
        expect(find.text('San Francisco'), findsOneWidget);
        expect(find.byIcon(Icons.location_city), findsOneWidget);
        expect(find.byIcon(Icons.edit), findsOneWidget);
      });

      testWidgets('displays loading when city is empty', (
        WidgetTester tester,
      ) async {
        when(() => mockThemeCubit.state).thenReturn(false);
        when(
          () => mockThemeCubit.stream,
        ).thenAnswer((_) => Stream.value(false));
        when(() => mockCityCubit.state).thenReturn('');
        when(() => mockCityCubit.stream).thenAnswer((_) => Stream.value(''));
        when(() => mockSettingsCubit.state).thenReturn(false);
        when(
          () => mockSettingsCubit.stream,
        ).thenAnswer((_) => Stream.value(false));

        await tester.pumpWidget(createWidgetUnderTest());

        expect(find.text('Loading...'), findsOneWidget);
      });

      testWidgets('opens dialog when city tile is tapped', (
        WidgetTester tester,
      ) async {
        when(() => mockThemeCubit.state).thenReturn(false);
        when(
          () => mockThemeCubit.stream,
        ).thenAnswer((_) => Stream.value(false));
        when(() => mockCityCubit.state).thenReturn('New York');
        when(
          () => mockCityCubit.stream,
        ).thenAnswer((_) => Stream.value('New York'));
        when(() => mockSettingsCubit.state).thenReturn(false);
        when(
          () => mockSettingsCubit.stream,
        ).thenAnswer((_) => Stream.value(false));

        await tester.pumpWidget(createWidgetUnderTest());

        await tester.tap(find.widgetWithText(ListTile, 'City'));
        await tester.pumpAndSettle();

        expect(find.text('Change City'), findsOneWidget);
        expect(find.widgetWithText(TextButton, 'Cancel'), findsOneWidget);
        expect(find.widgetWithText(FilledButton, 'Save'), findsOneWidget);
      });
    });

    group('Current Location', () {
      testWidgets('displays use current location tile', (
        WidgetTester tester,
      ) async {
        when(() => mockThemeCubit.state).thenReturn(false);
        when(
          () => mockThemeCubit.stream,
        ).thenAnswer((_) => Stream.value(false));
        when(() => mockCityCubit.state).thenReturn('New York');
        when(
          () => mockCityCubit.stream,
        ).thenAnswer((_) => Stream.value('New York'));
        when(() => mockSettingsCubit.state).thenReturn(false);
        when(
          () => mockSettingsCubit.stream,
        ).thenAnswer((_) => Stream.value(false));

        await tester.pumpWidget(createWidgetUnderTest());

        expect(find.text('Use Current Location'), findsOneWidget);
        expect(find.text('Reset to device location'), findsOneWidget);
        expect(find.byIcon(Icons.my_location), findsOneWidget);
      });

      testWidgets('displays loading indicator when loading', (
        WidgetTester tester,
      ) async {
        when(() => mockThemeCubit.state).thenReturn(false);
        when(
          () => mockThemeCubit.stream,
        ).thenAnswer((_) => Stream.value(false));
        when(() => mockCityCubit.state).thenReturn('New York');
        when(
          () => mockCityCubit.stream,
        ).thenAnswer((_) => Stream.value('New York'));
        when(() => mockSettingsCubit.state).thenReturn(true);
        when(
          () => mockSettingsCubit.stream,
        ).thenAnswer((_) => Stream.value(true));

        await tester.pumpWidget(createWidgetUnderTest());

        expect(find.text('Getting location...'), findsOneWidget);
        expect(find.byType(CircularProgressIndicator), findsOneWidget);
      });
    });

    group('UI Structure', () {
      testWidgets('displays all main sections', (WidgetTester tester) async {
        when(() => mockThemeCubit.state).thenReturn(false);
        when(
          () => mockThemeCubit.stream,
        ).thenAnswer((_) => Stream.value(false));
        when(() => mockCityCubit.state).thenReturn('New York');
        when(
          () => mockCityCubit.stream,
        ).thenAnswer((_) => Stream.value('New York'));
        when(() => mockSettingsCubit.state).thenReturn(false);
        when(
          () => mockSettingsCubit.stream,
        ).thenAnswer((_) => Stream.value(false));

        await tester.pumpWidget(createWidgetUnderTest());

        expect(find.byType(ListView), findsOneWidget);
        expect(find.byType(SwitchListTile), findsOneWidget);
        expect(find.byType(Divider), findsOneWidget);
        expect(find.byType(ListTile), findsAtLeastNWidgets(2));
      });
    });
  });
}
