import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../bloc/theme_cubit.dart';
import '../bloc/city_cubit.dart';
import '../bloc/restaurant_bloc.dart';
import '../bloc/restaurant_event.dart';
import '../bloc/settings_cubit.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListView(
        children: [
          BlocBuilder<ThemeCubit, bool>(
            builder: (context, isDarkMode) {
              return SwitchListTile(
                title: const Text('Dark Theme'),
                subtitle: Text(
                  isDarkMode ? 'Dark mode enabled' : 'Light mode enabled',
                ),
                value: isDarkMode,
                onChanged: (value) {
                  context.read<ThemeCubit>().toggleTheme();
                },
                secondary: Icon(
                  isDarkMode ? Icons.dark_mode : Icons.light_mode,
                ),
              );
            },
          ),
          const Divider(),
          BlocBuilder<CityCubit, String>(
            builder: (context, currentCity) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ListTile(
                    leading: const Icon(Icons.location_city),
                    title: const Text('City'),
                    subtitle: Text(
                      currentCity.isEmpty ? 'Loading...' : currentCity,
                    ),
                    trailing: const Icon(Icons.edit),
                    onTap: () => _showCityDialog(context, currentCity),
                  ),
                  BlocBuilder<SettingsCubit, bool>(
                    builder: (context, isLoading) {
                      return ListTile(
                        leading: const Icon(Icons.my_location),
                        title: const Text('Use Current Location'),
                        subtitle: isLoading
                            ? const Text('Getting location...')
                            : const Text('Reset to device location'),
                        trailing: isLoading
                            ? const SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : null,
                        enabled: !isLoading,
                        // make the onTap async so that events happens in correct order
                        // get the current city before marking settings page finish loading
                        // then get rid of the settings loading UI and then fetching restaurants
                        onTap: () async {
                          // Capture router, messenger and blocs before the async gap
                          // otherwise seeing warning about using context after await
                          final goRouter = GoRouter.of(context);
                          final messenger = ScaffoldMessenger.of(context);
                          final settingsCubit = context.read<SettingsCubit>();
                          final cityCubit = context.read<CityCubit>();
                          final restaurantBloc = context.read<RestaurantBloc>();

                          await settingsCubit.withLoading(() async {
                            await cityCubit.resetToCurrentLocation();

                            final position = cityCubit.currentPosition;

                            if (position != null) {
                              restaurantBloc.setCurrentLocation(
                                position.latitude,
                                position.longitude,
                              );
                            } else {
                              final city = cityCubit.state;
                              restaurantBloc.setCity(city);
                            }

                            restaurantBloc.add(FetchRestaurants());
                          });

                          goRouter.go('/home');
                          messenger.showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Location updated to current position',
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  void _showCityDialog(BuildContext context, String currentCity) {
    final controller = TextEditingController(text: currentCity);

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Change City'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'City name',
            hintText: 'Enter city name',
            border: OutlineInputBorder(),
          ),
          autofocus: true,
          onSubmitted: (value) {
            if (value.trim().isNotEmpty) {
              final city = value.trim();
              context.read<CityCubit>().setCity(city);
              context.read<RestaurantBloc>().setCity(city);
              context.read<RestaurantBloc>().add(FetchRestaurants());
              context.go('/home');
              Navigator.of(dialogContext).pop();
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text('City changed to $city')));
            }
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final city = controller.text.trim();
              if (city.isNotEmpty) {
                context.read<CityCubit>().setCity(city);
                context.read<RestaurantBloc>().setCity(city);
                context.read<RestaurantBloc>().add(FetchRestaurants());
                context.go('/home');
                Navigator.of(dialogContext).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('City changed to $city')),
                );
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}
