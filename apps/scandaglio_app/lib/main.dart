import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:scandaglio_app/app/app_preferences.dart';
import 'package:scandaglio_app/app/providers.dart';
import 'package:scandaglio_app/app/scandaglio_app.dart';
import 'package:scandaglio_data/scandaglio_data.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final dir = await getApplicationSupportDirectory();
  final dbFile = File(p.join(dir.path, 'scandaglio.sqlite'));
  final prefsStore = FilePreferencesStore(
    File(p.join(dir.path, 'scandaglio_prefs.json')),
  );
  final initialPrefs = await prefsStore.load();
  final database = ScandaglioDatabase(
    NativeDatabase.createInBackground(dbFile),
  );

  runApp(
    ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(database),
        preferencesStoreProvider.overrideWithValue(prefsStore),
        initialPreferencesProvider.overrideWithValue(initialPrefs),
      ],
      child: const ScandaglioApp(),
    ),
  );
}
