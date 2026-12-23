import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scandaglio_app/app/app_preferences.dart';
import 'package:scandaglio_app/app/app_router.dart';
import 'package:scandaglio_app/app/app_theme.dart';
import 'package:scandaglio_app/l10n/generated/app_localizations.dart';

/// Root Flutter widget configuring localization (EN/IT), Light/Dark themes,
/// and routing.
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

  @override
  void dispose() {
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
    );
  }
}
