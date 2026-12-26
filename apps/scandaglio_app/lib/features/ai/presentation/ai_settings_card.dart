import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scandaglio_app/app/app_palette.dart';
import 'package:scandaglio_app/features/ai/providers.dart';
import 'package:scandaglio_app/features/sync/providers.dart';
import 'package:scandaglio_app/l10n/generated/app_localizations.dart';
import 'package:scandaglio_app/shared/widgets/app_select_field.dart';
import 'package:scandaglio_app/shared/widgets/section_card.dart';
import 'package:scandaglio_app/shared/widgets/status_pill.dart';
import 'package:scandaglio_data/scandaglio_data.dart';

/// Localized labels for [AiProviderPreset] and [AiErrorCode].
String localizeAiPreset(AppLocalizations l10n, AiProviderPreset preset) =>
    switch (preset) {
      AiProviderPreset.supabaseEndpoint => l10n.aiProviderSupabase,
      AiProviderPreset.gemini => l10n.aiProviderGemini,
      AiProviderPreset.groq => l10n.aiProviderGroq,
      AiProviderPreset.openRouter => l10n.aiProviderOpenRouter,
      AiProviderPreset.featherless => l10n.aiProviderFeatherless,
      AiProviderPreset.huggingFace => l10n.aiProviderHuggingFace,
      AiProviderPreset.ollama => l10n.aiProviderOllama,
      AiProviderPreset.custom => l10n.aiProviderCustom,
    };

String localizeAiError(AppLocalizations l10n, AiErrorCode code) =>
    switch (code) {
      AiErrorCode.notConfigured => l10n.aiErrorNotConfigured,
      AiErrorCode.authRequired => l10n.aiErrorAuthRequired,
      AiErrorCode.invalidApiKey => l10n.aiErrorInvalidApiKey,
      AiErrorCode.rateLimited => l10n.aiErrorRateLimited,
      AiErrorCode.modelNotFound => l10n.aiErrorModelNotFound,
      AiErrorCode.networkError => l10n.aiErrorNetworkError,
      AiErrorCode.invalidResponse => l10n.aiErrorInvalidResponse,
      AiErrorCode.serverError => l10n.aiErrorServerError,
    };

/// Settings card allowing chefs to switch between Featherless, Gemini, Groq,
/// OpenRouter, Hugging Face, local Ollama, Supabase Edge Endpoint, or any
/// custom OpenAI-compatible model endpoint at runtime (US-308).
class AiSettingsCard extends ConsumerStatefulWidget {
  const AiSettingsCard({super.key});

  @override
  ConsumerState<AiSettingsCard> createState() => _AiSettingsCardState();
}

class _AiSettingsCardState extends ConsumerState<AiSettingsCard> {
  late AiProviderPreset _preset;
  late final TextEditingController _baseUrlController;
  late final TextEditingController _modelController;
  late final TextEditingController _apiKeyController;
  bool _obscureKey = true;
  bool _testing = false;
  bool? _testSucceeded;
  AiErrorCode? _testError;

  @override
  void initState() {
    super.initState();
    final initial = ref.read(aiEndpointConfigProvider);
    _preset = initial.preset;
    _baseUrlController = TextEditingController(text: initial.effectiveBaseUrl);
    _modelController = TextEditingController(text: initial.effectiveModel);
    _apiKeyController = TextEditingController(text: initial.apiKey);
  }

  @override
  void dispose() {
    _baseUrlController.dispose();
    _modelController.dispose();
    _apiKeyController.dispose();
    super.dispose();
  }

  AiEndpointConfig _buildDraftConfig() => AiEndpointConfig(
    preset: _preset,
    baseUrl: _preset.usesSupabaseAuth ? '' : _baseUrlController.text.trim(),
    model: _modelController.text.trim(),
    apiKey: (_preset.usesSupabaseAuth || _preset == AiProviderPreset.ollama)
        ? ''
        : _apiKeyController.text.trim(),
  );

  void _onPresetChanged(AiProviderPreset next) {
    setState(() {
      _preset = next;
      _baseUrlController.text = next.defaultBaseUrl;
      _modelController.text = next.defaultModel;
      _testSucceeded = null;
      _testError = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!; // App always installs l10n.
    final p = AppPalette.of(context);
    final saved = ref.watch(aiEndpointConfigProvider);
    final syncStatus = ref.watch(cloudSyncProvider);
    final syncConfig = ref.read(cloudSyncProvider.notifier).activeConfig;
    final needsSignIn =
        saved.preset.usesSupabaseAuth &&
        syncConfig.isConfigured &&
        !syncStatus.isSignedIn;
    final configured =
        saved.isConfigured(syncConfig: syncConfig) && !needsSignIn;

    return SectionCard(
      title: l10n.aiSettingsTitle,
      trailing: _buildStatusPill(
        l10n,
        configured: configured,
        needsSignIn: needsSignIn,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.aiSettingsSubtitle,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: p.inkMuted),
          ),
          const SizedBox(height: 14),
          AppSelectField<AiProviderPreset>(
            label: l10n.aiSettingsProviderLabel,
            value: _preset,
            options: [
              for (final preset in AiProviderPreset.values)
                SelectOption(
                  value: preset,
                  label: localizeAiPreset(l10n, preset),
                ),
            ],
            onChanged: _onPresetChanged,
          ),
          const SizedBox(height: 8),
          Text(
            _providerHint(l10n, _preset),
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: p.inkMuted),
          ),
          if (!_preset.usesSupabaseAuth) ...[
            const SizedBox(height: 12),
            TextField(
              controller: _baseUrlController,
              keyboardType: TextInputType.url,
              decoration: InputDecoration(
                labelText: l10n.aiSettingsBaseUrlLabel,
                hintText: 'https://api.featherless.ai/v1',
              ),
              onChanged: (_) => setState(() {
                _testSucceeded = null;
                _testError = null;
              }),
            ),
          ],
          const SizedBox(height: 12),
          TextField(
            controller: _modelController,
            decoration: InputDecoration(
              labelText: _preset.usesSupabaseAuth
                  ? l10n.aiSettingsModelOptionalLabel
                  : l10n.aiSettingsModelLabel,
            ),
            onChanged: (_) => setState(() {
              _testSucceeded = null;
              _testError = null;
            }),
          ),
          if (_preset.suggestedModels.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final modelId in _preset.suggestedModels)
                  ChoiceChip(
                    label: Text(
                      modelId,
                      style: const TextStyle(fontSize: 12),
                    ),
                    selected: _modelController.text.trim() == modelId,
                    onSelected: (_) => setState(() {
                      _modelController.text = modelId;
                      _testSucceeded = null;
                      _testError = null;
                    }),
                  ),
              ],
            ),
          ],
          if (!_preset.usesSupabaseAuth &&
              _preset != AiProviderPreset.ollama) ...[
            const SizedBox(height: 12),
            TextField(
              controller: _apiKeyController,
              obscureText: _obscureKey,
              autocorrect: false,
              enableSuggestions: false,
              decoration: InputDecoration(
                labelText: _preset.requiresApiKey
                    ? l10n.aiSettingsApiKeyLabel
                    : l10n.aiSettingsApiKeyOptionalLabel,
                suffixIcon: IconButton(
                  tooltip: _obscureKey
                      ? l10n.aiSettingsShowKeyTooltip
                      : l10n.aiSettingsHideKeyTooltip,
                  icon: Icon(
                    _obscureKey
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    size: 19,
                  ),
                  onPressed: () => setState(() => _obscureKey = !_obscureKey),
                ),
              ),
              onChanged: (_) => setState(() {
                _testSucceeded = null;
                _testError = null;
              }),
            ),
          ],
          if (_testError != null) ...[
            const SizedBox(height: 10),
            Text(
              localizeAiError(l10n, _testError!),
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: p.danger),
            ),
          ] else if (_testSucceeded ?? false) ...[
            const SizedBox(height: 10),
            Text(
              l10n.aiSettingsTestOk,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: p.positive),
            ),
          ],
          const SizedBox(height: 14),
          Wrap(
            alignment: WrapAlignment.end,
            spacing: 10,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: _testing ? null : _test,
                icon: _testing
                    ? const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.bolt_outlined, size: 18),
                label: Text(l10n.aiSettingsTestButton),
              ),
              FilledButton(
                onPressed: _save,
                child: Text(l10n.aiSettingsSaveButton),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusPill(
    AppLocalizations l10n, {
    required bool configured,
    required bool needsSignIn,
  }) {
    if (_testSucceeded ?? false) {
      return StatusPill(
        label: l10n.aiStatusConnected,
        tone: PillTone.positive,
        icon: Icons.check_rounded,
      );
    }
    if (needsSignIn) {
      return StatusPill(
        label: l10n.aiStatusSignInRequired,
        tone: PillTone.warning,
        icon: Icons.login_rounded,
      );
    }
    if (configured) {
      return StatusPill(
        label: l10n.aiStatusReady,
        tone: PillTone.accent,
        icon: Icons.auto_awesome_outlined,
      );
    }
    return StatusPill(label: l10n.aiStatusNotConfigured);
  }

  String _providerHint(AppLocalizations l10n, AiProviderPreset preset) =>
      switch (preset) {
        AiProviderPreset.supabaseEndpoint => l10n.aiHintSupabase,
        AiProviderPreset.gemini => l10n.aiHintGemini,
        AiProviderPreset.groq => l10n.aiHintGroq,
        AiProviderPreset.openRouter => l10n.aiHintOpenRouter,
        AiProviderPreset.featherless => l10n.aiHintFeatherless,
        AiProviderPreset.huggingFace => l10n.aiHintHuggingFace,
        AiProviderPreset.ollama => l10n.aiHintOllama,
        AiProviderPreset.custom => l10n.aiHintCustom,
      };

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context)!; // App always installs l10n.
    await ref.read(aiEndpointConfigProvider.notifier).save(_buildDraftConfig());
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(l10n.aiSettingsSavedSnack)));
  }

  Future<void> _test() async {
    final candidate = _buildDraftConfig();
    setState(() {
      _testing = true;
      _testSucceeded = null;
      _testError = null;
    });
    try {
      await ref
          .read(aiEndpointConfigProvider.notifier)
          .testConnection(candidate);
      if (!mounted) return;
      await ref.read(aiEndpointConfigProvider.notifier).save(candidate);
      if (!mounted) return;
      setState(() {
        _testing = false;
        _testSucceeded = true;
        _testError = null;
      });
    } on AiGatewayException catch (error) {
      if (!mounted) return;
      setState(() {
        _testing = false;
        _testSucceeded = false;
        _testError = error.code;
      });
    } on Object {
      if (!mounted) return;
      setState(() {
        _testing = false;
        _testSucceeded = false;
        _testError = AiErrorCode.serverError;
      });
    }
  }
}
