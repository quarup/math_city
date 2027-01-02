import 'dart:math';

import 'package:math_city/domain/questions/diagram_spec.dart';
import 'package:math_city/domain/questions/distractors.dart';
import 'package:math_city/domain/questions/generated_question.dart';

/// Kindergarten and Grade-1 counting generators (`counting` category).
///
/// All produce single-integer answers, no diagrams. Distractors are
/// nearby numbers picked from a small misconception pool plus the
/// generic ±i fallback.

List<String> _distinctIntStrings(int correct, List<String> candidates) {
  final out = <String>[];
  final seen = <String>{'$correct'};
  for (final c in candidates) {
    if (out.length >= 3) break;
    if (seen.add(c)) out.add(c);
  }
  for (var i = 1; out.length < 3 && i < 30; i++) {
    for (final delta in <int>[i, -i]) {
      final v = correct + delta;
      if (v < 0) continue;
      final s = '$v';
      if (seen.add(s)) out.add(s);
      if (out.length >= 3) break;
    }
  }
  return out.take(3).toList();
}

// ─────────────────────────────────────────────────────────────────────────
// count_to_10 / count_to_20 / count_to_100_by_1 (K)
// ─────────────────────────────────────────────────────────────────────────

/// "`n−1`, `n`, ___" — the next number when counting by 1, with the
/// terms chosen so the answer stays inside the relevant range.
/// A sequence with a gap is self-explanatory; the old "What number
/// comes right after n?" said the same thing in words. Two leading
/// terms, not one: a single "n, ___" never established the counting
/// direction, so typing n−1 (counting down) was a defensible answer
/// that got marked wrong.
///
/// Walk-through: up to 20 the numbers are counters, each with its number,
/// and the next one is orange. Past 20 nobody counts from 1: leave out the
/// tens, count on (7, 8, ?), and put the tens back. After a 9 the step is
/// which ten comes next; after a round ten it is that ten and 1 more.
List<WalkthroughStep> _countUpSteps(int n) {
  final next = n + 1;
  if (next <= 20) {
    return [
      WalkthroughStep(
        prompt: 'What number does the orange counter get?',
        answer: '$next',
        distractors: stepDistractors([n, n + 2, n - 1], answer: next),
        diagram: AreaGridSpec.count(
          cols: next <= 10 ? 5 : 10,
          count: next,
          countedObjects: n,
          askingObjects: 1,
        ),
      ),
    ];
  }
  final decade = n - n % 10;
  final ones = n % 10;
  final sequence = WorkLine('${n - 1}, $n, ?');
  if (ones == 9) {
    // The hard spot: the decade is used up, so the next ten starts.
    return [
      WalkthroughStep(
        prompt: '$n is the last of the ${decade}s. Which ten comes next?',
        answer: '$next',
        distractors: stepDistractors([
          decade, // went back to the start of the same ten
          n - 1, // counted down
          n + 10,
        ], answer: next),
        diagram: WorkBoardSpec(
          lines: [
            sequence,
            WorkLine('${decade - 10}, $decade, ?', mark: DiagramMark.asking),
          ],
        ),
      ),
    ];
  }
  if (ones == 0) {
    return [
      WalkthroughStep(
        prompt: '$n and 1 more. What number is that?',
        answer: '$next',
        distractors: stepDistractors([n - 1, n + 10, n], answer: next),
        diagram: WorkBoardSpec(
          lines: [
            sequence,
            WorkLine('$n + 1 = ?', mark: DiagramMark.asking),
          ],
        ),
      ),
    ];
  }
  return [
    WalkthroughStep(
      prompt: 'Leave out the $decade for now. What comes after $ones?',
      answer: '${ones + 1}',
      distractors: stepDistractors([
        ones,
        ones - 1,
        ones + 2,
      ], answer: ones + 1),
      diagram: WorkBoardSpec(
        lines: [
          sequence,
          WorkLine('${ones - 1}, $ones, ?', mark: DiagramMark.asking),
        ],
      ),
    ),
    WalkthroughStep(
      prompt: 'Now put the $decade back. What number comes next?',
      answer: '$next',
      distractors: stepDistractors([
        ones + 1, // left the tens out
        n - 1,
        n + 10,
      ], answer: next),
      diagram: WorkBoardSpec(
        lines: [
          sequence,
          WorkLine(
            '${ones - 1}, $ones, ${ones + 1}',
            mark: DiagramMark.worked,
          ),
          WorkLine('$decade + ${ones + 1} = ?', mark: DiagramMark.asking),
        ],
      ),
    ),
  ];
}

GeneratedQuestion _counterUpTo(int max, String conceptId, Random rand) {
  // n in [2, max - 1] so the shown n-1 stays ≥ 1 and the answer n+1 ≤ max.
  final n = rand.nextInt(max - 2) + 2;
  final correct = n + 1;
  final candidates = <String>[
    '${n - 1}', // counted down instead of up
    '$n', // didn't count at all
    '${n + 2}', // skipped one
  ];
  return GeneratedQuestion(
    conceptId: conceptId,
    prompt: '${n - 1}, $n, ___',
    correctAnswer: '$correct',
    distractors: _distinctIntStrings(correct, candidates),
    explanation: ['Counting up by 1: ${n - 1}, $n, then ${n + 1}.'],
    steps: _countUpSteps(n),
  );
}

GeneratedQuestion countTo10(Random rand) =>
    _counterUpTo(10, 'count_to_10', rand);
GeneratedQuestion countTo20(Random rand) =>
    _counterUpTo(20, 'count_to_20', rand);
GeneratedQuestion countTo100By1(Random rand) =>
    _counterUpTo(100, 'count_to_100_by_1', rand);

// ─────────────────────────────────────────────────────────────────────────
// one_more_one_less_within_20 (K)
// ─────────────────────────────────────────────────────────────────────────

/// "What is one more than `n`?" or "What is one less than `n`?" —
/// 50/50; `n` chosen so both options stay in `[0, 20]`.
///
/// Walk-through: which way to count (more is up, less is down), then
/// the hop itself on a short number line whose two neighbors of `n` are
/// left blank.
GeneratedQuestion oneMoreOneLessWithin20(Random rand) {
  // n ∈ [1, 19] so both n-1 and n+1 land in [0, 20].
  final n = rand.nextInt(19) + 1;
  final isMore = rand.nextBool();
  final correct = isMore ? n + 1 : n - 1;
  final candidates = <String>[
    '${isMore ? n - 1 : n + 1}', // wrong direction
    '${correct + 1}',
    '${correct - 1}',
    '$n', // gave n itself
  ];
  return GeneratedQuestion(
    conceptId: 'one_more_one_less_within_20',
    prompt: 'What is one ${isMore ? "more" : "less"} than $n?',
    correctAnswer: '$correct',
    distractors: _distinctIntStrings(correct, candidates),
    explanation: [
      'Count ${isMore ? "up" : "down"} by 1: $n → $correct.',
    ],
    steps: [
      WalkthroughStep(
        prompt:
            'For one ${isMore ? "more" : "less"} than $n, '
            'do you count up or down?',
        answer: isMore ? 'up' : 'down',
        distractors: [if (isMore) 'down' else 'up'],
        entry: StepEntry.choices,
        answerFormat: AnswerFormat.string,
        diagram: _neighborLine(n),
      ),
      WalkthroughStep(
        prompt:
            'Count ${isMore ? "up" : "down"} 1 from $n. '
            'Where do you land?',
        answer: '$correct',
        distractors: stepDistractors([
          if (isMore) n - 1 else n + 1, // hopped the wrong way
          n,
          if (isMore) n + 2 else if (n >= 2) n - 2,
        ], answer: correct),
        diagram: _neighborLine(n, hopTo: correct),
      ),
    ],
  );
}

/// A number line around [n] with a dot on it. The numbers right before
/// and right after `n` are not written, so a hop from `n` has to be
/// counted, not read. [hopTo] draws the hop being asked about.
NumberLineSpec _neighborLine(int n, {int? hopTo}) {
  final lo = max(0, n - 2);
  final hi = n + 2;
  return NumberLineSpec(
    min: lo,
    max: hi,
    divisions: hi - lo,
    markedPoints: [n],
    labelledValues: [
      for (var v = lo; v <= hi; v++)
        if (v != n - 1 && v != n + 1) v,
    ],
    hops: [
      if (hopTo != null)
        NumberLineHop(
          from: n,
          to: hopTo,
          label: hopTo > n ? '+1' : '−1',
          mark: DiagramMark.asking,
        ),
    ],
    ticks: [
      if (hopTo != null)
        NumberLineTick(value: hopTo, mark: DiagramMark.asking, label: '?')
      else
        NumberLineTick(value: n, mark: DiagramMark.asking),
    ],
  );
}

// ─────────────────────────────────────────────────────────────────────────
// compare_numerals_1_10 (K)
// ─────────────────────────────────────────────────────────────────────────

/// "Which number is greater: `a` or `b`?" — answer is the larger of
/// the two distinct integers in `[1, 10]`.
///
/// Walk-through: what decides it is the counting order. Which of the two
/// do you say first when you count up (it sits further left on the line)?
/// Then the verdict.
GeneratedQuestion compareNumerals1to10(Random rand) {
  late int a;
  late int b;
  do {
    a = rand.nextInt(10) + 1;
    b = rand.nextInt(10) + 1;
  } while (a == b);
  final isGreater = rand.nextBool();
  final correct = isGreater ? max(a, b) : min(a, b);
  final wrong = isGreater ? min(a, b) : max(a, b);
  final first = min(a, b);
  NumberLineSpec countingLine({required bool found}) => NumberLineSpec(
    min: 0,
    max: 10,
    divisions: 10,
    markedPoints: [a, b],
    ticks: [
      for (final v in [a, b])
        NumberLineTick(
          value: v,
          label: '$v',
          mark: !found
              ? DiagramMark.asking
              : v == first
              ? DiagramMark.worked
              : DiagramMark.none,
        ),
    ],
  );
  return GeneratedQuestion(
    conceptId: 'compare_numerals_1_10',
    prompt: 'Which number is ${isGreater ? "greater" : "smaller"}: $a or $b?',
    correctAnswer: '$correct',
    // Only the other number of the pair — off-pair distractors were
    // eliminable without comparing anything.
    distractors: ['$wrong'],
    explanation: [
      'The ${isGreater ? "greater" : "smaller"} of $a and $b is $correct.',
    ],
    multipleChoiceOnly: true,
    steps: [
      WalkthroughStep(
        prompt: 'Count up from 1. Which do you say first: $a or $b?',
        answer: '$first',
        distractors: ['${max(a, b)}'],
        entry: StepEntry.choices,
        diagram: countingLine(found: false),
      ),
      WalkthroughStep(
        prompt: isGreater
            ? 'The one you say later is greater. Which is greater?'
            : 'The one you say first is smaller. Which is smaller?',
        answer: '$correct',
        distractors: ['$wrong'],
        entry: StepEntry.choices,
        diagram: countingLine(found: true),
      ),
    ],
  );
}

/// Walk-through of a counting sequence with one blank ([terms] with the
/// number at [blank] left out): how big a jump is, read off the terms
/// before the blank, then one more jump of that size into the blank.
/// Every term is a tick on the line.
List<WalkthroughStep> _jumpSteps(List<int> terms, {required int blank}) {
  final step = terms[1] - terms[0];
  final answer = terms[blank];
  final from = terms[blank - 1];
  NumberLineSpec line({required bool found}) => NumberLineSpec(
    min: terms.first,
    max: terms.last,
    divisions: terms.length - 1,
    labelledValues: const [],
    hops: [
      for (var i = 0; i + 1 <= blank; i++)
        if (i + 1 < blank)
          NumberLineHop(
            from: terms[i],
            to: terms[i + 1],
            label: found ? '+$step' : '?',
            mark: found ? DiagramMark.worked : DiagramMark.asking,
          )
        else if (found)
          NumberLineHop(
            from: terms[i],
            to: terms[i + 1],
            label: '+$step',
            mark: DiagramMark.asking,
          ),
    ],
    ticks: [
      for (final (i, t) in terms.indexed)
        if (i != blank)
          NumberLineTick(value: t, label: '$t')
        else if (found)
          NumberLineTick(value: t, mark: DiagramMark.asking, label: '?'),
    ],
  );
  return [
    WalkthroughStep(
      prompt: blank > 2
          ? 'How big is each jump?'
          : 'How big is the jump from ${terms[0]} to ${terms[1]}?',
      answer: '$step',
      distractors: stepDistractors([
        1, // counting by ones
        terms[1], // gave the number landed on
        terms[0],
        step * 2,
      ], answer: step),
      diagram: line(found: false),
    ),
    WalkthroughStep(
      prompt: 'Jump $step more from $from. Where do you land?',
      answer: '$answer',
      distractors: stepDistractors([
        from + 1, // counted by 1 instead
        from, // did not jump
        if (blank + 1 < terms.length) terms[blank + 1],
        answer + 1,
      ], answer: answer),
      diagram: line(found: true),
    ),
  ];
}

// ─────────────────────────────────────────────────────────────────────────
// count_to_100_by_10 (K)
// ─────────────────────────────────────────────────────────────────────────

/// "10, 20, 30, ___" — the next multiple of 10 after the last shown.
/// Sequence has 3 terms visible, one blank at the end. No lead-in or
/// trailing question: the gapped sequence IS the question, and "What
/// comes next?" misread as the term after the blank.
GeneratedQuestion countTo100By10(Random rand) {
  // Start ∈ {10, 20, ..., 70} so the answer (start + 30) ∈ [40, 100].
  final start = (rand.nextInt(7) + 1) * 10;
  final correct = start + 30;
  final shown = [start, start + 10, start + 20];
  final candidates = <String>[
    '${start + 20}', // repeated the last term
    '${start + 31}', // off-by-one
    '${start + 29}',
    '${start + 25}',
  ];
  return GeneratedQuestion(
    conceptId: 'count_to_100_by_10',
    prompt: '${shown.join(", ")}, ___',
    correctAnswer: '$correct',
    distractors: _distinctIntStrings(correct, candidates),
    explanation: ['Each step adds 10: ${shown.last} + 10 = $correct.'],
    steps: _jumpSteps([...shown, correct], blank: 3),
  );
}

// ─────────────────────────────────────────────────────────────────────────
// count_to_120 (G1)
// ─────────────────────────────────────────────────────────────────────────

/// "`n−1`, `n`, ___" extended into G1 territory by having the last
/// shown term land in `[101, 119]`. Same shape as `count_to_10` but
/// tests the 100–120 range specifically. Two leading terms establish
/// the counting-up direction (see `_counterUpTo`).
GeneratedQuestion countTo120(Random rand) {
  final n = rand.nextInt(19) + 101; // 101..119
  final correct = n + 1;
  final candidates = <String>[
    '${n - 1}', // counted down instead of up
    '$n',
    '${n + 2}',
    '${n + 10}', // crossed a decade by accident
  ];
  return GeneratedQuestion(
    conceptId: 'count_to_120',
    prompt: '${n - 1}, $n, ___',
    correctAnswer: '$correct',
    distractors: _distinctIntStrings(correct, candidates),
    explanation: ['Counting up by 1: ${n - 1}, $n, then $correct.'],
    // Past 100 the count is the one the kid knows, with 100 in front.
    steps: [
      WalkthroughStep(
        prompt: 'Leave out the 100 for now. What comes after ${n - 100}?',
        answer: '${correct - 100}',
        distractors: stepDistractors([
          n - 101,
          n - 100,
          n - 98,
        ], answer: correct - 100),
        diagram: WorkBoardSpec(
          lines: [
            WorkLine('${n - 1}, $n, ?'),
            WorkLine(
              '${n - 101}, ${n - 100}, ?',
              mark: DiagramMark.asking,
            ),
          ],
        ),
      ),
      WalkthroughStep(
        prompt: 'Now put the 100 back. What number comes next?',
        answer: '$correct',
        distractors: stepDistractors([
          correct - 100, // left the 100 out
          n - 1,
          n + 10,
        ], answer: correct),
        diagram: WorkBoardSpec(
          lines: [
            WorkLine('${n - 1}, $n, ?'),
            WorkLine(
              '${n - 101}, ${n - 100}, ${correct - 100}',
              mark: DiagramMark.worked,
            ),
            WorkLine(
              '100 + ${correct - 100} = ?',
              mark: DiagramMark.asking,
            ),
          ],
        ),
      ),
    ],
  );
}

// ─────────────────────────────────────────────────────────────────────────
// count_forward_from_n (K)
// ─────────────────────────────────────────────────────────────────────────

/// "Start at `n` and count `k` more. What number do you reach?" — same
/// math as add_within_20 but framed as counting up rather than addition.
/// Start ∈ [10, 80], count ∈ [2, 5], answer = start + count ≤ 85.
GeneratedQuestion countForwardFromN(Random rand) {
  final start = rand.nextInt(71) + 10; // 10..80
  final count = rand.nextInt(4) + 2; // 2..5
  final correct = start + count;
  final candidates = <String>[
    '${start + count - 1}', // off-by-one (kid counted "start" as 1)
    '${start + count + 1}',
    '${start - count}', // counted backwards
    '$count', // gave the count instead of the result
    '$start',
  ];
  return GeneratedQuestion(
    conceptId: 'count_forward_from_n',
    prompt:
        'Start at $start and count forward $count steps. '
        'What number do you reach?',
    correctAnswer: '$correct',
    distractors: _distinctIntStrings(correct, candidates),
    // The listed steps catch the classic off-by-one (counting the start
    // number as step 1).
    explanation: [
      'Count up: ${List.generate(count, (i) => start + i + 1).join(', ')}.',
      '$start + $count = $correct.',
    ],
    // One step is one hop: the first hop already leaves the start number
    // (the off-by-one), the rest are counted on.
    steps: [
      WalkthroughStep(
        prompt: 'Hop 1 step forward from $start. Where do you land?',
        answer: '${start + 1}',
        distractors: stepDistractors([
          start, // counted the start as step 1
          start - 1,
          start + 2,
        ], answer: start + 1),
        diagram: _countOnLine(start, count, done: 0),
      ),
      WalkthroughStep(
        prompt: count == 2
            ? 'Now hop 1 more step. Where do you land?'
            : 'Now hop ${count - 1} more steps. Where do you land?',
        answer: '$correct',
        distractors: stepDistractors([
          correct - 1,
          correct + 1,
          start + 1,
        ], answer: correct),
        diagram: _countOnLine(start, count, done: 1),
      ),
    ],
  );
}

/// The number line of `count_forward_from_n`: a dot on [start], a tick per
/// number, and the hops. The first [done] hops are made (green, with where
/// they landed); the next one (before any is made) or all the rest are
/// being asked about.
NumberLineSpec _countOnLine(int start, int count, {required int done}) {
  final asked = done == 0 ? 1 : count;
  return NumberLineSpec(
    min: start,
    max: start + count + 1,
    divisions: count + 1,
    markedPoints: [start],
    labelledValues: [start],
    hops: [
      for (var i = 0; i < asked; i++)
        NumberLineHop(
          from: start + i,
          to: start + i + 1,
          mark: i < done ? DiagramMark.worked : DiagramMark.asking,
        ),
    ],
    ticks: [
      for (var i = 1; i <= done; i++)
        NumberLineTick(
          value: start + i,
          mark: DiagramMark.worked,
          label: '${start + i}',
        ),
      NumberLineTick(
        value: start + asked,
        mark: DiagramMark.asking,
        label: '?',
      ),
    ],
  );
}

// ─────────────────────────────────────────────────────────────────────────
// ten_more_ten_less (G1)
// ─────────────────────────────────────────────────────────────────────────

String _onesWords(int ones) => ones == 1 ? '1 one' : '$ones ones';

/// Walk-through of `ten_more_ten_less` on the blocks of the answer: ten
/// more or less is one ten rod more or less (count the rods), and the ones
/// do not change. With no rod left there is nothing to count, so that case
/// is worked on a board.
List<WalkthroughStep> _tenMoreLessSteps(int n, int correct) {
  final isMore = correct > n;
  final tens = correct ~/ 10;
  final ones = n % 10;
  final noRods = tens == 0;
  return [
    WalkthroughStep(
      prompt: isMore
          ? 'Here is $n with one more ten rod. How many ten rods now?'
          : 'Take one ten rod from $n. How many ten rods are left?',
      answer: '$tens',
      distractors: stepDistractors([
        n ~/ 10, // the rods of n itself
        if (isMore) n ~/ 10 - 1 else n ~/ 10 + 1, // wrong direction
        ones,
      ], answer: tens),
      diagram: noRods
          ? WorkBoardSpec(
              lines: [
                WorkLine('$n is 1 ten and ${_onesWords(ones)}'),
                const WorkLine('tens: 1 − 1 = ?', mark: DiagramMark.asking),
              ],
            )
          : BaseTenBlocksSpec(
              // Ten less: the rod taken away is still there, crossed out.
              tens: isMore ? tens : tens + 1,
              tensCrossed: isMore ? 0 : 1,
              ones: ones,
              tensMark: DiagramMark.asking,
              tensLabel: '?',
            ),
    ),
    WalkthroughStep(
      prompt: noRods
          ? 'The ones do not change. What number is that?'
          : '$tens ${tens == 1 ? 'ten' : 'tens'}, '
                'and the ones are still\u00A0$ones. '
                'What number is that?',
      answer: '$correct',
      distractors: stepDistractors([
        if (isMore) n - 10 else n + 10, // wrong direction
        if (isMore) n + 1 else n - 1, // changed the ones
        n,
      ], answer: correct),
      diagram: noRods
          ? WorkBoardSpec(
              lines: [
                WorkLine('$n is 1 ten and ${_onesWords(ones)}'),
                const WorkLine('tens: 1 − 1 = 0', mark: DiagramMark.worked),
                WorkLine(
                  '0 tens and ${_onesWords(ones)} = ?',
                  mark: DiagramMark.asking,
                ),
              ],
            )
          : BaseTenBlocksSpec(
              tens: tens,
              ones: ones,
              tensMark: DiagramMark.worked,
              tensLabel: '$tens',
              onesMark: DiagramMark.asking,
              onesLabel: '$ones',
            ),
    ),
  ];
}

/// "What is ten more / ten less than `n`?" with `n ∈ [10, 90]` so both
/// directions stay in [0, 100].
GeneratedQuestion tenMoreTenLess(Random rand) {
  final n = rand.nextInt(81) + 10; // 10..90
  final isMore = rand.nextBool();
  final correct = isMore ? n + 10 : n - 10;
  final candidates = <String>[
    '${isMore ? n - 10 : n + 10}', // wrong direction
    '${isMore ? n + 1 : n - 1}', // off by 1 instead of 10
    '${correct + 1}',
    '${correct - 1}',
    '$n',
  ];
  return GeneratedQuestion(
    conceptId: 'ten_more_ten_less',
    prompt: 'What is ten ${isMore ? "more" : "less"} than $n?',
    correctAnswer: '$correct',
    distractors: _distinctIntStrings(correct, candidates),
    explanation: [
      '$n ${isMore ? "+ 10" : "− 10"} = $correct.',
    ],
    steps: _tenMoreLessSteps(n, correct),
  );
}

// ─────────────────────────────────────────────────────────────────────────
// skip_count_5 / skip_count_10 / skip_count_100 (G1–G2)
// ─────────────────────────────────────────────────────────────────────────

GeneratedQuestion _skipCountByStep(
  int step,
  String conceptId,
  Random rand, {
  required int startMin,
  required int startMax,
}) {
  // Start ∈ [startMin, startMax], stepped on `step`.
  final stepCount = (startMax - startMin) ~/ step + 1;
  final start = startMin + rand.nextInt(stepCount) * step;
  final correct = start + 2 * step;
  final shown = [start, start + step, '___', start + 3 * step];
  final candidates = <String>[
    '${start + step}',
    '${start + 3 * step}',
    '${start + step + 1}', // counted by 1 instead
    '${start + 2 * step - 1}',
    '${start + 2 * step + 1}',
    '$start',
  ];
  return GeneratedQuestion(
    conceptId: conceptId,
    // The gapped sequence is the whole prompt — no "Skip count by Ns:"
    // lead-in, no "What number goes in the blank?" trailer.
    prompt: shown.join(', '),
    correctAnswer: '$correct',
    distractors: _distinctIntStrings(correct, candidates),
    explanation: ['Each step adds $step: ${start + step} + $step = $correct.'],
    steps: _jumpSteps([
      for (var i = 0; i < 4; i++) start + i * step,
    ], blank: 2),
  );
}

GeneratedQuestion skipCount5(Random rand) => _skipCountByStep(
  5,
  'skip_count_5',
  rand,
  startMin: 5,
  startMax: 50,
);

GeneratedQuestion skipCount10(Random rand) => _skipCountByStep(
  10,
  'skip_count_10',
  rand,
  startMin: 10,
  startMax: 60,
);

GeneratedQuestion skipCount100(Random rand) => _skipCountByStep(
  100,
  'skip_count_100',
  rand,
  startMin: 100,
  startMax: 600,
);

// ─────────────────────────────────────────────────────────────────────────
// skip_count_2 (G1)
// ─────────────────────────────────────────────────────────────────────────

/// "4, 6, ___, 10" — pick the missing term. Sequence is
/// `[start, start+2, start+4, start+6]` with the 3rd position blanked.
GeneratedQuestion skipCount2(Random rand) {
  // Start ∈ {2, 4, 6, ..., 20}.
  final start = (rand.nextInt(10) + 1) * 2;
  final correct = start + 4;
  final sequence = [start, start + 2, '___', start + 6];
  final candidates = <String>[
    '${start + 2}',
    '${start + 6}',
    '${start + 3}', // counted by 1 instead of 2
    '${start + 5}',
    '$start',
  ];
  return GeneratedQuestion(
    conceptId: 'skip_count_2',
    prompt: sequence.join(', '),
    correctAnswer: '$correct',
    distractors: _distinctIntStrings(correct, candidates),
    explanation: ['Each step adds 2: ${start + 2} + 2 = $correct.'],
    steps: _jumpSteps([
      for (var i = 0; i < 4; i++) start + i * 2,
    ], blank: 2),
  );
}
