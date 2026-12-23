import 'package:decimal/decimal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scandaglio_app/app/providers.dart';
import 'package:scandaglio_app/features/production/presentation/leftover_ingredient_tile.dart';
import 'package:scandaglio_app/features/recipes/providers.dart';
import 'package:scandaglio_app/l10n/generated/app_localizations.dart';
import 'package:scandaglio_app/shared/formatters/decimal_input_parser.dart';
import 'package:scandaglio_app/shared/widgets/kpi_tile.dart';
import 'package:scandaglio_app/shared/widgets/math_formula.dart';
import 'package:scandaglio_app/shared/widgets/scandaglio_formulas.dart';
import 'package:scandaglio_app/shared/widgets/section_card.dart';
import 'package:scandaglio_core/scandaglio_core.dart';

/// Stock availability, limiting ingredient and leftovers tab (US-501, US-502).
class ProductionTab extends ConsumerStatefulWidget {
  const ProductionTab({required this.snapshot, super.key});

  final RecipeSnapshot snapshot;

  @override
  ConsumerState<ProductionTab> createState() => _ProductionTabState();
}

class _ProductionTabState extends ConsumerState<ProductionTab> {
  late final TextEditingController _portionsController;
  late Decimal _plannedPortions;

  @override
  void initState() {
    super.initState();
    _plannedPortions = Decimal.fromInt(
      widget.snapshot.productionPlan.maxPortions,
    );
    _portionsController = TextEditingController(
      text: _plannedPortions.toString(),
    );
  }

  @override
  void didUpdateWidget(covariant ProductionTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.snapshot.recipe.id != widget.snapshot.recipe.id) {
      _plannedPortions = Decimal.fromInt(
        widget.snapshot.productionPlan.maxPortions,
      );
      _portionsController.text = _plannedPortions.toString();
    }
  }

  @override
  void dispose() {
    _portionsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!; // App always installs l10n.
    final ingredientsById =
        ref.watch(allIngredientsMapProvider).asData?.value ?? const {};
    final availableEp = ref.watch(availableEpStockProvider);

    final plan = widget.snapshot.productionPlan;
    final statusById = {
      for (final status in plan.ingredients) status.ingredientId: status,
    };
    final leftovers = ref
        .watch(leftoverCalculatorProvider)
        .calculate(
          recipe: widget.snapshot.recipe,
          availableEp: availableEp,
          portions: _plannedPortions,
          ingredientsById: ingredientsById,
        );
    final limitingNames = [
      for (final id in plan.limitingIngredientIds)
        ingredientsById[id]?.name ?? id,
    ];

    return Align(
      alignment: AlignmentDirectional.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 960),
        child: ListView(
          padding: const EdgeInsetsDirectional.all(16),
          children: [
            SectionCard(
              title: l10n.productionSummaryTitle,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      KpiTile(
                        label: l10n.recipesCardMaxPortions,
                        value: l10n.commonPortionsCount(plan.maxPortions),
                        accentColor: plan.maxPortions == 0
                            ? Theme.of(context).colorScheme.error
                            : Theme.of(context).colorScheme.primary,
                      ),
                      if (limitingNames.isNotEmpty)
                        KpiTile(
                          label: l10n.productionLimitingLabel,
                          value: limitingNames.join(', '),
                          accentColor: Theme.of(context).colorScheme.tertiary,
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Builder(
                    builder: (_) {
                      final spec = ScandaglioFormulas.stockSymbolic(l10n);
                      return MathFormulaBlock(
                        equations: spec.equations,
                        legendItems: spec.legend,
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            SectionCard(
              title: l10n.productionPlanHeading,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      SizedBox(
                        width: 170,
                        child: TextField(
                          controller: _portionsController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: InputDecoration(
                            labelText: l10n.productionPlanPortionsLabel,
                          ),
                          onChanged: (raw) {
                            final parsed = const DecimalInputParser().tryParse(
                              raw,
                            );
                            if (parsed != null && !parsed.isNegative) {
                              setState(() => _plannedPortions = parsed);
                            }
                          },
                        ),
                      ),
                      OutlinedButton(
                        onPressed: () {
                          final max = Decimal.fromInt(plan.maxPortions);
                          setState(() {
                            _plannedPortions = max;
                            _portionsController.text = max.toString();
                          });
                        },
                        child: Text(l10n.productionSetToMax(plan.maxPortions)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  for (final item in leftovers)
                    LeftoverIngredientTile(
                      name:
                          ingredientsById[item.ingredientId]?.name ??
                          item.ingredientId,
                      leftover: item,
                      status: statusById[item.ingredientId],
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
