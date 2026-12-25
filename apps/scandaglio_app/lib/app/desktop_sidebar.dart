import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scandaglio_app/app/app_palette.dart';
import 'package:scandaglio_app/app/app_preferences.dart';
import 'package:scandaglio_app/l10n/generated/app_localizations.dart';
import 'package:scandaglio_app/shared/widgets/language_flag.dart';
import 'package:scandaglio_app/shared/widgets/scandaglio_logo.dart';

/// Navigation item metadata shared between desktop sidebar and phone bar.
final class NavDestination {
  const NavDestination({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    this.shortLabel,
    this.count,
    this.sectionHeader,
    this.dividerBefore = false,
    this.hasBadge = false,
    this.badgeSemanticLabel,
  });

  final String label;
  final String? shortLabel;
  final IconData icon;
  final IconData selectedIcon;
  final int? count;
  final String? sectionHeader;
  final bool dividerBefore;
  final bool hasBadge;
  final String? badgeSemanticLabel;

  /// Concise single-line label for tight phone bottom navigation tabs.
  String get compactLabel => shortLabel ?? label;
}

/// Sleek desktop/tablet sidebar with brand header, live entity counts, and
/// 1-click flag language switcher + square-focus Light/Dark theme toggle.
class DesktopSidebar extends ConsumerWidget {
  const DesktopSidebar({
    required this.extended,
    required this.workspaceName,
    required this.destinations,
    required this.selectedIndex,
    required this.onSelect,
    this.availableUpdateTag,
    this.onTapUpdate,
    this.onDismissUpdate,
    super.key,
  });

  final bool extended;
  final String? workspaceName;
  final List<NavDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final String? availableUpdateTag;
  final VoidCallback? onTapUpdate;
  final VoidCallback? onDismissUpdate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!; // App always installs l10n.
    final p = AppPalette.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeLang = Localizations.localeOf(context).languageCode;

    return Container(
      width: extended ? 244 : 76,
      decoration: BoxDecoration(
        color: p.sidebar,
        border: BorderDirectional(end: BorderSide(color: p.border)),
      ),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildBrand(context, l10n, p),
            const SizedBox(height: 8),
            Expanded(
              child: ListView(
                padding: const EdgeInsetsDirectional.symmetric(horizontal: 10),
                children: [
                  for (var i = 0; i < destinations.length; i++) ...[
                    if (destinations[i].dividerBefore)
                      Padding(
                        padding: const EdgeInsetsDirectional.symmetric(
                          vertical: 10,
                          horizontal: 6,
                        ),
                        child: Divider(color: p.border),
                      ),
                    if (extended && destinations[i].sectionHeader != null)
                      Padding(
                        padding: const EdgeInsetsDirectional.fromSTEB(
                          10,
                          10,
                          8,
                          4,
                        ),
                        child: Text(
                          destinations[i].sectionHeader!.toUpperCase(),
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.7,
                            color: p.inkMuted,
                          ),
                        ),
                      ),
                    _SidebarItem(
                      destination: destinations[i],
                      selected: i == selectedIndex,
                      extended: extended,
                      onTap: () => onSelect(i),
                    ),
                  ],
                ],
              ),
            ),
            if (extended && availableUpdateTag != null)
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(10, 0, 10, 8),
                child: _DiscreetUpdatePill(
                  label: l10n.updateSidebarPill(availableUpdateTag!),
                  dismissTooltip: l10n.updateDismissTooltip,
                  onTap: onTapUpdate,
                  onDismiss: onDismissUpdate,
                ),
              ),
            Divider(color: p.border),
            Padding(
              padding: const EdgeInsetsDirectional.all(10),
              child: _SidebarControls(
                extended: extended,
                isDark: isDark,
                activeLang: activeLang,
                onToggleTheme: () => ref
                    .read(appPreferencesProvider.notifier)
                    .setThemeMode(isDark ? ThemeMode.light : ThemeMode.dark),
                onSelectLanguage: (code) => ref
                    .read(appPreferencesProvider.notifier)
                    .setLocale(Locale(code)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBrand(
    BuildContext context,
    AppLocalizations l10n,
    AppPalette p,
  ) => Padding(
    padding: EdgeInsetsDirectional.fromSTEB(
      extended ? 16 : 18,
      18,
      16,
      10,
    ),
    child: Row(
      children: [
        const ScandaglioLogo(),
        if (extended) ...[
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.appTitle,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.4,
                  ),
                ),
                if (workspaceName != null && workspaceName!.isNotEmpty)
                  Text(
                    workspaceName!, // Checked non-null above.
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
              ],
            ),
          ),
        ],
      ],
    ),
  );
}

class _SidebarItem extends StatelessWidget {
  const _SidebarItem({
    required this.destination,
    required this.selected,
    required this.extended,
    required this.onTap,
  });

  final NavDestination destination;
  final bool selected;
  final bool extended;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final fg = selected ? p.accent : p.inkMuted;
    final tile = Material(
      color: selected ? p.accentSoft : Colors.transparent,
      borderRadius: BorderRadius.circular(10),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          constraints: const BoxConstraints(minHeight: 46),
          padding: EdgeInsetsDirectional.symmetric(
            horizontal: extended ? 12 : 0,
            vertical: 10,
          ),
          child: Row(
            mainAxisAlignment: extended
                ? MainAxisAlignment.start
                : MainAxisAlignment.center,
            children: [
              _BadgedNavIcon(
                icon: selected ? destination.selectedIcon : destination.icon,
                color: fg,
                showBadge: destination.hasBadge && !extended,
                ringColor: selected ? p.accentSoft : p.sidebar,
              ),
              if (extended) ...[
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    destination.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                      color: selected ? p.accent : p.ink,
                    ),
                  ),
                ),
                if (destination.hasBadge)
                  Container(
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: p.accent,
                      shape: BoxShape.circle,
                    ),
                  )
                else if (destination.count != null)
                  Container(
                    padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: 7,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: selected
                          ? p.accent.withValues(alpha: 0.14)
                          : p.surface.withValues(alpha: 0.8),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '${destination.count}',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: selected ? p.accent : p.inkMuted,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
    );

    final tooltipText = destination.badgeSemanticLabel != null
        ? '${destination.label} · ${destination.badgeSemanticLabel}'
        : destination.label;

    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(vertical: 2),
      child: extended ? tile : Tooltip(message: tooltipText, child: tile),
    );
  }
}

class _BadgedNavIcon extends StatelessWidget {
  const _BadgedNavIcon({
    required this.icon,
    required this.color,
    required this.showBadge,
    required this.ringColor,
  });

  final IconData icon;
  final Color color;
  final bool showBadge;
  final Color ringColor;

  @override
  Widget build(BuildContext context) {
    final glyph = Icon(icon, size: 19, color: color);
    if (!showBadge) return glyph;
    final p = AppPalette.of(context);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        glyph,
        PositionedDirectional(
          top: -3,
          end: -3,
          child: Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: p.accent,
              shape: BoxShape.circle,
              border: Border.all(color: ringColor, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }
}

/// Quiet, single-line update chip placed unobtrusively at the bottom of the
/// extended desktop sidebar (US-906).
class _DiscreetUpdatePill extends StatelessWidget {
  const _DiscreetUpdatePill({
    required this.label,
    required this.dismissTooltip,
    required this.onTap,
    required this.onDismiss,
  });

  final String label;
  final String dismissTooltip;
  final VoidCallback? onTap;
  final VoidCallback? onDismiss;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Material(
      color: p.accentSoft,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: p.accent.withValues(alpha: 0.25)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(10, 9, 4, 9),
                child: Row(
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: p.accent,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: p.accent,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Tooltip(
            message: dismissTooltip,
            child: InkWell(
              onTap: onDismiss,
              child: Padding(
                padding: const EdgeInsetsDirectional.all(8),
                child: Icon(Icons.close_rounded, size: 15, color: p.inkMuted),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SidebarControls extends StatelessWidget {
  const _SidebarControls({
    required this.extended,
    required this.isDark,
    required this.activeLang,
    required this.onToggleTheme,
    required this.onSelectLanguage,
  });

  final bool extended;
  final bool isDark;
  final String activeLang;
  final VoidCallback onToggleTheme;
  final ValueChanged<String> onSelectLanguage;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!; // App always installs l10n.
    final p = AppPalette.of(context);

    final themeButton = _SquareFooterButton(
      tooltip: l10n.themeToggleTooltip,
      onTap: onToggleTheme,
      child: Icon(
        isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
        color: p.ink,
        size: 19,
      ),
    );

    if (!extended) {
      final nextCode = activeLang == 'it' ? 'en' : 'it';
      return Column(
        children: [
          themeButton,
          const SizedBox(height: 8),
          _SquareFooterButton(
            tooltip: l10n.languageSwitchTooltip,
            onTap: () => onSelectLanguage(nextCode),
            child: LanguageFlag(languageCode: activeLang),
          ),
        ],
      );
    }

    return Row(
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsetsDirectional.all(3),
            decoration: BoxDecoration(
              color: p.surface,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: p.border),
            ),
            child: Row(
              children: [
                _FlagTogglePill(
                  languageCode: 'en',
                  tooltip: l10n.languageEnglish,
                  selected: activeLang != 'it',
                  onTap: () => onSelectLanguage('en'),
                ),
                _FlagTogglePill(
                  languageCode: 'it',
                  tooltip: l10n.languageItalian,
                  selected: activeLang == 'it',
                  onTap: () => onSelectLanguage('it'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        themeButton,
      ],
    );
  }
}

/// Square rounded footer button whose hover, focus, and ripple states match
/// the exact 10px rounded-square silhouette (never a circular ring).
class _SquareFooterButton extends StatelessWidget {
  const _SquareFooterButton({
    required this.tooltip,
    required this.onTap,
    required this.child,
  });

  final String tooltip;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        label: tooltip,
        child: Material(
          color: p.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
            side: BorderSide(color: p.border),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(10),
            child: SizedBox(
              width: 48,
              height: 48,
              child: Center(child: child),
            ),
          ),
        ),
      ),
    );
  }
}

class _FlagTogglePill extends StatelessWidget {
  const _FlagTogglePill({
    required this.languageCode,
    required this.tooltip,
    required this.selected,
    required this.onTap,
  });

  final String languageCode;
  final String tooltip;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Expanded(
      child: Tooltip(
        message: tooltip,
        child: Semantics(
          button: true,
          selected: selected,
          label: tooltip,
          child: Material(
            color: selected ? p.accentSoft : Colors.transparent,
            borderRadius: BorderRadius.circular(7),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(7),
              child: Container(
                height: 40,
                alignment: AlignmentDirectional.center,
                child: Opacity(
                  opacity: selected ? 1.0 : 0.55,
                  child: LanguageFlag(languageCode: languageCode),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
