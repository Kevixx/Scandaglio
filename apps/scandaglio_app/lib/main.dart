import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:scandaglio_app/app/app_preferences.dart';
import 'package:scandaglio_app/app/providers.dart';
import 'package:scandaglio_app/app/scandaglio_app.dart';
import 'package:scandaglio_app/features/ai/providers.dart';
import 'package:scandaglio_app/features/sync/providers.dart';
import 'package:scandaglio_data/scandaglio_data.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final baseDir = await getApplicationSupportDirectory();
  final envSyncConfig = SyncConfig.fromEnvironment();
  // Isolate local/offline test databases from production data so testing
  // locally never mixes recipes or auth sessions with production Supabase.
  final dir = envSyncConfig.environment == SyncEnvironment.prod
      ? baseDir
      : (Directory(
          p.join(baseDir.path, 'env_${envSyncConfig.environment.name}'),
        )..createSync(recursive: true));

  final dbFile = File(p.join(dir.path, 'scandaglio.sqlite'));
  final prefsStore = FilePreferencesStore(
    File(p.join(baseDir.path, 'scandaglio_prefs.json')),
  );
  final syncConfigStore = FileSyncConfigStore(
    File(p.join(dir.path, 'scandaglio_sync_config.json')),
  );
  final authSessionStore = FileAuthSessionStore(
    File(p.join(dir.path, 'scandaglio_auth.json')),
  );
  final aiConfigStore = FileAiEndpointConfigStore(
    File(p.join(baseDir.path, 'scandaglio_ai_config.json')),
  );
  final initialSyncConfig = envSyncConfig.isOfflineOnly
      ? envSyncConfig
      : envSyncConfig.isConfigured
      ? envSyncConfig
      : (await syncConfigStore.load() ?? SyncConfig.empty);
  // Always use the app-configured Cloud AI endpoint (Featherless via Supabase
  // Edge Function by default); end users never need to manage AI API keys.
  final initialAiConfig = AiEndpointConfig.fromEnvironment(
    syncConfig: initialSyncConfig,
  );
  final initialPrefs = await prefsStore.load();
  final database = ScandaglioDatabase(
    NativeDatabase.createInBackground(dbFile),
  );

  runApp(
    ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(database),
        syncDatabaseProvider.overrideWithValue(database),
        preferencesStoreProvider.overrideWithValue(prefsStore),
        initialPreferencesProvider.overrideWithValue(initialPrefs),
        syncConfigStoreProvider.overrideWithValue(syncConfigStore),
        authSessionStoreProvider.overrideWithValue(authSessionStore),
        initialSyncConfigProvider.overrideWithValue(initialSyncConfig),
        aiConfigStoreProvider.overrideWithValue(aiConfigStore),
        initialAiConfigProvider.overrideWithValue(initialAiConfig),
      ],
      child: const ScandaglioApp(),
    ),
  );
}
