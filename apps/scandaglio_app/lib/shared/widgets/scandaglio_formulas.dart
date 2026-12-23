import 'package:scandaglio_app/l10n/generated/app_localizations.dart';
import 'package:scandaglio_app/shared/widgets/math_formula.dart';

/// Complete mathematical formula specification: clean single-equation lines
/// plus a structured, human-friendly symbol glossary.
final class FormulaSpec {
  const FormulaSpec({required this.equations, this.legend = const []});

  final List<MathEquationLine> equations;
  final List<MathLegendItem> legend;
}

/// Builders for every mathematical equation across Costing, Pricing,
/// Production, and How it works. Uses unique, non-colliding symbols (`k` for
/// the seasoning/Q-factor buffer, `Q` exclusively for bought quantity).
final class ScandaglioFormulas {
  const ScandaglioFormulas._();

  /// `c_paid = P / Q`
  static FormulaSpec paidUnitSymbolic(AppLocalizations l10n) => FormulaSpec(
    equations: const [
      MathEquationLine(
        node: MathRow([
          MathSym('c', sub: 'paid'),
          MathOp('=', accent: true),
          MathFrac(numerator: MathSym('P'), denominator: MathSym('Q')),
        ]),
      ),
    ],
    legend: [
      MathLegendItem(
        symbol: const MathSym('P'),
        description: l10n.mathSymPaidTotal,
      ),
      MathLegendItem(
        symbol: const MathSym('Q'),
        description: l10n.mathSymBoughtQty,
      ),
    ],
  );

  /// `c_usable = c_paid / y`
  static FormulaSpec usableUnitSymbolic(AppLocalizations l10n) => FormulaSpec(
    equations: const [
      MathEquationLine(
        node: MathRow([
          MathSym('c', sub: 'usable'),
          MathOp('=', accent: true),
          MathFrac(
            numerator: MathSym('c', sub: 'paid'),
            denominator: MathSym('y'),
          ),
        ]),
      ),
    ],
    legend: [
      MathLegendItem(
        symbol: const MathSym('c', sub: 'paid'),
        description: l10n.mathSymPaidUnitCost,
      ),
      MathLegendItem(
        symbol: const MathSym('y'),
        description: l10n.mathSymYield,
      ),
    ],
  );

  /// `C_plate = ((Σ_i q_i · c_i) · (1 + k)) / N`
  static FormulaSpec plateCostSymbolic(AppLocalizations l10n) => FormulaSpec(
    equations: const [
      MathEquationLine(
        node: MathRow([
          MathSym('C', sub: 'plate'),
          MathOp('=', accent: true),
          MathFrac(
            numerator: MathRow([
              MathGroup(
                MathRow([
                  MathSum(),
                  MathSym('q', sub: 'i'),
                  MathOp('·'),
                  MathSym('c', sub: 'i'),
                ]),
              ),
              MathOp('·'),
              MathGroup(MathRow([MathText('1'), MathOp('+'), MathSym('k')])),
            ]),
            denominator: MathSym('N'),
          ),
        ]),
      ),
    ],
    legend: [
      MathLegendItem(
        symbol: const MathSym('q', sub: 'i'),
        description: l10n.mathSymLineQty,
      ),
      MathLegendItem(
        symbol: const MathSym('c', sub: 'i'),
        description: l10n.mathSymLineUnitCost,
      ),
      MathLegendItem(
        symbol: const MathSym('k'),
        description: l10n.mathSymSeasoningBuffer,
      ),
      MathLegendItem(
        symbol: const MathSym('N'),
        description: l10n.mathSymPortions,
      ),
    ],
  );

  /// Live substituted plate cost equation.
  static List<MathEquationLine> plateCostLive({
    required String subtotal,
    required String qFactorPercent,
    required String portions,
    required String perPortion,
  }) => [
    MathEquationLine(
      node: MathRow([
        const MathSym('C', sub: 'plate'),
        const MathOp('=', accent: true),
        MathFrac(
          numerator: MathRow([
            MathText(subtotal),
            const MathOp('·'),
            MathGroup(
              MathRow([
                const MathText('1'),
                const MathOp('+'),
                MathText(qFactorPercent),
              ]),
            ),
          ]),
          denominator: MathText(portions),
        ),
        const MathOp('=', accent: true),
        MathText(perPortion, bold: true, accent: true),
      ]),
    ),
  ];

  /// Symbolic suggested menu price equations — one crisp equation per row.
  static FormulaSpec suggestPriceSymbolic(AppLocalizations l10n) {
    final taxSym = MathSym(l10n.mathTaxSymbol, italic: false);
    return FormulaSpec(
      equations: [
        MathEquationLine(
          caption: l10n.mathOptionMarkupLabel,
          node: const MathRow([
            MathSym('P', sub: 'net'),
            MathOp('=', accent: true),
            MathSym('C'),
            MathOp('·'),
            MathGroup(MathRow([MathText('1'), MathOp('+'), MathSym('m')])),
          ]),
        ),
        MathEquationLine(
          caption: l10n.mathOptionFoodCostLabel,
          node: const MathRow([
            MathSym('P', sub: 'net'),
            MathOp('=', accent: true),
            MathFrac(numerator: MathSym('C'), denominator: MathSym('FC')),
          ]),
        ),
        MathEquationLine(
          caption: l10n.mathOptionGrossLabel,
          node: MathRow([
            const MathSym('P', sub: 'menu'),
            const MathOp('=', accent: true),
            const MathSym('P', sub: 'net'),
            const MathOp('·'),
            MathGroup(
              MathRow([const MathText('1'), const MathOp('+'), taxSym]),
            ),
          ]),
        ),
      ],
      legend: [
        MathLegendItem(
          symbol: const MathSym('C'),
          description: l10n.mathSymPlateCost,
        ),
        MathLegendItem(
          symbol: const MathSym('m'),
          description: l10n.mathSymMarkup,
        ),
        MathLegendItem(
          symbol: const MathSym('FC'),
          description: l10n.mathSymTargetFc,
        ),
        MathLegendItem(symbol: taxSym, description: l10n.mathSymVat),
      ],
    );
  }

  /// Live substituted price suggestion from added % on cost.
  static List<MathEquationLine> suggestMarkupLive({
    required String cost,
    required String markupPercent,
    required String net,
    required String vatPercent,
    required String gross,
  }) => [
    MathEquationLine(
      node: MathRow([
        const MathSym('P', sub: 'net'),
        const MathOp('=', accent: true),
        MathText(cost),
        const MathOp('·'),
        MathGroup(
          MathRow([
            const MathText('1'),
            const MathOp('+'),
            MathText(markupPercent),
          ]),
        ),
        const MathOp('=', accent: true),
        MathText(net, bold: true),
      ]),
    ),
    MathEquationLine(
      node: MathRow([
        const MathSym('P', sub: 'menu'),
        const MathOp('=', accent: true),
        MathText(net),
        const MathOp('·'),
        MathGroup(
          MathRow([
            const MathText('1'),
            const MathOp('+'),
            MathText(vatPercent),
          ]),
        ),
        const MathOp('=', accent: true),
        MathText(gross, bold: true, accent: true),
      ]),
    ),
  ];

  /// Live substituted price suggestion from target food cost %.
  static List<MathEquationLine> suggestFoodCostLive({
    required String cost,
    required String targetPercent,
    required String net,
    required String vatPercent,
    required String gross,
  }) => [
    MathEquationLine(
      node: MathRow([
        const MathSym('P', sub: 'net'),
        const MathOp('=', accent: true),
        MathFrac(
          numerator: MathText(cost),
          denominator: MathText(targetPercent),
        ),
        const MathOp('=', accent: true),
        MathText(net, bold: true),
      ]),
    ),
    MathEquationLine(
      node: MathRow([
        const MathSym('P', sub: 'menu'),
        const MathOp('=', accent: true),
        MathText(net),
        const MathOp('·'),
        MathGroup(
          MathRow([
            const MathText('1'),
            const MathOp('+'),
            MathText(vatPercent),
          ]),
        ),
        const MathOp('=', accent: true),
        MathText(gross, bold: true, accent: true),
      ]),
    ),
  ];

  /// Symbolic menu price analysis equations — one crisp equation per row.
  static FormulaSpec analyzeSymbolic(AppLocalizations l10n) {
    final taxSym = MathSym(l10n.mathTaxSymbol, italic: false);
    return FormulaSpec(
      equations: [
        MathEquationLine(
          node: MathRow([
            const MathSym('P', sub: 'net'),
            const MathOp('=', accent: true),
            MathFrac(
              numerator: const MathSym('P', sub: 'menu'),
              denominator: MathRow([
                const MathText('1'),
                const MathOp('+'),
                taxSym,
              ]),
            ),
          ]),
        ),
        const MathEquationLine(
          node: MathRow([
            MathSym('Π', italic: false),
            MathOp('=', accent: true),
            MathSym('P', sub: 'net'),
            MathOp('−'),
            MathSym('C'),
          ]),
        ),
        const MathEquationLine(
          node: MathRow([
            MathSym('FC'),
            MathOp('=', accent: true),
            MathFrac(
              numerator: MathSym('C'),
              denominator: MathSym('P', sub: 'net'),
            ),
          ]),
        ),
      ],
      legend: [
        MathLegendItem(
          symbol: const MathSym('P', sub: 'menu'),
          description: l10n.mathSymMenuPrice,
        ),
        MathLegendItem(
          symbol: const MathSym('P', sub: 'net'),
          description: l10n.mathSymNetPrice,
        ),
        MathLegendItem(
          symbol: const MathSym('Π', italic: false),
          description: l10n.mathSymProfit,
        ),
        MathLegendItem(
          symbol: const MathSym('FC'),
          description: l10n.mathSymTargetFc,
        ),
      ],
    );
  }

  /// Live substituted menu price analysis equations — one equation per row.
  static List<MathEquationLine> analyzeLive({
    required String gross,
    required String vatPercent,
    required String net,
    required String cost,
    required String profit,
    required String foodCostPercent,
  }) => [
    MathEquationLine(
      node: MathRow([
        const MathSym('P', sub: 'net'),
        const MathOp('=', accent: true),
        MathFrac(
          numerator: MathText(gross),
          denominator: MathRow([
            const MathText('1'),
            const MathOp('+'),
            MathText(vatPercent),
          ]),
        ),
        const MathOp('=', accent: true),
        MathText(net, bold: true),
      ]),
    ),
    MathEquationLine(
      node: MathRow([
        const MathSym('Π', italic: false),
        const MathOp('=', accent: true),
        MathText(net),
        const MathOp('−'),
        MathText(cost),
        const MathOp('=', accent: true),
        MathText(profit, bold: true, accent: true),
      ]),
    ),
    MathEquationLine(
      node: MathRow([
        const MathSym('FC'),
        const MathOp('=', accent: true),
        MathFrac(
          numerator: MathText(cost),
          denominator: MathText(net),
        ),
        const MathOp('=', accent: true),
        MathText(foodCostPercent, bold: true),
      ]),
    ),
  ];

  /// Symbolic stock, max portions, and leftovers equations.
  static FormulaSpec stockSymbolic(AppLocalizations l10n) => FormulaSpec(
    equations: const [
      MathEquationLine(
        node: MathRow([
          MathSym('N', sub: 'max'),
          MathOp('=', accent: true),
          MathGroup(
            MathRow([
              MathText('min'),
              MathSym('', sub: 'i'),
              MathText(' '),
              MathFrac(
                numerator: MathSym('S', sub: 'i'),
                denominator: MathSym('q', sub: 'i'),
              ),
            ]),
            delimiter: MathDelimiter.floor,
          ),
        ]),
      ),
      MathEquationLine(
        node: MathRow([
          MathSym('R', sub: 'i'),
          MathOp('=', accent: true),
          MathSym('S', sub: 'i'),
          MathOp('−'),
          MathSym('N'),
          MathOp('·'),
          MathSym('q', sub: 'i'),
        ]),
      ),
    ],
    legend: [
      MathLegendItem(
        symbol: const MathSym('S', sub: 'i'),
        description: l10n.mathSymStock,
      ),
      MathLegendItem(
        symbol: const MathSym('q', sub: 'i'),
        description: l10n.mathSymDosePerPlate,
      ),
      MathLegendItem(
        symbol: const MathSym('N', sub: 'max'),
        description: l10n.mathSymMaxPlates,
      ),
      MathLegendItem(
        symbol: const MathSym('R', sub: 'i'),
        description: l10n.mathSymLeftover,
      ),
    ],
  );
}
