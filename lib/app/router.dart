import 'package:go_router/go_router.dart';

import '../features/home/home_screen.dart';
import '../features/map/map_screen.dart';
import '../features/places/discover_screen.dart';
import '../features/places/place_detail_screen.dart';
import '../features/setup_check/setup_check_screen.dart';
import '../l10n/app_localizations.dart';
import 'app_shell.dart';
import 'placeholder_screen.dart';
import 'routes.dart';

export 'routes.dart';

/// The app's routes. One branch per bottom-bar tab, in the same order as the
/// bar: Home, Discover, Map, Saved, Account. Each tab keeps its own state
/// when you switch tabs. The place detail opens above the tabs.
final GoRouter appRouter = GoRouter(
  initialLocation: AppRoutes.home,
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) =>
          AppShell(navigationShell: navigationShell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.home,
              builder: (context, state) => const HomeScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.discover,
              builder: (context, state) => const DiscoverScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.map,
              builder: (context, state) => const MapScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.saved,
              // Not built yet (needs sign-in).
              builder: (context, state) => PlaceholderScreen(
                title: AppLocalizations.of(context).navSaved,
              ),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.account,
              // Temporary: the setup-check screen keeps the Google sign-in
              // and Maps checks reachable until the real Account screen exists.
              builder: (context, state) => const SetupCheckScreen(),
            ),
          ],
        ),
      ],
    ),
    GoRoute(
      path: AppRoutes.place,
      builder: (context, state) => PlaceDetailScreen(
        placeId: int.tryParse(state.pathParameters['id'] ?? '') ?? -1,
      ),
    ),
  ],
);
