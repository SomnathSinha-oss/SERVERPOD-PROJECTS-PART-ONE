import 'package:flutter_test/flutter_test.dart';
import 'package:pantry_pod/services/pantry_engine.dart';
import 'package:pantry_pod_client/pantry_pod_client.dart';

void main() {
  final uuid = const Uuid();
  final now = DateTime(2026, 12, 19, 10, 30);

  group('PantryEngine scaling & formatting', () {
    test('scales quantities at 0.5x, 2x, and 3.5x cleanly', () {
      // 0.5x (base 4 -> target 2)
      expect(PantryEngine.scaleQuantity(250, 4, 2), 125);
      expect(PantryEngine.scaleQuantity(3, 4, 2), 1.5);
      // 2x (base 2 -> target 4)
      expect(PantryEngine.scaleQuantity(1.25, 2, 4), 2.5);
      expect(PantryEngine.scaleQuantity(120, 2, 4), 240);
      // 3.5x (base 2 -> target 7)
      expect(PantryEngine.scaleQuantity(100, 2, 7), 350);
      expect(PantryEngine.scaleQuantity(0.5, 2, 7), 1.75);
      // No repeating floating-point noise
      expect(PantryEngine.scaleQuantity(2, 3, 2), 1.33);
      expect(
        PantryEngine.formatQuantity(PantryEngine.scaleQuantity(2, 3, 2)),
        '1.33',
      );
      expect(PantryEngine.formatQuantity(1.5000000000000002), '1.5');
      expect(PantryEngine.formatQuantity(250.0), '250');
      expect(PantryEngine.formatQuantity(0.00001), '0');
    });

    test('guards zero baseServings and targetServings safely', () {
      expect(PantryEngine.scaleQuantity(100, 0, 2), 200);
      expect(PantryEngine.scaleQuantity(100, 2, 0), 50);
      expect(PantryEngine.scaleQuantity(100, 0, 0), 100);
    });

    test('converts compatible mass and volume units', () {
      expect(PantryEngine.convertUnit(1, 'kg', 'g'), 1000);
      expect(PantryEngine.convertUnit(500, 'g', 'kg'), 0.5);
      expect(PantryEngine.convertUnit(1.5, 'l', 'ml'), 1500);
      expect(PantryEngine.convertUnit(250, 'ml', 'l'), 0.25);
      expect(PantryEngine.convertUnit(2, 'tbsp', 'tsp'), 6);
      expect(PantryEngine.convertUnit(3, 'tsp', 'tbsp'), 1);
      expect(PantryEngine.convertUnit(100, 'g', 'ml'), isNull);
    });
  });

  group('PantryEngine readiness, smart merge & deduction', () {
    test(
      'resolves g <-> kg and ml <-> l during readiness and deficit math',
      () {
        final recipeId = uuid.v4obj();
        final recipe = Recipe(
          id: recipeId,
          title: 'Test Oats',
          category: 'Breakfast',
          prepMinutes: 5,
          cookMinutes: 5,
          baseServings: 2,
          instructions: 'Cook.',
          createdAt: now,
          updatedAt: now,
        );
        final ingredients = [
          RecipeIngredient(
            id: uuid.v4obj(),
            recipeId: recipeId,
            name: 'Rolled Oats',
            normalizedName: 'rolled oats',
            quantity: 500,
            unit: 'g',
            aisle: 'Pantry',
          ),
          RecipeIngredient(
            id: uuid.v4obj(),
            recipeId: recipeId,
            name: 'Whole Milk',
            normalizedName: 'whole milk',
            quantity: 1200,
            unit: 'ml',
            aisle: 'Dairy',
          ),
        ];
        final pantry = [
          PantryItem(
            id: uuid.v4obj(),
            name: 'Rolled Oats',
            normalizedName: 'rolled oats',
            quantity: 1,
            unit: 'kg',
            aisle: 'Pantry',
            lowStockThreshold: 0.2,
            updatedAt: now,
          ),
          PantryItem(
            id: uuid.v4obj(),
            name: 'Whole Milk',
            normalizedName: 'whole milk',
            quantity: 1,
            unit: 'l',
            aisle: 'Dairy',
            lowStockThreshold: 0.25,
            updatedAt: now,
          ),
        ];

        final readiness = PantryEngine.computeRecipeReadiness(
          recipe: recipe,
          ingredients: ingredients,
          pantryItems: pantry,
          targetServings: 2,
        );

        expect(readiness.totalCount, 2);
        expect(readiness.inStockCount, 1);
        expect(readiness.missingCount, 1);
        expect(readiness.canCookNow, isFalse);
        expect(readiness.matches[0].status, PantryMatchStatus.inStock);
        expect(readiness.matches[0].availableQuantity, 1000);
        expect(readiness.matches[1].status, PantryMatchStatus.low);
        expect(readiness.matches[1].deficitQuantity, 200);
      },
    );

    test(
      'merges duplicate normalizedName items into unchecked grocery rows',
      () {
        final recipeId = uuid.v4obj();
        final recipe = Recipe(
          id: recipeId,
          title: 'Cream Sauce',
          category: 'Dinner',
          prepMinutes: 5,
          cookMinutes: 10,
          baseServings: 2,
          instructions: 'Simmer.',
          createdAt: now,
          updatedAt: now,
        );
        final ingredients = [
          RecipeIngredient(
            id: uuid.v4obj(),
            recipeId: recipeId,
            name: 'Fresh Cream',
            normalizedName: '  Fresh   Cream ',
            quantity: 200,
            unit: 'ml',
            aisle: 'Dairy',
          ),
        ];
        final pantry = [
          PantryItem(
            id: uuid.v4obj(),
            name: 'Fresh Cream',
            normalizedName: 'fresh cream',
            quantity: 80,
            unit: 'ml',
            aisle: 'Dairy',
            lowStockThreshold: 100,
            updatedAt: now,
          ),
        ];

        final readiness = PantryEngine.computeRecipeReadiness(
          recipe: recipe,
          ingredients: ingredients,
          pantryItems: pantry,
          targetServings: 2,
        );

        final existingUnchecked = GroceryItem(
          id: uuid.v4obj(),
          name: 'Fresh Cream',
          normalizedName: 'fresh cream',
          quantity: 0.1,
          unit: 'l',
          aisle: 'Dairy',
          isChecked: false,
          createdAt: now,
          updatedAt: now,
        );
        final existingChecked = GroceryItem(
          id: uuid.v4obj(),
          name: 'Fresh Cream',
          normalizedName: 'fresh cream',
          quantity: 500,
          unit: 'ml',
          aisle: 'Dairy',
          isChecked: true,
          createdAt: now,
          updatedAt: now,
        );

        final actions = PantryEngine.planGroceryMerge(
          readiness: readiness,
          existingGroceryItems: [existingChecked, existingUnchecked],
          sourceRecipeId: recipeId,
          idGenerator: uuid.v4obj,
          now: now,
        );

        expect(actions, hasLength(1));
        expect(actions.first.isUpdate, isTrue);
        expect(actions.first.existing?.id, existingUnchecked.id);
        // 0.1 l + 120 ml (0.12 l) = 0.22 l
        expect(actions.first.newQuantity, 0.22);
      },
    );

    test(
      'clamps pantry deduction strictly at zero across compatible units',
      () {
        final pantryMl = PantryItem(
          id: uuid.v4obj(),
          name: 'Fresh Cream',
          normalizedName: 'fresh cream',
          quantity: 80,
          unit: 'ml',
          aisle: 'Dairy',
          lowStockThreshold: 100,
          updatedAt: now,
        );
        expect(
          PantryEngine.computeDeductedQuantity(
            pantry: pantryMl,
            requiredQty: 250,
            ingredientUnit: 'ml',
          ),
          0,
        );

        final pantryKg = PantryItem(
          id: uuid.v4obj(),
          name: 'Flour',
          normalizedName: 'flour',
          quantity: 0.3,
          unit: 'kg',
          aisle: 'Pantry',
          lowStockThreshold: 0.2,
          updatedAt: now,
        );
        expect(
          PantryEngine.computeDeductedQuantity(
            pantry: pantryKg,
            requiredQty: 500,
            ingredientUnit: 'g',
          ),
          0,
        );
      },
    );

    test('handles empty ingredient lists with zero ratio safely', () {
      final recipe = Recipe(
        id: uuid.v4obj(),
        title: 'Empty',
        category: 'Snack',
        prepMinutes: 0,
        cookMinutes: 0,
        baseServings: 0,
        instructions: 'None.',
        createdAt: now,
        updatedAt: now,
      );
      final readiness = PantryEngine.computeRecipeReadiness(
        recipe: recipe,
        ingredients: const [],
        pantryItems: const [],
        targetServings: 0,
      );
      expect(readiness.totalCount, 0);
      expect(readiness.inStockCount, 0);
      expect(readiness.ratio, 0);
      expect(readiness.canCookNow, isFalse);
    });
  });

  group('PantryEngine UTF-8 BOM CSV export', () {
    test('prefixes BOM and exports both grocery and pantry schemas', () {
      final csv = PantryEngine.buildCombinedInventoryCsv(
        now: now,
        groceryItems: [
          GroceryItem(
            id: uuid.v4obj(),
            name: 'Crème Fraîche, Organic',
            normalizedName: 'creme fraiche, organic',
            quantity: 1.5,
            unit: 'cup',
            aisle: 'Dairy',
            isChecked: false,
            createdAt: now,
            updatedAt: now,
          ),
        ],
        pantryItems: [
          PantryItem(
            id: uuid.v4obj(),
            name: 'Paneer',
            normalizedName: 'paneer',
            quantity: 250,
            unit: 'g',
            aisle: 'Protein',
            lowStockThreshold: 150,
            expiresAt: DateTime(2026, 12, 18), // Expired
            updatedAt: now,
          ),
          PantryItem(
            id: uuid.v4obj(),
            name: 'Fresh Cream',
            normalizedName: 'fresh cream',
            quantity: 80,
            unit: 'ml',
            aisle: 'Dairy',
            lowStockThreshold: 100,
            updatedAt: now,
          ),
        ],
      );

      expect(csv.startsWith('\uFEFF'), isTrue);
      final lines = csv.substring(1).trim().split('\n');
      expect(
        lines[0],
        'recordType,name,quantity,unit,aisle,status,expiresAt,updatedAt',
      );
      expect(
        lines[1],
        contains('grocery,"Crème Fraîche, Organic",1.5,cup,Dairy,to_buy,,'),
      );
      expect(
        lines[2],
        contains('pantry,Paneer,250,g,Protein,expired,2026-12-18,'),
      );
      expect(lines[3], contains('pantry,Fresh Cream,80,ml,Dairy,low_stock,,'));
    });
  });
}
