# User stories & backlog

Living backlog. **Update the status in the same change that implements a story** (see `AGENTS.md`).

**Status:** ⬜ Todo · 🟨 In progress · ✅ Done · ⏸️ Deferred
**Priority:** `MVP` (first usable release) · `NEXT` · `LATER`

Persona: **Chef/Owner** — runs a restaurant kitchen, buys groceries, writes recipes, sets menu prices.

---

## Progress summary

| Epic                           | Stories | Done |
| ------------------------------ | ------- | ---- |
| E0 Project foundation          | 6       | 6    |
| E1 Ingredients & units         | 6       | 5    |
| E2 Purchases / shopping list   | 6       | 3    |
| E3 Recipes                     | 8       | 4    |
| E4 Costing & pricing           | 9       | 7    |
| E5 Stock & production planning | 6       | 2    |
| E6 Menu & reports              | 5       | 0    |
| E7 Settings & localization     | 6       | 6    |
| E8 Sync & multi-device         | 6       | 3    |
| E9 Platforms & distribution    | 6       | 3    |

---

## E0 — Project foundation

| ID     | Story                                                                                                                                   | Priority | Status |
| ------ | --------------------------------------------------------------------------------------------------------------------------------------- | -------- | ------ |
| US-000 | As a developer, I want README, AGENTS.md, user stories, domain doc and ADRs so that humans and AI agents share the same rules.          | MVP      | ✅     |
| US-001 | As a developer, I want the Flutter toolchain pinned with `mise` and a pub-workspace monorepo scaffolded (`apps/`, `packages/`).         | MVP      | ✅     |
| US-002 | As a developer, I want strict lints (`very_good_analysis`) and `dart format` enforced.                                                  | MVP      | ✅     |
| US-003 | As a developer, I want CI (GitHub Actions) running analyze + tests + coverage on every push.                                            | MVP      | ✅     |
| US-004 | As a developer, I want `Money`, `Quantity`, `Percentage` value objects on `Decimal` so no money math uses `double`.                     | MVP      | ✅     |
| US-005 | As a developer, I want a Drift database with migrations and sync-ready columns (`id` UUIDv7, `workspace_id`, timestamps, `deleted_at`). | MVP      | ✅     |

## E1 — Ingredients & units

| ID     | Story                                                                                                                                                                               | Priority | Status |
| ------ | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | -------- | ------ |
| US-101 | As a chef, I want to create/edit/delete an ingredient with name, category and base unit (g / ml / pc) so I can reuse it in purchases and recipes (blocking delete if still in use). | MVP      | ✅     |
| US-102 | As a chef, I want to set a **yield %** (trim/waste) per ingredient so recipe costs use the edible portion.                                                                          | MVP      | ✅     |
| US-103 | As a chef, I want units converted automatically (kg↔g, l↔ml, dozen↔pc).                                                                                                             | MVP      | ✅     |
| US-104 | As a chef, I want to set density (g/ml) or average weight per piece so I can mix volume, mass and count.                                                                            | NEXT     | ✅     |
| US-105 | As a chef, I want to search and filter ingredients by name/category/supplier.                                                                                                       | NEXT     | ✅     |
| US-106 | As a chef, I want to mark allergens (EU 14) on ingredients so recipes inherit them.                                                                                                 | LATER    | ⬜     |

**Acceptance (US-102):** yield must be > 0 % and ≤ 100 %; default 100 %; EP cost = AP cost ÷ yield (see `DOMAIN.md`).

## E2 — Purchases / shopping list

| ID     | Story                                                                                                                                            | Priority | Status |
| ------ | ------------------------------------------------------------------------------------------------------------------------------------------------ | -------- | ------ |
| US-201 | As a chef, I want to enter a shopping list (date, supplier, lines of ingredient + quantity + unit + total price) so the app knows my real costs. | MVP      | ✅     |
| US-202 | As a chef, I want to enter pack prices ("6 × 1 l for €12") and get the unit cost computed.                                                       | MVP      | ✅     |
| US-203 | As a chef, I want to see the price history of an ingredient and be alerted when the price changes by more than X %.                              | NEXT     | ⬜     |
| US-204 | As a chef, I want to manage suppliers (name, contact, notes).                                                                                    | NEXT     | ⬜     |
| US-205 | As a chef, I want to choose the costing method (last price / weighted average).                                                                  | NEXT     | ✅     |
| US-206 | As a chef, I want to import a shopping list from CSV (and later scan a receipt/invoice).                                                         | LATER    | ⬜     |

**Acceptance (US-201):** totals shown in workspace currency; quantity > 0; price ≥ 0; unknown ingredients can be created inline.

## E3 — Recipes

| ID     | Story                                                                                                                                                                                 | Priority | Status |
| ------ | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | -------- | ------ |
| US-301 | As a chef, I want to create a recipe with ingredient lines (EP quantity + unit) for **1 portion by default**.                                                                         | MVP      | ✅     |
| US-302 | As a chef, I want to define a recipe for **N portions** (or a batch, e.g. "2 l of sauce") and still see the cost of **one** portion.                                                  | MVP      | ✅     |
| US-303 | As a chef, I want to scale a recipe to any number of portions and see scaled quantities.                                                                                              | MVP      | ✅     |
| US-304 | As a chef, I want to use a recipe as a **sub-recipe** inside another (sauce in a pasta dish) with cycle detection.                                                                    | NEXT     | ⬜     |
| US-305 | As a chef, I want to add method steps, photos and notes to a recipe.                                                                                                                  | LATER    | ⬜     |
| US-306 | As a chef, I want to duplicate a recipe to create a variant.                                                                                                                          | NEXT     | ⬜     |
| US-307 | As a chef, I want recipe allergens computed from ingredients.                                                                                                                         | LATER    | ⬜     |
| US-308 | As a chef, I want an AI chatbot assistant that drafts a recipe from a natural-language prompt and automatically creates any missing ingredients (with units and prices) in my pantry. | NEXT     | ✅     |

**Acceptance (US-302):** portions ≥ 1 (decimals allowed for batches); cost per portion = recipe cost ÷ portions.

## E4 — Costing & pricing

| ID     | Story                                                                                                                                                      | Priority | Status |
| ------ | ---------------------------------------------------------------------------------------------------------------------------------------------------------- | -------- | ------ |
| US-401 | As a chef, I want to see the **cost per portion** with a per-line breakdown and the most expensive lines highlighted.                                      | MVP      | ✅     |
| US-402 | As a chef, I want to add a **Q-factor %** (salt, oil, spices) to a recipe or as a workspace default.                                                       | MVP      | ✅     |
| US-403 | As a chef, I want to enter an **added % on cost** (or target food cost %) and get the suggested net and menu (incl. VAT) price.                            | MVP      | ✅     |
| US-404 | As a chef, I want to enter my actual menu price and see food cost %, added % on cost, and profit per plate.                                                | MVP      | ✅     |
| US-405 | As a chef, I want VAT % configurable (default 0 %, e.g. 10 % for Italy) and all % computed on the net price.                                               | MVP      | ✅     |
| US-406 | As a chef, I want suggested prices rounded to a chosen ending (.00 / .50 / .90).                                                                           | NEXT     | ⬜     |
| US-407 | As a chef, I want recipe costs to update automatically when a new purchase changes an ingredient price, with a "cost changed" badge.                       | NEXT     | ⬜     |
| US-408 | As a chef, I want clear in-app explanations of how Ingredients, Purchases, Recipes and every formula work.                                                 | MVP      | ✅     |
| US-409 | As a chef, I want to set a custom target food cost % per recipe (overriding the workspace default) so each dish is judged and priced against its own goal. | NEXT     | ✅     |

**Acceptance (US-403/404):** results match the worked example in `DOMAIN.md` to the cent.

## E5 — Stock & production planning

| ID     | Story                                                                                                                           | Priority | Status |
| ------ | ------------------------------------------------------------------------------------------------------------------------------- | -------- | ------ |
| US-501 | As a chef, I want to see **how many portions** of a recipe I can make from what I bought, and which ingredient is **limiting**. | MVP      | ✅     |
| US-502 | As a chef, I want to see **leftovers** of every ingredient after producing N portions.                                          | MVP      | ✅     |
| US-503 | As a chef, I want to plan production of several recipes at once (e.g. 20 carbonara + 15 amatriciana) and see shortages.         | NEXT     | ⬜     |
| US-504 | As a chef, I want to record production/sales so stock is consumed and on-hand quantities stay correct.                          | NEXT     | ⬜     |
| US-505 | As a chef, I want to record waste (spoilage, mistakes) with reason, and see waste cost.                                         | LATER    | ⬜     |
| US-506 | As a chef, I want a generated shopping list for planned production minus current stock.                                         | LATER    | ⬜     |

**Acceptance (US-501/502):** matches the production table in `DOMAIN.md` (10 portions, spaghetti limiting).

## E6 — Menu & reports

| ID     | Story                                                                                                | Priority | Status |
| ------ | ---------------------------------------------------------------------------------------------------- | -------- | ------ |
| US-601 | As an owner, I want a menu overview with every dish's cost, price, food cost % and margin, sortable. | NEXT     | ⬜     |
| US-602 | As an owner, I want dishes over the target food cost % flagged in red.                               | NEXT     | ⬜     |
| US-603 | As an owner, I want menu engineering (popularity × profitability: stars, plowhorses, puzzles, dogs). | LATER    | ⬜     |
| US-604 | As an owner, I want to export recipe cards and cost reports as PDF/CSV.                              | LATER    | ⬜     |
| US-605 | As an owner, I want theoretical vs actual food cost over a period.                                   | LATER    | ⬜     |

## E7 — Settings & localization

| ID     | Story                                                                                                                                                                                    | Priority | Status |
| ------ | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | -------- | ------ |
| US-701 | As a user, I want the app in **English**.                                                                                                                                                | MVP      | ✅     |
| US-702 | As a user, I want the app in **Italian**, switchable at runtime.                                                                                                                         | NEXT     | ✅     |
| US-703 | As a user, I want currency, VAT default, target food cost % and Q-factor default set per workspace.                                                                                      | MVP      | ✅     |
| US-704 | As a user, I want numbers, money and dates formatted for my locale (1.234,56 € vs €1,234.56).                                                                                            | MVP      | ✅     |
| US-705 | As a user, I want light/dark theme following the system.                                                                                                                                 | NEXT     | ✅     |
| US-706 | As a user who needs larger text, I want a font-size multiplier in Settings (`0.9×`–`1.6×`) and a centered, single-line phone bottom navigation bar that stays crisp at large text sizes. | NEXT     | ✅     |

## E8 — Sync & multi-device

| ID     | Story                                                                                                                                                | Priority | Status |
| ------ | ---------------------------------------------------------------------------------------------------------------------------------------------------- | -------- | ------ |
| US-801 | As a chef, I want to export/import all data as a backup file.                                                                                        | NEXT     | ⬜     |
| US-802 | As an owner, I want a Supabase-backed account and a **shared workspace** (restaurant) synced between Mac, iPhone, and Linux with Row-Level Security. | NEXT     | ✅     |
| US-803 | As a chef, I want the app to work fully offline (local Drift SQLite) and automatically sync changes with Supabase when back online.                  | NEXT     | ✅     |
| US-804 | As an owner, I want to invite staff with roles (owner, chef, viewer).                                                                                | LATER    | ⬜     |
| US-805 | As an owner, I want multiple workspaces (several restaurants).                                                                                       | LATER    | ⬜     |
| US-806 | As a user, I want to safely reset my local device database and/or permanently delete my Supabase cloud account and cloud workspaces from Settings.   | NEXT     | ✅     |
| US-807 | As a user, I want to reset a forgotten password via email (completing the reset on our hosted web page) and change my password while signed in.      | NEXT     | ✅     |

## E9 — Platforms & distribution

| ID     | Story                                                                                                                                                                | Priority | Status |
| ------ | -------------------------------------------------------------------------------------------------------------------------------------------------------------------- | -------- | ------ |
| US-901 | As a developer, I want to run the app on **Linux (Omarchy)** for testing.                                                                                            | MVP      | ✅     |
| US-902 | As an owner, I want a signed, notarized **macOS** app.                                                                                                               | NEXT     | ⬜     |
| US-903 | As an owner, I want an **iOS** app (iPhone + iPad layouts) via TestFlight.                                                                                           | LATER    | ⬜     |
| US-904 | As a user, I want Android and Windows builds.                                                                                                                        | LATER    | ⬜     |
| US-905 | As a developer, I want automated release builds per platform in CI.                                                                                                  | LATER    | ✅     |
| US-906 | As a user, I want an in-app update button that checks GitHub Releases for a newer version and runs `update-scandaglio` on macOS or opens SideStore on iOS to update. | NEXT     | ✅     |
