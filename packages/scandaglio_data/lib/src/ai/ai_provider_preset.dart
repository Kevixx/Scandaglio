/// Built-in OpenAI-compatible AI provider presets for Scandaglio (US-308).
///
/// Users can switch providers or models at runtime in Settings without code
/// changes to test free cloud tiers, Featherless models, local Ollama, or
/// Scandaglio's hosted Supabase Edge Function proxy.
enum AiProviderPreset {
  /// Hosted Supabase Edge Function (`/functions/v1/recipe-assistant`) keeping
  /// provider API keys server-side across iPhone, MacBook, and Linux.
  supabaseEndpoint(
    id: 'supabase_endpoint',
    defaultBaseUrl: '',
    defaultModel: '',
    suggestedModels: [],
    requiresApiKey: false,
    usesSupabaseAuth: true,
  ),

  /// Google AI Studio (generous permanent free tier, OpenAI-compatible).
  gemini(
    id: 'gemini',
    defaultBaseUrl: 'https://generativelanguage.googleapis.com/v1beta/openai',
    defaultModel: 'gemini-2.5-flash',
    suggestedModels: ['gemini-2.5-flash', 'gemini-2.5-pro'],
    requiresApiKey: true,
    usesSupabaseAuth: false,
  ),

  /// Groq LPU inference (fast free tier with rate limits).
  groq(
    id: 'groq',
    defaultBaseUrl: 'https://api.groq.com/openai/v1',
    defaultModel: 'llama-3.3-70b-versatile',
    suggestedModels: ['llama-3.3-70b-versatile', 'llama-3.1-8b-instant'],
    requiresApiKey: true,
    usesSupabaseAuth: false,
  ),

  /// OpenRouter unified gateway with `:free` model pool.
  openRouter(
    id: 'openrouter',
    defaultBaseUrl: 'https://openrouter.ai/api/v1',
    defaultModel: 'openrouter/free',
    suggestedModels: [
      'openrouter/free',
      'meta-llama/llama-3.3-70b-instruct:free',
      'google/gemma-3-27b-it:free',
    ],
    requiresApiKey: true,
    usesSupabaseAuth: false,
  ),

  /// Featherless.ai catalog of 50,000+ Hugging Face checkpoints.
  featherless(
    id: 'featherless',
    defaultBaseUrl: 'https://api.featherless.ai/v1',
    defaultModel: 'Qwen/Qwen2.5-32B-Instruct',
    suggestedModels: [
      'Qwen/Qwen2.5-32B-Instruct',
      'meta-llama/Llama-3.3-70B-Instruct',
      'mistralai/Mistral-Small-24B-Instruct-2501',
    ],
    requiresApiKey: true,
    usesSupabaseAuth: false,
  ),

  /// Hugging Face Inference Providers OpenAI-compatible router.
  huggingFace(
    id: 'huggingface',
    defaultBaseUrl: 'https://router.huggingface.co/v1',
    defaultModel: 'Qwen/Qwen2.5-72B-Instruct:fastest',
    suggestedModels: [
      'Qwen/Qwen2.5-72B-Instruct:fastest',
      'meta-llama/Llama-3.3-70B-Instruct:fastest',
      'deepseek-ai/DeepSeek-R1:fastest',
    ],
    requiresApiKey: true,
    usesSupabaseAuth: false,
  ),

  /// Local Ollama server (or Omarchy Ollama over Tailscale — no key needed).
  ollama(
    id: 'ollama',
    defaultBaseUrl: 'http://127.0.0.1:11434/v1',
    defaultModel: 'qwen2.5:7b',
    suggestedModels: ['qwen2.5:7b', 'qwen3:8b', 'gemma3:12b', 'llama3.1:8b'],
    requiresApiKey: false,
    usesSupabaseAuth: false,
  ),

  /// Any other OpenAI-compatible endpoint (Cerebras, Mistral, LM Studio, etc.).
  custom(
    id: 'custom',
    defaultBaseUrl: '',
    defaultModel: '',
    suggestedModels: [],
    requiresApiKey: false,
    usesSupabaseAuth: false,
  );

  const AiProviderPreset({
    required this.id,
    required this.defaultBaseUrl,
    required this.defaultModel,
    required this.suggestedModels,
    required this.requiresApiKey,
    required this.usesSupabaseAuth,
  });

  /// Stable serialized identifier.
  final String id;

  /// Canonical OpenAI-compatible base URL (without trailing `/chat/completions`).
  final String defaultBaseUrl;

  /// Recommended starter model ID for recipe costing drafts.
  final String defaultModel;

  /// One-tap model choices displayed in Settings for fast testing.
  final List<String> suggestedModels;

  /// Whether an API key must be supplied to call this provider directly.
  final bool requiresApiKey;

  /// Whether requests authenticate via the active Supabase session JWT.
  final bool usesSupabaseAuth;

  /// Parses a persisted or environment preset [raw] string cleanly.
  static AiProviderPreset fromId(String? raw) {
    final token = raw?.trim().toLowerCase() ?? '';
    return switch (token) {
      'supabase' || 'supabase_endpoint' || 'edge' => supabaseEndpoint,
      'gemini' || 'google' => gemini,
      'groq' => groq,
      'openrouter' || 'open_router' => openRouter,
      'featherless' => featherless,
      'huggingface' || 'hugging_face' || 'hf' => huggingFace,
      'ollama' => ollama,
      'custom' => custom,
      _ => gemini,
    };
  }
}
