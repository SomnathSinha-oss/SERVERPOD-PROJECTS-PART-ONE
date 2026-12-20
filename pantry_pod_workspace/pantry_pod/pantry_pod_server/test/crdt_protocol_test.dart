import 'dart:io';

import 'package:pantry_pod_server/src/generated/protocol.dart';
import 'package:serverpod/serverpod.dart';
import 'package:test/test.dart';

void main() {
  final uuid = const Uuid();
  final now = DateTime.utc(2026, 12, 19, 12, 0);

  group('CRDT model serialization', () {
    test('round-trips Recipe cleanly', () {
      final original = Recipe(
        id: uuid.v4obj(),
        spaceId: 42,
        title: 'Paneer Tikka Masala',
        category: 'Dinner',
        prepMinutes: 15,
        cookMinutes: 25,
        baseServings: 2,
        instructions: '1. Sear paneer.\n2. Simmer sauce.',
        tags: 'vegetarian,high-protein',
        isFavorite: true,
        createdAt: now,
        updatedAt: now,
      );

      final decoded = Recipe.fromJson(original.toJson());
      expect(decoded.id, original.id);
      expect(decoded.spaceId, 42);
      expect(decoded.title, 'Paneer Tikka Masala');
      expect(decoded.category, 'Dinner');
      expect(decoded.prepMinutes, 15);
      expect(decoded.cookMinutes, 25);
      expect(decoded.baseServings, 2);
      expect(decoded.tags, 'vegetarian,high-protein');
      expect(decoded.isFavorite, isTrue);
      expect(decoded.createdAt, now);
      expect(decoded.updatedAt, now);
    });

    test('round-trips RecipeIngredient cleanly', () {
      final recipeId = uuid.v4obj();
      final original = RecipeIngredient(
        id: uuid.v4obj(),
        spaceId: 7,
        recipeId: recipeId,
        name: 'Paneer',
        normalizedName: 'paneer',
        quantity: 250.5,
        unit: 'g',
        aisle: 'Protein',
        notes: 'cubed',
      );

      final decoded = RecipeIngredient.fromJson(original.toJson());
      expect(decoded.id, original.id);
      expect(decoded.recipeId, recipeId);
      expect(decoded.normalizedName, 'paneer');
      expect(decoded.quantity, 250.5);
      expect(decoded.unit, 'g');
      expect(decoded.aisle, 'Protein');
      expect(decoded.notes, 'cubed');
    });

    test('round-trips PantryItem cleanly', () {
      final expiry = DateTime.utc(2026, 12, 22);
      final original = PantryItem(
        id: uuid.v4obj(),
        spaceId: 1,
        name: 'Rolled Oats',
        normalizedName: 'rolled oats',
        quantity: 1.0,
        unit: 'kg',
        aisle: 'Pantry',
        lowStockThreshold: 0.25,
        expiresAt: expiry,
        updatedAt: now,
      );

      final decoded = PantryItem.fromJson(original.toJson());
      expect(decoded.id, original.id);
      expect(decoded.normalizedName, 'rolled oats');
      expect(decoded.quantity, 1.0);
      expect(decoded.unit, 'kg');
      expect(decoded.lowStockThreshold, 0.25);
      expect(decoded.expiresAt, expiry);
      expect(decoded.updatedAt, now);
    });

    test('round-trips GroceryItem cleanly', () {
      final sourceRecipeId = uuid.v4obj();
      final original = GroceryItem(
        id: uuid.v4obj(),
        spaceId: 1,
        name: 'Fresh Cream',
        normalizedName: 'fresh cream',
        quantity: 120.0,
        unit: 'ml',
        aisle: 'Dairy',
        sourceRecipeId: sourceRecipeId,
        isChecked: true,
        createdAt: now,
        updatedAt: now,
      );

      final decoded = GroceryItem.fromJson(original.toJson());
      expect(decoded.id, original.id);
      expect(decoded.sourceRecipeId, sourceRecipeId);
      expect(decoded.normalizedName, 'fresh cream');
      expect(decoded.quantity, 120.0);
      expect(decoded.unit, 'ml');
      expect(decoded.isChecked, isTrue);
    });
  });

  group('Migration integrity', () {
    test('PostgreSQL migration enforces Serverpod CRDT schema rules', () {
      final migrationFile = File('migrations/20261219174028459/migration.sql');
      expect(
        migrationFile.existsSync(),
        isTrue,
        reason:
            'Expected migration.sql to exist in pantry_pod_server/migrations',
      );

      final sql = migrationFile.readAsStringSync();

      // Domain tables.
      for (final table in [
        'recipes',
        'recipe_ingredients',
        'pantry_items',
        'grocery_items',
      ]) {
        expect(sql, contains('CREATE TABLE "$table"'));
      }

      // CRDT and offline sync metadata tables.
      for (final table in [
        'crdt_data_rows',
        'crdt_data_fields',
        'crdt_data_tombstone',
        'offline_sync_spaces',
        'offline_sync_space_members',
      ]) {
        expect(sql, contains('CREATE TABLE "$table"'));
      }

      // Unique indexes scoped to spaceId.
      expect(
        sql,
        contains(
          'CREATE UNIQUE INDEX "recipes__spaceId__title__unique_idx" ON "recipes" USING btree ("spaceId", "title")',
        ),
      );
      expect(
        sql,
        contains(
          'CREATE UNIQUE INDEX "pantry_items__spaceId__normalizedName__unique_idx" ON "pantry_items" USING btree ("spaceId", "normalizedName")',
        ),
      );

      // Non-nullable FK is deferred + Cascade.
      expect(sql, contains('FOREIGN KEY("recipeId")'));
      expect(sql, contains('DEFERRABLE INITIALLY DEFERRED'));
      expect(sql, isNot(contains('ON DELETE RESTRICT')));
    });

    test('Serverpod protocol exposes all 4 synced table definitions', () {
      final names = Protocol.targetTableDefinitions.map((t) => t.name).toSet();
      expect(
        names,
        containsAll([
          'recipes',
          'recipe_ingredients',
          'pantry_items',
          'grocery_items',
          'offline_sync_spaces',
          'crdt_data_rows',
        ]),
      );
    });
  });
}
