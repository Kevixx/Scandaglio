import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scandaglio_app/app/app_router.dart';
import 'package:scandaglio_app/app/app_theme.dart';
import 'package:scandaglio_app/l10n/generated/app_localizations.dart';

/// Root Flutter widget configuring localization, theming, and routing.
class ScandaglioApp extends StatefulWidget {
  const ScandaglioApp({this.initialLocation = '/recipes', super.key});

  final String initialLocation;

  @override
  State<ScandaglioApp> createState() => _ScandaglioAppState();
}

class _ScandaglioAppState extends State<ScandaglioApp> {
  late final GoRouter _router = createAppRouter(
    initialLocation: widget.initialLocation,
  );

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp.router(
    onGenerateTitle: (context) =>
        AppLocalizations.of(context)!.appTitle, // Always installed below.
    theme: AppTheme.light(),
    darkTheme: AppTheme.dark(),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    routerConfig: _router,
  );
}
