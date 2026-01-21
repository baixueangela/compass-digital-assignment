import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../bloc/restaurant_bloc.dart';
import '../bloc/restaurant_state.dart';

class TabbedScreen extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const TabbedScreen({required this.navigationShell, super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RestaurantBloc, RestaurantState>(
      builder: (context, state) {
        final currentIndex = navigationShell.currentIndex;

        String title = 'Restaurants List';
        if (currentIndex == 1) {
          title = 'Settings';
        }

        return Scaffold(
          appBar: AppBar(title: Text(title)),
          bottomNavigationBar: BottomNavigationBar(
            currentIndex: currentIndex,
            onTap: (index) {
              navigationShell.goBranch(
                index,
                initialLocation: index != currentIndex,
              );
            },
            items: const [
              BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
              BottomNavigationBarItem(
                icon: Icon(Icons.settings),
                label: 'Settings',
              ),
            ],
          ),
          body: navigationShell,
        );
      },
    );
  }
}
