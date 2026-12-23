# AGENTS.md — Rules for humans and AI coding agents

Read this file **before every task**. If a rule here conflicts with a habit, this file wins.
If you think a rule is wrong, propose a change to this file in the same PR — don't silently ignore it.

## 1. Project in one paragraph

**Scandaglio** is a restaurant-grade food-costing app: ingredients → purchases (shopping lists with prices)
→ recipes (1 or N portions) → cost per plate → pricing with margin/food-cost %/VAT → how many portions
the stock allows, limiting ingredient and leftovers. Flutter/Dart, local-first SQLite, sync later.
Targets: Linux (dev/test on Omarchy), macOS (production), iOS (next), Android/Windows (open).

Sources of truth:

| File | Purpose |
|---|---|
| `README.md` | Status, setup, roadmap, changelog — **living document** |
| `docs/USER_STORIES.md` | Backlog with IDs and status |
| `docs/DOMAIN.md` | Glossary, formulas, worked example (test oracle) |
| `docs/adr/` | Architecture Decision Records — one file per significant decision |

## 2. Golden rules (non-negotiable)

1. **Update docs in the same change:** tick the story in `docs/USER_STORIES.md`, update `README.md`
   (status table + changelog). A change without doc updates is not done.
2. **Never use `double` for money, quantities or percentages.** Use the `Money`, `Quantity`,
   `Percentage` value objects (backed by `Decimal`). Round only at display time.
3. **No user-visible hard-coded strings.** Every string goes through `AppLocalizations` (see §7).
4. **Business logic lives in `scandaglio_core` (pure Dart).** Never in widgets, never in Drift DAOs.
5. **Tests come with code.** Domain logic is written test-first. No PR lowers coverage.
6. **Formulas must match `docs/DOMAIN.md`.** If you change a formula, change the doc and its test.
7. **Sync-ready data:** UUIDv7 ids, `workspace_id`, UTC `created_at`/`updated_at`, soft delete `deleted_at`.
8. **Small, reversible steps.** One story (or part of one) per PR. No drive-by refactors.
9. **Record significant decisions** as a new ADR (`docs/adr/NNNN-title.md`).

## 3. Tech stack

Flutter (stable, pinned via `mise`) · Dart 3 · Riverpod · go_router · Drift (SQLite) · `decimal` ·
`intl` + `flutter gen-l10n` · `test` / `flutter_test` / `integration_test` · `mocktail` ·
`very_good_analysis`. Future sync: PowerSync + Supabase. See `docs/adr/0001-tech-stack.md`.

Adding a dependency requires: maintained (recent release), supports all target platforms,
permissive license, and a one-line justification in the PR. Prefer the SDK over a package.

## 4. Repository structure

Dart pub workspace monorepo. Dependencies point **inwards only**: `app → data → core`.

```text
scandaglio/
├── AGENTS.md  README.md  mise.toml  pubspec.yaml (workspace root)  analysis_options.yaml
├── docs/
│   ├── USER_STORIES.md  DOMAIN.md
│   └── adr/0001-tech-stack.md
├── packages/
│   ├── scandaglio_core/            # PURE DART — no Flutter, no DB, no IO
│   │   ├── lib/src/
│   │   │   ├── shared/             # value objects: Money, Quantity, Unit, Percentage, Id, Result
│   │   │   ├── ingredients/        # entities + repository interfaces + use cases
│   │   │   ├── purchases/
│   │   │   ├── recipes/
│   │   │   ├── costing/            # calculators: RecipeCostCalculator, PriceSuggester…
│   │   │   └── production/         # PortionPlanner, LeftoverCalculator
│   │   ├── lib/scandaglio_core.dart   # public barrel export
│   │   └── test/                   # mirrors lib/src/
│   └── scandaglio_data/            # Drift DB, DAOs, mappers, repository implementations, (later) sync
│       ├── lib/src/{database,tables,daos,mappers,repositories}/
│       └── test/
└── apps/
    └── scandaglio_app/             # Flutter UI
        ├── lib/
        │   ├── main.dart
        │   ├── app/                # App widget, router, theme, DI/provider overrides
        │   ├── features/
        │   │   └── <feature>/      # ingredients, purchases, recipes, costing, production, settings
        │   │       ├── presentation/   # screens, widgets (dumb), view models/notifiers
        │   │       └── providers.dart  # Riverpod wiring for this feature
        │   ├── shared/widgets/     # reusable UI (MoneyField, QuantityField, ...)
        │   └── l10n/               # app_en.arb, app_it.arb (+ generated)
        ├── test/                   # widget + golden tests, mirrors lib/
        └── integration_test/       # end-to-end flows
```

Conventions:

- **Feature-first** folders; inside a feature, layer-first.
- File names `snake_case.dart`; one public type per file; file name = type name.
- A file > ~300 lines or a widget `build` > ~80 lines is a smell → split.
- Import across packages only through the barrel (`package:scandaglio_core/scandaglio_core.dart`),
  never `lib/src/...` of another package.

## 5. Architecture (Clean / Hexagonal)

- **Domain (core):** entities, value objects, repository **interfaces**, use cases, calculators.
  Deterministic and pure. Time and ids come from injected `Clock` and `IdGenerator`.
- **Data:** implements core interfaces with Drift. Maps DB rows ↔ domain entities (mappers are tested).
- **Presentation (app):** widgets render state; notifiers call use cases. Widgets contain no math.
- Errors: domain returns `Result<T, Failure>` (sealed classes) for expected failures (validation,
  not found, unit mismatch). Exceptions only for programmer errors/bugs.
- Immutability by default: `final` fields, `copyWith`, `const` constructors, unmodifiable collections.
- Prefer Dart 3 `sealed` classes, records and pattern matching over flags and `dynamic`.

## 6. SOLID — applied to this codebase

| Principle | Rule here | Example |
|---|---|---|
| **S** — Single Responsibility | One reason to change per class. | `RecipeCostCalculator` only computes cost; `PriceSuggester` only computes prices; `MoneyFormatter` only formats. |
| **O** — Open/Closed | Extend by adding classes, not editing `switch`es scattered around. | Costing methods implement `CostingStrategy` (`LastPriceStrategy`, `WeightedAverageStrategy`, later `FifoStrategy`). |
| **L** — Liskov Substitution | Every implementation honours the interface contract; shared contract tests run against each. | `InMemoryRecipeRepository` and `DriftRecipeRepository` pass the same `recipeRepositoryContract()` test suite. |
| **I** — Interface Segregation | Small, focused interfaces. | `IngredientReader` / `IngredientWriter` instead of one fat `IngredientService`. |
| **D** — Dependency Inversion | Core defines interfaces; outer layers implement them; wiring happens in Riverpod providers. | Use cases depend on `RecipeRepository` (abstract), never on Drift. |

Also: **KISS**, **YAGNI** (build the MVP story, not the imagined future), **DRY** for knowledge
(formulas live in one place), **composition over inheritance**, **tell-don't-ask** for entities.

## 7. Internationalization (i18n) & localization (l10n)

- Locales: `en` (template, complete), `it` (next), others later. Template file: `lib/l10n/app_en.arb`.
- **Every** user-visible string, including errors, tooltips and semantics labels, is an ARB key.
- When adding a key to `app_en.arb`, add it to **every** other ARB file too
  (an English copy is acceptable temporarily, but list it in the PR as "needs translation").
- Key naming: `featureContextMeaning` in lowerCamelCase, e.g. `recipesListEmptyTitle`,
  `costingMarginLabel`. Always add an `@key` entry with a `description` for translators.
- Use ICU for plurals/selects — never concatenate: `"{count, plural, =1{1 portion} other{{count} portions}}"`.
- Format numbers, money, percentages and dates with `intl` using the active locale
  (`NumberFormat.currency`, `NumberFormat.decimalPercentPattern`, `DateFormat`). Never `toString()` in UI.
- Domain code never contains display strings; it returns codes/enums/failures that the UI localizes.
- Units have localized display names; stored units are locale-independent codes (`g`, `ml`, `pc`).
- Layouts must survive ~40 % longer text (Italian/German) — no fixed-width text containers.
- Prepare for RTL by using `EdgeInsetsDirectional` / `AlignmentDirectional`.

## 8. Testing

Test pyramid and targets:

| Layer | Tool | Coverage target |
|---|---|---|
| `scandaglio_core` | `package:test` — unit, TDD, table-driven | **≥ 95 %** lines |
| `scandaglio_data` | `package:test` + in-memory Drift (`NativeDatabase.memory()`) | ≥ 85 % |
| `scandaglio_app` | `flutter_test` widget tests + goldens; `integration_test` for key flows | ≥ 70 % |

Rules:

- **TDD for all calculations.** The worked example in `docs/DOMAIN.md` is a mandatory test case.
- Name tests as behaviour: `test('cost per portion divides recipe cost by portions', ...)`.
- Arrange–Act–Assert; one behaviour per test; group by unit under test.
- Use test data builders (`aRecipe().withPortions(4).build()`) in `test/helpers/`.
- No real clock, network, filesystem or randomness in unit tests — inject fakes.
- Prefer fakes/in-memory implementations over mocks; use `mocktail` only at boundaries.
- Repository implementations run shared **contract tests** (Liskov).
- Edge cases to always consider: zero/negative quantities, yield 0 %/100 %, portions < 1,
  unit mismatch, missing price, sub-recipe cycles, very large/small decimals, rounding at .005.
- Widget tests run under at least `en` and `it` locales once Italian exists; goldens on one
  pinned platform/font setup.
- A bug fix starts with a failing test that reproduces it.

## 9. Code style

- `dart format` (default 80 cols) and `very_good_analysis`; **zero** analyzer warnings.
- Public APIs in `scandaglio_core` have `///` doc comments.
- No `print` — use a logger. No `!` null assertions without a comment explaining why it's safe.
- No `dynamic`, no `late` unless unavoidable, no global mutable state.
- Comments explain *why*, not *what*.

## 10. Data & persistence

- Every schema change = Drift migration + migration test + bump `schemaVersion`.
- Columns: `id TEXT PRIMARY KEY` (UUIDv7), `workspace_id`, `created_at`, `updated_at` (UTC ISO-8601/epoch ms),
  `deleted_at` nullable. Money stored as **integer minor units** or decimal **string** — never REAL.
- Never hard-delete user data in MVP; soft delete and filter.

## 11. UX & accessibility

- Adaptive: phone (iOS), tablet, desktop (Linux/macOS) — use breakpoints, not platform checks.
- Keyboard-friendly on desktop (tab order, shortcuts, Enter to save).
- Minimum 48×48 tap targets, sufficient contrast, `Semantics` labels on icon buttons.
- Numeric inputs accept both `,` and `.` decimal separators according to locale.

## 12. Security & privacy

- No secrets in the repo (use `--dart-define-from-file` with git-ignored env files).
- Business data (prices, suppliers) is sensitive: no analytics/telemetry without explicit opt-in.

## 13. Git workflow

- Conventional Commits: `feat(costing): suggest price from target margin (US-403)`.
- Branches: `feat/US-403-target-margin`, `fix/...`, `docs/...`, `chore/...`.
- Reference story IDs in commits and PRs.

## 14. Definition of Done

- [ ] Story acceptance criteria met; behaviour matches `docs/DOMAIN.md`.
- [ ] Tests added/updated; all tests green; coverage not reduced.
- [ ] `dart format` clean, analyzer zero issues.
- [ ] No hard-coded user-visible strings; ARB keys added to all locales.
- [ ] Runs on Linux (Omarchy); no platform-specific code without an abstraction.
- [ ] `docs/USER_STORIES.md` status updated; `README.md` status + changelog updated.
- [ ] ADR written if an architectural decision was made.

## 15. Commands (once scaffolded)

```bash
mise install                                   # install pinned Flutter/Dart
flutter pub get                                # resolve the whole workspace
dart format .                                  # format
flutter analyze                                # lint
(cd packages/scandaglio_core && dart test --coverage=coverage)
(cd packages/scandaglio_data && dart test)
(cd apps/scandaglio_app && flutter test)
(cd apps/scandaglio_app && flutter gen-l10n)
(cd apps/scandaglio_app && flutter run -d linux)
(cd packages/scandaglio_data && dart run build_runner build)  # Drift codegen
```
