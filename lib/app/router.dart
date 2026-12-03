import 'package:go_router/go_router.dart';

import '../features/setup_check/setup_check_screen.dart';
import '../l10n/app_localizations.dart';
import 'app_shell.dart';
import 'placeholder_screen.dart';

/// Paths of the five tabs.
abstract final class AppRoutes {
  static const home = '/home';
  static const discover = '/discover';
  static const map = '/map';
  static const saved = '/saved';
  static const account = '/account';
}

/// The app's routes. One branch per bottom-bar tab, in the same order as the
/// bar: Home, Discover, Map, Saved, Account. Each tab keeps its own state
/// when you switch tabs.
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
              builder: (context, state) => PlaceholderScreen(
                title: AppLocalizations.of(context).navHome,
              ),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.discover,
              builder: (context, state) => PlaceholderScreen(
                title: AppLocalizations.of(context).navDiscover,
              ),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.map,
              builder: (context, state) => PlaceholderScreen(
                title: AppLocalizations.of(context).navMap,
              ),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.saved,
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
  ],
);
