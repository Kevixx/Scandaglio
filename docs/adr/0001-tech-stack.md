# ADR 0001 — Technology stack

- **Status:** Accepted
- **Date:** 2026-12-22

## Context

Scandaglio must:

1. Run on **Linux (Omarchy / Hyprland, Wayland)** for day-to-day development and testing.
2. Ship on **macOS** (production) and **iOS** (next).
3. Stay open to **Android, Windows** (and possibly web) without a rewrite.
4. Work **offline** in a kitchen, and later **sync** a shared workspace across devices.
5. Do **exact money/quantity math** (no floating-point drift on invoices).
6. Be localized (English now, Italian next, more later).

## Options considered

| Option | Linux | macOS | iOS | Android | Windows | Notes |
|---|---|---|---|---|---|---|
| **Flutter (Dart)** | ✅ native (GTK) | ✅ | ✅ | ✅ | ✅ | One codebase, one UI, mature desktop + mobile, great test tooling, first-class i18n (ARB/ICU). |
| Kotlin Multiplatform + Compose MP | ✅ (JVM) | ✅ | ✅ | ✅ | ✅ | Strong, but heavier toolchain; desktop is JVM-based; smaller desktop ecosystem. |
| Tauri 2 + TypeScript | ⚠️ WebKitGTK | ✅ | ✅ | ✅ | ✅ | WebKitGTK on Wayland/NVIDIA has rendering quirks; mobile less mature. |
| SwiftUI (native) | ❌ | ✅ | ✅ | ❌ | ❌ | Best Apple feel, but impossible to test on Omarchy and closes Android/Windows. |
| React Native | ❌ desktop Linux | ⚠️ | ✅ | ✅ | ⚠️ | No Linux desktop target. |
| .NET MAUI / Avalonia | ❌ / ✅ | ✅ | ✅ | ✅ | ✅ | MAUI has no Linux; Avalonia mobile is less proven. |

## Decision

**Flutter + Dart**, structured as a Dart pub workspace (monorepo):

| Concern | Choice |
|---|---|
| UI | Flutter (Material 3, adaptive layouts; Cupertino touches on Apple) |
| State management / DI | Riverpod |
| Navigation | go_router |
| Local database | SQLite via **Drift** (typed queries, migrations, works on every target) |
| Money & quantities | `package:decimal` wrapped in `Money` / `Quantity` value objects — **never `double`** |
| IDs | UUID v7 (sortable, generated offline, sync-safe) |
| i18n | `flutter gen-l10n` + ARB files (ICU plurals/selects), `intl` for number/currency/date formats |
| Testing | `package:test` (core), `flutter_test` (widgets + goldens), `integration_test` (end-to-end), `mocktail` |
| Lints | `very_good_analysis` (strict) |
| Toolchain pinning | `mise` (already installed on Omarchy) |
| CI | GitHub Actions — Linux runner for tests, macOS runner for macOS/iOS builds |

### Sync (future, designed-for now)

- **Phase 1 – Local only:** SQLite on device.
- **Phase 2 – Backup:** JSON/CSV export/import.
- **Phase 3 – Shared workspace:** **PowerSync + Supabase (Postgres, Auth, Row-Level Security)**.
  PowerSync keeps a local SQLite replica on each device (offline-first) and syncs to Postgres;
  it has a Dart/Flutter SDK and runs on Apple, Android, Windows and Linux. Supabase can be cloud
  or self-hosted. CloudKit was rejected because it locks us to Apple.

To keep Phase 3 a drop-in, **every table from day one** has: `id` (UUID v7), `workspace_id`,
`created_at`, `updated_at` (UTC), `deleted_at` (soft delete). No auto-increment keys.

## Consequences

- ✅ Develop and run the real app on Omarchy; same code ships to macOS/iOS.
- ✅ Pure-Dart domain package is fast to unit-test and reusable (e.g. a future CLI or server).
- ⚠️ macOS/iOS builds and App Store signing require Xcode on a Mac (or a macOS CI runner).
- ⚠️ Flutter desktop look is not 100% native macOS; mitigated with adaptive widgets
  (`macos_ui` can be evaluated later if needed).
