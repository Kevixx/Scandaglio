import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scandaglio_app/app/app_palette.dart';
import 'package:scandaglio_app/app/desktop_sidebar.dart';
import 'package:scandaglio_app/app/providers.dart';
import 'package:scandaglio_app/l10n/generated/app_localizations.dart';

/// Adaptive navigation shell: custom desktop/tablet sidebar with 1-click theme
/// and EN/IT controls, clean bottom bar on phone.
class AppShell extends ConsumerWidget {
  const AppShell({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  static const double _tabletBreakpoint = 720;
  static const double _desktopBreakpoint = 960;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!; // App always installs l10n.
    final p = AppPalette.of(context);
    final width = MediaQuery.sizeOf(context).width;
    final workspaceName = ref.watch(workspaceProvider).asData?.value.name;
    final counts = [
      ref.watch(recipesProvider).asData?.value.length,
      ref.watch(purchasesProvider).asData?.value.length,
      ref.watch(ingredientsProvider).asData?.value.length,
      null,
      null,
    ];
    final destinations = _destinations(l10n, counts);

    if (width < _tabletBreakpoint) {
      return Scaffold(
        body: SelectionArea(child: navigationShell),
        bottomNavigationBar: DecoratedBox(
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: p.border)),
          ),
          child: NavigationBar(
            selectedIndex: navigationShell.currentIndex,
            onDestinationSelected: _onSelect,
            destinations: [
              for (final dest in destinations)
                NavigationDestination(
                  icon: Icon(dest.icon),
                  selectedIcon: Icon(dest.selectedIcon, color: p.accent),
                  label: dest.label,
                ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      body: Row(
        children: [
          DesktopSidebar(
            extended: width >= _desktopBreakpoint,
            workspaceName: workspaceName,
            destinations: destinations,
            selectedIndex: navigationShell.currentIndex,
            onSelect: _onSelect,
          ),
          Expanded(
            child: ScaffoldMessenger(
              child: SelectionArea(child: navigationShell),
            ),
          ),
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

  List<NavDestination> _destinations(
    AppLocalizations l10n,
    List<int?> counts,
  ) => [
    NavDestination(
      label: l10n.navRecipes,
      icon: Icons.calculate_outlined,
      selectedIcon: Icons.calculate,
      count: counts[0],
      sectionHeader: l10n.navSectionCore,
    ),
    NavDestination(
      label: l10n.navPurchases,
      icon: Icons.shopping_bag_outlined,
      selectedIcon: Icons.shopping_bag,
      count: counts[1],
      sectionHeader: l10n.navSectionOptional,
      dividerBefore: true,
    ),
    NavDestination(
      label: l10n.navIngredients,
      icon: Icons.kitchen_outlined,
      selectedIcon: Icons.kitchen,
      count: counts[2],
    ),
    NavDestination(
      label: l10n.navGuide,
      icon: Icons.auto_stories_outlined,
      selectedIcon: Icons.auto_stories,
      dividerBefore: true,
    ),
    NavDestination(
      label: l10n.navSettings,
      icon: Icons.tune_outlined,
      selectedIcon: Icons.tune,
    ),
  ];
}
