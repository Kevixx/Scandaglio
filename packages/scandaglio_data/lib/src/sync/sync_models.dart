import 'package:meta/meta.dart';

/// Authenticated cloud user metadata.
@immutable
final class CloudUser {
  const CloudUser({required this.id, required this.email});

  final String id;
  final String email;

  @override
  bool operator ==(Object other) =>
      other is CloudUser && other.id == id && other.email == email;

  @override
  int get hashCode => Object.hash(id, email);
}

/// Locale-independent authentication failure codes localized by the UI.
enum AuthFailureCode {
  invalidCredentials,
  emailNotConfirmed,
  userAlreadyExists,
  weakPassword,
  samePassword,
  invalidEmail,
  rateLimited,
  network,
  notConfigured,
  unknown,
}

/// Outcome of a sign-in or sign-up request.
sealed class AuthResult {
  const AuthResult();
}

/// User is signed in with an active session.
final class AuthSignedIn extends AuthResult {
  const AuthSignedIn(this.user);

  final CloudUser user;
}

/// Account was created and awaits email confirmation before signing in.
final class AuthConfirmationRequired extends AuthResult {
  const AuthConfirmationRequired(this.email);

  final String email;
}

/// Sign-in or sign-up failed with a structured [code].
final class AuthFailure extends AuthResult {
  const AuthFailure(this.code, [this.detail]);

  final AuthFailureCode code;
  final String? detail;
}

/// Locale-independent sync failure codes localized by the UI.
enum SyncFailureCode {
  offline,
  unauthenticated,
  notConfigured,
  remoteError,
}

/// Current lifecycle phase of cloud synchronization.
enum SyncPhase {
  idle,
  syncing,
  synced,
  offline,
  error,
}

/// Raw row maps transferred between Drift SQLite and Supabase Postgres.
@immutable
final class SyncPayload {
  const SyncPayload({
    this.workspaces = const [],
    this.ingredients = const [],
    this.purchases = const [],
    this.purchaseLines = const [],
    this.recipes = const [],
    this.recipeLines = const [],
    this.maxServerUpdatedAt,
  });

  static const SyncPayload empty = SyncPayload();

  final List<Map<String, Object?>> workspaces;
  final List<Map<String, Object?>> ingredients;
  final List<Map<String, Object?>> purchases;
  final List<Map<String, Object?>> purchaseLines;
  final List<Map<String, Object?>> recipes;
  final List<Map<String, Object?>> recipeLines;

  /// Latest server-side `server_updated_at` watermark across all pulled rows.
  final DateTime? maxServerUpdatedAt;

  /// Total rows across all 6 synced tables.
  int get totalRowCount =>
      workspaces.length +
      ingredients.length +
      purchases.length +
      purchaseLines.length +
      recipes.length +
      recipeLines.length;

  /// Whether no rows are present in this payload.
  bool get isEmpty => totalRowCount == 0;
}

/// Result of a single synchronization cycle.
@immutable
final class SyncOutcome {
  const SyncOutcome({
    required this.workspaceId,
    required this.pushedCount,
    required this.pulledCount,
    required this.workspaceSwitched,
    required this.syncedAt,
  });

  final String workspaceId;
  final int pushedCount;
  final int pulledCount;
  final bool workspaceSwitched;
  final DateTime syncedAt;
}

/// Immutable snapshot observed by the presentation layer.
@immutable
final class SyncStatus {
  const SyncStatus({
    required this.isConfigured,
    this.user,
    this.activeWorkspaceId,
    this.phase = SyncPhase.idle,
    this.lastSyncedAt,
    this.failureCode,
    this.failureDetail,
    this.localResetEpoch = 0,
  });

  final bool isConfigured;
  final CloudUser? user;
  final String? activeWorkspaceId;
  final SyncPhase phase;
  final DateTime? lastSyncedAt;
  final SyncFailureCode? failureCode;
  final String? failureDetail;

  /// Incremented whenever local SQLite data is wiped so downstream workspace
  /// providers re-seed cleanly without circular Riverpod invalidation.
  final int localResetEpoch;

  bool get isSignedIn => user != null;

  SyncStatus copyWith({
    bool? isConfigured,
    CloudUser? user,
    bool clearUser = false,
    String? activeWorkspaceId,
    bool clearActiveWorkspaceId = false,
    SyncPhase? phase,
    DateTime? lastSyncedAt,
    bool clearLastSyncedAt = false,
    SyncFailureCode? failureCode,
    bool clearFailure = false,
    String? failureDetail,
    int? localResetEpoch,
  }) => SyncStatus(
    isConfigured: isConfigured ?? this.isConfigured,
    user: clearUser ? null : (user ?? this.user),
    activeWorkspaceId: clearActiveWorkspaceId
        ? null
        : (activeWorkspaceId ?? this.activeWorkspaceId),
    phase: phase ?? this.phase,
    lastSyncedAt: clearLastSyncedAt
        ? null
        : (lastSyncedAt ?? this.lastSyncedAt),
    failureCode: clearFailure ? null : (failureCode ?? this.failureCode),
    failureDetail: clearFailure ? null : (failureDetail ?? this.failureDetail),
    localResetEpoch: localResetEpoch ?? this.localResetEpoch,
  );
}
