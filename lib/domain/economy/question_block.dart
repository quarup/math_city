import 'package:math_city/domain/city/construction_site.dart';
import 'package:math_city/domain/concepts/dag_engine.dart';
import 'package:math_city/domain/proficiency/proficiency_band.dart';
import 'package:math_city/domain/questions/generated_question.dart';

/// How many fresh draws [QuestionBlock.drawUnique] tries before deciding the
/// concept has run out of new questions. Generous on purpose: a concept with
/// only six distinct questions should still fill a six-question block.
const int kUniqueDrawAttempts = 50;

/// One-time coin bonus paid when a concept's proficiency first crossed a
/// band boundary (see `band_crossings.dart`).
class BandCrossingBonus {
  const BandCrossingBonus({
    required this.conceptId,
    required this.band,
    required this.coins,
  });

  final String conceptId;

  /// The band the concept just entered.
  final ProficiencyBand band;
  final int coins;
}

/// Everything one answered question paid out, as computed and persisted by
/// the proficiency notifier. Pure value; the UI animates from it.
class AnswerReward {
  const AnswerReward({
    required this.correct,
    required this.coins,
    required this.streakCount,
    this.rescued = false,
    this.bandBonuses = const <BandCrossingBonus>[],
    this.unlocks = const <UnlockEvent>[],
    this.sitePayIn,
  });

  /// Right on the first try.
  final bool correct;

  /// Solved on the second try or after a walk-through (plan.md Phase 15):
  /// paid, but not a first-try correct answer.
  final bool rescued;

  /// Coins from the answer itself (0 on a wrong answer).
  final int coins;

  /// The player's consecutive-correct count *after* this answer (uncapped;
  /// pay tops out at `kStreakCap`).
  final int streakCount;

  /// Band-crossing bonuses this answer triggered (normally 0 or 1).
  final List<BandCrossingBonus> bandBonuses;

  /// Drip-feed concepts this answer introduced (the top-up after a mastery
  /// or a retirement can add several at once; usually empty).
  final List<UnlockEvent> unlocks;

  /// Where [totalCoins] went: the construction site the player is building
  /// (city_builder.md §8 — a coin only exists inside a site). Null when no
  /// site was active, or on a wrong answer (nothing to pay).
  final PayInResult? sitePayIn;

  int get bonusCoins => bandBonuses.fold(0, (sum, b) => sum + b.coins);

  /// Answer coins plus any band bonus.
  int get totalCoins => coins + bonusCoins;
}

/// A wheel spin's worth of questions on one concept, accumulating the
/// rewards as the player works through it. Mutable on purpose: the same
/// instance threads through the question → (red screen) → question → summary
/// chain, and the summary screen renders from it.
class QuestionBlock {
  QuestionBlock({
    required this.conceptId,
    required this.band,
    required int size,
    this.usesKeypad = false,
    this.opensWithWalkthrough = false,
  }) : assert(size >= 1, 'a block has at least one question'),
       _size = size;

  final String conceptId;

  /// The band at spin time.
  final ProficiencyBand band;

  /// Whether the block's questions use the number pad ([keypadUnlocked] at
  /// spin time). Fixed for the block, so the input mode is stable; individual
  /// questions whose answer can't be typed still fall back to MC.
  final bool usesKeypad;

  /// The concept is brand new to the player, so the first question that
  /// has steps opens as a walk-through before they try it (plan.md
  /// Phase 15). Cleared by [takeOpeningWalkthrough] once used.
  bool opensWithWalkthrough;

  /// Whether the question about to be shown should open as a
  /// walk-through; true at most once per block.
  bool takeOpeningWalkthrough({required bool hasSteps}) {
    if (!opensWithWalkthrough || !hasSteps) return false;
    opensWithWalkthrough = false;
    return true;
  }

  /// Total questions in the block (shrinks if [endEarly] runs out of
  /// distinct questions).
  int get size => _size;
  int _size;

  final List<AnswerReward> rewards = <AnswerReward>[];

  /// Prompt + answer of every question asked so far — two questions that
  /// read the same and have the same answer are the same question to a kid,
  /// whatever the diagram's incidental details.
  final Set<String> _asked = <String>{};

  int get answered => rewards.length;
  int get remaining => size - answered;
  bool get isComplete => answered >= size;

  /// The block ends here: every question answered, or the site it was paying
  /// opened — there's nothing left to build, so the player goes straight to
  /// the opening celebration instead of finishing the block.
  bool get isOver => isComplete || siteOpened;

  /// 1-based index of the question currently on screen (or about to be).
  int get currentIndex => answered + 1;

  /// Problems solved, first try or rescued.
  int get correctCount => rewards.where((r) => r.correct || r.rescued).length;

  /// Coins from answers alone (no bonuses).
  int get answerCoins => rewards.fold(0, (sum, r) => sum + r.coins);

  int get bonusCoins => rewards.fold(0, (sum, r) => sum + r.bonusCoins);

  /// Everything the block paid out.
  int get coinsEarned => answerCoins + bonusCoins;

  List<BandCrossingBonus> get bandBonuses => [
    for (final r in rewards) ...r.bandBonuses,
  ];

  List<UnlockEvent> get unlocks => [
    for (final r in rewards) ...r.unlocks,
  ];

  /// Streak count after the last answered question, or null if nothing has
  /// been answered yet.
  int? get streakCount => rewards.isEmpty ? null : rewards.last.streakCount;

  /// Every site payment this block made, in order.
  List<PayInResult> get sitePayIns => [
    for (final r in rewards) ?r.sitePayIn,
  ];

  /// The site as it stood after the block's last payment, or null if no
  /// coins reached a site (no active site, or nothing earned).
  ConstructionSite? get siteAfter =>
      sitePayIns.isEmpty ? null : sitePayIns.last.site;

  /// Coins the block put into the site (never more than the site could
  /// take — the bar stops at the price).
  int get siteCoins => sitePayIns.fold(0, (sum, p) => sum + p.accepted);

  /// The site's paid-in coins before this block started.
  int get sitePaidBefore => (siteAfter?.paidCoins ?? 0) - siteCoins;

  /// The block's payments took the site from short to full — it opened.
  bool get siteOpened => sitePayIns.any((p) => p.opened);

  /// A question this block hasn't asked yet, drawn from [generate] (up to
  /// [kUniqueDrawAttempts] tries), and marked as asked. Null when every try
  /// repeated one — the caller then [endEarly]s instead of asking it twice.
  GeneratedQuestion? drawUnique(GeneratedQuestion Function() generate) {
    for (var i = 0; i < kUniqueDrawAttempts; i++) {
      final q = generate();
      if (_asked.add('${q.prompt}\u0000${q.correctAnswer}')) return q;
    }
    return null;
  }

  GeneratedQuestion? _toRepeat;

  /// A missed fact ([q]) should be met again: it becomes the block's last
  /// question in place of a fresh one, so the block keeps its length
  /// (plan.md Phase 15). Only the first miss of a block is kept; a miss on
  /// the last question has nowhere to come back to.
  void repeatLater(GeneratedQuestion q) => _toRepeat ??= q;

  /// The question to repeat, if the one about to be drawn is the block's
  /// last; cleared once taken.
  GeneratedQuestion? takeRepeat() {
    if (remaining != 1) return null;
    final q = _toRepeat;
    _toRepeat = null;
    return q;
  }

  /// Shortens the block to the questions already answered, so it reads as
  /// complete (the recap's "all right" compares against [size]).
  void endEarly() {
    assert(answered >= 1, 'the first question is always new');
    _size = answered;
  }

  void record(AnswerReward reward) {
    assert(!isComplete, 'block already complete');
    rewards.add(reward);
  }
}
