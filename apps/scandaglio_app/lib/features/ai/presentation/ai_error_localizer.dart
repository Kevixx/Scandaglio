import 'package:scandaglio_app/l10n/generated/app_localizations.dart';
import 'package:scandaglio_data/scandaglio_data.dart';

/// Maps a domain [AiErrorCode] to its localized user-facing message.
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
