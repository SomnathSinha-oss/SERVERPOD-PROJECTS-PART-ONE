import 'package:pantry_pod_client/pantry_pod_client.dart';

/// Match state comparing a scaled recipe ingredient against pantry inventory.
enum PantryMatchStatus {
  inStock,
  low,
  missing,
}

/// Evaluation of a single scaled ingredient against current pantry stock.
class IngredientMatch {
  const IngredientMatch({
    required this.ingredient,
    required this.requiredQuantity,
    required this.availableQuantity,
    required this.deficitQuantity,
    required this.status,
    required this.pantryItem,
  });

  final RecipeIngredient ingredient;
  final double requiredQuantity;
  final double availableQuantity;
  final double deficitQuantity;
  final PantryMatchStatus status;
  final PantryItem? pantryItem;
}

/// Aggregated pantry readiness summary for a recipe at a given serving size.
class RecipeReadiness {
  const RecipeReadiness({
    required this.matches,
    required this.inStockCount,
    required this.totalCount,
  });

  final List<IngredientMatch> matches;
  final int inStockCount;
  final int totalCount;

  bool get canCookNow => totalCount > 0 && inStockCount == totalCount;
  double get ratio => totalCount == 0 ? 0 : inStockCount / totalCount;
  int get missingCount => totalCount - inStockCount;
}

/// Planned upsert/merge operation returned by [PantryEngine.planGroceryMerge].
class GroceryMergeAction {
  const GroceryMergeAction.update({
    required this.existing,
    required this.newQuantity,
    required this.sourceRecipeId,
  }) : isUpdate = true,
       newItem = null;

  const GroceryMergeAction.insert({
    required this.newItem,
  }) : isUpdate = false,
       existing = null,
       newQuantity = 0,
       sourceRecipeId = null;

  final bool isUpdate;
  final GroceryItem? existing;
  final double newQuantity;
  final UuidValue? sourceRecipeId;
  final GroceryItem? newItem;
}

/// Pure-Dart scaling, unit conversion, pantry readiness, and smart grocery
/// merge engine for PantryPod.
abstract final class PantryEngine {
  static const Map<String, double> _massToGrams = {
    'g': 1.0,
    'kg': 1000.0,
  };

  static const Map<String, double> _volumeToMl = {
    'ml': 1.0,
    'l': 1000.0,
    'tsp': 5.0,
    'tbsp': 15.0,
    'cup': 240.0,
  };

  /// Tolerance for floating-point stock comparisons (e.g., 1/3 * 3).
  static const double _epsilon = 0.005;

  /// Normalizes an item/ingredient name for canonical matching.
  static String normalizeName(String raw) =>
      raw.trim().replaceAll(RegExp(r'\s+'), ' ').toLowerCase();

  /// Scales [baseQty] from [baseServings] to [targetServings] and eliminates
  /// floating-point noise (e.g., `1.3333333333` -> `1.33`).
  static double scaleQuantity(
    double baseQty,
    int baseServings,
    int targetServings,
  ) {
    final safeBase = baseServings <= 0 ? 1 : baseServings;
    final safeTarget = targetServings <= 0 ? 1 : targetServings;
    final raw = baseQty * (safeTarget / safeBase);
    return _roundClean(raw);
  }

  /// Rounds a quantity to at most 2 decimals to prevent floating-point noise.
  static double _roundClean(double value) {
    if (value.isNaN || value.isInfinite) return 0;
    final rounded = (value * 100).round() / 100;
    return rounded.abs() < 0.0001 ? 0 : rounded;
  }

  /// Formats a numeric quantity cleanly without trailing zeros or float noise
  /// (e.g., `2`, `1.5`, `250`, `0.25`, `1.33`).
  static String formatQuantity(double value) {
    final clean = _roundClean(value);
    if (clean == 0) return '0';
    if ((clean - clean.roundToDouble()).abs() < 0.0001) {
      return clean.round().toString();
    }
    var text = clean.toStringAsFixed(2);
    while (text.endsWith('0')) {
      text = text.substring(0, text.length - 1);
    }
    if (text.endsWith('.')) {
      text = text.substring(0, text.length - 1);
    }
    return text;
  }

  /// Formats a quantity paired with its unit (e.g., `1.5 cup`, `250 g`).
  static String formatQuantityWithUnit(double value, String unit) =>
      '${formatQuantity(value)} $unit';

  /// Returns true when [fromUnit] and [toUnit] belong to the same dimension.
  static bool areUnitsCompatible(String fromUnit, String toUnit) {
    final from = fromUnit.trim().toLowerCase();
    final to = toUnit.trim().toLowerCase();
    if (from == to) return true;
    if (_massToGrams.containsKey(from) && _massToGrams.containsKey(to)) {
      return true;
    }
    if (_volumeToMl.containsKey(from) && _volumeToMl.containsKey(to)) {
      return true;
    }
    return false;
  }

  /// Converts [qty] from [fromUnit] into [toUnit] when compatible.
  ///
  /// Supports `g <-> kg`, `ml <-> l`, `tsp <-> tbsp`, and cross-volume
  /// conversions (`tsp`/`tbsp`/`cup`/`ml`/`l`). Returns `null` when units are
  /// incompatible (e.g., `g` vs `pcs`).
  static double? convertUnit(double qty, String fromUnit, String toUnit) {
    final from = fromUnit.trim().toLowerCase();
    final to = toUnit.trim().toLowerCase();
    if (from == to) return qty;

    if (_massToGrams.containsKey(from) && _massToGrams.containsKey(to)) {
      return qty * _massToGrams[from]! / _massToGrams[to]!;
    }
    if (_volumeToMl.containsKey(from) && _volumeToMl.containsKey(to)) {
      return qty * _volumeToMl[from]! / _volumeToMl[to]!;
    }
    return null;
  }

  /// Evaluates pantry readiness for [recipe] and its [ingredients] scaled to
  /// [targetServings] against [pantryItems].
  static RecipeReadiness computeRecipeReadiness({
    required Recipe recipe,
    required List<RecipeIngredient> ingredients,
    required List<PantryItem> pantryItems,
    int? targetServings,
  }) {
    final base = recipe.baseServings <= 0 ? 1 : recipe.baseServings;
    final desired = (targetServings ?? base).clamp(1, 99);

    final pantryByName = <String, PantryItem>{
      for (final item in pantryItems) normalizeName(item.normalizedName): item,
    };

    final matches = <IngredientMatch>[];
    var inStockCount = 0;

    for (final ing in ingredients) {
      final requiredQty = scaleQuantity(ing.quantity, base, desired);
      final normalized = normalizeName(ing.normalizedName);
      final pantry = pantryByName[normalized];

      if (pantry == null || pantry.quantity <= 0) {
        matches.add(
          IngredientMatch(
            ingredient: ing,
            requiredQuantity: requiredQty,
            availableQuantity: 0,
            deficitQuantity: requiredQty,
            status: PantryMatchStatus.missing,
            pantryItem: pantry,
          ),
        );
        continue;
      }

      final converted = convertUnit(pantry.quantity, pantry.unit, ing.unit);
      if (converted == null) {
        // Incompatible units: treat conservatively as missing so the user can
        // verify/reconcile stock rather than silently miscounting.
        matches.add(
          IngredientMatch(
            ingredient: ing,
            requiredQuantity: requiredQty,
            availableQuantity: 0,
            deficitQuantity: requiredQty,
            status: PantryMatchStatus.missing,
            pantryItem: pantry,
          ),
        );
        continue;
      }

      final availableQty = _roundClean(converted);
      if (availableQty + _epsilon >= requiredQty) {
        inStockCount++;
        matches.add(
          IngredientMatch(
            ingredient: ing,
            requiredQuantity: requiredQty,
            availableQuantity: availableQty,
            deficitQuantity: 0,
            status: PantryMatchStatus.inStock,
            pantryItem: pantry,
          ),
        );
      } else {
        final deficit = _roundClean(
          (requiredQty - availableQty).clamp(0.0, double.infinity),
        );
        matches.add(
          IngredientMatch(
            ingredient: ing,
            requiredQuantity: requiredQty,
            availableQuantity: availableQty,
            deficitQuantity: deficit,
            status: PantryMatchStatus.low,
            pantryItem: pantry,
          ),
        );
      }
    }

    return RecipeReadiness(
      matches: matches,
      inStockCount: inStockCount,
      totalCount: ingredients.length,
    );
  }

  /// Plans Smart Grocery Merge operations for missing/low ingredients in
  /// [readiness]. Merges quantities into existing unchecked [GroceryItem] rows
  /// that share the same `normalizedName` and a compatible unit; otherwise
  /// emits an insert action.
  static List<GroceryMergeAction> planGroceryMerge({
    required RecipeReadiness readiness,
    required List<GroceryItem> existingGroceryItems,
    required UuidValue? sourceRecipeId,
    required UuidValue Function() idGenerator,
    DateTime? now,
  }) {
    final timestamp = now ?? DateTime.now();
    // Working copy of unchecked items so multiple missing rows for the same
    // ingredient inside one recipe also merge cleanly.
    final workingUnchecked = existingGroceryItems
        .where((g) => !g.isChecked)
        .toList();
    final pendingById = <UuidValue?, double>{};
    final actions = <GroceryMergeAction>[];

    for (final match in readiness.matches) {
      if (match.status == PantryMatchStatus.inStock) continue;
      if (match.deficitQuantity <= _epsilon) continue;

      final ing = match.ingredient;
      final normalized = normalizeName(ing.normalizedName);

      GroceryItem? compatibleExisting;
      for (final candidate in workingUnchecked) {
        if (normalizeName(candidate.normalizedName) == normalized &&
            areUnitsCompatible(ing.unit, candidate.unit)) {
          compatibleExisting = candidate;
          break;
        }
      }

      if (compatibleExisting != null) {
        final deltaInExistingUnit =
            convertUnit(
              match.deficitQuantity,
              ing.unit,
              compatibleExisting.unit,
            ) ??
            match.deficitQuantity;
        final currentQty =
            pendingById[compatibleExisting.id] ?? compatibleExisting.quantity;
        final mergedQty = _roundClean(currentQty + deltaInExistingUnit);
        pendingById[compatibleExisting.id] = mergedQty;

        // Replace any prior pending update for the same row so each item is
        // written once with its final summed quantity.
        actions.removeWhere(
          (a) => a.isUpdate && a.existing?.id == compatibleExisting?.id,
        );
        actions.add(
          GroceryMergeAction.update(
            existing: compatibleExisting,
            newQuantity: mergedQty,
            sourceRecipeId: sourceRecipeId,
          ),
        );
      } else {
        final created = GroceryItem(
          id: idGenerator(),
          name: ing.name,
          normalizedName: normalized,
          quantity: _roundClean(match.deficitQuantity),
          unit: ing.unit,
          aisle: ing.aisle,
          sourceRecipeId: sourceRecipeId,
          isChecked: false,
          createdAt: timestamp,
          updatedAt: timestamp,
        );
        workingUnchecked.add(created);
        pendingById[created.id] = created.quantity;
        actions.add(GroceryMergeAction.insert(newItem: created));
      }
    }

    return actions;
  }

  /// Computes the remaining pantry quantity after deducting [requiredQty] (in
  /// [ingredientUnit]) from [pantry], clamped strictly at `0`.
  ///
  /// Returns `null` if units are incompatible.
  static double? computeDeductedQuantity({
    required PantryItem pantry,
    required double requiredQty,
    required String ingredientUnit,
  }) {
    final deductInPantryUnit = convertUnit(
      requiredQty,
      ingredientUnit,
      pantry.unit,
    );
    if (deductInPantryUnit == null) return null;
    final remaining = pantry.quantity - deductInPantryUnit;
    return _roundClean(remaining < 0 ? 0 : remaining);
  }

  /// Builds a UTF-8 BOM-prefixed RFC-4180 CSV combining both [groceryItems]
  /// and [pantryItems] so Microsoft Excel on Windows opens Unicode cleanly.
  ///
  /// Columns: `recordType,name,quantity,unit,aisle,status,expiresAt,updatedAt`.
  static String buildCombinedInventoryCsv({
    required List<GroceryItem> groceryItems,
    required List<PantryItem> pantryItems,
    DateTime? now,
  }) {
    final reference = now ?? DateTime.now();
    final startOfToday = DateTime(
      reference.year,
      reference.month,
      reference.day,
    );

    String esc(Object? value) {
      final str = value?.toString() ?? '';
      if (str.contains(',') || str.contains('"') || str.contains('\n')) {
        return '"${str.replaceAll('"', '""')}"';
      }
      return str;
    }

    String pantryStatus(PantryItem item) {
      if (item.quantity <= 0) return 'out_of_stock';
      final exp = item.expiresAt;
      if (exp != null) {
        final expDate = DateTime(exp.year, exp.month, exp.day);
        if (expDate.isBefore(startOfToday)) return 'expired';
      }
      if (item.quantity <= item.lowStockThreshold) return 'low_stock';
      return 'in_stock';
    }

    final buffer = StringBuffer('\uFEFF');
    buffer.writeln(
      'recordType,name,quantity,unit,aisle,status,expiresAt,updatedAt',
    );

    for (final g in groceryItems) {
      buffer.writeln(
        [
          'grocery',
          esc(g.name),
          formatQuantity(g.quantity),
          esc(g.unit),
          esc(g.aisle),
          g.isChecked ? 'checked' : 'to_buy',
          '',
          esc(g.updatedAt.toIso8601String()),
        ].join(','),
      );
    }

    for (final p in pantryItems) {
      buffer.writeln(
        [
          'pantry',
          esc(p.name),
          formatQuantity(p.quantity),
          esc(p.unit),
          esc(p.aisle),
          pantryStatus(p),
          esc(p.expiresAt?.toIso8601String().split('T').first),
          esc(p.updatedAt.toIso8601String()),
        ].join(','),
      );
    }

    return buffer.toString();
  }
}
