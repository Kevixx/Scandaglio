import 'dart:convert';

import 'package:decimal/decimal.dart';
import 'package:scandaglio_core/src/ai/ai_draft_response.dart';
import 'package:scandaglio_core/src/ai/ai_recipe_draft.dart';
import 'package:scandaglio_core/src/ai/ai_recipe_line_draft.dart';
import 'package:scandaglio_core/src/shared/dimension.dart';
import 'package:scandaglio_core/src/shared/money.dart';
import 'package:scandaglio_core/src/shared/percentage.dart';
import 'package:scandaglio_core/src/shared/quantity.dart';
import 'package:scandaglio_core/src/shared/unit.dart';

/// Resiliently parses raw LLM text into an [AiDraftResponse].
///
/// Tolerates `<think>...</think>` reasoning blocks, Markdown code fences,
/// common unit aliases (`gr`, `grams`, `liters`, `pcs`, `pz`), and numeric or
/// string decimal values without ever storing `double`.
final class RecipeAssistantParser {
  /// Creates a [RecipeAssistantParser].
  const RecipeAssistantParser();

  static final RegExp _thinkTag = RegExp(
    r'<think>[\s\S]*?</think>',
    caseSensitive: false,
  );
  static final RegExp _jsonFence = RegExp(
    r'```(?:json)?\s*([\s\S]*?)```',
    caseSensitive: false,
  );

  /// Parses [rawContent] into an [AiDraftResponse] in [currency].
  AiDraftResponse parse(String rawContent, {required String currency}) {
    final cleaned = rawContent.replaceAll(_thinkTag, '').trim();
    final jsonMap = _extractJsonObject(cleaned);
    if (jsonMap == null) {
      return AiDraftResponse(assistantMessage: cleaned);
    }

    final rawMessage = jsonMap['message'];
    final message = rawMessage is String && rawMessage.trim().isNotEmpty
        ? rawMessage.trim()
        : '';

    final rawRecipe = jsonMap['recipe'];
    final draft = rawRecipe is Map<String, Object?>
        ? _parseRecipe(rawRecipe, currency)
        : (jsonMap.containsKey('lines')
              ? _parseRecipe(jsonMap, currency)
              : null);

    final fallbackMessage = message.isNotEmpty
        ? message
        : (draft != null ? draft.name : cleaned);

    return AiDraftResponse(assistantMessage: fallbackMessage, draft: draft);
  }

  Map<String, Object?>? _extractJsonObject(String text) {
    final direct = _tryDecodeMap(text);
    if (direct != null) return direct;

    for (final match in _jsonFence.allMatches(text)) {
      final candidate = match.group(1)?.trim() ?? '';
      final decoded = _tryDecodeMap(candidate);
      if (decoded != null) return decoded;
    }

    final start = text.indexOf('{');
    final end = text.lastIndexOf('}');
    if (start != -1 && end > start) {
      return _tryDecodeMap(text.substring(start, end + 1));
    }
    return null;
  }

  Map<String, Object?>? _tryDecodeMap(String candidate) {
    if (candidate.isEmpty) return null;
    try {
      final decoded = jsonDecode(candidate);
      if (decoded is Map<String, Object?>) return decoded;
    } on FormatException {
      return null;
    }
    return null;
  }

  AiRecipeDraft? _parseRecipe(Map<String, Object?> map, String currency) {
    final rawName = map['name'];
    final name = rawName is String ? rawName.trim() : '';
    final rawLines = map['lines'];
    if (name.isEmpty || rawLines is! List) return null;

    final parsedPortions = _parseDecimal(map['portions']);
    final portions = parsedPortions != null && parsedPortions >= Decimal.one
        ? parsedPortions
        : Decimal.one;

    final lines = <AiRecipeLineDraft>[];
    for (final item in rawLines) {
      if (item is! Map<String, Object?>) continue;
      final line = _parseLine(item, currency);
      if (line != null) lines.add(line);
    }
    if (lines.isEmpty) return null;

    final notes = map['notes'] is String
        ? (map['notes']! as String).trim()
        : '';
    final menuPriceDec = _parseDecimal(map['suggested_menu_price']);
    final suggestedMenuPrice =
        menuPriceDec != null && menuPriceDec > Decimal.zero
        ? Money(menuPriceDec, currency)
        : null;

    final qFactorDec = _parseDecimal(map['q_factor_percent']);
    final qFactor =
        qFactorDec != null &&
            qFactorDec >= Decimal.zero &&
            qFactorDec <= Decimal.fromInt(100)
        ? Percentage.fromPercent(qFactorDec)
        : null;

    final targetFcDec = _parseDecimal(map['target_food_cost_percent']);
    final targetFoodCost =
        targetFcDec != null &&
            targetFcDec > Decimal.zero &&
            targetFcDec < Decimal.fromInt(100)
        ? Percentage.fromPercent(targetFcDec)
        : null;

    return AiRecipeDraft(
      name: name,
      portions: portions,
      lines: lines,
      notes: notes,
      suggestedMenuPrice: suggestedMenuPrice,
      qFactor: qFactor,
      targetFoodCost: targetFoodCost,
    );
  }

  AiRecipeLineDraft? _parseLine(Map<String, Object?> map, String currency) {
    final rawName = map['ingredient_name'] ?? map['name'];
    final name = rawName is String ? rawName.trim() : '';
    final qty = _parseDecimal(map['quantity']);
    if (name.isEmpty || qty == null || qty <= Decimal.zero) return null;

    final unit = _parseUnit(map['unit']) ?? Unit.gram;
    final rawPrice = _parseDecimal(map['unit_price']);
    Money? unitPrice;
    Unit? priceUnit;
    if (rawPrice != null && rawPrice >= Decimal.zero) {
      final parsedPriceUnit = _parseUnit(map['price_unit']);
      priceUnit =
          parsedPriceUnit != null && parsedPriceUnit.dimension == unit.dimension
          ? parsedPriceUnit
          : _defaultPriceUnit(unit.dimension);
      unitPrice = Money(rawPrice, currency);
    }

    return AiRecipeLineDraft(
      ingredientName: name,
      quantity: Quantity(qty, unit),
      unitPrice: unitPrice,
      priceUnit: priceUnit,
    );
  }

  /// Parses JSON numbers or localized numeric strings cleanly via [Decimal].
  Decimal? _parseDecimal(Object? value) {
    if (value == null) return null;
    if (value is int) return Decimal.fromInt(value);
    if (value is num) return Decimal.tryParse(value.toString());
    if (value is String) {
      final normalized = value.trim().replaceAll(',', '.');
      return Decimal.tryParse(normalized);
    }
    return null;
  }

  Unit? _parseUnit(Object? value) {
    if (value is! String) return null;
    final token = value.trim().toLowerCase();
    return switch (token) {
      'g' || 'gr' || 'gram' || 'grams' || 'grammi' => Unit.gram,
      'kg' ||
      'kilo' ||
      'kilos' ||
      'kilogram' ||
      'kilograms' ||
      'chili' => Unit.kilogram,
      'ml' ||
      'milliliter' ||
      'milliliters' ||
      'millilitre' ||
      'millilitri' => Unit.millilitre,
      'cl' => Unit.centilitre,
      'dl' => Unit.decilitre,
      'l' ||
      'lt' ||
      'liter' ||
      'liters' ||
      'litre' ||
      'litres' ||
      'litri' => Unit.litre,
      'pc' ||
      'pcs' ||
      'pz' ||
      'piece' ||
      'pieces' ||
      'pezzo' ||
      'pezzi' ||
      'unit' ||
      'units' ||
      'each' ||
      'uova' ||
      'egg' ||
      'eggs' => Unit.piece,
      'dz' || 'dozen' || 'dozzina' => Unit.dozen,
      _ => Unit.tryParse(token),
    };
  }

  Unit _defaultPriceUnit(Dimension dimension) => switch (dimension) {
    Dimension.mass => Unit.kilogram,
    Dimension.volume => Unit.litre,
    Dimension.count => Unit.piece,
  };
}
