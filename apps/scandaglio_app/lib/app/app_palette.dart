import 'package:material_ui/material_ui.dart';

/// Semantic color tokens for Scandaglio's Light and Dark themes.
@immutable
final class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.canvas,
    required this.sidebar,
    required this.surface,
    required this.surfaceSubtle,
    required this.border,
    required this.ink,
    required this.inkMuted,
    required this.accent,
    required this.accentSoft,
    required this.positive,
    required this.positiveSoft,
    required this.warning,
    required this.warningSoft,
    required this.danger,
    required this.dangerSoft,
  });

  final Color canvas;
  final Color sidebar;
  final Color surface;
  final Color surfaceSubtle;
  final Color border;
  final Color ink;
  final Color inkMuted;
  final Color accent;
  final Color accentSoft;
  final Color positive;
  final Color positiveSoft;
  final Color warning;
  final Color warningSoft;
  final Color danger;
  final Color dangerSoft;

  static const AppPalette light = AppPalette(
    canvas: Color(0xFFF7F5F0),
    sidebar: Color(0xFFEEEAE2),
    surface: Color(0xFFFFFFFF),
    surfaceSubtle: Color(0xFFF3F0E9),
    border: Color(0xFFE3DED5),
    ink: Color(0xFF1A1917),
    inkMuted: Color(0xFF66615A),
    accent: Color(0xFFC4532D),
    accentSoft: Color(0xFFFBECE6),
    positive: Color(0xFF1E7A4A),
    positiveSoft: Color(0xFFE7F5ED),
    warning: Color(0xFFB45309),
    warningSoft: Color(0xFFFEF3C7),
    danger: Color(0xFFC43235),
    dangerSoft: Color(0xFFFDECEC),
  );

  /// Warm espresso-charcoal dark palette — the true dark twin of [light]
  /// without cold blue tints or harsh neon accents.
  static const AppPalette dark = AppPalette(
    canvas: Color(0xFF121110),
    sidebar: Color(0xFF171614),
    surface: Color(0xFF1D1B19),
    surfaceSubtle: Color(0xFF252320),
    border: Color(0xFF33302B),
    ink: Color(0xFFEDEAE3),
    inkMuted: Color(0xFFA09A90),
    accent: Color(0xFFD96B43),
    accentSoft: Color(0xFF2E1E18),
    positive: Color(0xFF4CA877),
    positiveSoft: Color(0xFF16271F),
    warning: Color(0xFFD99B38),
    warningSoft: Color(0xFF2B2214),
    danger: Color(0xFFDF6365),
    dangerSoft: Color(0xFF2D191A),
  );

  /// Convenience accessor from any [BuildContext].
  static AppPalette of(BuildContext context) =>
      Theme.of(context).extension<AppPalette>() ?? light;

  @override
  AppPalette copyWith({
    Color? canvas,
    Color? sidebar,
    Color? surface,
    Color? surfaceSubtle,
    Color? border,
    Color? ink,
    Color? inkMuted,
    Color? accent,
    Color? accentSoft,
    Color? positive,
    Color? positiveSoft,
    Color? warning,
    Color? warningSoft,
    Color? danger,
    Color? dangerSoft,
  }) => AppPalette(
    canvas: canvas ?? this.canvas,
    sidebar: sidebar ?? this.sidebar,
    surface: surface ?? this.surface,
    surfaceSubtle: surfaceSubtle ?? this.surfaceSubtle,
    border: border ?? this.border,
    ink: ink ?? this.ink,
    inkMuted: inkMuted ?? this.inkMuted,
    accent: accent ?? this.accent,
    accentSoft: accentSoft ?? this.accentSoft,
    positive: positive ?? this.positive,
    positiveSoft: positiveSoft ?? this.positiveSoft,
    warning: warning ?? this.warning,
    warningSoft: warningSoft ?? this.warningSoft,
    danger: danger ?? this.danger,
    dangerSoft: dangerSoft ?? this.dangerSoft,
  );

  @override
  AppPalette lerp(AppPalette? other, double t) {
    if (other == null) return this;
    return AppPalette(
      canvas: Color.lerp(canvas, other.canvas, t) ?? canvas,
      sidebar: Color.lerp(sidebar, other.sidebar, t) ?? sidebar,
      surface: Color.lerp(surface, other.surface, t) ?? surface,
      surfaceSubtle:
          Color.lerp(surfaceSubtle, other.surfaceSubtle, t) ?? surfaceSubtle,
      border: Color.lerp(border, other.border, t) ?? border,
      ink: Color.lerp(ink, other.ink, t) ?? ink,
      inkMuted: Color.lerp(inkMuted, other.inkMuted, t) ?? inkMuted,
      accent: Color.lerp(accent, other.accent, t) ?? accent,
      accentSoft: Color.lerp(accentSoft, other.accentSoft, t) ?? accentSoft,
      positive: Color.lerp(positive, other.positive, t) ?? positive,
      positiveSoft:
          Color.lerp(positiveSoft, other.positiveSoft, t) ?? positiveSoft,
      warning: Color.lerp(warning, other.warning, t) ?? warning,
      warningSoft: Color.lerp(warningSoft, other.warningSoft, t) ?? warningSoft,
      danger: Color.lerp(danger, other.danger, t) ?? danger,
      dangerSoft: Color.lerp(dangerSoft, other.dangerSoft, t) ?? dangerSoft,
    );
  }
}
