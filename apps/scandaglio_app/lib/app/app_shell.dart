import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scandaglio_app/l10n/generated/app_localizations.dart';

/// Adaptive navigation shell using breakpoints (phone bottom bar, tablet rail,
/// desktop extended rail — AGENTS.md §11).
class AppShell extends StatelessWidget {
  const AppShell({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  static const double _tabletBreakpoint = 720;
  static const double _desktopBreakpoint = 1080;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!; // App always installs l10n.
    final width = MediaQuery.sizeOf(context).width;
    final destinations = _destinations(l10n);

    if (width < _tabletBreakpoint) {
      return Scaffold(
        body: navigationShell,
        bottomNavigationBar: NavigationBar(
          selectedIndex: navigationShell.currentIndex,
          onDestinationSelected: _onSelect,
          destinations: [
            for (final dest in destinations)
              NavigationDestination(
                icon: Icon(dest.icon),
                selectedIcon: Icon(dest.selectedIcon),
                label: dest.label,
              ),
          ],
        ),
      );
    }

    final extended = width >= _desktopBreakpoint;
    return Scaffold(
      body: Row(
        children: [
          NavigationRail(
            extended: extended,
            selectedIndex: navigationShell.currentIndex,
            onDestinationSelected: _onSelect,
            leading: Padding(
              padding: const EdgeInsetsDirectional.symmetric(vertical: 16),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.restaurant_menu,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  if (extended) ...[
                    const SizedBox(width: 10),
                    Text(
                      l10n.appTitle,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            destinations: [
              for (final dest in destinations)
                NavigationRailDestination(
                  icon: Icon(dest.icon),
                  selectedIcon: Icon(dest.selectedIcon),
                  label: Text(dest.label),
                ),
            ],
          ),
          const VerticalDivider(width: 1, thickness: 1),
          Expanded(child: navigationShell),
        ],
      ),
    );
  }

  void _onSelect(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  List<_NavDestination> _destinations(AppLocalizations l10n) => [
    _NavDestination(
      label: l10n.navRecipes,
      icon: Icons.menu_book_outlined,
      selectedIcon: Icons.menu_book,
    ),
    _NavDestination(
      label: l10n.navPurchases,
      icon: Icons.shopping_cart_outlined,
      selectedIcon: Icons.shopping_cart,
    ),
    _NavDestination(
      label: l10n.navIngredients,
      icon: Icons.kitchen_outlined,
      selectedIcon: Icons.kitchen,
    ),
    _NavDestination(
      label: l10n.navGuide,
      icon: Icons.help_outline,
      selectedIcon: Icons.help,
    ),
    _NavDestination(
      label: l10n.navSettings,
      icon: Icons.tune_outlined,
      selectedIcon: Icons.tune,
    ),
  ];
}

final class _NavDestination {
  const _NavDestination({
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}
