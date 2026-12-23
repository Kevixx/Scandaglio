# Scandaglio

> *Scandaglio* (Italian): a sounding line — the tool sailors use to measure depth.
> This app measures the real cost behind every plate.

Restaurant-grade **food costing**: enter what you bought, write your recipes, and instantly see
the **cost of one plate**, the **price** needed for your target **margin**, and **how many portions**
your stock allows — with the limiting ingredient and the leftovers.

> [!NOTE]
> This README is a **living document**. It is updated with every change (see `AGENTS.md` §2).

---

## Status

**Phase:** 1 — MVP implemented and verified on Linux (Omarchy).

| Area | Status |
|---|---|
| Docs (README, AGENTS, user stories, domain, ADR) | ✅ Done |
| Tech stack decision (ADR 0001) | ✅ Accepted |
| Toolchain (`mise`) + monorepo scaffold + CI | ✅ Done |
| Core domain (`scandaglio_core` — 100% line coverage) | ✅ Done |
| Local database (`scandaglio_data` — Drift SQLite, Liskov contracts) | ✅ Done |
| Flutter UI (`scandaglio_app` — redesigned Light/Dark culinary theme, EN + IT) | ✅ Done |
| Italian localization (`app_it.arb`, runtime EN/IT switcher) | ✅ Done |
| macOS / iOS signed builds | ⬜ Next |
| Sync between devices (PowerSync + Supabase) | ⬜ Later |

Full backlog: [`docs/USER_STORIES.md`](docs/USER_STORIES.md) (32/60 stories done — all MVP stories + Italian + theme switcher + E1 unit conversions & filtering + per-recipe target food cost % complete).

## Features

Implemented so far:

- **Ingredients** with base unit (`g` / `ml` / `pc`), automatic unit conversion (`kg↔g`, `l↔dl↔cl↔ml`, `dz↔pc`), optional **density (`g/ml`) & weight per piece (`g/pc`)** for exact cross-dimension conversions (`mass ↔ volume ↔ count`), **yield %** (trim/waste: AP → EP), and **search & filtering by name, category, and supplier**.
- **Shopping lists / purchases** with pack pricing (`6 × 1 l` for `€12`), live AP unit cost preview (including cross-dimension conversion preview), supplier, date, and **inline ingredient creation**.
- **Recipes** for 1 portion (default) or N portions / batches, interactive **portion scaling**, optional per-recipe **Q-factor %**, and optional per-recipe **target food cost %** (overriding the workspace default).
- **Costing:** exact `Decimal` cost per portion with per-line share breakdown, cross-dimension conversion annotations, top-cost driver highlighting, and unpriced-ingredient warnings.
- **Pricing:** adjust each recipe's **target food cost %** inline (or reset to the workspace default), suggest net & menu (incl. VAT) prices by **adding a % on top of cost** or choosing a **target food cost %**, and analyze actual menu prices (profit/plate, food cost %, added % on cost, VAT) with live formulas shown right next to the numbers.
- **Production planning:** max portions possible from purchases, **runs out first** limiting ingredient highlight, and interactive **leftovers / shortages** planner for any target portion count.
- **Built-in guide & live formulas:** a dedicated **How it works** screen explaining the difference between Ingredients (pantry catalog, no prices), Purchases (where prices & stock live), and Recipes, plus inline help banners and live formula breakdowns across every calculation.
- **Delete with safety:** straightforward **Delete** actions everywhere (with safety checks preventing accidental deletion of ingredients still used in recipes or purchases).
- **Settings & i18n:** workspace currency, VAT % (default 10%), target food cost %, default Q-factor %, costing method (*Last price paid* or *Weighted average*), English localization (`AppLocalizations`), locale-aware formatting with `,` and `.` numeric input, light & dark themes.
- **One-click sample:** load the worked *Spaghetti alla carbonara* example from [`docs/DOMAIN.md`](docs/DOMAIN.md) directly from any empty state.

Planned next: Italian localization, sub-recipes, menu overview & PDF/CSV export, macOS/iOS release builds, and PowerSync + Supabase shared-workspace sync.

Formulas and worked example: [`docs/DOMAIN.md`](docs/DOMAIN.md)

## Platforms

| Platform | Role | Status |
|---|---|---|
| Linux (Omarchy / Hyprland) | Development & testing | ✅ Builds & runs |
| macOS | Production | 🟨 Runner scaffolded (build on macOS/Xcode) |
| iOS / iPadOS | Next | 🟨 Runner scaffolded (build on macOS/Xcode) |
| Android, Windows | Open for later | 🟨 Runners scaffolded |

## Tech stack

Flutter 3.50.3 + Dart 3.14 · Riverpod 3 · go_router · Drift (SQLite) · `decimal` · `intl`/ARB i18n ·
future sync with PowerSync + Supabase. Rationale: [`docs/adr/0001-tech-stack.md`](docs/adr/0001-tech-stack.md)

```mermaid
flowchart LR
  app["apps/scandaglio_app<br/>Flutter UI"] --> data["packages/scandaglio_data<br/>Drift / SQLite"]
  app --> core["packages/scandaglio_core<br/>pure Dart domain"]
  data --> core
  data -. later .-> sync["PowerSync + Supabase<br/>shared workspace"]
```

## Getting started

```bash
mise install                                   # install pinned Flutter 3.50.3
flutter pub get                                # resolve the whole pub workspace
cd apps/scandaglio_app && flutter run -d linux # launch on Omarchy
```

Run tests & checks:

```bash
dart format --output=none --set-exit-if-changed packages apps/scandaglio_app/lib apps/scandaglio_app/test
(cd packages/scandaglio_core && dart analyze && dart test)
(cd packages/scandaglio_data && dart analyze && dart test)
(cd apps/scandaglio_app && flutter analyze && flutter test)
```

Linux build dependencies (Arch/Omarchy): `clang cmake ninja pkgconf gtk3 xz`.
macOS/iOS builds require a Mac with Xcode (or a macOS CI runner).

## Project docs

| Doc | What |
|---|---|
| [`AGENTS.md`](AGENTS.md) | Engineering rules: SOLID, testing, i18n, structure, Definition of Done |
| [`docs/USER_STORIES.md`](docs/USER_STORIES.md) | Backlog and progress |
| [`docs/DOMAIN.md`](docs/DOMAIN.md) | Glossary, formulas, worked example |
| [`docs/adr/`](docs/adr/) | Architecture decisions |

## Roadmap

1. **Foundation** — toolchain, monorepo, lints, CI, value objects, DB schema (E0). ✅
2. **MVP** — ingredients, purchases, recipes, cost per portion, pricing, portions & leftovers on Linux (E1–E5, E7, E9 MVP stories). ✅
3. **Polish** — Italian (`app_it.arb`), sub-recipes, menu overview, price-change alerts, backups, macOS signed release.
4. **Mobile & sync** — iOS app, accounts, shared workspace sync.
5. **Beyond** — Android/Windows releases, menu engineering, invoice scanning.

## Changelog

### 2026-12-23
- Implemented **per-recipe target food cost %** (`US-409`): chefs can override or reset the target food cost % on each recipe (both in the recipe form and inline on the **Pricing & profit** tab with quick presets), automatically updating the price suggester default, over-target warnings, hero KPI bar, and recipe list cards.
- Implemented **cross-dimension unit conversions** (`US-104`): optional density (`g/ml`) and average weight per piece (`g/pc`) on ingredients enable exact `Decimal` `mass ↔ volume ↔ count` conversions across purchases, recipes, weighted-average/last-price costing, stock, and leftovers, with Drift schema migration `v1 → v2` + migration tests.
- Implemented **ingredient search & filtering** (`US-105`): pure-Dart `IngredientFilter` + live search bar and category/supplier dropdown filters on the Ingredients screen with supplier attribution on ingredient cards.
- Refined typography and UI for a serious desktop/mobile feel: switched to bundled **Inter** + **JetBrains Mono**, harmonized Dark Mode with a warm espresso-charcoal palette matching Light Mode, replaced stock dropdowns with custom bordered `AppSelectField` menus, switched the language toggle to crisp vector UK/IT flags, fixed rounded-square button focus shapes, upgraded formula readouts to multi-line Markdown-style aligned equation blocks, and rendered localized Mermaid (`.mmd`) workflow diagrams (`Purchases → Ingredients → Recipes → Pricing & Stock`) plus a price breakdown chart inside **How it works**.
- Added complete idiomatic **Italian localization** (`app_it.arb`, US-702) with 1-click runtime flag switching, persisted local preferences, and widget tests covering both English and Italian locales.
- Removed confusing "margin %" terminology across UI, core pricing, and docs in favor of **Profit / plate**, **Add % on cost**, and **Food cost %**.
- Replaced **Archive** with **Delete** across UI, domain use cases, and repositories, with safety validation blocking deletion of ingredients still referenced in active recipes or purchases.
- Added **How it works** guide screen (`/guide`), inline screen explanation banners clarifying Ingredients vs. Purchases vs. Recipes (and where prices live), and live **Formula** breakdowns next to costing, pricing, trim-yield, and stock numbers.

### 2026-12-22
- Implemented Scandaglio MVP across `scandaglio_core`, `scandaglio_data`, and `scandaglio_app` (E0 + MVP stories of E1–E5, E7, E9; plus US-205 costing method toggle and US-705 system light/dark theme).
- Added pure-Dart costing/pricing/production engine with 100% line coverage including the `docs/DOMAIN.md` Spaghetti alla carbonara oracle.
- Added sync-ready Drift SQLite database (UUIDv7, `workspace_id`, UTC timestamps, soft deletes, decimal text storage) with Liskov repository contract tests.
- Added adaptive Flutter app (Linux/macOS/iOS/Android/Windows runners, English ARB localizations, `,`/`.` numeric parsing, Carbonara sample loader) with 89% widget/formatter test coverage and verified Linux desktop build.
- Added GitHub Actions CI workflow enforcing format, zero-warning analysis, coverage floors, and Linux desktop build.
- Accepted ADR 0001 (tech stack).
- Created project documentation: README, AGENTS.md, user stories, domain model, ADR 0001.
