// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:compass_digital_assignment/data/datasources/yelp_api_client.dart';
import 'package:compass_digital_assignment/data/datasources/location_service.dart';
import 'package:compass_digital_assignment/data/repositories/yelp_repository.dart';
import 'package:compass_digital_assignment/data/repositories/location_repository.dart';
import 'package:compass_digital_assignment/main.dart';

void main() {
  testWidgets('App starts and loads restaurant screen', (
    WidgetTester tester,
  ) async {
    // Initialize dependencies
    final yelpApiClient = YelpApiClient();
    final locationService = LocationService();
    final yelpRepository = YelpRepository(yelpApiClient);
    final locationRepository = LocationRepository(locationService);

    // Build our app and trigger a frame.
    await tester.pumpWidget(
      MyApp(
        yelpRepository: yelpRepository,
        locationRepository: locationRepository,
      ),
    );

    // Verify that the app starts
    expect(find.text('Local Restaurants'), findsOneWidget);
  });
}
