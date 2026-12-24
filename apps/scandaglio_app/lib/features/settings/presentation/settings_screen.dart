import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scandaglio_app/app/app_preferences.dart';
import 'package:scandaglio_app/app/providers.dart';
import 'package:scandaglio_app/features/sync/presentation/account_sync_card.dart';
import 'package:scandaglio_app/l10n/generated/app_localizations.dart';
import 'package:scandaglio_app/shared/formatters/decimal_input_parser.dart';
import 'package:scandaglio_app/shared/formatters/percentage_formatter.dart';
import 'package:scandaglio_app/shared/localization/domain_localizer.dart';
import 'package:scandaglio_app/shared/widgets/app_select_field.dart';
import 'package:scandaglio_app/shared/widgets/info_banner.dart';
import 'package:scandaglio_app/shared/widgets/language_flag.dart';
import 'package:scandaglio_app/shared/widgets/section_card.dart';
import 'package:scandaglio_app/shared/widgets/validation_banner.dart';
import 'package:scandaglio_core/scandaglio_core.dart';

/// Appearance (Light/Dark/System), Language (English/Italiano), and workspace
/// costing defaults screen (US-702, US-703, US-705, US-205).
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final _nameController = TextEditingController();
  final _currencyController = TextEditingController();
  final _vatController = TextEditingController();
  final _targetFcController = TextEditingController();
  final _qFactorController = TextEditingController();
  CostingMethod _costingMethod = CostingMethod.lastPrice;
  String? _seededWorkspaceId;
  List<String> _errors = const [];
  bool _saving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _currencyController.dispose();
    _vatController.dispose();
    _targetFcController.dispose();
    _qFactorController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!; // App always installs l10n.
    final workspaceAsync = ref.watch(workspaceProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: workspaceAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(child: Text(l10n.commonErrorGeneric)),
        data: (workspace) {
          _seedOnce(workspace);
          return _buildBody(context, l10n, workspace);
        },
      ),
    );
  }

  void _seedOnce(Workspace workspace) {
    if (_seededWorkspaceId == workspace.id) return;
    _seededWorkspaceId = workspace.id;
    const pctFmt = PercentageFormatter('en');
    _nameController.text = workspace.name;
    _currencyController.text = workspace.currency;
    _vatController.text = pctFmt.formatEditable(workspace.vatRate);
    _targetFcController.text = pctFmt.formatEditable(workspace.targetFoodCost);
    _qFactorController.text = pctFmt.formatEditable(workspace.defaultQFactor);
    _costingMethod = workspace.costingMethod;
  }

  Widget _buildBody(
    BuildContext context,
    AppLocalizations l10n,
    Workspace workspace,
  ) {
    final localizer = DomainLocalizer(l10n);
    final prefs = ref.watch(appPreferencesProvider);
    final activeLang =
        prefs.locale?.languageCode ??
        Localizations.localeOf(context).languageCode;

    return Align(
      alignment: AlignmentDirectional.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 680),
        child: ListView(
          padding: const EdgeInsetsDirectional.all(20),
          children: [
            _buildAppearanceCard(l10n, prefs, activeLang),
            const SizedBox(height: 16),
            InfoBanner(message: l10n.settingsHintBanner),
            const SizedBox(height: 16),
            SectionCard(
              title: l10n.settingsKitchenHeading,
              trailing: FilledButton(
                onPressed: _saving ? null : () => _save(workspace.id),
                child: Text(l10n.commonSave),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ValidationBanner(messages: _errors),
                  if (_errors.isNotEmpty) const SizedBox(height: 12),
                  TextField(
                    controller: _nameController,
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(
                      labelText: l10n.settingsWorkspaceNameLabel,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _currencyController,
                    textCapitalization: TextCapitalization.characters,
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(
                      labelText: l10n.settingsCurrencyLabel,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      SizedBox(
                        width: 196,
                        child: TextField(
                          controller: _vatController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          textInputAction: TextInputAction.next,
                          decoration: InputDecoration(
                            labelText: l10n.settingsVatLabel,
                          ),
                        ),
                      ),
                      SizedBox(
                        width: 196,
                        child: TextField(
                          controller: _targetFcController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          textInputAction: TextInputAction.next,
                          decoration: InputDecoration(
                            labelText: l10n.settingsTargetFoodCostLabel,
                          ),
                        ),
                      ),
                      SizedBox(
                        width: 196,
                        child: TextField(
                          controller: _qFactorController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: InputDecoration(
                            labelText: l10n.settingsDefaultQFactorLabel,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  AppSelectField<CostingMethod>(
                    label: l10n.settingsCostingMethodLabel,
                    value: _costingMethod,
                    options: [
                      for (final method in CostingMethod.values)
                        SelectOption(
                          value: method,
                          label: localizer.costingMethod(method),
                        ),
                    ],
                    onChanged: (value) =>
                        setState(() => _costingMethod = value),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const AccountSyncCard(),
          ],
        ),
      ),
    );
  }

  Widget _buildAppearanceCard(
    AppLocalizations l10n,
    AppPreferences prefs,
    String activeLang,
  ) {
    final notifier = ref.read(appPreferencesProvider.notifier);
    return SectionCard(
      title: l10n.settingsAppearanceHeading,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.settingsThemeLabel,
            style: Theme.of(context).textTheme.labelMedium,
          ),
          const SizedBox(height: 8),
          SegmentedButton<ThemeMode>(
            segments: [
              ButtonSegment(
                value: ThemeMode.system,
                icon: const Icon(Icons.brightness_auto_outlined, size: 18),
                label: Text(l10n.themeSystem),
              ),
              ButtonSegment(
                value: ThemeMode.light,
                icon: const Icon(Icons.light_mode_outlined, size: 18),
                label: Text(l10n.themeLight),
              ),
              ButtonSegment(
                value: ThemeMode.dark,
                icon: const Icon(Icons.dark_mode_outlined, size: 18),
                label: Text(l10n.themeDark),
              ),
            ],
            selected: {prefs.themeMode},
            onSelectionChanged: (selected) =>
                notifier.setThemeMode(selected.first),
          ),
          const SizedBox(height: 16),
          Text(
            l10n.settingsLanguageLabel,
            style: Theme.of(context).textTheme.labelMedium,
          ),
          const SizedBox(height: 8),
          SegmentedButton<String>(
            segments: [
              ButtonSegment(
                value: 'en',
                icon: const LanguageFlag(
                  languageCode: 'en',
                  width: 20,
                  height: 14,
                ),
                label: Text(l10n.languageEnglish),
              ),
              ButtonSegment(
                value: 'it',
                icon: const LanguageFlag(
                  languageCode: 'it',
                  width: 20,
                  height: 14,
                ),
                label: Text(l10n.languageItalian),
              ),
            ],
            selected: {if (activeLang == 'it') 'it' else 'en'},
            onSelectionChanged: (selected) =>
                notifier.setLocale(Locale(selected.first)),
          ),
        ],
      ),
    );
  }

  Future<void> _save(String workspaceId) async {
    final l10n = AppLocalizations.of(context)!; // App always installs l10n.
    const parser = DecimalInputParser();
    final vat = parser.tryParse(_vatController.text);
    final targetFc = parser.tryParse(_targetFcController.text);
    final qFactor = parser.tryParse(_qFactorController.text);
    if (vat == null || targetFc == null || qFactor == null) {
      setState(() => _errors = [l10n.validationInvalidNumber]);
      return;
    }

    setState(() {
      _saving = true;
      _errors = const [];
    });

    final result = await ref.read(saveWorkspaceSettingsProvider)(
      id: workspaceId,
      name: _nameController.text,
      currency: _currencyController.text,
      vatRate: Percentage.fromPercent(vat),
      targetFoodCost: Percentage.fromPercent(targetFc),
      defaultQFactor: Percentage.fromPercent(qFactor),
      costingMethod: _costingMethod,
    );

    if (!mounted) return;
    switch (result) {
      case Ok<Workspace>():
        setState(() => _saving = false);
        ScaffoldMessenger.of(context)
          ..clearSnackBars()
          ..showSnackBar(SnackBar(content: Text(l10n.settingsSaved)));
      case Err<Workspace>(:final failure):
        setState(() {
          _saving = false;
          _errors = DomainLocalizer(l10n).failureMessages(failure);
        });
    }
  }
}
