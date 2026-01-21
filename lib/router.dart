import 'package:go_router/go_router.dart';
import 'screens/home_screen.dart';
import 'screens/business_details_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/tabbed_screen.dart';

final GoRouter router = GoRouter(
  initialLocation: '/home',
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return TabbedScreen(navigationShell: navigationShell);
      },
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/home',
              name: 'home',
              builder: (context, state) => const HomeScreen(),
              routes: [
                GoRoute(
                  path: 'business/:restaurantId',
                  name: 'business_details',
                  builder: (context, state) {
                    final restaurantId = state.pathParameters['restaurantId']!;
                    final restaurantName =
                        state.uri.queryParameters['name'] ?? 'Restaurant';
                    return BusinessDetailsScreen(
                      restaurantId: restaurantId,
                      restaurantName: restaurantName,
                    );
                  },
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/settings',
              name: 'settings',
              builder: (context, state) => const SettingsScreen(),
            ),
          ],
        ),
      ],
    ),
  ],
);
