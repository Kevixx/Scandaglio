# ADR 0002 — Direct Supabase + Local-First Drift Delta Sync

- **Status:** Accepted
- **Date:** 2026-12-24
- **Supersedes (sync section only):** [ADR 0001](0001-tech-stack.md)

## Context

`US-802` and `US-803` require syncing a restaurant workspace across **macOS**, **iOS (including SideStore sideloaded builds)**, and **Linux (Omarchy)** while remaining 100% offline-first and zero-cost.

ADR 0001 originally penciled in PowerSync + Supabase for Phase 3. Re-evaluating that choice before implementation surfaced three practical drawbacks for a small-restaurant MVP:

1. **Two hosted services to provision and maintain** (Supabase + PowerSync Cloud, with separate Sync Rules YAML and JWT bridging).
2. **Heavy native SQLite extension dependency** (`drift_sqlite_async` + `powersync` Rust/C extension across Linux, macOS, and iOS), increasing build complexity and risk for unsigned SideStore `.ipa` builds.
3. **Our existing Drift schema already carries all sync primitives** (`id` UUIDv7, `workspace_id`, UTC `created_at`/`updated_at`, soft-delete `deleted_at`, exact `Decimal` text columns).

## Decision

Use **direct Supabase (Postgres + Auth + Row-Level Security + Realtime)** paired with a **pure-Dart bidirectional delta sync engine** (`SyncEngine`) over our existing **Drift SQLite** database:

1. **Pure-Dart `package:supabase` in `scandaglio_data`** (not `supabase_flutter`), keeping `scandaglio_data` Flutter-free and avoiding native deep-link / Keychain plugins (`app_links`, `shared_preferences`) that complicate SideStore iOS builds and desktop Linux setups.
2. **Email + password authentication** persisted via a `GotrueAsyncStorage` file store in `getApplicationSupportDirectory()` alongside `scandaglio.sqlite`.
3. **Server-monotonic pull watermarks (`server_updated_at`)** maintained by a Postgres trigger (`clock_timestamp()`), preventing missed deltas when client clocks drift between Mac and iPhone.
4. **Last-Write-Wins (LWW) on `updated_at`** enforced both on Postgres (`BEFORE UPDATE` trigger ignores older writes) and in Drift SQLite (incoming remote rows never overwrite newer unsynced local rows).
5. **First-sign-in workspace reconciliation:** if a signed-in user already owns a cloud workspace, local rows created offline under an auto-generated placeholder workspace are re-homed into the cloud workspace before pushing, preventing duplicate workspaces and data loss.
6. **Least-privilege Postgres security:** RLS enabled on every table, `private.is_workspace_member(workspace_id)` helper in a non-exposed schema, zero `anon` grants, and no hard `DELETE` grants (soft delete via `deleted_at` only).
7. **Zero secrets in git:** `SUPABASE_URL` and `SUPABASE_PUBLISHABLE_KEY` are supplied via `--dart-define` / `--dart-define-from-file` (locally via git-ignored env file and in CI via GitHub Actions Secrets), with optional runtime entry in Settings for local builds.

## Consequences

- ✅ **One free service** (Supabase free tier) powers Auth, Postgres, RLS, and Realtime across Linux, macOS, and iOS.
- ✅ **100% offline-first:** every read and write hits local Drift SQLite immediately; sync runs opportunistically on startup, local changes, Realtime events, and manual trigger.
- ✅ **Fully unit-testable in pure Dart:** `RemoteSyncGateway` and `CloudAuthGateway` interfaces allow testing push/pull, LWW conflicts, soft deletes, clock skew, and workspace re-homing against in-memory fakes with >90% coverage.
- ✅ **Compatible with PowerSync later:** the Postgres schema matches Drift 1:1 with UUIDv7 keys and soft deletes, so PowerSync can still be adopted later without a schema rewrite if multi-user conflict volume ever demands it.
- ⚠️ Row-level LWW means concurrent offline edits to different fields of the *same* row resolve to the latest `updated_at` timestamp (acceptable for a single chef/small kitchen team).
