import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import '../l10n/app_localizations.dart';

/// The frame around the five tabs: the current tab on top, the flat bottom
/// bar below (hairline top border, Map tab as a wine pill).
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  void _onTap(int index) {
    // Tapping the tab you are already on goes back to that tab's first screen.
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    // Same order as the branches in router.dart.
    final items = [
      _TabItem(
        label: texts.navHome,
        icon: Icons.home_outlined,
        selectedIcon: Icons.home,
      ),
      _TabItem(
        label: texts.navDiscover,
        icon: Icons.explore_outlined,
        selectedIcon: Icons.explore,
      ),
      _TabItem(
        label: texts.navMap,
        icon: Icons.location_on,
        selectedIcon: Icons.location_on,
        isMap: true,
      ),
      _TabItem(
        label: texts.navSaved,
        icon: Icons.bookmark_border,
        selectedIcon: Icons.bookmark,
      ),
      _TabItem(
        label: texts.navProfile,
        icon: Icons.person_outline,
        selectedIcon: Icons.person,
      ),
    ];

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: Material(
        color: AppTheme.cream,
        child: DecoratedBox(
          decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: AppTheme.line, width: 1)),
          ),
          child: SafeArea(
            top: false,
            child: SizedBox(
              height: 64,
              child: Row(
                children: [
                  for (var i = 0; i < items.length; i++)
                    Expanded(
                      child: _TabButton(
                        item: items[i],
                        selected: i == navigationShell.currentIndex,
                        onTap: () => _onTap(i),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TabItem {
  const _TabItem({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    this.isMap = false,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final bool isMap;
}

class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final _TabItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppTheme.wine : AppTheme.softText;

    final Widget icon = item.isMap
        ? Container(
            width: 52,
            height: 30,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppTheme.wine,
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Icon(
              Icons.location_on,
              size: 20,
              color: AppTheme.cream,
            ),
          )
        : Icon(selected ? item.selectedIcon : item.icon, size: 26, color: color);

    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            icon,
            const SizedBox(height: 3),
            Text(
              item.label,
              style: TextStyle(
                fontSize: 12,
                color: color,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
