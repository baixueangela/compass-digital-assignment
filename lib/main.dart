import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'bloc/restaurant_bloc.dart';
import 'bloc/theme_cubit.dart';
import 'bloc/city_cubit.dart';
import 'bloc/settings_cubit.dart';
import 'router.dart';
import 'data/datasources/yelp_api_client.dart';
import 'data/datasources/location_service.dart';
import 'data/repositories/yelp_repository.dart';
import 'data/repositories/location_repository.dart';

void main() {
  // Initialize data sources
  final yelpApiClient = YelpApiClient();
  final locationService = LocationService();

  // Initialize repositories
  final yelpRepository = YelpRepository(yelpApiClient);
  final locationRepository = LocationRepository(locationService);

  runApp(
    MyApp(
      yelpRepository: yelpRepository,
      locationRepository: locationRepository,
    ),
  );
}

class MyApp extends StatelessWidget {
  final YelpRepository yelpRepository;
  final LocationRepository locationRepository;

  const MyApp({
    super.key,
    required this.yelpRepository,
    required this.locationRepository,
  });

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => RestaurantBloc(
            yelpRepository: yelpRepository,
            locationRepository: locationRepository,
          ),
        ),
        BlocProvider(create: (context) => ThemeCubit()),
        BlocProvider(create: (context) => SettingsCubit()),
        BlocProvider(create: (context) => CityCubit(locationRepository)),
      ],
      child: BlocListener<CityCubit, String>(
        listener: (context, city) {
          // Update restaurant bloc when city changes
          if (city.isNotEmpty) {
            context.read<RestaurantBloc>().setCity(city);
          }
        },
        child: BlocBuilder<ThemeCubit, bool>(
          builder: (context, isDarkMode) {
            return MaterialApp.router(
              title: 'Restaurant App',
              theme: ThemeData(
                primarySwatch: Colors.blue,
                brightness: Brightness.light,
                useMaterial3: true,
              ),
              darkTheme: ThemeData(
                primarySwatch: Colors.blue,
                brightness: Brightness.dark,
                useMaterial3: true,
              ),
              themeMode: isDarkMode ? ThemeMode.dark : ThemeMode.light,
              routerConfig: router,
            );
          },
        ),
      ),
    );
  }
}
