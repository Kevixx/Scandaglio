/// Domain-safe error classification for AI provider requests, localized in UI.
enum AiErrorCode {
  /// Provider URL, model, or required API key has not been configured yet.
  notConfigured,

  /// Supabase Edge Endpoint requires the user to sign in first.
  authRequired,

  /// Provider rejected the API key or bearer token (HTTP 401/403).
  invalidApiKey,

  /// Provider rate limit or free-tier quota reached (HTTP 429).
  rateLimited,

  /// Requested model or endpoint path was not found (HTTP 404).
  modelNotFound,

  /// Device is offline, Ollama is not running, or the request timed out.
  networkError,

  /// Provider returned an empty or unreadable completion payload.
  invalidResponse,

  /// Upstream server returned a 5xx or unmapped error response.
  serverError,
}

/// Typed exception raised by AI gateway adapters.
final class AiGatewayException implements Exception {
  /// Creates an [AiGatewayException] with a typed [code] and optional [detail].
  const AiGatewayException(this.code, [this.detail = '']);

  /// Localized-friendly error category.
  final AiErrorCode code;

  /// Diagnostic detail for debugging (never shown raw as the sole message).
  final String detail;

  @override
  String toString() => detail.isEmpty
      ? 'AiGatewayException(${code.name})'
      : 'AiGatewayException(${code.name}): $detail';
}
