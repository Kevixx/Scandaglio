import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scandaglio_app/app/app_palette.dart';
import 'package:scandaglio_app/features/ai/presentation/ai_settings_card.dart';
import 'package:scandaglio_app/features/ai/providers.dart';
import 'package:scandaglio_app/features/sync/providers.dart';
import 'package:scandaglio_app/l10n/generated/app_localizations.dart';
import 'package:scandaglio_app/shared/formatters/money_formatter.dart';
import 'package:scandaglio_app/shared/formatters/quantity_formatter.dart';
import 'package:scandaglio_app/shared/localization/domain_localizer.dart';
import 'package:scandaglio_app/shared/widgets/status_pill.dart';
import 'package:scandaglio_core/scandaglio_core.dart';

/// Opens the conversational AI Recipe Assistant dialog and returns an
/// [AiRecipeDraft] when the chef clicks "Edit & save recipe" (US-308).
Future<AiRecipeDraft?> showAiRecipeAssistantDialog(BuildContext context) =>
    showDialog<AiRecipeDraft>(
      context: context,
      builder: (_) => const AiRecipeAssistantDialog(),
    );

/// Interactive AI recipe drafter: describe any dish, iterate in chat, and
/// hand the structured recipe draft straight into `RecipeFormDialog` to fix
/// quantities, prices, and save (auto-creating missing ingredients).
class AiRecipeAssistantDialog extends ConsumerStatefulWidget {
  const AiRecipeAssistantDialog({super.key});

  @override
  ConsumerState<AiRecipeAssistantDialog> createState() =>
      _AiRecipeAssistantDialogState();
}

class _AiRecipeAssistantDialogState
    extends ConsumerState<AiRecipeAssistantDialog> {
  final _promptController = TextEditingController();
  final _scrollController = ScrollController();

  @override
  void dispose() {
    _promptController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!; // App always installs l10n.
    final p = AppPalette.of(context);
    final config = ref.watch(aiEndpointConfigProvider);
    final chat = ref.watch(aiRecipeChatProvider);
    final syncStatus = ref.watch(cloudSyncProvider);
    final syncConfig = ref.read(cloudSyncProvider.notifier).activeConfig;
    final needsSignIn =
        config.preset.usesSupabaseAuth &&
        syncConfig.isConfigured &&
        !syncStatus.isSignedIn;
    final configured =
        config.isConfigured(syncConfig: syncConfig) && !needsSignIn;

    final activeModel = config.effectiveModel;
    final activeLabel = activeModel.isEmpty
        ? localizeAiPreset(l10n, config.preset)
        : '${localizeAiPreset(l10n, config.preset)} · $activeModel';

    return AlertDialog(
      titlePadding: const EdgeInsetsDirectional.fromSTEB(20, 16, 12, 8),
      contentPadding: const EdgeInsetsDirectional.fromSTEB(20, 8, 20, 12),
      title: Row(
        children: [
          Icon(Icons.auto_awesome_outlined, size: 20, color: p.accent),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.aiChatTitle,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Text(
                  activeLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: p.inkMuted),
                ),
              ],
            ),
          ),
          if (chat.messages.isNotEmpty)
            IconButton(
              tooltip: l10n.aiChatClearTooltip,
              icon: const Icon(Icons.delete_sweep_outlined, size: 20),
              onPressed: chat.isSending
                  ? null
                  : () => ref.read(aiRecipeChatProvider.notifier).clear(),
            ),
          IconButton(
            tooltip: l10n.aiChatConfigureTooltip,
            icon: const Icon(Icons.tune_outlined, size: 20),
            onPressed: () {
              Navigator.of(context).pop();
              context.go('/settings');
            },
          ),
          IconButton(
            tooltip: l10n.commonCancel,
            icon: const Icon(Icons.close_rounded, size: 20),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
      content: SizedBox(
        width: 640,
        height: 480,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (needsSignIn)
              _buildSetupBanner(
                context,
                l10n,
                p,
                message: l10n.aiChatSignInBanner,
                actionLabel: l10n.aiChatSignInButton,
              )
            else if (!configured)
              _buildSetupBanner(
                context,
                l10n,
                p,
                message: l10n.aiChatSetupBanner,
                actionLabel: l10n.aiChatOpenSettingsButton,
              ),
            Expanded(
              child: chat.messages.isEmpty
                  ? _buildEmptyStarter(context, l10n, p, configured)
                  : ListView.separated(
                      controller: _scrollController,
                      padding: const EdgeInsetsDirectional.symmetric(
                        vertical: 8,
                      ),
                      itemCount:
                          chat.messages.length + (chat.isSending ? 1 : 0),
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        if (index >= chat.messages.length) {
                          return _ThinkingBubble(label: l10n.aiChatThinking);
                        }
                        return _MessageBubble(
                          message: chat.messages[index],
                          onUseDraft: (draft) =>
                              Navigator.of(context).pop(draft),
                        );
                      },
                    ),
            ),
            if (chat.errorCode != null) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsetsDirectional.all(10),
                decoration: BoxDecoration(
                  color: p.dangerSoft,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  localizeAiError(l10n, chat.errorCode!),
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: p.danger),
                ),
              ),
            ],
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: TextField(
                    controller: _promptController,
                    enabled: !chat.isSending,
                    minLines: 1,
                    maxLines: 3,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _send(),
                    decoration: InputDecoration(
                      hintText: l10n.aiChatInputHint,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton.icon(
                  onPressed: chat.isSending ? null : _send,
                  icon: const Icon(Icons.send_rounded, size: 17),
                  label: Text(l10n.aiChatSendButton),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSetupBanner(
    BuildContext context,
    AppLocalizations l10n,
    AppPalette p, {
    required String message,
    required String actionLabel,
  }) => Container(
    margin: const EdgeInsetsDirectional.only(bottom: 10),
    padding: const EdgeInsetsDirectional.all(12),
    decoration: BoxDecoration(
      color: p.warningSoft,
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: p.warning.withValues(alpha: 0.35)),
    ),
    child: Wrap(
      spacing: 12,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      alignment: WrapAlignment.spaceBetween,
      children: [
        Text(
          message,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: p.ink),
        ),
        OutlinedButton(
          onPressed: () {
            Navigator.of(context).pop();
            context.go('/settings');
          },
          child: Text(actionLabel),
        ),
      ],
    ),
  );

  Widget _buildEmptyStarter(
    BuildContext context,
    AppLocalizations l10n,
    AppPalette p,
    bool configured,
  ) {
    final starters = [
      l10n.aiChatStarterTiramisu,
      l10n.aiChatStarterRisotto,
      l10n.aiChatStarterBurger,
    ];
    return SingleChildScrollView(
      padding: const EdgeInsetsDirectional.symmetric(vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.aiChatEmptyBody,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: p.inkMuted),
          ),
          const SizedBox(height: 16),
          Text(
            l10n.aiChatExamplesHeading,
            style: Theme.of(context).textTheme.labelMedium,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final prompt in starters)
                ActionChip(
                  avatar: Icon(
                    Icons.auto_awesome_outlined,
                    size: 16,
                    color: p.accent,
                  ),
                  label: Text(prompt),
                  onPressed: configured ? () => _send(prompt) : null,
                ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _send([String? overridePrompt]) async {
    final text = overridePrompt ?? _promptController.text;
    if (text.trim().isEmpty) return;
    if (overridePrompt == null) {
      _promptController.clear();
    }
    final localeCode = Localizations.localeOf(context).languageCode;
    await ref
        .read(aiRecipeChatProvider.notifier)
        .sendPrompt(text, localeCode: localeCode);
    if (!mounted) return;
    if (_scrollController.hasClients) {
      await _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    }
  }
}

class _ThinkingBubble extends StatelessWidget {
  const _ThinkingBubble({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Container(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: 14,
          vertical: 10,
        ),
        decoration: BoxDecoration(
          color: p.surfaceSubtle,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: p.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            const SizedBox(width: 10),
            Text(label, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.message, required this.onUseDraft});

  final AiChatMessage message;
  final ValueChanged<AiRecipeDraft> onUseDraft;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final isUser = message.role == AiChatRole.user;

    return Align(
      alignment: isUser
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Container(
          padding: const EdgeInsetsDirectional.all(12),
          decoration: BoxDecoration(
            color: isUser ? p.accentSoft : p.surfaceSubtle,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isUser ? p.accent.withValues(alpha: 0.25) : p.border,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                message.text,
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: p.ink),
              ),
              if (message.draft != null) ...[
                const SizedBox(height: 10),
                _DraftPreviewCard(
                  draft: message.draft!,
                  onUseDraft: () => onUseDraft(message.draft!),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _DraftPreviewCard extends StatelessWidget {
  const _DraftPreviewCard({required this.draft, required this.onUseDraft});

  final AiRecipeDraft draft;
  final VoidCallback onUseDraft;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!; // App always installs l10n.
    final locale = Localizations.localeOf(context).toLanguageTag();
    final p = AppPalette.of(context);
    final qtyFmt = QuantityFormatter(locale, l10n);
    final moneyFmt = MoneyFormatter(locale);
    final localizer = DomainLocalizer(l10n);

    return Container(
      padding: const EdgeInsetsDirectional.all(12),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: p.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 6,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                draft.name,
                style: Theme.of(
                  context,
                ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
              ),
              StatusPill(
                label: l10n.aiDraftPortionsBadge(draft.portions.toString()),
                tone: PillTone.accent,
              ),
            ],
          ),
          const SizedBox(height: 8),
          for (final line in draft.lines)
            Padding(
              padding: const EdgeInsetsDirectional.only(bottom: 4),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${qtyFmt.format(line.quantity)} ${line.ingredientName}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: p.ink,
                      ),
                    ),
                  ),
                  if (line.unitPrice != null && line.priceUnit != null)
                    Text(
                      '${moneyFmt.format(line.unitPrice!)}/'
                      '${localizer.unit(line.priceUnit!)}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: p.inkMuted,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                ],
              ),
            ),
          const SizedBox(height: 10),
          FilledButton.icon(
            onPressed: onUseDraft,
            icon: const Icon(Icons.edit_note_rounded, size: 18),
            label: Text(l10n.aiDraftEditAndSaveButton),
          ),
        ],
      ),
    );
  }
}
