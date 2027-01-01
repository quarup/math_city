/// When a guided walk-through starts and what a problem pays (plan.md
/// Phase 15). Pure rules; the question screen walks them and the
/// proficiency notifier persists what they say.
library;

/// First-try correct answers on a concept, in the current input mode,
/// before a miss earns one more try instead of a walk-through at once.
/// Below this the kid has little track record (a concept just met, or
/// typing just unlocked), so a miss is more likely "doesn't know how" than
/// a slip.
const int kEstablishedFirstTryCorrect = 3;

/// Where one problem stands.
enum ProblemPhase {
  /// The question, unassisted, first try.
  attempt,

  /// The same question again after a miss, for a kid who usually gets it
  /// right.
  retry,

  /// Small steps about the same problem.
  walkthrough,

  /// The same question back with no help, after the walk-through.
  redo,
}

/// What happens after a miss.
enum MissResponse {
  /// One more try at the same question.
  retry,

  /// Start the walk-through.
  walkthrough,

  /// Show the answer with its worked steps (the red screen) and move on.
  showAnswer,
}

/// Whether a block's first question opens as a walk-through, before the
/// kid has tried it: only for a concept they have never played, and not
/// for one below the grade the account was set up with (those start
/// comfortable or mastered, and walking a fourth-grader through
/// `add_within_10` is an insult).
bool opensWithWalkthrough({
  required bool hasSteps,
  required bool neverPlayed,
  required int conceptGrade,
  required int playerGrade,
}) => hasSteps && neverPlayed && conceptGrade >= playerGrade;

/// What a miss in [phase] leads to.
///
/// Without steps a miss is today's red screen, so the rules roll out
/// concept by concept. With steps: a miss with little track record in the
/// current input mode goes straight to the walk-through; a miss with a
/// good one gets one more try, and the second miss starts it; a miss on
/// the unassisted redo shows the answer.
MissResponse afterMiss({
  required ProblemPhase phase,
  required bool hasSteps,
  required int firstTryCorrectInMode,
}) {
  if (!hasSteps) return MissResponse.showAnswer;
  switch (phase) {
    case ProblemPhase.attempt:
      return firstTryCorrectInMode >= kEstablishedFirstTryCorrect
          ? MissResponse.retry
          : MissResponse.walkthrough;
    case ProblemPhase.retry:
      return MissResponse.walkthrough;
    case ProblemPhase.walkthrough:
    case ProblemPhase.redo:
      return MissResponse.showAnswer;
  }
}

/// How one problem came out, or how far it has come. Each is one call to
/// the proficiency notifier.
enum ProblemOutcome {
  /// Right the first time.
  firstTryCorrect,

  /// Missed, and no rescue follows (a concept without steps): the red
  /// screen. The behaviour from before walk-throughs.
  missed,

  /// Missed the first try, with a retry or a walk-through still to come.
  /// The problem stays open.
  missOpened,

  /// Solved on the second try or after the walk-through that followed a
  /// miss.
  rescued,

  /// Solved after a walk-through that opened the problem (a brand new
  /// concept): there was no unassisted first try to measure.
  introRescued,

  /// Missed again after the help that followed a first miss.
  missedAfterHelp,

  /// Missed after a walk-through that opened the problem.
  introMissed,

  /// Left the problem after a first miss, before finishing the help.
  abandoned,
}

/// Which way proficiency moves.
enum ProficiencyMove { up, down, none }

/// What happens to the answer streak.
enum StreakMove { grow, hold, reset }

/// Everything a [ProblemOutcome] does to the player's saved state.
class OutcomeEffects {
  const OutcomeEffects({
    required this.proficiency,
    required this.streak,
    required this.pays,
    required this.closesProblem,
    this.countsFirstTry = false,
  });

  final ProficiencyMove proficiency;
  final StreakMove streak;

  /// Whether coins are paid (once, the normal amount, at the streak after
  /// [streak] is applied).
  final bool pays;

  /// Whether this ends the problem: it takes its slot in the block and
  /// moves the round clock.
  final bool closesProblem;

  /// Whether it adds to the first-try-correct count for the input mode.
  final bool countsFirstTry;
}

/// The pay and measurement rules:
///
/// - **Proficiency moves on the first unassisted attempt only.** A rescued
///   problem is still a miss for measurement. A problem that *opened* with
///   a walk-through has no such attempt: solving it moves nothing, but
///   missing it after being walked through is real evidence and counts.
/// - **A rescued problem pays the normal amount once, at the current
///   streak, and the streak holds** (no growth, no reset).
/// - **Only a miss after the help pays nothing and resets the streak** —
///   and walking away from the help, which would otherwise be the cheap
///   way out.
OutcomeEffects effectsOf(ProblemOutcome outcome) => switch (outcome) {
  ProblemOutcome.firstTryCorrect => const OutcomeEffects(
    proficiency: ProficiencyMove.up,
    streak: StreakMove.grow,
    pays: true,
    closesProblem: true,
    countsFirstTry: true,
  ),
  ProblemOutcome.missed => const OutcomeEffects(
    proficiency: ProficiencyMove.down,
    streak: StreakMove.reset,
    pays: false,
    closesProblem: true,
  ),
  ProblemOutcome.missOpened => const OutcomeEffects(
    proficiency: ProficiencyMove.down,
    streak: StreakMove.hold,
    pays: false,
    closesProblem: false,
  ),
  ProblemOutcome.rescued || ProblemOutcome.introRescued => const OutcomeEffects(
    proficiency: ProficiencyMove.none,
    streak: StreakMove.hold,
    pays: true,
    closesProblem: true,
  ),
  ProblemOutcome.missedAfterHelp => const OutcomeEffects(
    proficiency: ProficiencyMove.none,
    streak: StreakMove.reset,
    pays: false,
    closesProblem: true,
  ),
  ProblemOutcome.introMissed => const OutcomeEffects(
    proficiency: ProficiencyMove.down,
    streak: StreakMove.reset,
    pays: false,
    closesProblem: true,
  ),
  ProblemOutcome.abandoned => const OutcomeEffects(
    proficiency: ProficiencyMove.none,
    streak: StreakMove.reset,
    pays: false,
    closesProblem: false,
  ),
};

/// The streak after [move]. A rescued problem is paid at this count but at
/// least one step of the ramp ([payStreakFor]).
int streakAfter(int current, StreakMove move) => switch (move) {
  StreakMove.grow => current + 1,
  StreakMove.hold => current,
  StreakMove.reset => 0,
};

/// The streak count a paying outcome is paid at: the streak after the
/// outcome, but never below 1 — a kid rescued at streak 0 still earned the
/// first step of the ramp, as a first correct answer would.
int payStreakFor(int streakAfterOutcome) =>
    streakAfterOutcome < 1 ? 1 : streakAfterOutcome;

/// The outcome of the answer that ends a problem in [phase].
///
/// [openedWithWalkthrough]: the walk-through came before any attempt.
ProblemOutcome closingOutcome({
  required ProblemPhase phase,
  required bool correct,
  required bool openedWithWalkthrough,
}) {
  switch (phase) {
    case ProblemPhase.attempt:
      return correct ? ProblemOutcome.firstTryCorrect : ProblemOutcome.missed;
    case ProblemPhase.retry:
      return correct ? ProblemOutcome.rescued : ProblemOutcome.missedAfterHelp;
    case ProblemPhase.walkthrough:
    case ProblemPhase.redo:
      if (openedWithWalkthrough) {
        return correct
            ? ProblemOutcome.introRescued
            : ProblemOutcome.introMissed;
      }
      return correct ? ProblemOutcome.rescued : ProblemOutcome.missedAfterHelp;
  }
}
