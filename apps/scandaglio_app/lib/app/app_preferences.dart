import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Per-device UI preferences (theme mode and language), persisted locally
/// without mixing device settings into synced restaurant business data.
@immutable
final class AppPreferences {
  const AppPreferences({
    this.themeMode = ThemeMode.system,
    this.locale,
  });

  factory AppPreferences.fromJson(Map<String, Object?> json) {
    final modeName = json['themeMode'] as String?;
    final mode =
        ThemeMode.values.where((m) => m.name == modeName).firstOrNull ??
        ThemeMode.system;
    final code = json['localeCode'] as String?;
    final locale = switch (code) {
      'en' => const Locale('en'),
      'it' => const Locale('it'),
      _ => null,
    };
    return AppPreferences(themeMode: mode, locale: locale);
  }

  final ThemeMode themeMode;

  /// Explicit locale (`en` or `it`), or `null` to follow the OS locale.
  final Locale? locale;

  AppPreferences copyWith({
    ThemeMode? themeMode,
    Locale? locale,
    bool clearLocale = false,
  }) => AppPreferences(
    themeMode: themeMode ?? this.themeMode,
    locale: clearLocale ? null : (locale ?? this.locale),
  );

  Map<String, Object?> toJson() => {
    'themeMode': themeMode.name,
    'localeCode': locale?.languageCode,
  };

  @override
  bool operator ==(Object other) =>
      other is AppPreferences &&
      other.themeMode == themeMode &&
      other.locale == locale;

  @override
  int get hashCode => Object.hash(themeMode, locale);
}

/// Persistence port for [AppPreferences].
abstract interface class AppPreferencesStore {
  Future<AppPreferences> load();
  Future<void> save(AppPreferences preferences);
}

/// JSON file store backed by `dart:io` (zero extra plugin dependencies).
final class FilePreferencesStore implements AppPreferencesStore {
  const FilePreferencesStore(this._file);

  final File _file;

  @override
  Future<AppPreferences> load() async {
    if (!_file.existsSync()) return const AppPreferences();
    try {
      final decoded = jsonDecode(await _file.readAsString());
      if (decoded is Map<String, Object?>) {
        return AppPreferences.fromJson(decoded);
      }
    } on Object {
      // Ignore malformed local preferences and fall back to defaults.
    }
    return const AppPreferences();
  }

  @override
  Future<void> save(AppPreferences preferences) async {
    await _file.writeAsString(jsonEncode(preferences.toJson()));
  }
}

/// In-memory store for tests.
final class InMemoryPreferencesStore implements AppPreferencesStore {
  InMemoryPreferencesStore([this._current = const AppPreferences()]);

  AppPreferences _current;

  @override
  Future<AppPreferences> load() async => _current;

  @override
  Future<void> save(AppPreferences preferences) async {
    _current = preferences;
  }
}

/// Riverpod notifier controlling theme mode and language at runtime.
final class AppPreferencesNotifier extends Notifier<AppPreferences> {
  @override
  AppPreferences build() => ref.watch(initialPreferencesProvider);

  Future<void> setThemeMode(ThemeMode mode) async {
    final next = state.copyWith(themeMode: mode);
    state = next;
    await ref.read(preferencesStoreProvider).save(next);
  }

  Future<void> setLocale(Locale? locale) async {
    final next = locale == null
        ? state.copyWith(clearLocale: true)
        : state.copyWith(locale: locale);
    state = next;
    await ref.read(preferencesStoreProvider).save(next);
  }
}

final initialPreferencesProvider = Provider<AppPreferences>(
  (ref) => const AppPreferences(),
);

final preferencesStoreProvider = Provider<AppPreferencesStore>(
  (ref) => InMemoryPreferencesStore(),
);

final appPreferencesProvider =
    NotifierProvider<AppPreferencesNotifier, AppPreferences>(
      AppPreferencesNotifier.new,
    );
