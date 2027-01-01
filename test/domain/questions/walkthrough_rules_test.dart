import 'package:flutter_test/flutter_test.dart';
import 'package:math_city/domain/questions/walkthrough_rules.dart';

void main() {
  group('opensWithWalkthrough', () {
    test('a brand new concept at or above the player grade opens with it', () {
      expect(
        opensWithWalkthrough(
          hasSteps: true,
          neverPlayed: true,
          conceptGrade: 3,
          playerGrade: 3,
        ),
        isTrue,
      );
      expect(
        opensWithWalkthrough(
          hasSteps: true,
          neverPlayed: true,
          conceptGrade: 4,
          playerGrade: 3,
        ),
        isTrue,
      );
    });

    test('not for a concept below the grade the account started at', () {
      expect(
        opensWithWalkthrough(
          hasSteps: true,
          neverPlayed: true,
          conceptGrade: 2,
          playerGrade: 3,
        ),
        isFalse,
      );
    });

    test('not for a concept already played, or one without steps', () {
      expect(
        opensWithWalkthrough(
          hasSteps: true,
          neverPlayed: false,
          conceptGrade: 3,
          playerGrade: 3,
        ),
        isFalse,
      );
      expect(
        opensWithWalkthrough(
          hasSteps: false,
          neverPlayed: true,
          conceptGrade: 3,
          playerGrade: 3,
        ),
        isFalse,
      );
    });
  });

  group('afterMiss', () {
    MissResponse miss(ProblemPhase phase, {int count = 0, bool steps = true}) =>
        afterMiss(phase: phase, hasSteps: steps, firstTryCorrectInMode: count);

    test('without steps every miss is the red screen, as before', () {
      for (final phase in ProblemPhase.values) {
        expect(
          miss(phase, steps: false, count: 9),
          MissResponse.showAnswer,
        );
      }
    });

    test('little track record: the walk-through starts at once', () {
      for (var n = 0; n < kEstablishedFirstTryCorrect; n++) {
        expect(
          miss(ProblemPhase.attempt, count: n),
          MissResponse.walkthrough,
        );
      }
    });

    test('a good track record earns one more try first', () {
      expect(
        miss(ProblemPhase.attempt, count: kEstablishedFirstTryCorrect),
        MissResponse.retry,
      );
      expect(miss(ProblemPhase.attempt, count: 40), MissResponse.retry);
    });

    test('a second miss starts the walk-through', () {
      expect(miss(ProblemPhase.retry, count: 40), MissResponse.walkthrough);
    });

    test('a miss on the unassisted redo shows the answer', () {
      expect(miss(ProblemPhase.redo), MissResponse.showAnswer);
      expect(miss(ProblemPhase.redo, count: 40), MissResponse.showAnswer);
    });
  });

  group('effectsOf', () {
    test('right the first time: everything moves up', () {
      final e = effectsOf(ProblemOutcome.firstTryCorrect);
      expect(e.proficiency, ProficiencyMove.up);
      expect(e.streak, StreakMove.grow);
      expect(e.pays, isTrue);
      expect(e.countsFirstTry, isTrue);
      expect(e.closesProblem, isTrue);
    });

    test('a miss with no rescue is the old red-screen miss', () {
      final e = effectsOf(ProblemOutcome.missed);
      expect(e.proficiency, ProficiencyMove.down);
      expect(e.streak, StreakMove.reset);
      expect(e.pays, isFalse);
      expect(e.closesProblem, isTrue);
    });

    test('the first miss is the measurement; the streak waits', () {
      final e = effectsOf(ProblemOutcome.missOpened);
      expect(e.proficiency, ProficiencyMove.down);
      expect(e.streak, StreakMove.hold);
      expect(e.pays, isFalse);
      expect(e.closesProblem, isFalse);
    });

    test('a rescued problem pays once and the streak holds', () {
      for (final o in [ProblemOutcome.rescued, ProblemOutcome.introRescued]) {
        final e = effectsOf(o);
        expect(e.proficiency, ProficiencyMove.none, reason: '$o');
        expect(e.streak, StreakMove.hold, reason: '$o');
        expect(e.pays, isTrue, reason: '$o');
        expect(e.countsFirstTry, isFalse, reason: '$o');
        expect(e.closesProblem, isTrue, reason: '$o');
      }
    });

    test('only a miss after the help resets the streak and pays nothing', () {
      final e = effectsOf(ProblemOutcome.missedAfterHelp);
      expect(e.proficiency, ProficiencyMove.none, reason: 'already counted');
      expect(e.streak, StreakMove.reset);
      expect(e.pays, isFalse);
    });

    test('a miss after an opening walk-through is the first measurement', () {
      final e = effectsOf(ProblemOutcome.introMissed);
      expect(e.proficiency, ProficiencyMove.down);
      expect(e.streak, StreakMove.reset);
      expect(e.pays, isFalse);
    });

    test('walking away from the help resets the streak', () {
      final e = effectsOf(ProblemOutcome.abandoned);
      expect(e.proficiency, ProficiencyMove.none);
      expect(e.streak, StreakMove.reset);
      expect(e.pays, isFalse);
      expect(e.closesProblem, isFalse);
    });

    test('no outcome both moves proficiency up and fails to pay', () {
      for (final o in ProblemOutcome.values) {
        final e = effectsOf(o);
        if (e.proficiency == ProficiencyMove.up) expect(e.pays, isTrue);
        if (e.countsFirstTry) expect(e.proficiency, ProficiencyMove.up);
      }
    });
  });

  group('streak and pay', () {
    test('streakAfter', () {
      expect(streakAfter(3, StreakMove.grow), 4);
      expect(streakAfter(3, StreakMove.hold), 3);
      expect(streakAfter(3, StreakMove.reset), 0);
    });

    test('a rescue at streak 0 is paid at the first step of the ramp', () {
      expect(payStreakFor(0), 1);
      expect(payStreakFor(1), 1);
      expect(payStreakFor(4), 4);
    });
  });

  group('closingOutcome', () {
    ProblemOutcome close(
      ProblemPhase phase, {
      required bool correct,
      bool intro = false,
    }) => closingOutcome(
      phase: phase,
      correct: correct,
      openedWithWalkthrough: intro,
    );

    test('first try', () {
      expect(
        close(ProblemPhase.attempt, correct: true),
        ProblemOutcome.firstTryCorrect,
      );
      expect(
        close(ProblemPhase.attempt, correct: false),
        ProblemOutcome.missed,
      );
    });

    test('second try', () {
      expect(close(ProblemPhase.retry, correct: true), ProblemOutcome.rescued);
      expect(
        close(ProblemPhase.retry, correct: false),
        ProblemOutcome.missedAfterHelp,
      );
    });

    test('redo after a walk-through that followed a miss', () {
      expect(close(ProblemPhase.redo, correct: true), ProblemOutcome.rescued);
      expect(
        close(ProblemPhase.redo, correct: false),
        ProblemOutcome.missedAfterHelp,
      );
    });

    test('redo after a walk-through that opened the problem', () {
      expect(
        close(ProblemPhase.redo, correct: true, intro: true),
        ProblemOutcome.introRescued,
      );
      expect(
        close(ProblemPhase.redo, correct: false, intro: true),
        ProblemOutcome.introMissed,
      );
    });
  });
}
