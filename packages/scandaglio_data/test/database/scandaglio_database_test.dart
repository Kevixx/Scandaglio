import 'package:decimal/decimal.dart';
import 'package:drift/native.dart';
import 'package:scandaglio_core/scandaglio_core.dart';
import 'package:scandaglio_data/scandaglio_data.dart';
import 'package:sqlite3/sqlite3.dart' as sql;
import 'package:test/test.dart';

void main() {
  group('ScandaglioDatabase & UuidV7Generator', () {
    test(
      'enables foreign keys and creates sync-ready schema version 4',
      () async {
        final db = ScandaglioDatabase(NativeDatabase.memory());
        addTearDown(db.close);

        expect(db.schemaVersion, 4);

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

    test(
      'migrates schema v1 through v4 preserving existing ingredients & recipes',
      () async {
        final raw = sql.sqlite3.openInMemory();
        final iso = DateTime.utc(2026, 12, 22, 12).toIso8601String();

        // Construct exact v1 schema prior to US-104 and US-409 columns.
        raw
          ..execute('''
            CREATE TABLE workspaces (
              id TEXT NOT NULL PRIMARY KEY,
              name TEXT NOT NULL,
              currency TEXT NOT NULL,
              vat_rate TEXT NOT NULL,
              target_food_cost TEXT NOT NULL,
              default_q_factor TEXT NOT NULL,
              costing_method TEXT NOT NULL,
              created_at TEXT NOT NULL,
              updated_at TEXT NOT NULL,
              deleted_at TEXT NULL
            );
          ''')
          ..execute('''
            CREATE TABLE ingredients (
              id TEXT NOT NULL PRIMARY KEY,
              workspace_id TEXT NOT NULL REFERENCES workspaces(id),
              name TEXT NOT NULL,
              category TEXT NOT NULL DEFAULT '',
              dimension TEXT NOT NULL,
              yield_fraction TEXT NOT NULL,
              created_at TEXT NOT NULL,
              updated_at TEXT NOT NULL,
              deleted_at TEXT NULL
            );
          ''')
          ..execute('''
            CREATE TABLE purchases (
              id TEXT NOT NULL PRIMARY KEY,
              workspace_id TEXT NOT NULL REFERENCES workspaces(id),
              purchased_at TEXT NOT NULL,
              currency TEXT NOT NULL,
              supplier TEXT NOT NULL DEFAULT '',
              note TEXT NOT NULL DEFAULT '',
              created_at TEXT NOT NULL,
              updated_at TEXT NOT NULL,
              deleted_at TEXT NULL
            );
          ''')
          ..execute('''
            CREATE TABLE purchase_lines (
              id TEXT NOT NULL PRIMARY KEY,
              workspace_id TEXT NOT NULL REFERENCES workspaces(id),
              purchase_id TEXT NOT NULL REFERENCES purchases(id),
              ingredient_id TEXT NOT NULL REFERENCES ingredients(id),
              position INTEGER NOT NULL,
              pack_count TEXT NOT NULL,
              pack_size_amount TEXT NOT NULL,
              pack_size_unit TEXT NOT NULL,
              total_price_amount TEXT NOT NULL,
              currency TEXT NOT NULL,
              created_at TEXT NOT NULL,
              updated_at TEXT NOT NULL,
              deleted_at TEXT NULL
            );
          ''')
          ..execute('''
            CREATE TABLE recipes (
              id TEXT NOT NULL PRIMARY KEY,
              workspace_id TEXT NOT NULL REFERENCES workspaces(id),
              name TEXT NOT NULL,
              portions TEXT NOT NULL,
              q_factor_fraction TEXT NULL,
              menu_price_amount TEXT NULL,
              menu_price_currency TEXT NULL,
              notes TEXT NOT NULL DEFAULT '',
              created_at TEXT NOT NULL,
              updated_at TEXT NOT NULL,
              deleted_at TEXT NULL
            );
          ''')
          ..execute('''
            CREATE TABLE recipe_lines (
              id TEXT NOT NULL PRIMARY KEY,
              workspace_id TEXT NOT NULL REFERENCES workspaces(id),
              recipe_id TEXT NOT NULL REFERENCES recipes(id),
              ingredient_id TEXT NOT NULL REFERENCES ingredients(id),
              position INTEGER NOT NULL,
              quantity_amount TEXT NOT NULL,
              quantity_unit TEXT NOT NULL,
              created_at TEXT NOT NULL,
              updated_at TEXT NOT NULL,
              deleted_at TEXT NULL
            );
          ''')
          ..execute('PRAGMA user_version = 1')
          ..execute(
            '''
            INSERT INTO workspaces (
              id, name, currency, vat_rate, target_food_cost,
              default_q_factor, costing_method, created_at, updated_at
            ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
            ''',
            [
              'ws-1',
              'Osteria',
              'EUR',
              '0.1',
              '0.3',
              '0.03',
              'lastPrice',
              iso,
              iso,
            ],
          )
          ..execute(
            '''
            INSERT INTO ingredients (
              id, workspace_id, name, category, dimension, yield_fraction,
              created_at, updated_at
            ) VALUES (?, ?, ?, ?, ?, ?, ?, ?)
            ''',
            ['ing-1', 'ws-1', 'Olive oil', 'Pantry', 'volume', '1', iso, iso],
          )
          ..execute(
            '''
            INSERT INTO recipes (
              id, workspace_id, name, portions, notes, created_at, updated_at
            ) VALUES (?, ?, ?, ?, ?, ?, ?)
            ''',
            ['rec-1', 'ws-1', 'Bruschetta', '1', '', iso, iso],
          )
          ..execute(
            '''
            INSERT INTO recipe_lines (
              id, workspace_id, recipe_id, ingredient_id, position,
              quantity_amount, quantity_unit, created_at, updated_at
            ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
            ''',
            ['rl-1', 'ws-1', 'rec-1', 'ing-1', 0, '20', 'ml', iso, iso],
          );

        final db = ScandaglioDatabase(NativeDatabase.opened(raw));
        addTearDown(db.close);

        final ingRepo = DriftIngredientRepository(db.ingredientDao);
        final recRepo = DriftRecipeRepository(db.recipeDao);

        // Existing v1 rows read cleanly with null new fields.
        final existingIng = (await ingRepo.findById('ing-1'))!;
        expect(existingIng.name, 'Olive oil');
        expect(existingIng.defaultUnitCost, isNull);
        expect(existingIng.densityGPerMl, isNull);
        expect(existingIng.gramsPerPiece, isNull);

        final existingRec = (await recRepo.findById('rec-1'))!;
        expect(existingRec.name, 'Bruschetta');
        expect(existingRec.targetFoodCost, isNull);

        // New v2 & v3 columns accept exact decimal values.
        final updatedIng = Ingredient(
          id: existingIng.id,
          workspaceId: existingIng.workspaceId,
          name: existingIng.name,
          category: existingIng.category,
          dimension: existingIng.dimension,
          yieldRate: existingIng.yieldRate,
          defaultUnitCost: Money.parse('0.0091', 'EUR'),
          densityGPerMl: Decimal.parse('0.91'),
          gramsPerPiece: Decimal.parse('15'),
          createdAt: existingIng.createdAt,
          updatedAt: DateTime.utc(2026, 12, 23),
        );
        await ingRepo.save(updatedIng);
        expect(await ingRepo.findById('ing-1'), updatedIng);

        final updatedRec = Recipe(
          id: existingRec.id,
          workspaceId: existingRec.workspaceId,
          name: existingRec.name,
          portions: existingRec.portions,
          lines: existingRec.lines,
          targetFoodCost: Percentage.parsePercent('24.5'),
          createdAt: existingRec.createdAt,
          updatedAt: DateTime.utc(2026, 12, 23),
        );
        await recRepo.save(updatedRec);
        expect(await recRepo.findById('rec-1'), updatedRec);

        final version = await db
            .customSelect('PRAGMA user_version')
            .getSingle();
        expect(version.read<int>('user_version'), 4);

        // Verify v4 sync_state table works cleanly after upgrade.
        await db.syncDao.saveState(
          activeWorkspaceId: 'ws-1',
          lastPulledAt: DateTime.utc(2026, 12, 24, 10),
          lastPushedAt: DateTime.utc(2026, 12, 24, 10),
          lastSyncedAt: DateTime.utc(2026, 12, 24, 10),
        );
        final syncState = await db.syncDao.readState();
        expect(syncState?.activeWorkspaceId, 'ws-1');

        // Verify wipeAllLocalData clears all tables cleanly under FK pragma.
        final wsRepo = DriftWorkspaceRepository(db.workspaceDao);
        await db.syncDao.wipeAllLocalData();
        expect(await db.syncDao.readState(), isNull);
        expect(await ingRepo.findById('ing-1'), isNull);
        expect(await recRepo.findById('rec-1'), isNull);
        expect(await wsRepo.findById('ws-1'), isNull);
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
