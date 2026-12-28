import 'dart:convert';
import 'dart:io';

import 'package:meta/meta.dart';

/// Target database environment selected via `SCANDAGLIO_ENV` in `.env` or
/// `--dart-define`.
enum SyncEnvironment {
  /// Live production Supabase project (stores SQLite in default app dir).
  prod,

  /// Local test environment (isolated `env_local/` SQLite dir + optional
  /// local Supabase CLI instance at `SUPABASE_LOCAL_URL`).
  local,

  /// Strictly offline local SQLite sandbox (`env_offline/` dir, cloud disabled).
  offline,
}

/// Supabase connection settings supplied via `.env` / `--dart-define-from-file`
/// or optional per-device Settings configuration.
@immutable
final class SyncConfig {
  /// Creates a [SyncConfig] with trimmed [url] and [publishableKey].
  const SyncConfig({
    required this.url,
    required this.publishableKey,
    this.environment = SyncEnvironment.prod,
    this.emailRedirectUrl = defaultEmailRedirectUrl,
  });

  /// Reads compile-time `--dart-define` / `.env` values.
  ///
  /// Supports both single-target CI defines (`SUPABASE_URL`,
  /// `SUPABASE_PUBLISHABLE_KEY`) and multi-target `.env` switching via
  /// `SCANDAGLIO_ENV` (`prod` | `local` | `offline`) alongside
  /// `SUPABASE_PROD_*` and `SUPABASE_LOCAL_*` variables.
  factory SyncConfig.fromEnvironment() {
    const rawEnv = String.fromEnvironment(
      'SCANDAGLIO_ENV',
      defaultValue: 'prod',
    );
    const directUrl = String.fromEnvironment('SUPABASE_URL');
    const directKey = String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');
    const legacyKey = String.fromEnvironment('SUPABASE_ANON_KEY');
    const prodUrl = String.fromEnvironment('SUPABASE_PROD_URL');
    const prodKey = String.fromEnvironment('SUPABASE_PROD_PUBLISHABLE_KEY');
    const localUrl = String.fromEnvironment('SUPABASE_LOCAL_URL');
    const localKey = String.fromEnvironment('SUPABASE_LOCAL_PUBLISHABLE_KEY');
    const authRedirectUrl = String.fromEnvironment('AUTH_REDIRECT_URL');

    return SyncConfig.resolve(
      rawEnvironment: rawEnv,
      directUrl: directUrl,
      directKey: directKey.isNotEmpty ? directKey : legacyKey,
      prodUrl: prodUrl,
      prodKey: prodKey,
      localUrl: localUrl,
      localKey: localKey,
      emailRedirectUrl: authRedirectUrl,
    );
  }

  /// Resolves the active [SyncConfig] for [rawEnvironment] from explicit and
  /// per-environment URL/key pairs.
  factory SyncConfig.resolve({
    required String rawEnvironment,
    String? directUrl,
    String? directKey,
    String? prodUrl,
    String? prodKey,
    String? localUrl,
    String? localKey,
    String? emailRedirectUrl,
  }) {
    final env = parseEnvironment(rawEnvironment);
    final dUrl = (directUrl ?? '').trim();
    final dKey = (directKey ?? '').trim();
    final pUrl = (prodUrl ?? '').trim();
    final pKey = (prodKey ?? '').trim();
    final lUrl = (localUrl ?? '').trim();
    final lKey = (localKey ?? '').trim();
    final rawRedirect = (emailRedirectUrl ?? '').trim();
    final redirect = rawRedirect.isNotEmpty
        ? rawRedirect
        : defaultEmailRedirectUrl;

    switch (env) {
      case SyncEnvironment.offline:
        return const SyncConfig(
          url: '',
          publishableKey: '',
          environment: SyncEnvironment.offline,
          emailRedirectUrl: null,
        );
      case SyncEnvironment.local:
        return SyncConfig(
          url: lUrl.isNotEmpty ? lUrl : dUrl,
          publishableKey: lKey.isNotEmpty ? lKey : dKey,
          environment: SyncEnvironment.local,
          emailRedirectUrl: redirect,
        );
      case SyncEnvironment.prod:
        return SyncConfig(
          url: dUrl.isNotEmpty ? dUrl : pUrl,
          publishableKey: dKey.isNotEmpty ? dKey : pKey,
          emailRedirectUrl: redirect,
        );
    }
  }

  /// Parses a persisted JSON map.
  factory SyncConfig.fromJson(Map<String, Object?> json) => SyncConfig(
    url: (json['url'] as String? ?? '').trim(),
    publishableKey: (json['publishableKey'] as String? ?? '').trim(),
  );

  /// Parses `SCANDAGLIO_ENV` string (`local`/`test`/`dev` -> `local`,
  /// `offline` -> `offline`, everything else -> `prod`).
  static SyncEnvironment parseEnvironment(String raw) =>
      switch (raw.trim().toLowerCase()) {
        'local' || 'test' || 'dev' || 'development' => SyncEnvironment.local,
        'offline' => SyncEnvironment.offline,
        _ => SyncEnvironment.prod,
      };

  /// Default hosted landing page for Supabase Auth confirmation links.
  static const String defaultEmailRedirectUrl =
      'https://kevixx.github.io/Scandaglio/';

  /// Empty unconfigured placeholder.
  static const SyncConfig empty = SyncConfig(url: '', publishableKey: '');

  /// Supabase project REST URL (e.g. `https://<ref>.supabase.co`).
  final String url;

  /// Supabase client-side publishable key (`sb_publishable_...`).
  final String publishableKey;

  /// Active target environment (`prod`, `local`, or `offline`).
  final SyncEnvironment environment;

  /// Redirect URL passed to Supabase Auth for confirmation emails.
  final String? emailRedirectUrl;

  /// Whether cloud sync was explicitly disabled via `SCANDAGLIO_ENV=offline`.
  bool get isOfflineOnly => environment == SyncEnvironment.offline;

  /// Whether both [url] and [publishableKey] look validly populated.
  bool get isConfigured {
    if (isOfflineOnly || url.isEmpty || publishableKey.isEmpty) return false;
    final uri = Uri.tryParse(url);
    return uri != null &&
        (uri.scheme == 'https' || uri.scheme == 'http') &&
        uri.host.isNotEmpty;
  }

  /// Serializes to JSON.
  Map<String, Object?> toJson() => {
    'url': url,
    'publishableKey': publishableKey,
  };

  @override
  bool operator ==(Object other) =>
      other is SyncConfig &&
      other.url == url &&
      other.publishableKey == publishableKey &&
      other.environment == environment &&
      other.emailRedirectUrl == emailRedirectUrl;

  @override
  int get hashCode =>
      Object.hash(url, publishableKey, environment, emailRedirectUrl);
}

/// Persistence port for optional runtime [SyncConfig] overrides.
abstract interface class SyncConfigStore {
  Future<SyncConfig?> load();
  Future<void> save(SyncConfig config);
  Future<void> clear();
}

/// JSON file store for [SyncConfig].
final class FileSyncConfigStore implements SyncConfigStore {
  const FileSyncConfigStore(this._file);

  final File _file;

  @override
  Future<SyncConfig?> load() async {
    if (!_file.existsSync()) return null;
    try {
      final decoded = jsonDecode(await _file.readAsString());
      if (decoded is Map<String, Object?>) {
        final cfg = SyncConfig.fromJson(decoded);
        return cfg.isConfigured ? cfg : null;
      }
    } on Object {
      // Ignore malformed local sync config file.
    }
    return null;
  }

  @override
  Future<void> save(SyncConfig config) async {
    await _file.writeAsString(jsonEncode(config.toJson()));
  }

  @override
  Future<void> clear() async {
    if (_file.existsSync()) {
      await _file.delete();
    }
  }
}

/// In-memory [SyncConfigStore] for unit and widget tests.
final class InMemorySyncConfigStore implements SyncConfigStore {
  InMemorySyncConfigStore([this._config]);

  SyncConfig? _config;

  @override
  Future<SyncConfig?> load() async => _config;

  @override
  Future<void> save(SyncConfig config) async {
    _config = config;
  }

  @override
  Future<void> clear() async {
    _config = null;
  }
}
