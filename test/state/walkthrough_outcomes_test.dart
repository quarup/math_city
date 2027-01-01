import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:math_city/data/database.dart';
import 'package:math_city/domain/economy/coin_economy.dart';
import 'package:math_city/domain/economy/expected_seconds.dart';
import 'package:math_city/domain/proficiency/proficiency_band.dart';
import 'package:math_city/domain/questions/walkthrough_rules.dart';
import 'package:math_city/state/introduced_concepts_provider.dart';
import 'package:math_city/state/player_provider.dart';
import 'package:math_city/state/proficiency_provider.dart';

/// What each walk-through outcome saves (plan.md Phase 15 *Coins and
/// streak*), through the real notifier and an in-memory database.
void main() {
  setUp(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

  const concept = 'fraction_a_over_b'; // grade 3
  final seconds = expectedSecondsFor(concept);

  Future<(AppDatabase, int, ProficiencyNotifier)> start({int grade = 3}) async {
    final db = AppDatabase(NativeDatabase.memory());
    final p = await db.createPlayer(
      name: 'tester',
      gradeLevel: grade,
      avatarConfigJson: '{}',
    );
    final container = ProviderContainer(
      overrides: [appDatabaseProvider.overrideWithValue(db)],
    );
    addTearDown(container.dispose);
    container.read(activePlayerIdProvider.notifier).selected = p.id;
    await container.read(activePlayerProvider.future);
    await container.read(introducedConceptsProvider.future);
    await container.read(proficiencyProvider.future);
    return (db, p.id, container.read(proficiencyProvider.notifier));
  }

  Future<AnswerRewardLike> record(
    ProficiencyNotifier n,
    ProblemOutcome outcome, {
    bool keypad = false,
  }) async {
    final r = await n.recordAnswer(
      concept,
      correct: outcome == ProblemOutcome.firstTryCorrect,
      usesKeypad: keypad,
      outcome: outcome,
    );
    return (
      coins: r.coins,
      streak: r.streakCount,
      correct: r.correct,
      rescued: r.rescued,
    );
  }

  test(
    'a miss then a rescue: measured as a miss, paid once, streak held',
    () async {
      final (db, pid, n) = await start();
      // Three first-try corrects: streak 3.
      for (var i = 0; i < 3; i++) {
        await record(n, ProblemOutcome.firstTryCorrect);
      }
      final before = await db.getPlayerById(pid);
      final pBefore = (await db.proficiencyMapForPlayer(pid))[concept]!;
      expect(before.streakCount, 3);
      expect(before.roundsPlayed, 3);

      // The first miss: proficiency down, nothing else yet.
      final opened = await record(n, ProblemOutcome.missOpened);
      expect(opened.coins, 0);
      final mid = await db.getPlayerById(pid);
      expect(mid.streakCount, 3, reason: 'the streak waits for the outcome');
      expect(mid.roundsPlayed, 3, reason: 'the problem is still open');
      final pMid = (await db.proficiencyMapForPlayer(pid))[concept]!;
      expect(pMid, closeTo(updateProficiency(pBefore, correct: false), 1e-9));

      // Solved after the walk-through.
      final rescued = await record(n, ProblemOutcome.rescued);
      expect(rescued.correct, isFalse);
      expect(rescued.rescued, isTrue);
      expect(rescued.streak, 3);
      expect(
        rescued.coins,
        coinsForCorrectAnswer(
          expectedSeconds: seconds,
          usesKeypad: false,
          streakCount: 3,
        ),
      );
      final after = await db.getPlayerById(pid);
      expect(after.streakCount, 3);
      expect(after.roundsPlayed, 4, reason: 'one problem, one round');
      expect(
        after.lifetimeCoinsEarned,
        before.lifetimeCoinsEarned + rescued.coins,
      );
      expect(
        (await db.proficiencyMapForPlayer(pid))[concept],
        closeTo(pMid, 1e-9),
        reason: 'a rescue does not move proficiency back up',
      );
      // Three first tries, and the rescue is not a fourth.
      expect(await db.firstTryCorrectCount(pid, concept, usesKeypad: false), 3);
    },
  );

  test('a miss after the help pays nothing and resets the streak', () async {
    final (db, pid, n) = await start();
    await record(n, ProblemOutcome.firstTryCorrect);
    await record(n, ProblemOutcome.firstTryCorrect);
    await record(n, ProblemOutcome.missOpened);
    final pMid = (await db.proficiencyMapForPlayer(pid))[concept]!;
    final r = await record(n, ProblemOutcome.missedAfterHelp);
    expect(r.coins, 0);
    expect(r.streak, 0);
    expect((await db.getPlayerById(pid)).streakCount, 0);
    expect(
      (await db.proficiencyMapForPlayer(pid))[concept],
      closeTo(pMid, 1e-9),
      reason: 'the miss was already counted once',
    );
  });

  test('a rescue at streak 0 is paid the first step of the ramp', () async {
    final (_, _, n) = await start();
    await record(n, ProblemOutcome.missOpened);
    final r = await record(n, ProblemOutcome.rescued);
    expect(r.streak, 0);
    expect(
      r.coins,
      coinsForCorrectAnswer(
        expectedSeconds: seconds,
        usesKeypad: false,
        streakCount: 1,
      ),
    );
  });

  test('solving after an opening walk-through: no measurement, but the '
      'concept is no longer brand new', () async {
    final (db, pid, n) = await start();
    expect(
      (await db.proficiencyMapForPlayer(pid)).containsKey(concept),
      isFalse,
    );
    final r = await record(n, ProblemOutcome.introRescued);
    expect(r.rescued, isTrue);
    expect(r.coins, greaterThan(0));
    final prof = await db.proficiencyMapForPlayer(pid);
    expect(prof[concept], closeTo(0.40, 1e-9), reason: 'the starting value');
    expect((await db.correctAnswerCountsForPlayer(pid))[concept], 0);
    expect(await db.firstTryCorrectCount(pid, concept, usesKeypad: false), 0);
  });

  test(
    'a miss after an opening walk-through counts as the first attempt',
    () async {
      final (db, pid, n) = await start();
      final r = await record(n, ProblemOutcome.introMissed);
      expect(r.coins, 0);
      expect(r.streak, 0);
      expect(
        (await db.proficiencyMapForPlayer(pid))[concept],
        closeTo(updateProficiency(0.40, correct: false), 1e-9),
      );
    },
  );

  test(
    'walking away after a first miss resets the streak, nothing else',
    () async {
      final (db, pid, n) = await start();
      await record(n, ProblemOutcome.firstTryCorrect);
      await record(n, ProblemOutcome.firstTryCorrect);
      await record(n, ProblemOutcome.missOpened);
      final pMid = (await db.proficiencyMapForPlayer(pid))[concept]!;
      final rounds = (await db.getPlayerById(pid)).roundsPlayed;
      await record(n, ProblemOutcome.abandoned);
      final after = await db.getPlayerById(pid);
      expect(after.streakCount, 0);
      expect(after.roundsPlayed, rounds);
      expect(
        (await db.proficiencyMapForPlayer(pid))[concept],
        closeTo(pMid, 1e-9),
      );
    },
  );

  test('first-try corrects count in the mode they were given in', () async {
    final (db, pid, n) = await start();
    await record(n, ProblemOutcome.firstTryCorrect);
    await record(n, ProblemOutcome.firstTryCorrect, keypad: true);
    expect(await n.firstTryCorrectCount(concept, usesKeypad: false), 1);
    expect(await n.firstTryCorrectCount(concept, usesKeypad: true), 1);
    expect((await db.correctAnswerCountsForPlayer(pid))[concept], 2);
  });

  test('a missed step counts against the concept it practices, without '
      'making it the concept just played', () async {
    final (db, pid, n) = await start();
    await record(n, ProblemOutcome.firstTryCorrect);
    await n.recordStepMiss('add_within_20');
    final prof = await db.proficiencyMapForPlayer(pid);
    // Grade 1 concept for a grade 3 player starts mastered (0.95).
    expect(
      prof['add_within_20'],
      closeTo(updateProficiency(0.95, correct: false), 1e-9),
    );
    await n.recordStepMiss('not_a_concept'); // ignored, no throw
  });
}

typedef AnswerRewardLike = ({
  int coins,
  int streak,
  bool correct,
  bool rescued,
});
