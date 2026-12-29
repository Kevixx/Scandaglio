# Domain — Restaurant food costing

This is the single source of truth for business vocabulary and formulas.
Code in `packages/scandaglio_core` must match this document; tests reference the worked example below.

## Data flow

```mermaid
flowchart TD
  recipes["Recipes (Core calculator)<br/>Enter dish, ingredients & direct prices"]
  ingredients["Ingredients (Optional)<br/>Auto-saved pantry, direct prices & trim yield %"]
  purchases["Purchases (Optional)<br/>Receipts update prices & add kitchen stock"]
  pricing["Pricing & profit<br/>Target food cost %, VAT, menu price & profit"]
  stock["Stock & leftovers<br/>Max plates, runs out first & leftovers"]

  purchases -->|"Receipt prices & bought qty"| ingredients
  ingredients -->|"Reusable items & unit costs"| recipes
  recipes -->|"Plate cost"| pricing
  recipes -->|"Dose / plate"| stock
```

(Bundled as `.mmd` assets in `apps/scandaglio_app/assets/diagrams/workflow_{en,it}.mmd` and rendered inside the app's **How it works** screen.)

## Glossary

| Term | Meaning |
|---|---|
| **Ingredient** | A purchasable product (e.g. "Guanciale"). Has a base unit dimension: mass (g), volume (ml) or count (pc). |
| **Purchase / Shopping list line** | What was bought: ingredient, pack size, quantity, price, supplier, date. Price is **AP**. |
| **AP — As Purchased** | Quantity/price as it arrives from the supplier (with rind, bones, peel…). |
| **EP — Edible Portion** | Usable quantity after trimming/cleaning/cooking loss. Recipes are written in EP. |
| **Yield %** | `EP / AP`. Guanciale with rind removed ≈ 90 %. Defaults to 100 %. |
| **Recipe** | List of ingredient lines (EP quantities) and/or sub-recipes, for **N portions** (default 1). |
| **Sub-recipe** | A recipe used as an ingredient (sauce, dough, stock). Has its own batch yield. |
| **Q-factor** | % added to cover un-measured items (salt, oil, spices, garnish). Defaults to 0 % (typical 2–5 % when enabled). |
| **Food cost (plate cost)** | Cost of ingredients for one portion. |
| **Food cost %** | Plate cost ÷ **net** selling price. Restaurant target typically 25–35 %; configurable as a workspace default and optionally overridden per recipe (US-409). |
| **Added % on cost (markup)** | (Net price − cost) ÷ cost. Adding +200 % on a €2 plate sets the net price to €6. |
| **Profit per plate** | Net price − plate cost (before kitchen overhead). |
| **VAT (IVA)** | Tax on selling price. Defaults to 0 % (e.g. 10 % for Italy restaurant service). Food cost % and profit are always computed on the **net** (ex-VAT) price. |
| **Costing method** | How the unit cost of an ingredient is chosen: *last price* (default), *weighted average*, later *FIFO lots*. |
| **Limiting ingredient** | The ingredient that runs out first and caps how many portions can be produced. |

## Units

- Store every quantity in its **base unit**: `g` (mass), `ml` (volume), `pc` (count).
- Display units: kg, g, l, dl, cl, ml, pc, dozen, plus user-defined packs ("case of 6 × 1 l").
- Converting **volume ↔ mass** requires an ingredient density (`g/ml`), e.g. olive oil `0.91`: `g = ml × density`, `ml = g ÷ density`.
- Converting **count ↔ mass** requires an average weight per piece (`g/pc`), e.g. egg `60 g`: `g = pc × g/pc`, `pc = g ÷ g/pc`.
- When both factors are set, **count ↔ volume** converts transitively via grams.
- Without those factors, cross-dimension conversion is a **validation error**, not a guess.

## Formulas

```text
AP unit cost       = purchase price ÷ purchased quantity (base units)
EP unit cost       = AP unit cost ÷ yield
Line cost          = EP quantity × EP unit cost
Recipe cost        = Σ line costs + Σ sub-recipe costs
Recipe cost (Q)    = recipe cost × (1 + Q-factor)
Cost per portion   = recipe cost (Q) ÷ portions

Food cost %        = cost per portion ÷ net price
Added % on cost    = (net price − cost per portion) ÷ cost per portion
Profit / plate     = net price − cost per portion

Net price from added % on cost     = cost per portion × (1 + added %)
Net price from target food cost %  = cost per portion ÷ target FC %
Gross price (menu, incl. VAT)      = net price × (1 + VAT %)
Net price from menu price          = gross price ÷ (1 + VAT %)

Available EP of ingredient i   = Σ purchased AP_i × yield_i − already consumed
Portions possible              = floor( min_i ( available EP_i ÷ EP needed per portion_i ) )
Leftover EP of ingredient i    = available EP_i − portions possible × EP needed per portion_i
```

### Rounding rules

- Calculate with full `Decimal` precision; **round only for display** (money 2 dp, % 1 dp).
- Suggested menu price may be rounded up to a "price ending" (e.g. .00 / .50 / .90) — a setting.

## Worked example — Spaghetti alla carbonara (1 portion)

Purchases:

| Ingredient | Bought | Price | Yield |
|---|---|---|---|
| Spaghetti | 1 kg | €2.40 | 100 % |
| Guanciale | 1 kg | €18.00 | 90 % |
| Pecorino Romano | 1 kg | €22.00 | 100 % |
| Eggs | 30 pc | €7.50 | 100 % |

Recipe (EP, 1 portion), Q-factor 3 % (pepper, salt):

| Line | EP qty | EP unit cost | Line cost |
|---|---|---|---|
| Spaghetti | 100 g | €0.0024/g | €0.2400 |
| Guanciale | 40 g | €0.018 ÷ 0.90 = €0.0200/g | €0.8000 |
| Pecorino | 20 g | €0.0220/g | €0.4400 |
| Eggs | 2 pc | €0.2500/pc | €0.5000 |
| **Subtotal** | | | **€1.9800** |
| + Q-factor 3 % | | | €0.0594 |
| **Cost per portion** | | | **€2.0394 → €2.04** |

Pricing:

- Target food cost 28 % → net price = 2.0394 ÷ 0.28 = **€7.28**; with IVA 10 % → **€8.01** (round to €8.50 if ".50" ending is chosen).
- Menu price €12.00 incl. IVA → net €10.91 → food cost **18.7 %**, added % on cost **434.9 %**, profit **€8.87**/plate.

Production from the purchases above:

| Ingredient | Available EP | Needed/portion | Portions |
|---|---|---|---|
| Spaghetti | 1000 g | 100 g | **10** ← limiting |
| Guanciale | 900 g | 40 g | 22.5 |
| Pecorino | 1000 g | 20 g | 50 |
| Eggs | 30 pc | 2 pc | 15 |

→ **10 portions** possible. Leftovers: guanciale 500 g EP, pecorino 800 g, eggs 10 pc, spaghetti 0 g.
