/// Failure raised when fetching release metadata from an upstream feed fails
/// (offline, timeout, rate limit, or unexpected response).
final class ReleaseFeedException implements Exception {
  /// Creates a [ReleaseFeedException] with a technical [message] and optional
  /// HTTP [statusCode].
  const ReleaseFeedException(this.message, {this.statusCode});

  /// Diagnostic description (not displayed directly to end users).
  final String message;

  /// HTTP status code if the server returned an error response.
  final int? statusCode;

  @override
  String toString() => statusCode == null
      ? 'ReleaseFeedException: $message'
      : 'ReleaseFeedException($statusCode): $message';
}
