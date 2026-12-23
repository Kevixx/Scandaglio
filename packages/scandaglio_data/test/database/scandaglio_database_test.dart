import 'package:drift/native.dart';
import 'package:scandaglio_core/scandaglio_core.dart';
import 'package:scandaglio_data/scandaglio_data.dart';
import 'package:test/test.dart';

void main() {
  group('ScandaglioDatabase & UuidV7Generator', () {
    test(
      'enables foreign keys and creates sync-ready schema version 1',
      () async {
        final db = ScandaglioDatabase(NativeDatabase.memory());
        addTearDown(db.close);

        expect(db.schemaVersion, 1);

        final fk = await db.customSelect('PRAGMA foreign_keys').getSingle();
        expect(fk.read<int>('foreign_keys'), 1);

        // Every table avoids REAL columns and carries sync-ready audit fields.
        for (final table in [
          'workspaces',
          'ingredients',
          'purchases',
          'purchase_lines',
          'recipes',
          'recipe_lines',
        ]) {
          final cols = await db.customSelect('PRAGMA table_info($table)').get();
          final types = [for (final col in cols) col.read<String>('type')];
          expect(types, isNot(contains('REAL')), reason: table);
          final names = [for (final col in cols) col.read<String>('name')];
          expect(
            names,
            containsAll(['id', 'created_at', 'updated_at', 'deleted_at']),
            reason: table,
          );
        }

        // Inserting an ingredient with a missing workspace must violate FK.
        final repo = DriftIngredientRepository(db.ingredientDao);
        await expectLater(
          () => repo.save(
            Ingredient(
              id: 'ing-orphan',
              workspaceId: 'no-such-workspace',
              name: 'Salt',
              dimension: Dimension.mass,
              yieldRate: Percentage.hundred,
              createdAt: DateTime.utc(2026),
              updatedAt: DateTime.utc(2026),
            ),
          ),
          throwsA(anything),
        );
      },
    );

    test('UuidV7Generator produces unique valid UUID v7 strings', () {
      const generator = UuidV7Generator();
      final a = generator.newId();
      final b = generator.newId();

      expect(a, isNot(equals(b)));
      // Version nibble (13th hex char, index 14 with hyphens) must be 7.
      expect(a.length, 36);
      expect(a[14], '7');
      expect(b[14], '7');
    });
  });
}
