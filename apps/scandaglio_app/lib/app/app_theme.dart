import 'package:material_ui/material_ui.dart';
import 'package:scandaglio_app/app/app_palette.dart';

/// Crisp, serious Material 3 theme (Light + Dark) built on bundled IBM Plex
/// Sans for UI copy/headings and STIX Two Text for mathematical equations.
final class AppTheme {
  const AppTheme._();

  static const String uiFont = 'IBMPlexSans';
  static const String displayFont = 'IBMPlexSans';
  static const String mathFont = 'STIXTwoText';
  static const String monoFont = 'JetBrainsMono';

  static ThemeData light() => _build(Brightness.light, AppPalette.light);

  static ThemeData dark() => _build(Brightness.dark, AppPalette.dark);

  static ThemeData _build(Brightness brightness, AppPalette p) {
    final isDark = brightness == Brightness.dark;
    final scheme = ColorScheme(
      brightness: brightness,
      primary: p.accent,
      onPrimary: Colors.white,
      primaryContainer: p.accentSoft,
      onPrimaryContainer: p.accent,
      secondary: p.positive,
      onSecondary: Colors.white,
      secondaryContainer: p.surfaceSubtle,
      onSecondaryContainer: p.ink,
      tertiary: p.warning,
      onTertiary: Colors.white,
      tertiaryContainer: p.warningSoft,
      onTertiaryContainer: p.warning,
      error: p.danger,
      onError: Colors.white,
      errorContainer: p.dangerSoft,
      onErrorContainer: p.danger,
      surface: p.surface,
      onSurface: p.ink,
      onSurfaceVariant: p.inkMuted,
      outline: p.border,
      outlineVariant: p.border,
      surfaceContainerLowest: p.surface,
      surfaceContainerLow: p.surfaceSubtle,
      surfaceContainer: p.surfaceSubtle,
      surfaceContainerHigh: p.sidebar,
      surfaceContainerHighest: p.border,
    );

    final textTheme = _textTheme(p);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      fontFamily: uiFont,
      textTheme: textTheme,
      scaffoldBackgroundColor: p.canvas,
      extensions: [p],
      appBarTheme: AppBarTheme(
        backgroundColor: p.canvas,
        foregroundColor: p.ink,
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: textTheme.headlineSmall,
      ),
      dividerTheme: DividerThemeData(color: p.border, thickness: 1, space: 1),
      cardTheme: CardThemeData(
        elevation: 0,
        color: p.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: p.border),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: p.surface,
        surfaceTintColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: p.border),
        ),
        titleTextStyle: textTheme.titleLarge,
      ),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: p.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: p.border),
        ),
      ),
      menuTheme: MenuThemeData(
        style: MenuStyle(
          backgroundColor: WidgetStatePropertyAll(p.surface),
          surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
          elevation: const WidgetStatePropertyAll(6),
          padding: const WidgetStatePropertyAll(
            EdgeInsetsDirectional.symmetric(vertical: 6, horizontal: 6),
          ),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: p.border),
            ),
          ),
        ),
      ),
      menuButtonTheme: MenuButtonThemeData(
        style: ButtonStyle(
          foregroundColor: WidgetStatePropertyAll(p.ink),
          overlayColor: WidgetStatePropertyAll(p.surfaceSubtle),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
          padding: const WidgetStatePropertyAll(
            EdgeInsetsDirectional.symmetric(horizontal: 12, vertical: 10),
          ),
          textStyle: const WidgetStatePropertyAll(
            TextStyle(
              fontFamily: uiFont,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: p.surfaceSubtle,
        labelStyle: TextStyle(color: p.inkMuted, fontWeight: FontWeight.w500),
        helperStyle: TextStyle(color: p.inkMuted, fontSize: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: p.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: p.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: p.accent, width: 1.5),
        ),
        contentPadding: const EdgeInsetsDirectional.symmetric(
          horizontal: 14,
          vertical: 13,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 48),
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: 18,
            vertical: 12,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          textStyle: const TextStyle(
            fontFamily: uiFont,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 48),
          foregroundColor: p.ink,
          side: BorderSide(color: p.border),
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: 16,
            vertical: 12,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          textStyle: const TextStyle(
            fontFamily: uiFont,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(48, 48),
          foregroundColor: p.accent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          textStyle: const TextStyle(
            fontFamily: uiFont,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size(48, 48),
          foregroundColor: p.inkMuted,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? p.accentSoft
                : p.surfaceSubtle,
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
            (states) =>
                states.contains(WidgetState.selected) ? p.accent : p.ink,
          ),
          side: WidgetStatePropertyAll(BorderSide(color: p.border)),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
          textStyle: const WidgetStatePropertyAll(
            TextStyle(
              fontFamily: uiFont,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: p.surfaceSubtle,
        selectedColor: p.accentSoft,
        side: BorderSide(color: p.border),
        labelStyle: TextStyle(
          fontFamily: uiFont,
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          color: p.ink,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: p.surface,
        indicatorColor: p.accentSoft,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            fontFamily: uiFont,
            fontSize: 12,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w600
                : FontWeight.w500,
            color: states.contains(WidgetState.selected)
                ? p.accent
                : p.inkMuted,
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isDark ? p.surfaceSubtle : p.ink,
        contentTextStyle: TextStyle(
          fontFamily: uiFont,
          color: isDark ? p.ink : Colors.white,
          fontWeight: FontWeight.w500,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: p.accent,
        unselectedLabelColor: p.inkMuted,
        indicatorColor: p.accent,
        dividerColor: p.border,
        labelStyle: const TextStyle(
          fontFamily: uiFont,
          fontWeight: FontWeight.w600,
          fontSize: 13.5,
        ),
        unselectedLabelStyle: const TextStyle(
          fontFamily: uiFont,
          fontWeight: FontWeight.w500,
          fontSize: 13.5,
        ),
      ),
    );
  }

  static TextTheme _textTheme(AppPalette p) => TextTheme(
    displaySmall: TextStyle(
      fontFamily: uiFont,
      fontSize: 27,
      fontWeight: FontWeight.w600,
      letterSpacing: -0.2,
      color: p.ink,
    ),
    headlineMedium: TextStyle(
      fontFamily: uiFont,
      fontSize: 22,
      fontWeight: FontWeight.w600,
      letterSpacing: -0.15,
      color: p.ink,
    ),
    headlineSmall: TextStyle(
      fontFamily: uiFont,
      fontSize: 19,
      fontWeight: FontWeight.w600,
      letterSpacing: -0.1,
      color: p.ink,
    ),
    titleLarge: TextStyle(
      fontFamily: uiFont,
      fontSize: 17,
      fontWeight: FontWeight.w600,
      color: p.ink,
    ),
    titleMedium: TextStyle(
      fontFamily: uiFont,
      fontSize: 15,
      fontWeight: FontWeight.w600,
      color: p.ink,
    ),
    titleSmall: TextStyle(
      fontFamily: uiFont,
      fontSize: 13.5,
      fontWeight: FontWeight.w600,
      color: p.ink,
    ),
    bodyLarge: TextStyle(
      fontFamily: uiFont,
      fontSize: 14.5,
      height: 1.45,
      color: p.ink,
    ),
    bodyMedium: TextStyle(
      fontFamily: uiFont,
      fontSize: 13.5,
      height: 1.45,
      color: p.ink,
    ),
    bodySmall: TextStyle(
      fontFamily: uiFont,
      fontSize: 12,
      height: 1.4,
      color: p.inkMuted,
    ),
    labelLarge: TextStyle(
      fontFamily: uiFont,
      fontSize: 13,
      fontWeight: FontWeight.w600,
      color: p.ink,
    ),
    labelMedium: TextStyle(
      fontFamily: uiFont,
      fontSize: 12,
      fontWeight: FontWeight.w600,
      color: p.inkMuted,
    ),
    labelSmall: TextStyle(
      fontFamily: uiFont,
      fontSize: 11,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.15,
      color: p.inkMuted,
    ),
  );
}
