# Restaurant Discovery App

A Flutter application that helps users discover local restaurants using the Yelp API. Features location-based search, restaurant details, and customizable settings with BLoC state management.

## Features

- **Location-Based Search**: Automatically fetches restaurants based on device location
- **Manual City Selection**: Search restaurants in any city
- **Restaurant List**: Browse restaurants with images, ratings, and addresses
- **Detailed View**: View comprehensive restaurant information including hours, contact, and photos
- **Sorting**: Sort restaurants by rating (high to low / low to high)
- **Pagination**: Load more restaurants with "View More" button (max 25 results)
- **Dark/Light Theme**: Toggle between dark and light mode
- **Pull to Refresh**: Refresh restaurant list by pulling down
- **Settings Page**: Configure location preferences and theme

### Screenshots

<p float="left">
  <img src="screenshots/restaurant_list.png" width="200" alt="Restaurant List" />
  <img src="screenshots/restaurant_details.png" width="200" alt="Restaurant Details" />
  <img src="screenshots/settings.png" width="200" alt="Settings" />
</p>

## Architecture

The app follows a clean architecture pattern with separation of concerns:

![Architecture Diagram](screenshots/architecture_diagram.png)

- **Presentation Layer**: Screens and UI components
- **Business Logic Layer**: BLoC pattern for state management
- **Data Layer ( & Domain Layer)**: Repositories and API clients. Entities and repository interfaces

### State Management

- `RestaurantBloc`: Manages restaurant data fetching and business details
- `CityCubit`: Handles location and city state
- `ThemeCubit`: Manages theme preferences

## Setup

### Prerequisites

- Flutter SDK (3.10.4 or higher)
- Dart SDK
- Yelp API Key

### Installation

1. Clone the repository:
   ```bash
   git clone <repository-url>
   cd compass_digital_assignment
   ```

2. Install dependencies:
   ```bash
   flutter pub get
   ```

3. Get a Yelp API key:
   - Visit https://www.yelp.com/developers/v3/manage_app
   - Create an app and copy your API key

4. Add your API key:
   - Open `lib/data/datasources/yelp_api_client.dart`
   - Replace the `_apiKey` value with your actual API key

5. Run the app:
   ```bash
   flutter run
   ```

### Platform-Specific Setup

#### Android
The app requires internet and location permissions, which are configured in `android/app/src/main/AndroidManifest.xml`.

#### iOS
Location permissions are configured in `ios/Runner/Info.plist`. Make sure location usage descriptions are present.

## Dependencies

### Core
- `flutter_bloc: ^9.1.1` - State management
- `bloc: ^9.2.0` - BLoC pattern implementation
- `go_router: ^14.0.0` - Navigation and routing

### Networking
- `http: ^1.6.0` - HTTP requests to Yelp API

### Location
- `geolocator: ^10.0.0` - Access device location
- `geocoding: ^3.0.0` - Reverse geocoding (coordinates to addresses)

### Persistence
- `shared_preferences: ^2.5.4` - Local data storage

### UI
- `cupertino_icons: ^1.0.8` - iOS-style icons

## Project Structure

```
lib/
├── bloc/                    # BLoC state management
│   ├── city_cubit.dart
│   ├── restaurant_bloc.dart
│   ├── restaurant_event.dart
│   ├── restaurant_state.dart
│   └── theme_cubit.dart
├── data/                    # Data layer
│   ├── datasources/
│   │   ├── location_service.dart
│   │   └── yelp_api_client.dart
│   ├── models/
│   │   └── restaurant_model.dart
│   └── repositories/
│       ├── location_repository.dart
│       └── yelp_repository.dart
├── domain/                  # Domain layer
│   └── repositories/
│       └── yelp_repository.dart
├── screens/                 # UI screens
│   ├── business_details_screen.dart
│   ├── home_screen.dart
│   └── settings_screen.dart
├── main.dart               # App entry point
└── router.dart             # Navigation configuration
```

## Usage

### Home Screen
- View list of nearby restaurants
- Pull down to refresh
- Tap restaurant to view details
- Use sort icon to filter by rating
- Tap "View More" to load additional restaurants

### Settings Screen
- **Dark Theme**: Toggle dark/light mode
- **City**: Manually enter a city name to search
- **Use Current Location**: Reset to device GPS location

### Restaurant Details
- View restaurant photos, ratings, reviews
- See operating hours and contact information
- View full address and categories

## API Documentation

- Yelp Fusion API: https://docs.developer.yelp.com/docs/getting-started
- Business Search Endpoint: https://docs.developer.yelp.com/reference/v3_business_search
- Business Details Endpoint: https://docs.developer.yelp.com/reference/v3_business_info

## Known Limitations

- Maximum of 25 restaurants displayed per search
- Reverse geocoding may timeout on some emulators/simulators
- Location permissions required for automatic location detection

## License

This project is for educational/assignment purposes.
