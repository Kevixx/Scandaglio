import 'dart:convert';
import 'dart:io';

import 'package:meta/meta.dart';
import 'package:scandaglio_data/src/ai/ai_provider_preset.dart';
import 'package:scandaglio_data/src/sync/sync_config.dart';

/// Persisted per-device AI endpoint settings allowing runtime provider and
/// model switching without modifying app code (US-308).
@immutable
final class AiEndpointConfig {
  /// Creates an [AiEndpointConfig].
  const AiEndpointConfig({
    this.preset = AiProviderPreset.gemini,
    this.baseUrl = '',
    this.model = '',
    this.apiKey = '',
  });

  /// Creates a default config pre-filled with [preset]'s canonical URL & model.
  factory AiEndpointConfig.forPreset(
    AiProviderPreset preset, {
    String apiKey = '',
  }) => AiEndpointConfig(
    preset: preset,
    baseUrl: preset.defaultBaseUrl,
    model: preset.defaultModel,
    apiKey: apiKey,
  );

  /// Reads optional build-time defaults from `--dart-define` / `.env`.
  ///
  /// When no explicit `AI_PROVIDER` or `AI_BASE_URL` is provided and
  /// [syncConfig] is configured, defaults to Scandaglio's hosted
  /// [AiProviderPreset.supabaseEndpoint] so signed-in users need no API key.
  ///
  /// Supported keys: `AI_PROVIDER`, `AI_BASE_URL`, `AI_MODEL`, `AI_API_KEY`.
  factory AiEndpointConfig.fromEnvironment({SyncConfig? syncConfig}) {
    const rawProvider = String.fromEnvironment('AI_PROVIDER');
    const rawBaseUrl = String.fromEnvironment('AI_BASE_URL');
    const rawModel = String.fromEnvironment('AI_MODEL');
    const rawApiKey = String.fromEnvironment('AI_API_KEY');
    return AiEndpointConfig.resolve(
      rawProvider: rawProvider,
      rawBaseUrl: rawBaseUrl,
      rawModel: rawModel,
      rawApiKey: rawApiKey,
      syncConfig: syncConfig,
    );
  }

  /// Resolves an [AiEndpointConfig] from explicit strings (used by tests and
  /// `fromEnvironment`).
  factory AiEndpointConfig.resolve({
    String? rawProvider,
    String? rawBaseUrl,
    String? rawModel,
    String? rawApiKey,
    SyncConfig? syncConfig,
  }) {
    final providerText = rawProvider?.trim() ?? '';
    final baseUrlText = rawBaseUrl?.trim() ?? '';
    final modelText = rawModel?.trim() ?? '';
    final apiKeyText = rawApiKey?.trim() ?? '';

    if (providerText.isEmpty && baseUrlText.isEmpty) {
      if (syncConfig != null && syncConfig.isConfigured) {
        return AiEndpointConfig(
          preset: AiProviderPreset.supabaseEndpoint,
          model: modelText,
        );
      }
      if (modelText.isEmpty && apiKeyText.isEmpty) {
        return AiEndpointConfig.forPreset(AiProviderPreset.gemini);
      }
    }
    final preset = providerText.isNotEmpty
        ? AiProviderPreset.fromId(providerText)
        : (baseUrlText.isNotEmpty
              ? AiProviderPreset.custom
              : AiProviderPreset.gemini);
    return AiEndpointConfig(
      preset: preset,
      baseUrl: baseUrlText.isNotEmpty ? baseUrlText : preset.defaultBaseUrl,
      model: modelText.isNotEmpty ? modelText : preset.defaultModel,
      apiKey: preset.usesSupabaseAuth ? '' : apiKeyText,
    );
  }

  /// Deserializes from a local JSON preferences map.
  factory AiEndpointConfig.fromJson(Map<String, Object?> json) {
    final preset = AiProviderPreset.fromId(json['preset'] as String?);
    final rawUrl = (json['baseUrl'] as String? ?? '').trim();
    final rawModel = (json['model'] as String? ?? '').trim();
    final rawKey = (json['apiKey'] as String? ?? '').trim();
    return AiEndpointConfig(
      preset: preset,
      baseUrl: rawUrl.isNotEmpty ? rawUrl : preset.defaultBaseUrl,
      model: rawModel.isNotEmpty ? rawModel : preset.defaultModel,
      apiKey: rawKey,
    );
  }

  /// Active provider preset.
  final AiProviderPreset preset;

  /// Base OpenAI-compatible URL (e.g. `https://api.featherless.ai/v1`).
  final String baseUrl;

  /// Model identifier passed in `"model"` (optional for Supabase Edge default).
  final String model;

  /// Optional bearer API key stored locally on this device only.
  final String apiKey;

  /// Effective base URL (falling back to [preset]'s default if blank).
  String get effectiveBaseUrl =>
      baseUrl.trim().isNotEmpty ? baseUrl.trim() : preset.defaultBaseUrl;

  /// Effective model ID (falling back to [preset]'s default if blank).
  String get effectiveModel =>
      model.trim().isNotEmpty ? model.trim() : preset.defaultModel;

  /// Resolves the exact HTTP endpoint URI to `POST` chat completions to.
  Uri? resolvedEndpointUri({SyncConfig? syncConfig}) {
    if (preset.usesSupabaseAuth) {
      final sbUrl = syncConfig?.url.trim() ?? '';
      if (sbUrl.isEmpty) return null;
      final normalized = sbUrl.endsWith('/')
          ? sbUrl.substring(0, sbUrl.length - 1)
          : sbUrl;
      return Uri.tryParse('$normalized/functions/v1/recipe-assistant');
    }

    final raw = effectiveBaseUrl;
    if (raw.isEmpty) return null;
    final trimmed = raw.endsWith('/') ? raw.substring(0, raw.length - 1) : raw;
    final full = trimmed.endsWith('/chat/completions')
        ? trimmed
        : '$trimmed/chat/completions';
    final uri = Uri.tryParse(full);
    if (uri == null || !uri.hasScheme || uri.host.isEmpty) return null;
    return uri;
  }

  /// Whether this config has enough fields to attempt a request.
  bool isConfigured({SyncConfig? syncConfig}) {
    if (resolvedEndpointUri(syncConfig: syncConfig) == null) return false;
    if (preset.usesSupabaseAuth) {
      return syncConfig != null && syncConfig.isConfigured;
    }
    if (effectiveModel.isEmpty) return false;
    if (preset.requiresApiKey && apiKey.trim().isEmpty) return false;
    return true;
  }

  /// Returns an updated copy.
  AiEndpointConfig copyWith({
    AiProviderPreset? preset,
    String? baseUrl,
    String? model,
    String? apiKey,
  }) => AiEndpointConfig(
    preset: preset ?? this.preset,
    baseUrl: baseUrl ?? this.baseUrl,
    model: model ?? this.model,
    apiKey: apiKey ?? this.apiKey,
  );

  /// Serializes to JSON for local device storage.
  Map<String, Object?> toJson() => {
    'preset': preset.id,
    'baseUrl': baseUrl.trim(),
    'model': model.trim(),
    'apiKey': apiKey.trim(),
  };

  @override
  bool operator ==(Object other) =>
      other is AiEndpointConfig &&
      other.preset == preset &&
      other.baseUrl == baseUrl &&
      other.model == model &&
      other.apiKey == apiKey;

  @override
  int get hashCode => Object.hash(preset, baseUrl, model, apiKey);
}

/// Persistence port for [AiEndpointConfig] (local device only — never synced).
abstract interface class AiEndpointConfigStore {
  /// Loads the saved [AiEndpointConfig], or `null` if none exists yet.
  Future<AiEndpointConfig?> load();

  /// Saves [config] locally.
  Future<void> save(AiEndpointConfig config);
}

/// JSON file store backed by `dart:io` (zero native plugins required).
final class FileAiEndpointConfigStore implements AiEndpointConfigStore {
  /// Creates a [FileAiEndpointConfigStore] writing to [_file].
  const FileAiEndpointConfigStore(this._file);

  final File _file;

  @override
  Future<AiEndpointConfig?> load() async {
    if (!_file.existsSync()) return null;
    try {
      final decoded = jsonDecode(await _file.readAsString());
      if (decoded is Map<String, Object?>) {
        return AiEndpointConfig.fromJson(decoded);
      }
    } on Object {
      // Ignore corrupt config file and fall back to defaults.
    }
    return null;
  }

  @override
  Future<void> save(AiEndpointConfig config) async {
    await _file.writeAsString(jsonEncode(config.toJson()));
  }
}

/// In-memory [AiEndpointConfigStore] for unit & widget tests.
final class InMemoryAiEndpointConfigStore implements AiEndpointConfigStore {
  /// Creates an [InMemoryAiEndpointConfigStore].
  InMemoryAiEndpointConfigStore([this._current]);

  AiEndpointConfig? _current;

  @override
  Future<AiEndpointConfig?> load() async => _current;

  @override
  Future<void> save(AiEndpointConfig config) async {
    _current = config;
  }
}
