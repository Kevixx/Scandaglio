<p align="center">
  <img src="apps/scandaglio_app/assets/images/scandaglio_logo.svg" width="64" height="64" alt="Scandaglio logo" />
</p>

# Scandaglio

> _Scandaglio_ (Italian): a sounding line — the tool sailors use to measure depth.
> This app measures the real cost behind every plate.

Restaurant-grade **food costing** built around a fast, direct **dish food cost calculator**: enter a recipe with its ingredients and unit prices right in one place to instantly see the **cost of one plate**, **food cost %**, **suggested menu price (incl. VAT)**, and **profit per plate**. Optional **Ingredients** and **Purchases** tools add reusable pantry pricing, trim yield %, and stock/leftover planning whenever you need them.

> [!NOTE]
> This README is a **living document**. It is updated with every change (see `AGENTS.md` §2).

---

## Status

**Phase:** 1 — MVP implemented and verified on Linux (Omarchy).

| Area                                                                          | Status                                                             |
| ----------------------------------------------------------------------------- | ------------------------------------------------------------------ |
| Docs (README, AGENTS, user stories, domain, ADR)                              | ✅ Done                                                            |
| Tech stack decision (ADR 0001)                                                | ✅ Accepted                                                        |
| Toolchain (`mise`) + monorepo scaffold + CI                                   | ✅ Done                                                            |
| Core domain (`scandaglio_core` — 100% line coverage)                          | ✅ Done                                                            |
| Local database (`scandaglio_data` — Drift SQLite, Liskov contracts)           | ✅ Done                                                            |
| Flutter UI (`scandaglio_app` — redesigned Light/Dark culinary theme, EN + IT) | ✅ Done                                                            |
| Italian localization (`app_it.arb`, runtime EN/IT switcher)                   | ✅ Done                                                            |
| macOS / iOS builds (GitHub Actions `.dmg` + SideStore `.ipa`)                 | ✅ Automated + in-app update check (`US-906`)                      |
| Sync between devices (Supabase Postgres + Auth + local-first Drift sync)      | ✅ Done (`US-802` / `US-803`, ADR 0002)                            |
| AI recipe assistant (switchable OpenAI-compatible + Supabase Edge Function)   | ✅ Done (`US-308`, [`docs/AI_PROVIDERS.md`](docs/AI_PROVIDERS.md)) |

Full backlog: [`docs/USER_STORIES.md`](docs/USER_STORIES.md) (40/65 stories done — all MVP stories + Italian + theme switcher + font size multiplier + E1 unit conversions & filtering + per-recipe target food cost % + automated macOS/iOS CI releases + discreet in-app update check + AI recipe assistant + Supabase local-first multi-device sync, forgot/change password & account/local-DB deletion complete).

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
- **Settings & i18n:** workspace currency, VAT % (default 0%), target food cost % (default 30%), default Q-factor % (default 0%), costing method (_Last price paid_ or _Weighted average_), English & Italian localization (`AppLocalizations`), locale-aware formatting with `,` and `.` numeric input, light & dark themes.
- **One-click sample:** load the worked _Spaghetti alla carbonara_ example from [`docs/DOMAIN.md`](docs/DOMAIN.md) directly from any empty state.

Planned next: Italian localization, sub-recipes, menu overview & PDF/CSV export, macOS/iOS release builds, and PowerSync + Supabase shared-workspace sync.

Formulas and worked example: [`docs/DOMAIN.md`](docs/DOMAIN.md)

## Platforms

| Platform                   | Role                  | Status                                                    |
| -------------------------- | --------------------- | --------------------------------------------------------- |
| Linux (Omarchy / Hyprland) | Development & testing | ✅ Builds & runs                                          |
| macOS                      | Production            | ✅ CI `.dmg` + `update-scandaglio`                        |
| iOS / iPadOS               | Next                  | ✅ CI `.ipa` + SideStore `apps.json` (verified on iPhone) |
| Android, Windows           | Open for later        | 🟨 Runners scaffolded                                     |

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
cd apps/scandaglio_app && flutter run -d linux # launch on Omarchy (debug)
./scripts/install-linux.sh                     # build & install native app on Omarchy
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

| Doc                                            | What                                                                                                                        |
| ---------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------- |
| [`AGENTS.md`](AGENTS.md)                       | Engineering rules: SOLID, testing, i18n, structure, Definition of Done                                                      |
| [`docs/USER_STORIES.md`](docs/USER_STORIES.md) | Backlog and progress                                                                                                        |
| [`docs/DOMAIN.md`](docs/DOMAIN.md)             | Glossary, formulas, worked example                                                                                          |
| [`docs/adr/`](docs/adr/)                       | Architecture decisions                                                                                                      |
| [`docs/RELEASING.md`](docs/RELEASING.md)       | Zero-cost macOS + iOS + Linux release & install guide                                                                       |
| [`docs/AI_PROVIDERS.md`](docs/AI_PROVIDERS.md) | Recommended free & local AI providers (Gemini, Groq, OpenRouter, Featherless, Hugging Face, Ollama, Supabase Edge Endpoint) |

## Roadmap

1. **Foundation** — toolchain, monorepo, lints, CI, value objects, DB schema (E0). ✅
2. **MVP** — ingredients, purchases, recipes, cost per portion, pricing, portions & leftovers on Linux (E1–E5, E7, E9 MVP stories). ✅
3. **Polish** — Italian (`app_it.arb`), sub-recipes, menu overview, price-change alerts, backups, macOS signed release.
4. **Mobile & sync** — iOS app, accounts, shared workspace sync.
5. **Beyond** — Android/Windows releases, menu engineering, invoice scanning.

## Changelog

### 2026-12-30

- **Consistent compact KPI tile sizing for Q-factor & VAT:**
  - Tightened [`HelpInfoIcon`](apps/scandaglio_app/lib/shared/widgets/help_info_icon.dart) in `compact` mode (`14px` icon matching the edit pencil height instead of a `28×28` box) so KPI tiles with `?` icons (**Q-factor** in [`CostingTab`](apps/scandaglio_app/lib/features/costing/presentation/costing_tab.dart) and **VAT** in [`PricingCalculatorCard`](apps/scandaglio_app/lib/features/costing/presentation/pricing_calculator_card.dart)) match the exact height of their sibling KPI tiles.
  - Added concise `costingQFactorTileLabel` (`Q-factor (3%)` / `Fattore Q (3%)`, EN + IT) for the `Cost & scaling` KPI tile so it matches sibling tile widths cleanly (the full seasoning explanation stays in the adjacent `?` popup and the ingredients summary row).
- **Auto-scrollable Recipe detail TabBar under large phone text sizes:**
  - Replaced the fixed-width `TabBar` in [`RecipeDetailScreen`](apps/scandaglio_app/lib/features/recipes/presentation/recipe_detail_screen.dart) with `_AdaptiveRecipeTabBar`, measuring rendered tab label widths with `TextPainter` against the active `TextScaler` so the bar stays a full-width 3-column bar whenever titles fit and automatically switches to horizontally scrollable (`isScrollable: true`, `TabAlignment.start`) when enlarged iOS/system fonts or Italian labels (*Prezzo e guadagno*, *Scorte e avanzi*) exceed a 1/3 column width — preventing any text clipping.
- **Clearer `Packs (qty) × Pack size (unit)` labels & `?` help in Purchases:**
  - Updated [`PurchaseLineEditorCard`](apps/scandaglio_app/lib/features/purchases/presentation/purchase_line_editor_card.dart) to label **Packs (qty)** (IT: **Confezioni (n.)**) × **Pack size (`unit`)** (IT: **Formato (`unit`)**, dynamically showing `(ml)`, `(kg)`, `(pc)`, etc.), added a `?` `HelpInfoIcon` popup with a worked `5 × 250 ml = 1.25 l` example, and showed the `N × size = total` breakdown in the live paid-price preview when `packs != 1`.
- **Top-right status pill & last-checked timestamp in App & updates (`US-906`):**
  - Updated [`SectionCard`](apps/scandaglio_app/lib/shared/widgets/section_card.dart), [`AppUpdateCard`](apps/scandaglio_app/lib/features/updates/presentation/app_update_card.dart), and [`AccountSyncCard`](apps/scandaglio_app/lib/features/sync/presentation/account_sync_card.dart) (`headerStackBelow: 250`, `stackedTrailingAlignment: CrossAxisAlignment.end`) so **Up to date** / status pills stay in the top-right corner on phones instead of dropping under the title.
  - Added a localized **Last checked** readout (`just now · HH:mm`, `X min ago · HH:mm`, `X hours ago · HH:mm`, or localized date/time) under the installed version in `AppUpdateCard` (EN + IT).
- **Pack-size price input (`Price` + `For [ amount ] [ unit ]`) across Recipes & Ingredients:**
  - Added pure-Dart [`UnitPriceCalculator`](packages/scandaglio_core/lib/src/costing/unit_price_calculator.dart) (with unit tests in [`unit_price_calculator_test.dart`](packages/scandaglio_core/test/costing/unit_price_calculator_test.dart)) and optional `priceAmount` (defaulting to `1`) in [`QuickRecipeLineInput`](packages/scandaglio_core/lib/src/recipes/quick_recipe_line_input.dart), [`SaveRecipeWithIngredients`](packages/scandaglio_core/lib/src/recipes/save_recipe_with_ingredients.dart), and [`UpdateRecipeLineAndIngredient`](packages/scandaglio_core/lib/src/recipes/update_recipe_line_and_ingredient.dart).
  - Replaced single-unit `Per [ unit ]` selectors with **`For [ amount ]` + `[ Unit ]`** (EN: `For` / IT: `Per`, defaulting to `1`) across [`RecipeLineEditorRow`](apps/scandaglio_app/lib/features/recipes/presentation/recipe_line_editor_row.dart), [`RecipeLivePreviewBar`](apps/scandaglio_app/lib/features/recipes/presentation/recipe_live_preview_bar.dart), [`CostingAddLineCard`](apps/scandaglio_app/lib/features/costing/presentation/costing_add_line_card.dart), [`CostingLineInlineEditor`](apps/scandaglio_app/lib/features/costing/presentation/costing_line_inline_editor.dart), and [`IngredientEditorCard`](apps/scandaglio_app/lib/features/ingredients/presentation/ingredient_editor_card.dart) so chefs can enter pack prices directly (e.g. `€3` for `250 ml` Panna → `€12.00/l`, `€2.80` for `250 g` butter → `€11.20/kg`) with zero mental math.

### 2026-12-29

- **Highlight color on new empty ingredient slots until edited:**
  - Added `isUntouchedEmpty` to [`PurchaseLineDraft`](apps/scandaglio_app/lib/features/purchases/presentation/purchase_line_draft.dart) and [`RecipeLineDraft`](apps/scandaglio_app/lib/features/recipes/presentation/recipe_line_draft.dart), highlighting newly added blank slots in [`PurchaseLineEditorCard`](apps/scandaglio_app/lib/features/purchases/presentation/purchase_line_editor_card.dart) and [`RecipeLineEditorRow`](apps/scandaglio_app/lib/features/recipes/presentation/recipe_line_editor_row.dart) with a soft terracotta fill and accent border (`AnimatedContainer`) that smoothly clears as soon as you start writing into any field.
- **Themed date picker dialog with proper bottom margin on Cancel / OK:**
  - Added [`ScandaglioDatePickerDialog`](apps/scandaglio_app/lib/shared/widgets/scandaglio_date_picker.dart) (`showScandaglioDatePicker`) wrapping Flutter's `CalendarDatePicker` with `16px` bottom/side margins around **Cancel** and **OK** (replacing Material's cramped 52px action bar in [`PurchaseEditorCard`](apps/scandaglio_app/lib/features/purchases/presentation/purchase_editor_card.dart)), plus `datePickerTheme` in [`AppTheme`](apps/scandaglio_app/lib/app/app_theme.dart).
- **Right-aligned Edit & Delete icons on Purchase cards on phones:**
  - Updated [`PurchaseCard`](apps/scandaglio_app/lib/features/purchases/presentation/purchase_card.dart) so on compact phone widths the purchase total stays on the left while the **Edit** and **Delete** icons sit flush on the right edge (matching `IngredientCard`).
- **iOS SideStore Wi-Fi + WireGuard VPN note in Settings (`US-906`):**
  - Added an EN/IT note in [`AppUpdateCard`](apps/scandaglio_app/lib/features/updates/presentation/app_update_card.dart) (both in the idle/up-to-date state and inside the iOS update banner) reminding iOS users that updates currently require Wi-Fi with the WireGuard SideStore VPN connected, installed from SideStore.
- **Left-aligned AppBar titles across iOS & macOS (`centerTitle: false`):**
  - Set `centerTitle: false` in [`AppTheme`](apps/scandaglio_app/lib/app/app_theme.dart) so AppBar titles (**Recipes**, **Purchases**, **Ingredients**, **Settings**, **Guide**) sit flush on the left while action buttons stay aligned on the right on iOS and macOS (matching Linux/Android), verified under `TargetPlatform.iOS` in [`mobile_responsive_layout_test.dart`](apps/scandaglio_app/test/features/mobile_responsive_layout_test.dart).
- **Usable yield `?` help popup (cleaner yield input):**
  - Moved the static `"100% = no waste, 90% = 10% trim loss."` helper text out of `UsableYieldField`'s inline caption and into a `?` [`HelpInfoIcon`](apps/scandaglio_app/lib/shared/widgets/help_info_icon.dart) inside [`UsableYieldField`](apps/scandaglio_app/lib/shared/widgets/usable_yield_field.dart) (EN + IT, tap & hover, explaining trim loss, `%` vs unit entry, and usable unit cost impact across both recipe line editing and ingredient editing).
- **Rate-limit-free GitHub Releases update check (`US-906`):**
  - Switched [`GithubReleaseFeedReader`](packages/scandaglio_data/lib/src/updates/github_release_feed_reader.dart) from `api.github.com/repos/.../releases/latest` (which hit GitHub's 60 req/hr unauthenticated IP rate limit with HTTP 403 on shared Wi-Fi / mobile CGNAT) to `https://github.com/Kevixx/Scandaglio/releases/latest` (`followRedirects = false`, reading the `302 Location` tag URL with zero REST API quota while keeping full JSON payload support), and added `_fallbackGithubAssetUrl` for Windows zip downloads in [`DesktopUpdateInstaller`](apps/scandaglio_app/lib/features/updates/desktop_update_installer.dart).
- **Consistent editor footer layout (2 buttons right; 3+ buttons `Cancel` left, rest right) & bottom-right Notes edit:**
  - Added shared [`EditorActionRow`](apps/scandaglio_app/lib/shared/widgets/editor_action_row.dart) and wired it into [`InlineEditorCard`](apps/scandaglio_app/lib/shared/widgets/inline_editor_card.dart) and [`costing_recipe_inline_editors.dart`](apps/scandaglio_app/lib/features/costing/presentation/costing_recipe_inline_editors.dart) so 2-button footers (**Cancel** + **Save**) stay grouped on the right while 3-button footers anchor **Cancel** on the left and keep **Use default** / **Remove** + **Save** on the right.
  - Moved the **Edit** action on [`RecipeNotesCard`](apps/scandaglio_app/lib/features/costing/presentation/costing_recipe_inline_editors.dart) beneath the notes text aligned to the bottom right (`OutlinedButton.icon`) instead of stacking a pencil icon under the `Notes` heading on phones.
- **Base vs. target portions `?` help popup in Cost & scaling:**
  - Added a `HelpInfoIcon` (`?`) inside **Target portions** in [`CostingTab`](apps/scandaglio_app/lib/features/costing/presentation/costing_tab.dart) (EN + IT, hover & tap) explaining the difference between **Base recipe** portions (saved yield that defines Cost / plate) and **Target portions** (temporary scaling for prep/service without changing the saved recipe).
- **Single unified Food cost (%) field with one-tap `Use default` input:**
  - Removed the separate per-recipe target food cost pill and inline editor (`Custom: X%` / `Recipe target food cost (%)`) from [`PricingCalculatorCard`](apps/scandaglio_app/lib/features/costing/presentation/pricing_calculator_card.dart) and **More options** in [`RecipeEditorCard`](apps/scandaglio_app/lib/features/recipes/presentation/recipe_editor_card.dart).
  - Attached **`Use default (30%)`** directly beneath the **`Food cost (%)`** field so tapping it inputs the restaurant default food cost % directly into **Food cost (%)** and live-recomputes **Menu price incl. VAT**, profit, and formulas (staying disabled in place once already at the default).
- **Direct in-place editing everywhere on Recipe detail (removed top Edit button):**
  - Removed the separate top-right **Edit** mode from [`RecipeDetailScreen`](apps/scandaglio_app/lib/features/recipes/presentation/recipe_detail_screen.dart) and sprinkled every remaining recipe edit directly into its natural place:
    - **Title bar:** tap the recipe name (`✎`) to rename inline right in the AppBar.
    - **Cost & scaling:** tap the **Q-factor** KPI tile to override or reset Q-factor % inline; tap the **Base recipe: N portions** pill in **Scale recipe** to change base portions inline; use **+ Add ingredient** (inserting at the top via [`CostingAddLineCard`](apps/scandaglio_app/lib/features/costing/presentation/costing_add_line_card.dart)) and **Remove** inside [`CostingLineInlineEditor`](apps/scandaglio_app/lib/features/costing/presentation/costing_line_inline_editor.dart) to add/edit/remove ingredients in place; edit kitchen notes inline in the **Notes** card at the bottom.
    - **Pricing & profit:** menu price, food cost %, and per-recipe target override remain directly editable in place.
- **Unified Purchase item/ingredient entry & top-inserted slots:**
  - Added pure Dart [`SavePurchaseWithIngredients`](packages/scandaglio_core/lib/src/purchases/save_purchase_with_ingredients.dart) (with unit tests) so typing a new ingredient name directly inside a shopping list automatically creates it in the Pantry when saving.
  - Replaced the separate **Create ingredient** button + dropdown in `PurchaseEditorCard` / `PurchaseLineEditorCard` with one unified **Add item** button and `Ingredient (pick or type new)` autocomplete field matching `RecipeEditorCard`.
  - Updated **Add item** (`PurchaseEditorCard`) and **Add ingredient** (`RecipeEditorCard`) to always insert new slots at the **top** of the list (`insert(0, …)`) right underneath the button.
- **Usable yield `%` ↔ unit toggle & cleaner `Quantity` label:**
  - Added pure Dart [`YieldCalculator`](packages/scandaglio_core/lib/src/ingredients/yield_calculator.dart) (with unit tests) and reusable [`UsableYieldField`](apps/scandaglio_app/lib/shared/widgets/usable_yield_field.dart) letting chefs toggle usable trim yield between `%` and the preselected unit (bounded to `0 < usable ≤ original quantity`, converting live in both directions).
  - Wired `UsableYieldField` into `CostingLineInlineEditor` (measured out of the recipe line's `Quantity`) and `IngredientEditorCard` (measured out of `1` price unit in its base unit, e.g. `g` out of `1 kg`), and renamed **Usable quantity** → **Quantity** (IT: **Quantità**).
- **Removed portion scaler presets:**
  - Removed the `1 / 4 / 10 / 20 portions` preset chips from **Scale recipe** in `CostingTab`, leaving only the direct **Target portions** input field and base yield caption.
- **Default VAT and Q-factor set to `0%`:**
  - Updated [`EnsureWorkspace`](packages/scandaglio_core/lib/src/workspace/ensure_workspace.dart) so new workspaces start with `vatRate: 0%` and `defaultQFactor: 0%` (while keeping `targetFoodCost: 30%`, `currency: EUR`, and full configurability in Settings).
- **Interactive `?` help popups for VAT and Q-factor:**
  - Added reusable [`HelpInfoIcon`](apps/scandaglio_app/lib/shared/widgets/help_info_icon.dart) showing a themed multi-line explanation popup on both mouse hover (desktop) and tap/click (mobile & desktop), localized in EN and IT.
  - Added `?` help icons to **Default VAT / IVA (%)** and **Default Q-factor (%)** in `SettingsScreen`, **Q-factor %** in `RecipeEditorCard`, the **Q-factor** tile & summary row in `CostingTab`, and the **VAT** tile in `PricingCalculatorCard`.

### 2026-12-28

- **In-place inline editing across the entire app (no modal overlay editors):**
  - Replaced all floating `AlertDialog` editor popups with a shared [`InlineEditorCard`](apps/scandaglio_app/lib/shared/widgets/inline_editor_card.dart) embedded directly inside each list or detail screen so mobile keyboards scroll the full page naturally:
    - **Ingredients (`IngredientEditorCard`):** tapping **Edit** transforms that ingredient card in place; **New ingredient** opens an inline card at the top of the list (and inside **Purchases**, **Create ingredient** expands inline above bought items without a nested popup).
    - **Purchases (`PurchaseEditorCard`):** tapping **Edit** transforms that shopping list card in place; **New purchase** opens inline at the top of the list.
    - **Recipes & AI draft (`RecipeEditorCard`, `AiRecipeAssistantCard`):** **New recipe** and **AI draft** open inline at the top of **Recipes** (handing AI drafts straight into the inline recipe editor); tapping **Edit** on a recipe detail page switches the screen cleanly into inline edit mode.
    - **Cost & scaling (`CostingLineInlineEditor`):** tapping any ingredient row expands that row in place to edit name, dose, AP price, and usable yield %.
- **Compact inline recipe target food cost override & cleaner pricing card (`US-409`):**
  - Removed the redundant standalone **Target food cost % for this recipe** card and removed the `20% / 25% / 28% / 30% / 35%` food-cost percentage preset chips from `PricingCalculatorCard`, leaving only the clean interconnected **Menu price incl. VAT ↔ Food cost (%)** fields with **Save menu price** right-aligned on both phone and desktop.
  - Recipes always default to the restaurant's target food cost % (`Default: 30%` pill in the calculator header); tapping the pill opens a compact `RecipeTargetInlineEditor` to rewrite the override when needed, with a one-tap **Use default (`30%`)** reset action whenever customized.
  - Tucked the optional **Target food cost %** field into **More options** inside `RecipeFormDialog` alongside Q-factor % and notes (auto-expanding if already customized).
- **Inline single-ingredient & price editor in Cost & scaling:**
  - Added pure Dart `UpdateRecipeLineAndIngredient` use case (`scandaglio_core`) updating one recipe line's dose along with its ingredient name, usable yield %, and AP unit price (automatically keeping the ingredient's latest purchase line price in sync while preserving pack stock quantities).
  - Made every `CostingLineTile` in `CostingTab` tappable with a subtle edit affordance opening `CostingLineEditDialog` (EN/IT localized, live `qty × usable price = line cost` preview, responsive on 390px phones at `1.5×` font scale).
  - Turned the recipe detail hero KPI bar into a single-row horizontal strip on compact phone widths (`< 560 px`) so large text sizes (`1.5×`) keep generous unobstructed room for the Costing, Pricing, and Stock tabs.
- **Coordinated desktop self-exit + PID-awaited relaunch (`US-906`):**
  - Added `AppUpdateLauncher.exitForRestart()` and wired `AppUpdateController` to cleanly close SQLite (`syncDatabaseProvider`) and self-exit on desktop once the updater reaches `restarting` (never leaving two windows open after an update).
  - Passed exact `SCANDAGLIO_APP_PID` from `DesktopUpdateInstaller` into `update-scandaglio` (`scripts/install-linux.sh`, `scripts/update-scandaglio.sh`) and the detached macOS/Windows swap helpers so every OS waits for the old PID to exit (with `TERM`/`KILL` fallback, plus broadened `scandaglio` + `scandaglio_app` fallback for manual Linux CLI runs) before launching the updated app.
- **Portrait workflow graph tree-rail connectors in How it works:**
  - Added [`mermaid_compact_rail_painters.dart`](apps/scandaglio_app/lib/features/guide/presentation/mermaid_compact_rail_painters.dart) and updated `MermaidFlowchartView`'s compact portrait layout so **AI draft**, **Ingredients**, and **Purchases** each connect directly into a continuous left-hand rail entering **Recipes (Central hub)** with accurate dashed/solid/two-way arrows (and **Pricing & profit** + **Stock & leftovers** both branch directly out of **Recipes**), instead of drawing a single ambiguous arrow beneath the bottom card.
- **Fixed cloud account deletion (`delete-account` 500 / Postgres `42501`, `US-806`):**
  - Added migration [`20261228194000_grant_service_role_table_privileges.sql`](supabase/migrations/20261228194000_grant_service_role_table_privileges.sql) and applied it to production Supabase so `service_role` (used by the `delete-account` Edge Function) has `SELECT, INSERT, UPDATE, DELETE` on all 7 `public` sync tables while keeping `anon` revoked and `authenticated` restricted to RLS soft-deletes.
- **Simplified text-size selector & settings polish (`US-706`):**
  - Removed the `1× / 1.15× / 1.3× / 1.5×` preset buttons from `TextScaleSelector`, leaving the slider, live multiplier badge + **Reset** link, and clearer bordered `A-` / `A+` buttons (`surfaceSubtle` fill + crisp border + 48×48 targets).
  - Moved the **Save** button in `SettingsScreen`'s **Restaurant defaults** card from the header down to the bottom right (`AlignmentDirectional.centerEnd`).
- **Live desktop in-app update loader for macOS, Windows, and Linux (`US-906`):**
  - Added `ReleaseAsset` parsing to `scandaglio_core` (`ReleaseInfo.assets`) and `GithubReleaseFeedReader` so desktop builds discover exact GitHub Release installer assets and byte sizes automatically.
  - Built `DesktopUpdateInstaller` + `AppUpdateProgress` with a live animated progress bar, stage labels (_Starting → Downloading MB/% → Building → Installing → Restarting_), and inline failure/retry handling inside `AppUpdateCard`:
    - **macOS:** zero-setup built-in `.dmg` streaming download with live MB & `%` progress bar, `hdiutil` mount, detached bundle swap, quarantine strip, and automatic relaunch (with status-tracked `update-scandaglio` and browser fallbacks).
    - **Windows:** first-class `UpdatePlatformKind.windows` support with `Scandaglio-Windows.zip` streaming download, live MB & `%` progress bar, PowerShell extraction + detached swap/relaunch, and browser release-page fallback (`cmd /c start`).
    - **Linux:** live `SCANDAGLIO_STATUS_FILE` progress tracking from `update-scandaglio` (`scripts/install-linux.sh`) stepping smoothly through `Downloading → Building → Installing → Restarting` inside Settings.
  - Right-aligned the **Release notes** and primary **Update now / Open SideStore** buttons in `AppUpdateCard` (`WrapAlignment.end`, primary CTA at trailing end).
- **Responsive titles, dialogs, forms, and AppBars on narrow phones & enlarged fonts (`US-706`):**
  - Added reusable `ResponsiveHeader` widget that evaluates `constraints.maxWidth / textScale` and stacks trailing pills/buttons cleanly beneath titles before titles can collapse into vertical 1-character columns (fixing `SectionCard`, `PurchaseFormDialog`, `RecipeFormDialog`, `PurchaseCard`, `IngredientCard`, `IngredientFilterBar`, `RecipeListCard`, `CostingLineTile`, `CostingTab` summary rows, and `AiRecipeAssistantDialog` drafts).
  - Updated `AppTheme.dialogTheme` (`insetPadding: 16px`), compact dialog padding, and top scroll padding inside form `SingleChildScrollView`s so floating field labels (e.g. _Supplier / store_) are never clipped at the top edge.
  - Replaced cramped fixed-width fields in `PurchaseFormDialog`, `PurchaseLineEditorCard`, `RecipeFormDialog`, `RecipeLineEditorRow`, `IngredientFormDialog`, and `IngredientFilterBar` with responsive `LayoutBuilder` grids so labels like _Packs_ never truncate to _Pa…_.
  - Applied compact mobile `AppBar` titles & clamped action scaling across `RecipesScreen`, `PurchasesScreen`, `IngredientsScreen`, `RecipeDetailScreen`, `SettingsScreen`, and `GuideScreen`, plus flexible `StatusPill` wrapping and compact `EmptyStateView` padding.
  - Added EN + IT narrow-phone (`390×844`) `1.5×` text-scale widget regression tests in `mobile_responsive_layout_test.dart`.
- **Zero-config built-in AI for end users (`US-308`):**
  - Removed the developer-facing AI provider/API-key card from `SettingsScreen` and the provider/settings chrome from `AiRecipeAssistantDialog` so normal users simply sign in and use the built-in Scandaglio Cloud AI (Featherless `google/gemma-4-31B-it`), while keeping the full switchable provider engine in `scandaglio_data` and `supabase/functions/recipe-assistant` for code/server-side changes later.
- **Unified interconnected Menu price ↔ Food cost % calculator:**
  - Replaced the separate **Suggest a selling price** (with unnecessary _Add % on cost_ markup mode) and **Analyze your menu price** cards in `PricingTab` with one live, two-way `PricingCalculatorCard`: editing **Menu price incl. VAT** immediately recalculates **Food cost %**, and editing **Food cost %** (or tapping a quick `%` chip) immediately recalculates **Menu price incl. VAT**, **Net price**, **VAT**, **Profit / plate**, and the live math formula.
  - Removed the _Added % on cost_ KPI and _Add % on cost_ formula equation from `PricingTab` and `ScandaglioFormulas.suggestPriceSymbolic`.
- **More visible bordered AI button on mobile & desktop (`US-308`):**
  - Styled the **AI draft** button in `RecipesScreen` with a soft terracotta fill and subtle accent border on both desktop and phone, replacing the borderless sparkle icon on narrow screens with a compact bordered `✨ AI` button (`recipesAiShortButton`) while keeping the full tooltip (`AI draft` / `Bozza AI`).
- **Forgot / Reset password & Change password (`US-807`):**
  - Added `resetPasswordForEmail` (`POST /auth/v1/recover` with `redirect_to`) and `updatePassword` (`PUT /auth/v1/user`) across `CloudAuthGateway`, `SupabaseSyncClient`, and `CloudSyncController`, plus structured `rateLimited` and `samePassword` auth failure codes.
  - Upgraded [`site/index.html`](site/index.html) (EN/IT, Light/Dark) to detect Supabase recovery links (`#access_token=...&type=recovery`), strip tokens from the URL bar immediately, render an inline **Set a new password** form calling Supabase Auth `PUT /auth/v1/user`, and revoke the temporary browser session afterwards.
  - Added **Forgot password?** (signed out) and **Change password** (signed in) dialogs in `AccountSyncCard` + `password_dialogs.dart` with full EN/IT localizations and unit/widget tests.
- **Email confirmation redirect URL (`emailRedirectTo`):**
  - Updated `SyncConfig` (`defaultEmailRedirectUrl = https://kevixx.github.io/Scandaglio/`, overridable via `AUTH_REDIRECT_URL`) and `SupabaseSyncClient.signUp` so sign-up confirmation emails explicitly redirect to Scandaglio's hosted GitHub Pages confirmation page instead of falling back to `localhost:3000`.
- **Global `update-scandaglio` CLI & 1-click in-app updater on Linux (Omarchy):**
  - Updated [`scripts/install-linux.sh`](scripts/install-linux.sh) to atomically install `~/.local/bin/update-scandaglio` (remembering the repo path so `update-scandaglio` works from `~` or any directory, with `--relaunch` + desktop notification support and clean removal on `--uninstall`).
  - Wired `PlatformAppUpdateLauncher` and `AppUpdateCard` on Linux to run `update-scandaglio --relaunch` directly via **Update now**, show **Release notes**, and copy `update-scandaglio` instead of a repo-relative `git pull` command.

### 2026-12-26

- **Stable top position for App & updates in Settings (`US-906`):**
  - Anchored `AppUpdateCard` permanently at the top of `SettingsScreen` so tapping **Check now** never causes the card to jump from bottom to top, and automatically hid **Check now** once a newer release is detected.
- **Multi-entry, live-adjustable workflow graph in How it works:**
  - Redesigned [`workflow_en.mmd`](apps/scandaglio_app/assets/diagrams/workflow_en.mmd) and [`workflow_it.mmd`](apps/scandaglio_app/assets/diagrams/workflow_it.mmd) around **Recipes** as a central live hub fed by parallel entry points (**AI draft**, **Ingredients**, **Purchases**) with two-way sync (`<-->`) to **Ingredients** and **Pricing & profit** plus live **Stock & leftovers** outputs.
  - Extended `MermaidFlowchartParser` to support bidirectional (`<-->`, `<-.->`) and dashed (`-.->`) Mermaid edges, and upgraded `MermaidFlowchartView` + `mermaid_flowchart_painters.dart` with `N → 1` fan-in / `1 → N` fan-out connectors, responsive phone stacking (even at enlarged text scales), visual legend chips, and direct tap-to-open navigation in `GuideScreen` (EN + IT).
- **GitHub Actions Node 24 upgrades:**
  - Upgraded `actions/checkout@v6`, `softprops/action-gh-release@v3`, `actions/upload-artifact@v6`, and `actions/upload-pages-artifact@v5` across [`.github/workflows/ci.yml`](.github/workflows/ci.yml), [`.github/workflows/release.yml`](.github/workflows/release.yml), and [`.github/workflows/pages.yml`](.github/workflows/pages.yml) to clear the Node.js 20 deprecation warning.
- **Refined Scandaglio SVG logo & app icons:**
  - Polished [`scandaglio_logo.svg`](apps/scandaglio_app/assets/images/scandaglio_logo.svg) (building on the cleaner tick-free direction) with mathematically concentric parted plate arcs, a hollow top nautical eyelet ring, a sculpted two-tone faceted plumb bob, ceramic terracotta lighting with a hairline inner rim, and subtle grounded shadow; synced [`ScandaglioLogo`](apps/scandaglio_app/lib/shared/widgets/scandaglio_logo.dart), [`site/index.html`](site/index.html), and regenerated all macOS, iOS, SideStore, and Linux app icons via [`scripts/generate-icons.sh`](scripts/generate-icons.sh).
- **Built-in Scandaglio Cloud AI default (Featherless `google/gemma-4-31B-it`) & Recipes AppBar spacing (`US-308`):**
  - Defaulted `AiEndpointConfig` to **Scandaglio Cloud AI** (`AiProviderPreset.supabaseEndpoint`) whenever Supabase is configured so signed-in users on iPhone, MacBook, and Linux can draft recipes immediately with zero API key setup (while keeping full provider/model switching in Settings and clear EN/IT sign-in prompts when signed out).
  - Updated [`supabase/functions/recipe-assistant/index.ts`](supabase/functions/recipe-assistant/index.ts) to default to Featherless (`https://api.featherless.ai/v1` · `google/gemma-4-31B-it`, live-benchmarked at ~8 s and ~\$0.0005/recipe) with instant server-side override via Supabase `AI_BASE_URL` / `AI_MODEL` / `AI_API_KEY` secrets and zero API key exposure in app binaries.
  - Added clear spacing between the **AI draft** and **New recipe** buttons on both phone and desktop in `RecipesScreen`, right-aligned the **Test connection** and **Save endpoint** buttons in `AiSettingsCard`, and hardened `RecipeAssistantPromptBuilder` to keep JSON keys strictly in English even when drafting Italian recipes.
  - Updated Featherless presets and [`docs/AI_PROVIDERS.md`](docs/AI_PROVIDERS.md) with live-verified Featherless models (`google/gemma-4-31B-it`, `deepseek-ai/DeepSeek-V4.1-Flash`, `Qwen/Qwen4-35B-A3B`).

### 2026-12-25

- **Delete cloud account & reset local database (`US-806`):**
  - Created and deployed [`supabase/functions/delete-account/index.ts`](supabase/functions/delete-account/index.ts) (`verify_jwt: true`, `withSupabase({ auth: 'user' })`) to clean owned workspaces in reverse foreign-key order (respecting `ON DELETE RESTRICT` on line items), remove memberships, and permanently delete the calling user from `auth.users`.
  - Added `SyncDao.wipeAllLocalData()` (atomic reverse-FK Drift wipe) and `CloudAuthGateway.deleteAccount()` in `scandaglio_data`, plus `DataPrivacyCard` in **Settings** (EN + IT) offering **Reset local database** (with confirmation dialog) and **Delete cloud account** (email-match confirmation guard + optional local database wipe checkbox).
- **AI recipe assistant & switchable provider endpoint (`US-308`, [`docs/AI_PROVIDERS.md`](docs/AI_PROVIDERS.md)):**
  - Added pure-Dart AI recipe draft entities, prompt builder, and resilient JSON/unit parser (`<think>` stripping, Markdown fence unwrapping, unit alias normalization, exact `Decimal` quantities/prices) in `scandaglio_core`.
  - Added switchable `OpenAiCompatibleRecipeGateway` + `AiProviderPreset` + local `FileAiEndpointConfigStore` in `scandaglio_data` supporting **Google Gemini**, **Groq**, **OpenRouter**, **Featherless.ai**, **Hugging Face Router**, **local/Tailscale Ollama**, **Custom OpenAI-compatible**, and **Supabase Edge Endpoint** (zero new third-party packages).
  - Created and deployed [`supabase/functions/recipe-assistant/index.ts`](supabase/functions/recipe-assistant/index.ts) (`withSupabase({ auth: 'user' })`) so iPhone, MacBook, and Linux can share one server-side AI provider key (`AI_BASE_URL`, `AI_API_KEY`, `AI_MODEL` secrets).
  - Added **Settings → AI recipe assistant** (provider presets, 1-tap model chips, Base URL/Model/API Key fields, **Test connection**), **AI draft** conversational dialog on **Recipes**, and seamless handoff into the pre-filled **Recipe Editor** to fix/modify any quantity or price before saving (auto-creating missing ingredients).
  - Added [`docs/AI_PROVIDERS.md`](docs/AI_PROVIDERS.md) comparing free cloud tiers, Featherless.ai, Hugging Face, local/Tailscale Ollama, and Supabase Edge Function setup.
- **Discreet in-app version check & platform update button (`US-906`):**
  - Added pure-Dart `SemanticVersion`, `ReleaseInfo`, `UpdateCheckResult`, `ReleaseFeedReader`, and `CheckForUpdate` in `scandaglio_core` with full SemVer 2.0.0 comparison tests, plus `GithubReleaseFeedReader` (pure `dart:io` `HttpClient`, zero new dependencies) with loopback `HttpServer` tests in `scandaglio_data`.
  - Wired build-time `APP_VERSION` across [`.github/workflows/release.yml`](.github/workflows/release.yml), [`scripts/install-linux.sh`](scripts/install-linux.sh), [`scripts/run-dev.sh`](scripts/run-dev.sh), and `pubspec.yaml`, plus `--relaunch` in [`scripts/update-scandaglio.sh`](scripts/update-scandaglio.sh) and a native Swift `com.scandaglio/launcher` channel in `ios/Runner/AppDelegate.swift` (`sidestore://`).
  - Added silent background GitHub release checking (startup + 6h resume throttle, offline-silent) with a discreet badge dot on **Settings** (phone & collapsed sidebar), a subtle dismissible `vX.Y.Z available` pill in the desktop sidebar (dismissal persisted per tag in `AppPreferences`), and an **App & updates** card in Settings (EN + IT) running `update-scandaglio --relaunch` on macOS, opening SideStore on iOS, or opening the GitHub release + copyable rebuild command on Linux.
- **Native Omarchy / Linux installer (`scripts/install-linux.sh`):**
  - Added [`scripts/install-linux.sh`](scripts/install-linux.sh) to build a Linux release bundle (reading `.env`, defaulting to `prod`, with `local`/`offline`/`--uninstall` options) and install the app bundle, icons, `~/.local/bin/scandaglio` symlink, and `com.scandaglio.scandaglio_app.desktop` launcher entry under `~/.local/`.
  - Updated Linux GTK window title in `apps/scandaglio_app/linux/runner/my_application.cc` from `scandaglio_app` to `Scandaglio`.

### 2026-12-24

- **Email confirmation landing page (`site/index.html` + GitHub Pages):**
  - Added a bilingual (EN/IT, Light/Dark) confirmation page at `site/index.html` deployed via [`.github/workflows/pages.yml`](.github/workflows/pages.yml) to `https://kevixx.github.io/Scandaglio/` for Supabase Auth `Site URL` redirects (replacing the default `localhost:3000` redirect).
- **Adjustable text size multiplier & mobile navigation polish (`US-706`):**
  - Added a persisted per-device **Text size / Dimensione testo** multiplier (`0.9×`–`1.6×` with `1×` / `1.15×` / `1.3×` / `1.5×` quick presets, `−`/`+` steppers, slider, Reset, and live dish preview) in **Settings → Appearance**, multiplying the OS accessibility `TextScaler` app-wide in `ScandaglioApp`.
  - Replaced stock Material `NavigationBar` on phone widths with centered, single-line `MobileBottomNavBar` (level pill indicators, clamped tab scaling, concise `Guide`/`Guida` label) so Italian labels (`Impostazioni`, `Guida`) stay centered and never wrap mid-word.
  - Polished mobile `SettingsScreen` (full-width numeric fields on narrow phones, non-wrapping Theme/Language segments) and `InfoBanner` (stacked action button on phones and enlarged text scales).
- **Supabase account & offline-first multi-device sync (`US-802`, `US-803`, [ADR 0002](docs/adr/0002-supabase-local-first-sync.md)):**
  - Applied [`supabase/migrations/20261224103500_initial_scandaglio_sync_schema.sql`](supabase/migrations/20261224103500_initial_scandaglio_sync_schema.sql) to Supabase Postgres (`workspaces`, `workspace_members`, `ingredients`, `purchases`, `purchase_lines`, `recipes`, `recipe_lines`) with strict Row-Level Security (`private.is_workspace_member`), least-privilege grants (no `anon`, no hard `DELETE`), LWW `updated_at` guard + monotonic `server_updated_at` trigger, and Realtime publication.
  - Upgraded Drift local DB to `schemaVersion = 4` (`sync_state` checkpoint table + `v1 → v4` migration test) and implemented pure-Dart `SyncDao`, `SupabaseSyncClient`, and `SyncEngine` with FK-safe push/pull, clock-skew-safe server watermarks, first-sign-in workspace reconciliation (preserving offline recipes), and offline queue resilience.
  - Added **Account & cloud sync** card in **Settings** (EN + IT localizations, sign-in/sign-up, email-confirmation handling, sync status pill, **Sync now**, **Sign out**), automatic debounced local push, Realtime pull, and app-resume sync; wired `SUPABASE_URL` and `SUPABASE_PUBLISHABLE_KEY` `--dart-define` injection in [`.github/workflows/release.yml`](.github/workflows/release.yml) and multi-environment `.env` switching (`prod` / `local` / `offline` with isolated local SQLite storage + `scripts/run-dev.sh`).
- Added new user stories to [`docs/USER_STORIES.md`](docs/USER_STORIES.md): **Supabase account & cross-device sync** (`US-802` / `US-803`, promoted to `NEXT`), **AI recipe & ingredient chatbot** (`US-308`), and **in-app version check & update button** for macOS (`update-scandaglio`) and iOS (SideStore) (`US-906`).

### 2026-12-23

- **Fix SideStore custom URL scheme launch (`go_router` fallback) & zero-dependency macOS updater:**
  - Updated `createAppRouter` to redirect custom URL schemes (such as SideStore's `sidestore-<bundleId>:///` launcher URL), `/`, and unknown paths to `/recipes` instead of showing GoRouter's unstyled "Page Not Found" screen; disabled `FlutterDeepLinkingEnabled` in `ios/Runner/Info.plist`; added regression widget tests in `test/app/app_router_test.dart`.
  - Updated `scripts/update-scandaglio.sh` to fall back to built-in macOS `curl` (no Homebrew/`gh` required for public releases) and fall back to `~/Applications` when `/Applications` is not writable.
- **Automated zero-cost macOS & iOS release pipeline (`US-905`):**
  - Added [`.github/workflows/release.yml`](.github/workflows/release.yml) triggered by `v*` tags (and manual dispatch) to build deep ad-hoc-signed `Scandaglio-macOS.dmg`, unsigned `Scandaglio-iOS-unsigned.ipa`, and auto-generated SideStore/AltStore `apps.json` feed.
  - Updated iOS display name (`Info.plist`) to `Scandaglio`, configured macOS `Release.entitlements` for direct unsigned updates + network client access, and generated full macOS/iOS AppIcon sets from `scandaglio_logo.svg` (`scripts/generate-icons.sh`).
  - Added MacBook updater (`scripts/update-scandaglio.sh`), private-repo SideStore Tailscale sync helper (`scripts/sync-sidestore-feed.sh`), and [`docs/RELEASING.md`](docs/RELEASING.md).
- **Simplified core UX around direct Food Cost Calculation:**
  - Redesigned the Recipe editor into a direct, live **Food Cost Calculator** (inspired by Qubi): type any ingredient name (with autocomplete for existing pantry items) + quantity + inline unit price (`€/kg`, `€/l`, `€/pc`) and see live plate cost, suggested menu price, food cost %, and profit as you type — **newly typed ingredients and their direct prices are automatically added to your pantry** (`SaveRecipeWithIngredients`, Drift schema `v2 → v3`).
  - Made **Ingredients** and **Purchases** clearly optional under an **Optional · Pantry & stock** sidebar section; simplified the New Ingredient dialog to just Name, Measurement type, and optional direct Price (tucking trim waste %, category, and unit conversions cleanly inside an expandable **Advanced options** panel).
  - Created a bespoke geometric SVG logo ([`scandaglio_logo.svg`](apps/scandaglio_app/assets/images/scandaglio_logo.svg)) depicting concentric plate arcs + calibrated sounding line & plumb bob.
  - Replaced Inter with bundled **IBM Plex Sans** (serious industrial/desktop typography) + **STIX Two Text** for genuine **mathematical notation** (stacked fractions with horizontal vinculum bars, $\sum$, $\lfloor \cdot \rfloor$, italic math variables & subscripts) across Costing, Pricing, Production, and How it works.
  - Removed the developer-only `Show .mmd` button from **How it works** and updated the workflow diagram to reflect the recipe-first flow.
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
