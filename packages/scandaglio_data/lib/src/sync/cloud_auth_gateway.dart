import 'dart:convert';
import 'dart:io';

import 'package:meta/meta.dart';
import 'package:scandaglio_data/src/sync/sync_models.dart';

/// Stored refresh/access tokens persisted per device for offline-friendly auth.
@immutable
final class StoredAuthSession {
  const StoredAuthSession({
    required this.refreshToken,
    required this.userId,
    required this.email,
    this.accessToken,
  });

  factory StoredAuthSession.fromJson(Map<String, Object?> json) =>
      StoredAuthSession(
        refreshToken: json['refreshToken'] as String? ?? '',
        accessToken: json['accessToken'] as String?,
        userId: json['userId'] as String? ?? '',
        email: json['email'] as String? ?? '',
      );

  final String refreshToken;
  final String? accessToken;
  final String userId;
  final String email;

  bool get isValid =>
      refreshToken.isNotEmpty && userId.isNotEmpty && email.isNotEmpty;

  CloudUser get user => CloudUser(id: userId, email: email);

  Map<String, Object?> toJson() => {
    'refreshToken': refreshToken,
    'accessToken': accessToken,
    'userId': userId,
    'email': email,
  };
}

/// Persistence port for [StoredAuthSession].
abstract interface class AuthSessionStore {
  Future<StoredAuthSession?> load();
  Future<void> save(StoredAuthSession session);
  Future<void> clear();
}

/// JSON file store for [StoredAuthSession] (zero native plugin dependencies).
final class FileAuthSessionStore implements AuthSessionStore {
  const FileAuthSessionStore(this._file);

  final File _file;

  @override
  Future<StoredAuthSession?> load() async {
    if (!_file.existsSync()) return null;
    try {
      final decoded = jsonDecode(await _file.readAsString());
      if (decoded is Map<String, Object?>) {
        final session = StoredAuthSession.fromJson(decoded);
        return session.isValid ? session : null;
      }
    } on Object {
      // Ignore corrupt session file and require fresh sign-in.
    }
    return null;
  }

  @override
  Future<void> save(StoredAuthSession session) async {
    await _file.writeAsString(jsonEncode(session.toJson()));
  }

  @override
  Future<void> clear() async {
    if (_file.existsSync()) {
      await _file.delete();
    }
  }
}

/// In-memory [AuthSessionStore] for tests.
final class InMemoryAuthSessionStore implements AuthSessionStore {
  InMemoryAuthSessionStore([this._session]);

  StoredAuthSession? _session;

  @override
  Future<StoredAuthSession?> load() async => _session;

  @override
  Future<void> save(StoredAuthSession session) async {
    _session = session;
  }

  @override
  Future<void> clear() async {
    _session = null;
  }
}

/// Authentication port implemented by Supabase Auth and in-memory fakes.
abstract interface class CloudAuthGateway {
  /// Restores any persisted session (offline-safe).
  Future<void> restoreSession();

  /// Currently signed-in user, or `null`.
  CloudUser? get currentUser;

  /// Current bearer JWT access token for authenticated Edge Function calls.
  String? get currentAccessToken;

  /// Broadcast stream of signed-in user changes.
  Stream<CloudUser?> get authStateChanges;

  /// Signs in with email and password.
  Future<AuthResult> signIn({
    required String email,
    required String password,
  });

  /// Creates an account with email and password.
  Future<AuthResult> signUp({
    required String email,
    required String password,
  });

  /// Sends a password-recovery email pointing to the configured reset page.
  ///
  /// Returns `null` on success or an [AuthFailureCode] on failure.
  Future<AuthFailureCode?> resetPasswordForEmail({required String email});

  /// Updates the signed-in user's password.
  ///
  /// Returns `null` on success or an [AuthFailureCode] on failure.
  Future<AuthFailureCode?> updatePassword({required String newPassword});

  /// Signs out locally and revokes the active session if reachable.
  Future<void> signOut();

  /// Permanently deletes the signed-in cloud account (and its owned cloud
  /// workspaces) via the server-side `delete-account` Edge Function, returning
  /// `null` on success or an [AuthFailureCode] on failure.
  Future<AuthFailureCode?> deleteAccount();

  /// Releases underlying resources.
  Future<void> dispose();
}
