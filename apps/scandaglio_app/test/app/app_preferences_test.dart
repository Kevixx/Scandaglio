import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scandaglio_app/app/app_palette.dart';
import 'package:scandaglio_app/app/app_preferences.dart';

void main() {
  group('AppPreferences & FilePreferencesStore', () {
    test(
      'persists theme mode and locale to JSON and recovers defaults',
      () async {
        final dir = await Directory.systemTemp.createTemp('scandaglio_prefs_');
        addTearDown(() => dir.delete(recursive: true));

        final file = File('${dir.path}/prefs.json');
        final store = FilePreferencesStore(file);
        expect(await store.load(), const AppPreferences());

        const saved = AppPreferences(
          themeMode: ThemeMode.dark,
          locale: Locale('it'),
          textScaleFactor: 1.35,
          dismissedUpdateTag: 'v0.3.0',
        );
        await store.save(saved);
        final loaded = await store.load();
        expect(loaded, saved);
        expect(loaded.hashCode, saved.hashCode);
        expect(loaded.copyWith(clearLocale: true).locale, isNull);
        expect(
          loaded.copyWith(clearDismissedUpdateTag: true).dismissedUpdateTag,
          isNull,
        );
        expect(
          loaded.copyWith(textScaleFactor: 5).textScaleFactor,
          AppPreferences.maxTextScale,
        );
        expect(
          loaded.copyWith(textScaleFactor: 0.2).textScaleFactor,
          AppPreferences.minTextScale,
        );

        // Corrupted file falls back safely to defaults.
        await file.writeAsString('{bad json');
        expect(await store.load(), const AppPreferences());
      },
    );

    test('AppPalette supports copyWith and lerp between light and dark', () {
      const light = AppPalette.light;
      const dark = AppPalette.dark;
      expect(light.copyWith(accent: dark.accent).accent, dark.accent);
      expect(light.lerp(null, 0.5), light);
      expect(light.lerp(dark, 1).canvas, dark.canvas);
    });
  });
}
