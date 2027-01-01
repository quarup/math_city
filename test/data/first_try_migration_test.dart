import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:math_city/data/database.dart';

/// Schema v22 (guided walk-throughs) adds two columns to a table full of
/// kids' progress. This opens a database laid out as v21 left it and checks
/// the upgrade keeps every row and seeds the new counts — the rule in
/// CLAUDE.md *Preserving player data across updates*.
void main() {
  setUp(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

  test('v21 → v22 keeps proficiency rows and seeds first-try counts', () async {
    // A v22 database, wound back to v21: drop the two new columns and set
    // the version, so the upgrade step runs on open exactly as it will on
    // a tester's iPad.
    final fresh = AppDatabase(NativeDatabase.memory());
    final player = await fresh.createPlayer(
      name: 'Ada',
      gradeLevel: 3,
      avatarConfigJson: '{}',
    );
    await fresh.close();

    final db = AppDatabase(
      NativeDatabase.memory(
        setup: (raw) {
          raw
            ..execute('''
              CREATE TABLE players (
                id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
                name TEXT NOT NULL,
                grade_level INTEGER NOT NULL,
                lifetime_coins_earned INTEGER NOT NULL DEFAULT 0,
                credit_balance INTEGER NOT NULL DEFAULT 0,
                streak_count INTEGER NOT NULL DEFAULT 0,
                rounds_played INTEGER NOT NULL DEFAULT 0,
                guide_step INTEGER NOT NULL DEFAULT 0,
                guide_hints INTEGER NOT NULL DEFAULT 0,
                next_building_type_id TEXT,
                created_at INTEGER NOT NULL,
                avatar_config TEXT
              )''')
            ..execute('''
              CREATE TABLE concept_proficiencies (
                player_id INTEGER NOT NULL REFERENCES players (id),
                concept_id TEXT NOT NULL,
                proficiency REAL NOT NULL,
                questions_answered INTEGER NOT NULL DEFAULT 0,
                questions_correct INTEGER NOT NULL DEFAULT 0,
                last_updated_at INTEGER NOT NULL,
                PRIMARY KEY (player_id, concept_id)
              )''')
            ..execute(
              'INSERT INTO players (id, name, grade_level, streak_count, '
              "rounds_played, created_at) VALUES (1, 'Ada', 3, 4, 57, 0)",
            )
            ..execute(
              'INSERT INTO concept_proficiencies VALUES '
              "(1, 'add_within_10', 0.91, 30, 28, 1700000000), "
              "(1, 'fraction_a_over_b', 0.44, 6, 2, 1700000100), "
              "(1, 'slope_from_two_points', 0.36, 1, 0, 1700000200)",
            )
            ..execute('PRAGMA user_version = 21');
        },
      ),
    );
    addTearDown(db.close);

    // Nothing lost.
    final ada = await db.getPlayerById(player.id);
    expect(ada.name, 'Ada');
    expect(ada.streakCount, 4);
    expect(ada.roundsPlayed, 57);
    final prof = await db.proficiencyMapForPlayer(1);
    expect(prof, {
      'add_within_10': 0.91,
      'fraction_a_over_b': 0.44,
      'slope_from_two_points': 0.36,
    });
    expect(await db.correctAnswerCountsForPlayer(1), {
      'add_within_10': 28,
      'fraction_a_over_b': 2,
      'slope_from_two_points': 0,
    });

    // Every correct answer so far was a first try: all of it counts for
    // multiple choice, and what came after the five that unlock the keypad
    // for typing.
    Future<int> count(String id, {required bool keypad}) =>
        db.firstTryCorrectCount(1, id, usesKeypad: keypad);
    expect(await count('add_within_10', keypad: false), 28);
    expect(await count('add_within_10', keypad: true), 23);
    expect(await count('fraction_a_over_b', keypad: false), 2);
    expect(await count('fraction_a_over_b', keypad: true), 0);
    expect(await count('slope_from_two_points', keypad: false), 0);
    expect(await count('never_played', keypad: false), 0);
  });

  test('first-try counts are kept per input mode', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final p = await db.createPlayer(
      name: 'Ada',
      gradeLevel: 3,
      avatarConfigJson: '{}',
    );
    const id = 'fraction_a_over_b';
    await db.upsertProficiency(
      p.id,
      id,
      0.5,
      correct: true,
      firstTryKeypad: false,
    );
    await db.upsertProficiency(
      p.id,
      id,
      0.6,
      correct: true,
      firstTryKeypad: true,
    );
    await db.upsertProficiency(
      p.id,
      id,
      0.7,
      correct: true,
      firstTryKeypad: true,
    );
    // A miss, and a solve with nothing to measure, count for neither.
    await db.upsertProficiency(p.id, id, 0.6, correct: false);
    await db.upsertProficiency(p.id, id, 0.6, correct: null);

    expect(await db.firstTryCorrectCount(p.id, id, usesKeypad: false), 1);
    expect(await db.firstTryCorrectCount(p.id, id, usesKeypad: true), 2);
    expect((await db.correctAnswerCountsForPlayer(p.id))[id], 3);
  });
}
