import 'dart:convert';
import 'dart:io';

import 'package:scandaglio_core/scandaglio_core.dart';
import 'package:scandaglio_data/src/ai/ai_endpoint_config.dart';
import 'package:scandaglio_data/src/ai/ai_gateway_exception.dart';
import 'package:scandaglio_data/src/ai/ai_provider_preset.dart';
import 'package:scandaglio_data/src/sync/sync_config.dart';

/// Pure-Dart OpenAI Chat Completions adapter supporting Featherless.ai,
/// Google Gemini, Groq, OpenRouter, Hugging Face Router, local/Tailscale
/// Ollama, custom endpoints, and Scandaglio's Supabase Edge Function proxy
/// (US-308).
final class OpenAiCompatibleRecipeGateway implements RecipeAssistantGateway {
  /// Creates an [OpenAiCompatibleRecipeGateway].
  OpenAiCompatibleRecipeGateway({
    required this.config,
    this.syncConfig,
    this.accessTokenProvider,
    this.timeout = const Duration(seconds: 45),
    RecipeAssistantPromptBuilder promptBuilder =
        const RecipeAssistantPromptBuilder(),
    RecipeAssistantParser parser = const RecipeAssistantParser(),
    HttpClient Function()? httpClientFactory,
  }) : _promptBuilder = promptBuilder,
       _parser = parser,
       _httpClientFactory = httpClientFactory ?? HttpClient.new;

  /// Active provider, base URL, model, and optional API key.
  final AiEndpointConfig config;

  /// Active Supabase project config (used when
  /// [AiProviderPreset.supabaseEndpoint] is selected).
  final SyncConfig? syncConfig;

  /// Callback returning the signed-in user's current Supabase JWT access token.
  final String? Function()? accessTokenProvider;

  /// HTTP connection and response timeout.
  final Duration timeout;

  final RecipeAssistantPromptBuilder _promptBuilder;
  final RecipeAssistantParser _parser;
  final HttpClient Function() _httpClientFactory;

  @override
  Future<AiDraftResponse> generateDraft(AiDraftRequest request) async {
    final uri = _validateAndResolveUri();
    final messages = <Map<String, String>>[
      {'role': 'system', 'content': _promptBuilder.buildSystemPrompt(request)},
      for (final msg in request.messages)
        {
          'role': msg.role == AiChatRole.user ? 'user' : 'assistant',
          'content': _serializeHistoryMessage(msg),
        },
    ];

    final payload = <String, Object?>{
      if (config.effectiveModel.isNotEmpty) 'model': config.effectiveModel,
      'messages': messages,
      'temperature': 0.3,
    };

    final decoded = await _postJson(uri, payload);
    final rawContent = _extractAssistantText(decoded);
    if (rawContent == null || rawContent.trim().isEmpty) {
      throw const AiGatewayException(
        AiErrorCode.invalidResponse,
        'Completion contained no assistant text.',
      );
    }

    return _parser.parse(rawContent, currency: request.currency);
  }

  @override
  Future<void> testConnection() async {
    final uri = _validateAndResolveUri();
    final payload = <String, Object?>{
      if (config.effectiveModel.isNotEmpty) 'model': config.effectiveModel,
      'messages': const [
        {'role': 'user', 'content': 'Reply with OK.'},
      ],
      'max_tokens': 256,
      'temperature': 0,
    };
    final decoded = await _postJson(uri, payload);
    final text = _extractAssistantText(decoded);
    if (text == null || text.trim().isEmpty) {
      throw const AiGatewayException(
        AiErrorCode.invalidResponse,
        'Endpoint responded without a completion message.',
      );
    }
  }

  Uri _validateAndResolveUri() {
    final uri = config.resolvedEndpointUri(syncConfig: syncConfig);
    if (uri == null) {
      throw const AiGatewayException(
        AiErrorCode.notConfigured,
        'Missing AI endpoint URL.',
      );
    }
    if (config.preset.usesSupabaseAuth) {
      if (syncConfig == null || !syncConfig!.isConfigured) {
        throw const AiGatewayException(
          AiErrorCode.notConfigured,
          'Supabase project is not configured.',
        );
      }
      final token = accessTokenProvider?.call()?.trim() ?? '';
      if (token.isEmpty) {
        throw const AiGatewayException(
          AiErrorCode.authRequired,
          'Sign in to your Scandaglio account to use the Supabase AI endpoint.',
        );
      }
      return uri;
    }

    if (config.effectiveModel.isEmpty) {
      throw const AiGatewayException(
        AiErrorCode.notConfigured,
        'Model ID is required.',
      );
    }
    if (config.preset.requiresApiKey && config.apiKey.trim().isEmpty) {
      throw const AiGatewayException(
        AiErrorCode.notConfigured,
        'API key is required for this provider.',
      );
    }
    return uri;
  }

  Future<Map<String, Object?>> _postJson(
    Uri uri,
    Map<String, Object?> payload,
  ) async {
    final client = _httpClientFactory()..connectionTimeout = timeout;
    try {
      final request = await client.postUrl(uri).timeout(timeout);
      request.headers.contentType = ContentType.json;
      request.headers.set(HttpHeaders.acceptHeader, 'application/json');

      if (config.preset.usesSupabaseAuth) {
        final token = accessTokenProvider?.call()?.trim() ?? '';
        request.headers.set('apikey', syncConfig!.publishableKey);
        request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');
      } else {
        final key = config.apiKey.trim();
        if (key.isNotEmpty) {
          request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $key');
        }
        if (config.preset == AiProviderPreset.openRouter) {
          request.headers.set(
            'HTTP-Referer',
            'https://github.com/Kevixx/Scandaglio',
          );
          request.headers.set('X-Title', 'Scandaglio');
        }
      }

      request.add(utf8.encode(jsonEncode(payload)));
      final response = await request.close().timeout(timeout);
      final body = await utf8.decodeStream(response).timeout(timeout);

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw _mapHttpError(response.statusCode, body);
      }

      final Object? decoded;
      try {
        decoded = jsonDecode(body);
      } on FormatException catch (error) {
        throw AiGatewayException(
          AiErrorCode.invalidResponse,
          'Non-JSON completion response: $error',
        );
      }
      if (decoded is! Map<String, Object?>) {
        throw const AiGatewayException(
          AiErrorCode.invalidResponse,
          'Unexpected JSON response root.',
        );
      }
      return decoded;
    } on AiGatewayException {
      rethrow;
    } on Object catch (error) {
      throw AiGatewayException(
        AiErrorCode.networkError,
        'Network failure contacting $uri: $error',
      );
    } finally {
      client.close(force: true);
    }
  }

  AiGatewayException _mapHttpError(int statusCode, String body) {
    final detail = body.length > 240 ? body.substring(0, 240) : body;
    if (statusCode == HttpStatus.unauthorized ||
        statusCode == HttpStatus.forbidden) {
      return AiGatewayException(
        config.preset.usesSupabaseAuth
            ? AiErrorCode.authRequired
            : AiErrorCode.invalidApiKey,
        'HTTP $statusCode: $detail',
      );
    }
    if (statusCode == HttpStatus.notFound) {
      return AiGatewayException(
        AiErrorCode.modelNotFound,
        'HTTP 404: $detail',
      );
    }
    if (statusCode == HttpStatus.tooManyRequests) {
      return AiGatewayException(
        AiErrorCode.rateLimited,
        'HTTP 429: $detail',
      );
    }
    return AiGatewayException(
      AiErrorCode.serverError,
      'HTTP $statusCode: $detail',
    );
  }

  String? _extractAssistantText(Map<String, Object?> response) {
    final choices = response['choices'];
    if (choices is List && choices.isNotEmpty) {
      final first = choices.first;
      if (first is Map<String, Object?>) {
        final message = first['message'];
        if (message is Map<String, Object?>) {
          final content = message['content'];
          if (content is String) return content;
          if (content is List) {
            final buffer = StringBuffer();
            for (final part in content) {
              if (part is Map<String, Object?> && part['text'] is String) {
                buffer.write(part['text']);
              }
            }
            return buffer.toString();
          }
        }
      }
    }
    // Support simplified `{ "content": "..." }` proxy responses too.
    final directContent = response['content'];
    if (directContent is String) return directContent;
    return null;
  }

  String _serializeHistoryMessage(AiChatMessage message) {
    final draft = message.draft;
    if (message.role != AiChatRole.assistant || draft == null) {
      return message.text;
    }
    return jsonEncode({
      'message': message.text,
      'recipe': {
        'name': draft.name,
        'portions': draft.portions.toString(),
        if (draft.notes.isNotEmpty) 'notes': draft.notes,
        if (draft.suggestedMenuPrice != null)
          'suggested_menu_price': draft.suggestedMenuPrice!.amount.toString(),
        'lines': [
          for (final line in draft.lines)
            {
              'ingredient_name': line.ingredientName,
              'quantity': line.quantity.amount.toString(),
              'unit': line.quantity.unit.code,
              if (line.unitPrice != null)
                'unit_price': line.unitPrice!.amount.toString(),
              if (line.priceUnit != null) 'price_unit': line.priceUnit!.code,
            },
        ],
      },
    });
  }
}
