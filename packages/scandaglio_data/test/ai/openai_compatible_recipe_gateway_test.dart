import 'dart:convert';
import 'dart:io';

import 'package:decimal/decimal.dart';
import 'package:scandaglio_core/scandaglio_core.dart';
import 'package:scandaglio_data/scandaglio_data.dart';
import 'package:test/test.dart';

Future<void> _respond(
  HttpRequest request,
  int statusCode,
  String body,
) async {
  request.response
    ..statusCode = statusCode
    ..headers.contentType = ContentType.json
    ..write(body);
  await request.response.close();
}

void main() {
  group('AiProviderPreset & AiEndpointConfig', () {
    test(
      'parses preset ids, resolves URLs, and persists via JSON store',
      () async {
        expect(
          AiProviderPreset.fromId('featherless'),
          AiProviderPreset.featherless,
        );
        expect(AiProviderPreset.fromId('hf'), AiProviderPreset.huggingFace);
        expect(
          AiProviderPreset.fromId('openrouter'),
          AiProviderPreset.openRouter,
        );
        expect(AiProviderPreset.fromId('ollama'), AiProviderPreset.ollama);
        expect(AiProviderPreset.fromId('groq'), AiProviderPreset.groq);
        expect(
          AiProviderPreset.fromId('supabase'),
          AiProviderPreset.supabaseEndpoint,
        );
        expect(AiProviderPreset.fromId('custom'), AiProviderPreset.custom);
        expect(AiProviderPreset.fromId('unknown'), AiProviderPreset.gemini);

        final envResolved = AiEndpointConfig.resolve(
          rawProvider: 'featherless',
          rawModel: 'google/gemma-4-31B-it',
          rawApiKey: 'rc_key_123',
        );
        expect(envResolved.preset, AiProviderPreset.featherless);
        expect(
          envResolved.resolvedEndpointUri().toString(),
          'https://api.featherless.ai/v1/chat/completions',
        );
        expect(envResolved.isConfigured(), isTrue);

        final emptyEnv = AiEndpointConfig.fromEnvironment();
        expect(emptyEnv.preset, AiProviderPreset.gemini);

        // When Supabase is configured and no explicit client provider is set,
        // Scandaglio defaults to the built-in Supabase Edge Function (even if a
        // server-side AI_API_KEY is present in `.env`).
        const prodSync = SyncConfig(
          url: 'https://demo.supabase.co',
          publishableKey: 'sb_publishable_123',
        );
        final cloudDefault = AiEndpointConfig.resolve(
          rawApiKey: 'rc_server_only_key',
          syncConfig: prodSync,
        );
        expect(cloudDefault.preset, AiProviderPreset.supabaseEndpoint);
        expect(cloudDefault.apiKey, isEmpty);
        expect(cloudDefault.isConfigured(syncConfig: prodSync), isTrue);

        final customUrlOnly = AiEndpointConfig.resolve(
          rawBaseUrl: 'http://127.0.0.1:1234/v1/chat/completions',
          rawModel: 'local-model',
        );
        expect(customUrlOnly.preset, AiProviderPreset.custom);
        expect(
          customUrlOnly.resolvedEndpointUri().toString(),
          'http://127.0.0.1:1234/v1/chat/completions',
        );

        final dir = await Directory.systemTemp.createTemp('scandaglio_ai_cfg_');
        addTearDown(() => dir.delete(recursive: true));
        final file = File('${dir.path}/ai_config.json');
        final store = FileAiEndpointConfigStore(file);
        expect(await store.load(), isNull);

        await store.save(envResolved);
        final loaded = await store.load();
        expect(loaded, envResolved);
        expect(loaded.hashCode, envResolved.hashCode);
        expect(loaded!.copyWith(model: 'other').model, 'other');

        await file.writeAsString('{broken');
        expect(await store.load(), isNull);

        final memStore = InMemoryAiEndpointConfigStore();
        expect(await memStore.load(), isNull);
        await memStore.save(envResolved);
        expect(await memStore.load(), envResolved);
      },
    );

    test('resolves Supabase Edge Function URI and readiness', () {
      final cfg = AiEndpointConfig.forPreset(AiProviderPreset.supabaseEndpoint);
      expect(cfg.isConfigured(), isFalse);

      const syncCfg = SyncConfig(
        url: 'https://demo.supabase.co/',
        publishableKey: 'sb_publishable_123',
      );
      expect(
        cfg.resolvedEndpointUri(syncConfig: syncCfg).toString(),
        'https://demo.supabase.co/functions/v1/recipe-assistant',
      );
      expect(cfg.isConfigured(syncConfig: syncCfg), isTrue);
    });
  });

  group('OpenAiCompatibleRecipeGateway (HTTP stub integration)', () {
    late HttpServer server;
    late Future<void> Function(HttpRequest request, String body) handler;

    setUp(() async {
      handler = (req, _) => _respond(req, HttpStatus.notFound, '{}');
      server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0)
        ..listen((request) async {
          final body = await utf8.decodeStream(request);
          await handler(request, body);
        });
    });

    tearDown(() async {
      await server.close(force: true);
    });

    String baseUrl() => 'http://${server.address.address}:${server.port}/v1';

    test(
      'sends OpenAI chat completion request with history and parses draft',
      () async {
        String? capturedPath;
        String? capturedAuth;
        String? capturedReferer;
        Map<String, Object?>? capturedJson;

        handler = (req, body) async {
          capturedPath = req.uri.path;
          capturedAuth = req.headers.value(HttpHeaders.authorizationHeader);
          capturedReferer = req.headers.value('HTTP-Referer');
          capturedJson = jsonDecode(body) as Map<String, Object?>;
          await _respond(
            req,
            HttpStatus.ok,
            jsonEncode({
              'choices': [
                {
                  'message': {
                    'role': 'assistant',
                    'content': jsonEncode({
                      'message': 'Updated Carbonara for 2 portions.',
                      'recipe': {
                        'name': 'Spaghetti alla Carbonara',
                        'portions': 2,
                        'lines': [
                          {
                            'ingredient_name': 'Spaghetti',
                            'quantity': 200,
                            'unit': 'g',
                            'unit_price': 1.8,
                            'price_unit': 'kg',
                          },
                        ],
                      },
                    }),
                  },
                },
              ],
            }),
          );
        };

        final gateway = OpenAiCompatibleRecipeGateway(
          config: AiEndpointConfig(
            preset: AiProviderPreset.openRouter,
            baseUrl: baseUrl(),
            model: 'meta-llama/llama-3.3-70b-instruct:free',
            apiKey: 'or-secret',
          ),
        );

        final response = await gateway.generateDraft(
          AiDraftRequest(
            messages: [
              const AiChatMessage(role: AiChatRole.user, text: 'Carbonara'),
              AiChatMessage(
                role: AiChatRole.assistant,
                text: '1 portion draft.',
                draft: AiRecipeDraft(
                  name: 'Carbonara',
                  portions: Decimal.one,
                  notes: 'Al dente',
                  suggestedMenuPrice: Money.parse('12', 'EUR'),
                  lines: [
                    AiRecipeLineDraft(
                      ingredientName: 'Spaghetti',
                      quantity: Quantity(Decimal.fromInt(100), Unit.gram),
                      unitPrice: Money.parse('1.8', 'EUR'),
                      priceUnit: Unit.kilogram,
                    ),
                  ],
                ),
              ),
              const AiChatMessage(
                role: AiChatRole.user,
                text: 'Double it to 2 portions',
              ),
            ],
            currency: 'EUR',
            localeCode: 'en',
            existingIngredientNames: const ['Spaghetti'],
          ),
        );

        expect(capturedPath, '/v1/chat/completions');
        expect(capturedAuth, 'Bearer or-secret');
        expect(capturedReferer, 'https://github.com/Kevixx/Scandaglio');
        expect(
          capturedJson!['model'],
          'meta-llama/llama-3.3-70b-instruct:free',
        );
        expect(response.assistantMessage, 'Updated Carbonara for 2 portions.');
        expect(response.draft?.portions, Decimal.fromInt(2));
        expect(response.draft?.lines.single.ingredientName, 'Spaghetti');
      },
    );

    test(
      'supports Supabase Edge Endpoint headers, multipart text, and test probe',
      () async {
        String? capturedPath;
        String? capturedApiKey;
        String? capturedAuth;

        handler = (req, _) async {
          capturedPath = req.uri.path;
          capturedApiKey = req.headers.value('apikey');
          capturedAuth = req.headers.value(HttpHeaders.authorizationHeader);
          await _respond(
            req,
            HttpStatus.ok,
            jsonEncode({
              'choices': [
                {
                  'message': {
                    'content': [
                      {'type': 'text', 'text': 'OK'},
                    ],
                  },
                },
              ],
            }),
          );
        };

        final gateway = OpenAiCompatibleRecipeGateway(
          config: AiEndpointConfig.forPreset(AiProviderPreset.supabaseEndpoint),
          syncConfig: SyncConfig(
            url: 'http://${server.address.address}:${server.port}',
            publishableKey: 'sb_publishable_demo',
          ),
          accessTokenProvider: () => 'user-jwt-abc',
        );

        await gateway.testConnection();
        expect(capturedPath, '/functions/v1/recipe-assistant');
        expect(capturedApiKey, 'sb_publishable_demo');
        expect(capturedAuth, 'Bearer user-jwt-abc');

        // Also supports simplified `{ "content": "OK" }` proxy format.
        handler = (req, _) => _respond(
          req,
          HttpStatus.ok,
          jsonEncode({'content': 'OK'}),
        );
        await gateway.testConnection();
      },
    );

    test(
      'supports keyless local Ollama and validates missing configuration',
      () async {
        String? capturedAuth;
        handler = (req, _) async {
          capturedAuth = req.headers.value(HttpHeaders.authorizationHeader);
          await _respond(
            req,
            HttpStatus.ok,
            jsonEncode({
              'choices': [
                {
                  'message': {'content': 'OK'},
                },
              ],
            }),
          );
        };

        final ollamaGateway = OpenAiCompatibleRecipeGateway(
          config: AiEndpointConfig(
            preset: AiProviderPreset.ollama,
            baseUrl: baseUrl(),
            model: 'qwen2.5:7b',
          ),
        );
        await ollamaGateway.testConnection();
        expect(capturedAuth, isNull);

        // Missing API key on Featherless -> notConfigured
        final missingKey = OpenAiCompatibleRecipeGateway(
          config: AiEndpointConfig.forPreset(AiProviderPreset.featherless),
        );
        await expectLater(
          missingKey.testConnection(),
          throwsA(
            isA<AiGatewayException>().having(
              (e) => e.code,
              'code',
              AiErrorCode.notConfigured,
            ),
          ),
        );

        // Missing session JWT on Supabase Edge Endpoint -> authRequired
        final noJwt = OpenAiCompatibleRecipeGateway(
          config: AiEndpointConfig.forPreset(AiProviderPreset.supabaseEndpoint),
          syncConfig: const SyncConfig(
            url: 'https://demo.supabase.co',
            publishableKey: 'sb_publishable_demo',
          ),
        );
        await expectLater(
          noJwt.testConnection(),
          throwsA(
            isA<AiGatewayException>().having(
              (e) => e.code,
              'code',
              AiErrorCode.authRequired,
            ),
          ),
        );

        // Missing Supabase config on Supabase Edge Endpoint -> notConfigured
        final noSb = OpenAiCompatibleRecipeGateway(
          config: AiEndpointConfig.forPreset(AiProviderPreset.supabaseEndpoint),
        );
        await expectLater(
          noSb.testConnection(),
          throwsA(
            isA<AiGatewayException>().having(
              (e) => e.code,
              'code',
              AiErrorCode.notConfigured,
            ),
          ),
        );

        // Missing model on custom endpoint -> notConfigured
        final noModel = OpenAiCompatibleRecipeGateway(
          config: AiEndpointConfig(
            preset: AiProviderPreset.custom,
            baseUrl: baseUrl(),
          ),
        );
        await expectLater(
          noModel.testConnection(),
          throwsA(
            isA<AiGatewayException>().having(
              (e) => e.code,
              'code',
              AiErrorCode.notConfigured,
            ),
          ),
        );
      },
    );

    test(
      'maps HTTP 401, 404, 429, 500, malformed JSON, and network failures',
      () async {
        final gateway = OpenAiCompatibleRecipeGateway(
          config: AiEndpointConfig(
            preset: AiProviderPreset.featherless,
            baseUrl: baseUrl(),
            model: 'Qwen/Qwen2.5-32B-Instruct',
            apiKey: 'bad-key',
          ),
        );

        for (final (status, expected) in [
          (HttpStatus.unauthorized, AiErrorCode.invalidApiKey),
          (HttpStatus.notFound, AiErrorCode.modelNotFound),
          (HttpStatus.tooManyRequests, AiErrorCode.rateLimited),
          (HttpStatus.internalServerError, AiErrorCode.serverError),
        ]) {
          handler = (req, _) => _respond(req, status, 'error body');
          await expectLater(
            gateway.testConnection(),
            throwsA(
              isA<AiGatewayException>()
                  .having((e) => e.code, 'code', expected)
                  .having(
                    (e) => e.toString(),
                    'toString',
                    contains(expected.name),
                  ),
            ),
          );
        }

        // Malformed JSON
        handler = (req, _) => _respond(req, HttpStatus.ok, '{not json');
        await expectLater(
          gateway.testConnection(),
          throwsA(
            isA<AiGatewayException>().having(
              (e) => e.code,
              'code',
              AiErrorCode.invalidResponse,
            ),
          ),
        );

        // Empty completion
        handler = (req, _) => _respond(req, HttpStatus.ok, '{"choices":[]}');
        await expectLater(
          gateway.testConnection(),
          throwsA(
            isA<AiGatewayException>().having(
              (e) => e.code,
              'code',
              AiErrorCode.invalidResponse,
            ),
          ),
        );

        // Unreachable host -> networkError
        final dead = OpenAiCompatibleRecipeGateway(
          config: const AiEndpointConfig(
            preset: AiProviderPreset.ollama,
            baseUrl: 'http://127.0.0.1:1/v1',
            model: 'qwen2.5:7b',
          ),
          timeout: const Duration(milliseconds: 500),
        );
        await expectLater(
          dead.testConnection(),
          throwsA(
            isA<AiGatewayException>().having(
              (e) => e.code,
              'code',
              AiErrorCode.networkError,
            ),
          ),
        );
      },
    );
  });
}
