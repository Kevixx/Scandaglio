import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scandaglio_app/app/app_preferences.dart';
import 'package:scandaglio_app/app/app_router.dart';
import 'package:scandaglio_app/app/app_theme.dart';
import 'package:scandaglio_app/features/sync/providers.dart';
import 'package:scandaglio_app/features/updates/providers.dart';
import 'package:scandaglio_app/l10n/generated/app_localizations.dart';

/// Root Flutter widget configuring localization (EN/IT), Light/Dark themes,
/// cloud sync lifecycle hooks, and routing.
class ScandaglioApp extends ConsumerStatefulWidget {
  const ScandaglioApp({this.initialLocation = '/recipes', super.key});

  final String initialLocation;

  @override
  ConsumerState<ScandaglioApp> createState() => _ScandaglioAppState();
}

class _ScandaglioAppState extends ConsumerState<ScandaglioApp> {
  late final GoRouter _router = createAppRouter(
    initialLocation: widget.initialLocation,
  );
  late final AppLifecycleListener _lifecycleListener;

  @override
  void initState() {
    super.initState();
    // Eagerly bootstrap cloud sync and silent background update check so both
    // run cleanly on app startup without blocking the UI.
    ref
      ..read(cloudSyncProvider)
      ..read(appUpdateProvider);
    _lifecycleListener = AppLifecycleListener(
      onResume: () {
        unawaited(ref.read(cloudSyncProvider.notifier).syncNow());
        unawaited(ref.read(appUpdateProvider.notifier).checkIfStale());
      },
    );
  }

  @override
  void dispose() {
    _lifecycleListener.dispose();
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final prefs = ref.watch(appPreferencesProvider);
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (context) =>
          AppLocalizations.of(context)!.appTitle, // Always installed below.
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: prefs.themeMode,
      locale: prefs.locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: _router,
      builder: (context, child) {
        final media = MediaQuery.of(context);
        final effectiveScale =
            (media.textScaler.scale(1) * prefs.textScaleFactor).clamp(
              0.85,
              2.2,
            );
        return MediaQuery(
          data: media.copyWith(textScaler: TextScaler.linear(effectiveScale)),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
  }
}
