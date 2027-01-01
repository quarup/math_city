import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:math_city/data/database.dart';
import 'package:math_city/domain/concepts/wheel_selection.dart';
import 'package:math_city/state/player_provider.dart';
import 'package:math_city/state/proficiency_provider.dart';

const _allCatalogIds = [
  'add_within_5',
  'sub_within_5',
  'add_within_10',
  'sub_within_10',
  'add_within_20',
  'sub_within_20',
  'add_within_100',
  'sub_within_100',
  'add_2digit_carry',
  'sub_2digit_borrow',
  'add_within_1000',
  'sub_within_1000',
  'add_multidigit_standard_alg',
  'sub_multidigit_standard_alg',
  'mult_facts_within_100',
  'div_facts_within_100',
  'fraction_a_over_b',
  'compare_fractions_same_denom',
  'equivalent_fractions_visual',
  'add_fractions_like_denom',
  'time_to_hour_half',
  'time_to_5_min',
];

Future<int> _seedFrontierPlayer(AppDatabase db) async {
  // Grade-1 player: K (1 below = comfortable) + G1 (at-grade = challenging)
  // gives well over kActivePoolTarget implemented frontier concepts, so the
  // starter pack reaches its full size. Tests that seed proficiency
  // directly don't depend on the player's grade.
  final p = await db.createPlayer(
    name: 'frontier_tester',
    gradeLevel: 1,
    avatarConfigJson: '{}',
  );
  return p.id;
}

Future<ProviderContainer> _setupContainer(AppDatabase db, int playerId) async {
  final container = ProviderContainer(
    overrides: [appDatabaseProvider.overrideWithValue(db)],
  );
  container.read(activePlayerIdProvider.notifier).selected = playerId;
  await container.read(activePlayerProvider.future);
  return container;
}

void main() {
  setUp(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  group('wheelConceptsProvider', () {
    test('a fresh player sees a full wheel from the first spin', () async {
      final db = AppDatabase(NativeDatabase.memory());
      final pid = await _seedFrontierPlayer(db);

      final container = await _setupContainer(db, pid);
      addTearDown(container.dispose);

      final wheel = await container.read(wheelConceptsProvider.future);
      expect(wheel, hasLength(kWheelSegments));
    });

    test(
      'wheel caps at 8 segments and surfaces a different sample over rounds',
      () async {
        final db = AppDatabase(NativeDatabase.memory());
        final pid = await _seedFrontierPlayer(db);

        // Manually seed 12 introduced concepts, all in the challenging band
        // (proficiency = 0.4) so they all qualify.
        for (final id in _allCatalogIds.take(12)) {
          await db.introduceConcept(pid, id);
          await db.upsertProficiency(pid, id, 0.4, correct: true);
        }

        final container = await _setupContainer(db, pid);
        addTearDown(container.dispose);

        // Read wheel many times; collect the sets we see.
        final samples = <Set<String>>{};
        for (var i = 0; i < 30; i++) {
          // Force the provider to re-evaluate by cycling proficiency on a
          // single concept (simulates "answered a round").
          await db.upsertProficiency(
            pid,
            'add_within_5',
            0.4 + (i % 2) * 0.001,
            correct: true,
          );
          container.invalidate(proficiencyProvider);
          final wheel = await container.read(wheelConceptsProvider.future);
          expect(wheel, hasLength(8));
          samples.add(wheel.map((c) => c.id).toSet());
        }

        // With 12 candidates and an 8-cap, we should see at least 2
        // distinct samples across 30 reads (probability of always picking
        // the same 8 by chance is astronomically low).
        expect(
          samples.length,
          greaterThan(1),
          reason: 'wheel should random-sample when count > kWheelSegments',
        );
      },
    );

    test('wheel surfaces all eligible when fewer than 8 qualify', () async {
      final db = AppDatabase(NativeDatabase.memory());
      final pid = await _seedFrontierPlayer(db);

      // Introduce 6 concepts (between min=4 and max=8).
      for (final id in _allCatalogIds.take(6)) {
        await db.introduceConcept(pid, id);
        await db.upsertProficiency(pid, id, 0.4, correct: true);
      }

      final container = await _setupContainer(db, pid);
      addTearDown(container.dispose);

      // All but the one answered last.
      final wheel = await container.read(wheelConceptsProvider.future);
      expect(wheel, hasLength(5));
    });

    test('the concept just landed on is off the next wheel', () async {
      final db = AppDatabase(NativeDatabase.memory());
      final pid = await _seedFrontierPlayer(db);
      final container = await _setupContainer(db, pid);
      addTearDown(container.dispose);

      var wheel = await container.read(wheelConceptsProvider.future);
      for (var i = 0; i < 20; i++) {
        final landed = wheel[i % wheel.length].id;
        container.read(lastLandedConceptProvider.notifier).landed = landed;
        // Every other spin is abandoned without an answer.
        if (i.isEven) {
          await container
              .read(proficiencyProvider.notifier)
              .recordAnswer(landed, correct: true, usesKeypad: false);
        }
        // The overlay builds from `asData`: it must not see the old wheel.
        expect(container.read(wheelConceptsProvider).asData, isNull);
        wheel = await container.read(wheelConceptsProvider.future);
        expect(wheel.map((c) => c.id), isNot(contains(landed)));
      }
    });

    test('after a restart the last answered concept is still off', () async {
      final db = AppDatabase(NativeDatabase.memory());
      final pid = await _seedFrontierPlayer(db);
      final before = await _setupContainer(db, pid);
      final wheel = await before.read(wheelConceptsProvider.future);
      final played = wheel.first.id;
      await before
          .read(proficiencyProvider.notifier)
          .recordAnswer(played, correct: false, usesKeypad: false);
      before.dispose();

      for (var i = 0; i < 20; i++) {
        final after = await _setupContainer(db, pid);
        final next = await after.read(wheelConceptsProvider.future);
        expect(next.map((c) => c.id), isNot(contains(played)));
        after.dispose();
      }
    });

    test('mastered concepts fill at most kReviewSlots review slots', () async {
      final db = AppDatabase(NativeDatabase.memory());
      final pid = await _seedFrontierPlayer(db);

      // 10 frontier (p = 0.4) + 5 mastered (p = 0.9). None retire: the
      // grade-1 player is at most one grade above any of them.
      final ids = _allCatalogIds.take(15).toList();
      for (final id in ids.take(10)) {
        await db.introduceConcept(pid, id);
        await db.upsertProficiency(pid, id, 0.4, correct: true);
      }
      for (final id in ids.skip(10)) {
        await db.introduceConcept(pid, id);
        await db.upsertProficiency(pid, id, 0.9, correct: true);
      }

      final container = await _setupContainer(db, pid);
      addTearDown(container.dispose);

      final mastered = ids.skip(10).toSet();
      for (var i = 0; i < 10; i++) {
        container.invalidate(proficiencyProvider);
        final wheel = await container.read(wheelConceptsProvider.future);
        expect(wheel, hasLength(kWheelSegments));
        expect(
          wheel.where((c) => mastered.contains(c.id)).length,
          kReviewSlots,
        );
      }
    });

    test('the next wheel rotates at least kMinRotation segments', () async {
      final db = AppDatabase(NativeDatabase.memory());
      final pid = await _seedFrontierPlayer(db);
      for (final id in _allCatalogIds.take(12)) {
        await db.introduceConcept(pid, id);
        await db.upsertProficiency(pid, id, 0.4, correct: true);
      }

      final container = await _setupContainer(db, pid);
      addTearDown(container.dispose);

      var previous = (await container.read(
        wheelConceptsProvider.future,
      )).map((c) => c.id).toSet();
      for (var i = 0; i < 10; i++) {
        container.read(lastWheelProvider.notifier).record(previous);
        container.invalidate(proficiencyProvider);
        final next = (await container.read(
          wheelConceptsProvider.future,
        )).map((c) => c.id).toSet();
        expect(next, hasLength(kWheelSegments));
        expect(
          next.difference(previous).length,
          greaterThanOrEqualTo(kMinRotation),
        );
        previous = next;
      }
    });

    test(
      'a concept ≥2 grades below the player retires once comfortable, '
      'but stays while still challenging',
      () async {
        final db = AppDatabase(NativeDatabase.memory());
        // Grade-3 player; add_within_5 is K (3 below), add_within_100 is G2.
        final p = await db.createPlayer(
          name: 'retire_tester',
          gradeLevel: 3,
          avatarConfigJson: '{}',
        );
        final pid = p.id;
        for (final id in ['add_within_5', 'sub_within_5', 'add_within_100']) {
          await db.introduceConcept(pid, id);
        }
        // K concept, comfortable → retired. K concept, challenging → stays.
        // G2 (one below), comfortable → stays.
        await db.upsertProficiency(pid, 'add_within_5', 0.7, correct: true);
        await db.upsertProficiency(pid, 'sub_within_5', 0.4, correct: true);
        await db.upsertProficiency(pid, 'add_within_100', 0.7, correct: true);

        final container = await _setupContainer(db, pid);
        addTearDown(container.dispose);
        // The just-played concept is off the wheel anyway; make it the
        // retired one so it can't hide the others.
        container.read(lastLandedConceptProvider.notifier).landed =
            'add_within_5';

        final wheel = await container.read(wheelConceptsProvider.future);
        final ids = wheel.map((c) => c.id).toSet();
        expect(ids, isNot(contains('add_within_5')));
        expect(ids, contains('sub_within_5'));
        expect(ids, contains('add_within_100'));
      },
    );

    test('retired concepts stay off even the all-mastered fallback', () async {
      final db = AppDatabase(NativeDatabase.memory());
      final p = await db.createPlayer(
        name: 'fallback_tester',
        gradeLevel: 3,
        avatarConfigJson: '{}',
      );
      final pid = p.id;
      // Everything introduced is either mastered or outgrown; the fallback
      // still prefers the merely-mastered G2 concept over the retired K one.
      await db.introduceConcept(pid, 'add_within_5');
      await db.introduceConcept(pid, 'add_within_100');
      await db.upsertProficiency(pid, 'add_within_5', 0.7, correct: true);
      await db.upsertProficiency(pid, 'add_within_100', 0.9, correct: true);

      final container = await _setupContainer(db, pid);
      addTearDown(container.dispose);

      final wheel = await container.read(wheelConceptsProvider.future);
      expect(wheel.map((c) => c.id), ['add_within_100']);
    });
  });
}

// Suppress unused-import warning for the broad `drift/drift.dart` import.
// ignore: unused_element
const _x = Value<int>(0);
