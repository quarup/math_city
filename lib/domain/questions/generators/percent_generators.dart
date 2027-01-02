import 'dart:math';

import 'package:math_city/domain/questions/decimal.dart';
import 'package:math_city/domain/questions/diagram_spec.dart';
import 'package:math_city/domain/questions/distractors.dart';
import 'package:math_city/domain/questions/fraction.dart';
import 'package:math_city/domain/questions/generated_question.dart';

/// Percent generators (Grade 6).
///
/// All three answers are bare whole-number strings (no `%` symbol) so
/// the keypad stays digits-only and the answer-checker can use plain
/// exact-string match. Parameters are constrained so every answer lands
/// on an integer — no decimal results.

// ─────────────────────────────────────────────────────────────────────────
// Shared helpers
// ─────────────────────────────────────────────────────────────────────────

/// Returns three distinct whole-number-string distractors that differ
/// from [correct]. Seeds with [candidates], then walks outward by ±i
/// from [correct] to fill the rest.
List<String> _wholeDistractors(
  int correct,
  List<String> candidates,
  Random rand,
) {
  final out = <String>[];
  final seen = <String>{'$correct'};
  for (final c in candidates) {
    if (out.length >= 3) break;
    if (seen.add(c)) out.add(c);
  }
  for (var i = 1; out.length < 3 && i < 30; i++) {
    for (final delta in <int>[i, -i]) {
      final v = correct + delta;
      if (v < 1) continue;
      final s = '$v';
      if (seen.add(s)) out.add(s);
      if (out.length >= 3) break;
    }
  }
  return out.take(3).toList();
}

// ─────────────────────────────────────────────────────────────────────────
// percent_intro (Grade 6)
// ─────────────────────────────────────────────────────────────────────────

/// "What percent is shaded?" — shows a 10×10 grid with N cells shaded,
/// asks for N. Avoids 0, 100, and the trivial 50 so the kid has to count
/// rather than recognise a stock fraction.
GeneratedQuestion percentIntro(Random rand) {
  int n;
  do {
    n = rand.nextInt(99) + 1; // 1..99
  } while (n == 50);
  final correct = '$n';

  // Misconception distractors:
  //   - misread the grid (off-by-one row or column)
  //   - swapped shaded/unshaded (100 − n)
  //   - read it as a fraction-over-10 instead of out-of-100
  final candidates = <String>[
    '${100 - n}',
    '${(n ~/ 10) + 1}',
    '${n ~/ 10}',
  ];

  // Walk-through: count the whole grid, the full rows, the squares left
  // over, then name the total "out of 100" as a percent.
  final fullRows = n ~/ 10;
  final tens = fullRows * 10;
  final rest = n % 10;
  const none = DiagramMark.none;
  const asking = DiagramMark.asking;
  const worked = DiagramMark.worked;
  PercentGridSpec grid({
    DiagramMark total = worked,
    DiagramMark rows = none,
    DiagramMark last = none,
  }) => PercentGridSpec(
    shadedCount: n,
    totalMark: total,
    fullRowsMark: rows,
    lastRowMark: last,
  );
  final steps = <WalkthroughStep>[
    WalkthroughStep(
      prompt: 'How many small squares are in the whole grid?',
      answer: '100',
      // Counted one row, or added the two sides.
      distractors: const ['10', '20', '50'],
      diagram: grid(total: asking),
    ),
    if (fullRows > 0)
      WalkthroughStep(
        prompt: fullRows == 1
            ? 'How many squares are in the full row?'
            : 'How many squares are in the $fullRows full rows?',
        answer: '$tens',
        distractors: _percentStepChoices(tens, [
          fullRows,
          tens + 10,
          tens - 10,
          100 - tens,
        ]),
        diagram: grid(rows: asking),
      ),
    if (rest > 0)
      WalkthroughStep(
        prompt: fullRows == 0
            ? 'How many squares are shaded?'
            : 'How many squares are shaded in the next row?',
        answer: '$rest',
        entry: StepEntry.keypad,
        diagram: grid(rows: worked, last: asking),
      ),
    WalkthroughStep(
      prompt: fullRows > 0 && rest > 0
          ? 'Percent means out of 100. You counted $tens and $rest more. '
                'What percent is that?'
          : 'Percent means out of 100. What percent is $n out of 100?',
      answer: correct,
      distractors: _percentStepChoices(n, [
        100 - n, // the unshaded part
        if (fullRows > 0) fullRows, // out of 10
        if (rest > 0 && fullRows > 0) rest,
        n + 10,
        n - 10,
        n * 10,
      ]),
      diagram: grid(rows: worked, last: worked),
    ),
  ];

  return GeneratedQuestion(
    conceptId: 'percent_intro',
    prompt: 'What percent is shaded?',
    diagram: PercentGridSpec(shadedCount: n),
    correctAnswer: correct,
    distractors: _wholeDistractors(n, candidates, rand),
    explanation: [
      'The grid has 100 squares.',
      '$n of them are shaded.',
      '"Percent" means "out of 100" — so $n out of 100 is $n%.',
    ],
    steps: steps,
  );
}

/// Up to three wrong choices for a `percent_intro` step: the [slips] that
/// are positive, not the [answer] and not repeats.
List<String> _percentStepChoices(int answer, List<int> slips) {
  final out = <int>[];
  for (final s in slips) {
    if (s > 0 && s != answer && !out.contains(s)) out.add(s);
  }
  return [for (final s in out.take(3)) '$s'];
}

// ─────────────────────────────────────────────────────────────────────────
// percent_of_quantity (Grade 6)
// ─────────────────────────────────────────────────────────────────────────

/// A line of working an earlier step settled.
WorkLine _done(String text) => WorkLine(text, mark: DiagramMark.worked);

/// The work board while a step asks about [ask]; a word problem's [story]
/// stays on top with [lit] highlighted.
WorkBoardSpec _board(
  List<WorkLine> lines,
  String ask, {
  String? story,
  List<String> lit = const [],
}) => WorkBoardSpec(
  story: story,
  storyHighlights: lit,
  lines: [
    ...lines,
    WorkLine(ask, mark: DiagramMark.asking),
  ],
);

/// Up to three fractions that differ in value from [top]/[bottom], the
/// [slips] first. Does not draw from a `Random`.
List<String> _otherFractions(int top, int bottom, List<(int, int)> slips) {
  final out = <String>[];
  for (final (n, d) in [
    ...slips,
    (top, bottom * 2),
    for (var k = 1; k <= 4; k++) (top, bottom + k),
  ]) {
    if (out.length == 3) break;
    if (d == 0 || n * bottom == d * top || out.contains('$n/$d')) continue;
    out.add('$n/$d');
  }
  return out;
}

/// Walk-through for "[rate]% of [quantity]", shared by the percent
/// generators. A whole number of hundreds is taken [rate] at a time;
/// anything else goes through the fraction: one part, then the parts.
/// [ask] names what the last step finds. Also returns the lines the steps
/// leave on the board, for a generator that carries on from there.
({List<WalkthroughStep> steps, List<WorkLine> lines}) _percentOfSteps({
  required int rate,
  required int quantity,
  required String ask,
  List<WorkLine> given = const [],
  String? story,
}) {
  WorkBoardSpec board(List<WorkLine> lines, String line, String lit) => _board(
    [...given, ...lines],
    line,
    story: story,
    lit: [if (story != null) lit],
  );
  final result = rate * quantity ~/ 100;
  final percentLit = '$rate%';
  final quantityLit = '$quantity coins';

  if (quantity == 100) {
    return (
      steps: [
        WalkthroughStep(
          prompt: '$rate% means $rate out of every how many?',
          answer: '100',
          distractors: stepDistractors([10, 1000, rate], answer: 100),
          diagram: board(const [], '$rate% = $rate out of ?', percentLit),
        ),
        WalkthroughStep(
          prompt: 'Here the whole is exactly 100. $ask',
          answer: '$result',
          distractors: stepDistractors([
            100 - rate,
            100 + rate,
            100,
          ], answer: result),
          diagram: board(
            [_done('$rate% = $rate out of 100')],
            '$rate% of 100 = ?',
            quantityLit,
          ),
        ),
      ],
      lines: [...given, _done('$rate% of 100 = $result')],
    );
  }

  if (quantity % 100 == 0) {
    final hundreds = quantity ~/ 100;
    final split = _done('$quantity = $hundreds hundreds');
    return (
      steps: [
        WalkthroughStep(
          prompt: 'How many hundreds are in $quantity?',
          answer: '$hundreds',
          distractors: stepDistractors([
            quantity ~/ 10,
            hundreds + 1,
            hundreds - 1,
          ], answer: hundreds),
          diagram: board(const [], '$quantity = ? hundreds', quantityLit),
        ),
        WalkthroughStep(
          prompt: '$rate% is $rate for each hundred. $ask',
          answer: '$result',
          distractors: stepDistractors([
            rate,
            rate + hundreds,
            rate * (hundreds + 1),
          ], answer: result),
          diagram: board([split], '$hundreds × $rate = ?', percentLit),
        ),
      ],
      lines: [...given, split, _done('$hundreds × $rate = $result')],
    );
  }

  final top = rate ~/ _gcd(rate, 100);
  final bottom = 100 ~/ _gcd(rate, 100);
  final part = quantity ~/ bottom;
  final asFraction = _done('$rate% = $top/$bottom');
  final onePart = _done('$quantity ÷ $bottom = $part');
  return (
    steps: [
      WalkthroughStep(
        prompt:
            '$rate% is $rate out of 100. What fraction is that, simplified?',
        answer: '$top/$bottom',
        distractors: _otherFractions(top, bottom, [
          (1, rate),
          (top, bottom * 10),
          (bottom - top, bottom),
        ]),
        entry: StepEntry.choices,
        answerFormat: AnswerFormat.fraction,
        diagram: board(const [], '$rate% = ?', percentLit),
      ),
      WalkthroughStep(
        prompt: top == 1
            ? '$rate% is 1 of $bottom equal parts of $quantity. $ask'
            : 'Split $quantity into $bottom equal parts. How big is one part?',
        answer: '$part',
        distractors: stepDistractors([
          quantity - bottom,
          bottom,
          part + 1,
        ], answer: part),
        diagram: board([asFraction], '$quantity ÷ $bottom = ?', quantityLit),
        practices: quantity <= 100 && bottom <= 10 && part <= 10
            ? 'div_facts_within_100'
            : null,
      ),
      if (top > 1)
        WalkthroughStep(
          prompt: '$rate% is $top of those parts. $ask',
          answer: '$result',
          distractors: stepDistractors([
            part,
            part + top,
            quantity - result,
          ], answer: result),
          diagram: board(
            [asFraction, onePart],
            '$top × $part = ?',
            percentLit,
          ),
          practices: top <= 10 && part <= 10 ? 'mult_facts_within_100' : null,
        ),
    ],
    lines: [
      ...given,
      asFraction,
      onePart,
      if (top > 1) _done('$top × $part = $result'),
    ],
  );
}

/// "What is P% of Q?" — picks P, Q so the answer is a whole number.
///
/// To guarantee an integer result, parameters are drawn from two
/// templates with equal probability:
///   * P ∈ {10, 20, 25, 30, 40, 50, 60, 70, 75, 80, 90} with Q a
///     multiple of (100 ÷ gcd(P, 100)). E.g. P=25 → Q ∈ {4, 8, 12, …}.
///   * P ∈ {1..99} with Q a multiple of 100 (P% of 100k = k·P).
GeneratedQuestion percentOfQuantity(Random rand) {
  final useFriendlyPercent = rand.nextBool();
  final int percent;
  final int quantity;
  if (useFriendlyPercent) {
    const friendly = <int>[10, 20, 25, 30, 40, 50, 60, 70, 75, 80, 90];
    percent = friendly[rand.nextInt(friendly.length)];
    // Quantity must be a multiple of 100 / gcd(percent, 100) for an
    // integer result.
    final step = 100 ~/ _gcd(percent, 100);
    // Pick a multiple in [step, step·12] so the answer stays small-ish.
    final units = rand.nextInt(12) + 1; // 1..12
    quantity = step * units;
  } else {
    percent = rand.nextInt(99) + 1; // 1..99
    // Quantity = 100·k for k ∈ [1, 10]. Answer = percent · k.
    final k = rand.nextInt(10) + 1;
    quantity = 100 * k;
  }
  final answer = (percent * quantity) ~/ 100;
  final correct = '$answer';

  // Misconception distractors:
  //   - dropped the % entirely (used percent as a multiplier).
  //   - applied the percent twice / forgot to divide by 100.
  //   - swapped percent and quantity in the division.
  final candidates = <String>[
    '${percent * quantity}',
    '${quantity ~/ percent.clamp(1, 100)}',
    '${quantity - answer}', // "the rest"
  ];

  final walk = _percentOfSteps(
    rate: percent,
    quantity: quantity,
    ask: 'How much is that?',
    given: [WorkLine('$percent% of $quantity')],
  );

  return GeneratedQuestion(
    conceptId: 'percent_of_quantity',
    prompt: 'What is $percent% of $quantity?',
    correctAnswer: correct,
    distractors: _wholeDistractors(answer, candidates, rand),
    steps: walk.steps,
    explanation: [
      '$percent% means $percent/100.',
      '$percent% of $quantity = $percent ÷ 100 × $quantity.',
      '= $correct.',
    ],
  );
}

// ─────────────────────────────────────────────────────────────────────────
// find_whole_from_part_percent (Grade 6)
// ─────────────────────────────────────────────────────────────────────────

/// "P% of what number is X?" — inverse of [percentOfQuantity]. Generated
/// by drawing the same friendly parameter sets, computing the part, and
/// then asking for the whole.
GeneratedQuestion findWholeFromPartPercent(Random rand) {
  final useFriendlyPercent = rand.nextBool();
  final int percent;
  final int whole;
  if (useFriendlyPercent) {
    const friendly = <int>[10, 20, 25, 40, 50, 60, 75, 80];
    percent = friendly[rand.nextInt(friendly.length)];
    final step = 100 ~/ _gcd(percent, 100);
    final units = rand.nextInt(10) + 1;
    whole = step * units;
  } else {
    percent = rand.nextInt(99) + 1;
    final k = rand.nextInt(8) + 1;
    whole = 100 * k;
  }
  final part = (percent * whole) ~/ 100;
  final correct = '$whole';

  // Misconception distractors:
  //   - took the part as the whole.
  //   - inverted percent (e.g. "100 / percent · part").
  //   - just multiplied percent × part, forgetting the percent meaning.
  final candidates = <String>[
    '$part',
    '${part * percent}',
    '${part + percent}',
  ];

  // Walk-through. Friendly percents go through the fraction (find one
  // part, then all of them); the others count groups of `percent`, each of
  // which came from 100.
  final problem = WorkLine('$part is $percent% of ?');
  final List<WalkthroughStep> steps;
  if (useFriendlyPercent) {
    final top = percent ~/ _gcd(percent, 100);
    final bottom = 100 ~/ _gcd(percent, 100);
    final one = part ~/ top;
    final asFraction = _done('$percent% = $top/$bottom');
    steps = [
      WalkthroughStep(
        prompt:
            '$percent% is $percent out of 100. What fraction is that, '
            'simplified?',
        answer: '$top/$bottom',
        distractors: _otherFractions(top, bottom, [
          (1, percent),
          (top, bottom * 10),
          (bottom - top, bottom),
        ]),
        entry: StepEntry.choices,
        answerFormat: AnswerFormat.fraction,
        diagram: _board([problem], '$percent% = ?'),
      ),
      if (top > 1)
        WalkthroughStep(
          prompt:
              '$part is $top of the $bottom equal parts. How big is one part?',
          answer: '$one',
          distractors: stepDistractors([
            part * top,
            part - top,
            one + 1,
          ], answer: one),
          diagram: _board([problem, asFraction], '$part ÷ $top = ?'),
        ),
      WalkthroughStep(
        prompt: top == 1
            ? '$part is 1 of $bottom equal parts. How big is the whole?'
            : 'The whole is all $bottom parts. How big is the whole?',
        answer: correct,
        distractors: stepDistractors([
          one + bottom,
          part * bottom,
          one * (bottom - 1),
        ], answer: whole),
        diagram: _board([
          problem,
          asFraction,
          if (top > 1) _done('$part ÷ $top = $one'),
        ], '$bottom × $one = ?'),
      ),
    ];
  } else {
    final groups = part ~/ percent;
    steps = [
      WalkthroughStep(
        prompt:
            '$percent% means $percent out of every 100. How many groups of '
            '$percent are in $part?',
        answer: '$groups',
        distractors: stepDistractors([
          part - percent,
          groups + 1,
          groups * 10,
        ], answer: groups),
        diagram: _board([problem], '$part ÷ $percent = ?'),
      ),
      WalkthroughStep(
        prompt:
            'Each group of $percent came from 100. So how big is the '
            'whole?',
        answer: correct,
        distractors: stepDistractors([part, 100 + part, 100], answer: whole),
        diagram: _board([
          problem,
          _done('$part ÷ $percent = $groups'),
        ], '$groups × 100 = ?'),
      ),
    ];
  }

  return GeneratedQuestion(
    conceptId: 'find_whole_from_part_percent',
    prompt: '$part is $percent% of what number?',
    correctAnswer: correct,
    distractors: _wholeDistractors(whole, candidates, rand),
    steps: steps,
    explanation: [
      '"$part is $percent% of W" means $part = $percent/100 × W.',
      'So W = $part × 100 ÷ $percent.',
      '= $correct.',
    ],
  );
}

// ─────────────────────────────────────────────────────────────────────────
// percent_change (Grade 7)
// ─────────────────────────────────────────────────────────────────────────

/// "Increased from O to N. What's the percent increase?" — or the
/// decrease variant. Picks parameters so the percent is a clean whole
/// number in [5, 90], avoiding ±100% so the kid never sees a degenerate
/// "all gone" or "doubled" case.
GeneratedQuestion percentChange(Random rand) {
  final isIncrease = rand.nextBool();
  // Friendly percent magnitudes that produce clean integer values
  // against the friendly original magnitudes below.
  const friendlyPercents = <int>[10, 20, 25, 30, 40, 50, 60, 75, 80];
  final percent = friendlyPercents[rand.nextInt(friendlyPercents.length)];
  // Step makes percent × original divisible by 100.
  final step = 100 ~/ _gcd(percent, 100);
  final units = rand.nextInt(8) + 2; // 2..9
  final original = step * units;
  final delta = original * percent ~/ 100;
  final updated = isIncrease ? original + delta : original - delta;
  final correct = '$percent';

  final word = isIncrease ? 'increase' : 'decrease';
  final candidates = <String>[
    // Misconception: reported the raw change magnitude, not the percent.
    '$delta',
    // Misconception: used updated instead of original as the base.
    '${(delta * 100) ~/ (updated == 0 ? 1 : updated)}',
    // Off-by-power-of-10.
    '${percent * 10}',
  ];

  // Walk-through: the change, the change as a fraction of the start, then
  // that fraction of 100.
  final story = isIncrease
      ? 'A value goes from $original to $updated. What percent increase?'
      : 'A value goes from $original to $updated. What percent decrease?';
  final common = _gcd(delta, original);
  final top = delta ~/ common;
  final bottom = original ~/ common;
  final hundredPart = 100 ~/ bottom;
  final changed = _done('change = $delta');
  final overStart = _done('change ÷ start = $delta/$original');
  final simplified = _done('$delta/$original = $top/$bottom');
  // The change itself is the top of the fraction by now; leaving its line
  // out keeps the board readable above the number pad.
  final fractionLines = [overStart, if (common > 1) simplified];
  final steps = [
    WalkthroughStep(
      prompt: 'How much did the value go ${isIncrease ? 'up' : 'down'}?',
      answer: '$delta',
      distractors: stepDistractors([
        original + updated,
        updated,
        delta + 10,
      ], answer: delta),
      diagram: _board(
        const [],
        'change = ?',
        story: story,
        lit: ['$original', '$updated'],
      ),
      practices: original <= 100 && updated <= 100 ? 'sub_within_100' : null,
    ),
    WalkthroughStep(
      prompt: 'The change is what fraction of the start, $original?',
      answer: '$delta/$original',
      distractors: _otherFractions(delta, original, [
        (delta, updated),
        (updated, original),
        (original, delta),
      ]),
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.fraction,
      diagram: _board(
        [changed],
        'change ÷ start = ?',
        story: story,
        lit: ['$original'],
      ),
    ),
    if (common > 1)
      WalkthroughStep(
        prompt: 'Now simplify $delta/$original as far as you can.',
        answer: '$top/$bottom',
        distractors: _otherFractions(top, bottom, [
          (top, bottom + top),
          (bottom, top),
          (top + 1, bottom),
        ]),
        entry: StepEntry.choices,
        answerFormat: AnswerFormat.fraction,
        diagram: _board(
          [changed, overStart],
          '$delta/$original = ?',
          story: story,
        ),
      ),
    WalkthroughStep(
      prompt: top == 1
          ? 'The start is 100%. The change is 1 of $bottom equal parts. '
                'What percent is that?'
          : 'The start is 100%. Split it into $bottom equal parts. How big '
                'is one?',
      answer: '$hundredPart',
      distractors: stepDistractors([
        bottom,
        100 - bottom,
        hundredPart + 5,
      ], answer: hundredPart),
      diagram: _board(fractionLines, '100 ÷ $bottom = ?', story: story),
    ),
    if (top > 1)
      WalkthroughStep(
        prompt: 'The change is $top of those parts. What percent is that?',
        answer: correct,
        distractors: stepDistractors([
          hundredPart,
          delta,
          100 - percent,
        ], answer: percent),
        diagram: _board(
          [...fractionLines, _done('100 ÷ $bottom = $hundredPart')],
          '$top × $hundredPart = ?',
          story: story,
        ),
      ),
  ];

  return GeneratedQuestion(
    conceptId: 'percent_change',
    prompt: story,
    correctAnswer: correct,
    distractors: _wholeDistractors(percent, candidates, rand),
    steps: steps,
    explanation: [
      'Change = |$updated − $original| = $delta.',
      'Percent $word = change ÷ original × 100.',
      '$delta ÷ $original × 100 = $percent%.',
    ],
  );
}

/// "1 coin" / "12 coins" — small percents of small prices can land on 1.
String _coins(int n) => n == 1 ? '1 coin' : '$n coins';

// ─────────────────────────────────────────────────────────────────────────
// simple_interest (Grade 7)
// ─────────────────────────────────────────────────────────────────────────

/// "P coins at R% per year for T years. How much interest?"
/// I = P × R × T / 100. Parameters chosen so I is always a whole number
/// of coins.
GeneratedQuestion simpleInterest(Random rand) {
  // Friendly rates (small whole percents).
  const rates = <int>[2, 3, 4, 5, 6, 8, 10];
  final rate = rates[rand.nextInt(rates.length)];
  // Term in years 1..5.
  final years = rand.nextInt(5) + 1;
  // Principal must make rate × years × principal divisible by 100.
  // Easiest: principal is a multiple of 100.
  final principal = 100 * (rand.nextInt(20) + 1); // 100..2000 in 100s
  final interest = principal * rate * years ~/ 100;
  final correct = '$interest';

  final candidates = <String>[
    // Misconception: forgot to multiply by time.
    '${principal * rate ~/ 100}',
    // Misconception: added rate + years instead of multiplying.
    '${principal * (rate + years) ~/ 100}',
    // Off by ÷100.
    '${principal * rate * years}',
  ];

  // Walk-through: one year's interest, then that many years of it.
  final story =
      '$principal coins earn $rate% simple interest per year for $years '
      'year${years == 1 ? "" : "s"}. How much interest? (in coins)';
  final oneYear = _percentOfSteps(
    rate: rate,
    quantity: principal,
    ask: 'How much interest in one year?',
    story: story,
  );
  final yearly = principal * rate ~/ 100;
  final steps = [
    ...oneYear.steps,
    if (years > 1)
      WalkthroughStep(
        prompt:
            'Simple interest is the same every year. How much after $years '
            'years?',
        answer: correct,
        distractors: stepDistractors([
          yearly,
          yearly + years,
          yearly * (years - 1),
        ], answer: interest),
        diagram: _board(
          oneYear.lines,
          '$years × $yearly = ?',
          story: story,
          lit: ['$years years'],
        ),
      ),
  ];

  return GeneratedQuestion(
    conceptId: 'simple_interest',
    prompt: story,
    correctAnswer: correct,
    distractors: _wholeDistractors(interest, candidates, rand),
    steps: steps,
    explanation: [
      'Simple interest = principal × rate × time ÷ 100.',
      '$principal × $rate × $years ÷ 100 = $correct coins.',
    ],
  );
}

// ─────────────────────────────────────────────────────────────────────────
// commission (Grade 7)
// ─────────────────────────────────────────────────────────────────────────

/// "A salesperson earns R% commission on a sale of S coins. Commission = ?"
/// Reuses the percent-of-quantity arithmetic shape.
GeneratedQuestion commission(Random rand) {
  const rates = <int>[2, 3, 4, 5, 6, 8, 10, 12, 15, 20];
  final rate = rates[rand.nextInt(rates.length)];
  // Sale must make rate × sale divisible by 100.
  final step = 100 ~/ _gcd(rate, 100);
  final units = rand.nextInt(10) + 1; // 1..10
  final sale = step * units;
  final earned = sale * rate ~/ 100;
  final correct = '$earned';

  final candidates = <String>[
    // Misconception: full sale (forgot to take a percent).
    '$sale',
    // Misconception: forgot the ÷100 step.
    '${sale * rate}',
    // Misconception: subtracted rate from sale.
    '${sale - rate}',
  ];

  final story =
      'A salesperson earns $rate% commission on a sale of $sale coins. '
      'How much commission? (in coins)';
  final walk = _percentOfSteps(
    rate: rate,
    quantity: sale,
    ask: 'How many coins is the commission?',
    story: story,
  );

  return GeneratedQuestion(
    conceptId: 'commission',
    prompt: story,
    correctAnswer: correct,
    distractors: _wholeDistractors(earned, candidates, rand),
    steps: walk.steps,
    explanation: [
      'Commission = sale × rate ÷ 100.',
      '$sale × $rate ÷ 100 = ${_coins(earned)}.',
    ],
  );
}

// ─────────────────────────────────────────────────────────────────────────
// markup_markdown (Grade 7)
// ─────────────────────────────────────────────────────────────────────────

/// Either "marked UP by R% from P → new price?" or "marked DOWN".
/// Currently tagged `dataset` in curriculum.md but implemented
/// algorithmically per the design principle 4 precedent (mult_compare_word).
GeneratedQuestion markupMarkdown(Random rand) {
  final isUp = rand.nextBool();
  const rates = <int>[10, 15, 20, 25, 30, 40, 50];
  final rate = rates[rand.nextInt(rates.length)];
  final step = 100 ~/ _gcd(rate, 100);
  final units = rand.nextInt(8) + 2; // 2..9
  final original = step * units;
  final delta = original * rate ~/ 100;
  final updated = isUp ? original + delta : original - delta;
  final correct = '$updated';

  final candidates = <String>[
    // Misconception: just the change amount.
    '$delta',
    // Misconception: wrong direction.
    '${isUp ? original - delta : original + delta}',
    // Misconception: original price.
    '$original',
  ];

  final prompt = isUp
      ? 'A store buys an item for $original coins and marks it up $rate%. '
            'What is the new price? (in coins)'
      : 'An item costs $original coins. After a $rate% markdown, what is '
            'the sale price? (in coins)';

  final change = isUp ? 'Markup' : 'Markdown';

  // Walk-through: how big the change is, which way it goes, the new price.
  final walk = _percentOfSteps(
    rate: rate,
    quantity: original,
    ask: 'How many coins is the ${change.toLowerCase()}?',
    story: prompt,
  );
  final sum = '$original ${isUp ? "+" : "−"} $delta';
  final steps = [
    ...walk.steps,
    WalkthroughStep(
      prompt:
          'The price goes ${isUp ? "up" : "down"}. How do you find the new '
          'price?',
      answer: sum,
      distractors: [
        '$original ${isUp ? "−" : "+"} $delta',
        // Worked with the rate as if it were coins.
        if (rate != delta && rate != original)
          '$original ${isUp ? "+" : "−"} $rate'
        else
          '$original × $delta',
      ],
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: _board(
        walk.lines,
        'new price = ?',
        story: prompt,
        lit: [if (isUp) 'marks it up' else 'markdown'],
      ),
    ),
    WalkthroughStep(
      prompt:
          '$delta coins ${isUp ? "more" : "less"} than $original. What is '
          'the new price?',
      answer: correct,
      distractors: stepDistractors([
        delta,
        if (isUp) original - delta else original + delta,
        original,
      ], answer: updated),
      diagram: _board(walk.lines, '$sum = ?', story: prompt),
      practices: original <= 100 && updated <= 100
          ? (isUp ? 'add_within_100' : 'sub_within_100')
          : null,
    ),
  ];
  return GeneratedQuestion(
    conceptId: 'markup_markdown',
    prompt: prompt,
    correctAnswer: correct,
    distractors: _wholeDistractors(updated, candidates, rand),
    steps: steps,
    explanation: [
      '$change = $original × $rate ÷ 100 = $delta coins.',
      'New = $original ${isUp ? "+" : "−"} $delta = $correct coins.',
    ],
  );
}

// ─────────────────────────────────────────────────────────────────────────
// sales_tax_tip (Grade 7)
// ─────────────────────────────────────────────────────────────────────────

/// "A price is B coins; a tax or service charge of R% is added. How much
/// extra?" Asks just for the added amount (not the total) so the answer
/// is a clean percent-of-quantity. Tipping is a regional custom, so the
/// second variant is a service charge on a meal rather than a tip.
/// Currently tagged `dataset` in curriculum.md but implemented
/// algorithmically per design-principle-4 precedent.
GeneratedQuestion salesTaxTip(Random rand) {
  final isTip = rand.nextBool(); // true → service charge on a meal
  const tipRates = <int>[10, 12, 15, 20, 25];
  const taxRates = <int>[5, 6, 7, 8, 10];
  final rate = (isTip
      ? tipRates
      : taxRates)[rand.nextInt((isTip ? tipRates : taxRates).length)];
  final step = 100 ~/ _gcd(rate, 100);
  final units = rand.nextInt(10) + 1; // 1..10
  final bill = step * units;
  final extra = bill * rate ~/ 100;
  final correct = '$extra';

  final candidates = <String>[
    // Misconception: gave the total instead of just the extra.
    '${bill + extra}',
    // Misconception: gave the bill instead of the extra.
    '$bill',
    // Misconception: forgot the ÷100 step.
    '${bill * rate}',
  ];

  final prompt = isTip
      ? 'A meal costs $bill coins. A $rate% service charge is added. '
            'How much is the service charge? (in coins)'
      : 'A bike costs $bill coins. A $rate% tax is added. How much is '
            'the tax? (in coins)';

  final walk = _percentOfSteps(
    rate: rate,
    quantity: bill,
    ask: 'How many coins is the ${isTip ? "service charge" : "tax"}?',
    story: prompt,
  );

  return GeneratedQuestion(
    conceptId: 'sales_tax_tip',
    prompt: prompt,
    correctAnswer: correct,
    distractors: _wholeDistractors(extra, candidates, rand),
    steps: walk.steps,
    explanation: [
      '${isTip ? "Service charge" : "Tax"} = price × rate ÷ 100.',
      '$bill × $rate ÷ 100 = ${_coins(extra)}.',
    ],
  );
}

// ─────────────────────────────────────────────────────────────────────────
// convert_fraction_decimal_percent (Grade 6)
// ─────────────────────────────────────────────────────────────────────────

/// "Write X as Y" where X is one of {fraction, decimal, percent} and Y
/// is a different form. Six variants, equally likely. Base values are
/// drawn from a curated set with clean three-way equivalents (multiples
/// of 5% with neat fraction reductions).
GeneratedQuestion convertFractionDecimalPercent(Random rand) {
  // Pick percent ∈ multiples of 5 in [5, 95] excluding 50 (too trivial)
  // and 100 (degenerate).
  const percents = <int>[
    5,
    10,
    15,
    20,
    25,
    30,
    35,
    40,
    45,
    55,
    60,
    65,
    70,
    75,
    80,
    85,
    90,
    95,
  ];
  final percent = percents[rand.nextInt(percents.length)];
  // Derive the three representations.
  final decimal = Decimal(percent, 2); // e.g. 25 → 0.25
  final fraction = Fraction(percent, 100).reduce(); // e.g. 25/100 → 1/4
  final percentStr = '$percent';
  final decimalStr = decimal.toCanonical();
  final fractionStr = fraction.toCanonical();

  // Pick a (from, to) pair from the 6 variants. `from` is the form
  // shown in the prompt; `to` is the form the answer must be in.
  const variants = <(_Form, _Form)>[
    (_Form.fraction, _Form.decimal),
    (_Form.fraction, _Form.percent),
    (_Form.decimal, _Form.fraction),
    (_Form.decimal, _Form.percent),
    (_Form.percent, _Form.fraction),
    (_Form.percent, _Form.decimal),
  ];
  final variant = variants[rand.nextInt(variants.length)];
  final from = variant.$1;
  final to = variant.$2;

  String shown;
  switch (from) {
    case _Form.fraction:
      shown = fractionStr;
    case _Form.decimal:
      shown = decimalStr;
    case _Form.percent:
      shown = '$percentStr%';
  }
  String targetWord;
  String correct;
  AnswerFormat answerFormat;
  AnswerShape answerShape;
  switch (to) {
    case _Form.fraction:
      targetWord = 'a fraction in lowest terms';
      correct = fractionStr;
      answerFormat = AnswerFormat.fraction;
      // Exact-string because the lesson IS "in lowest terms".
      answerShape = AnswerShape.exactString;
    case _Form.decimal:
      targetWord = 'a decimal';
      correct = decimalStr;
      answerFormat = AnswerFormat.decimal;
      answerShape = AnswerShape.any;
    case _Form.percent:
      targetWord = 'a percent';
      correct = percentStr;
      answerFormat = AnswerFormat.integer;
      answerShape = AnswerShape.any;
  }

  // Distractors: pick one of the other-form representations (a classic
  // confusion: writing the percent number when asked for the decimal,
  // etc.), plus off-by-power-of-10 perturbations.
  final misconceptions = <String>[
    if (to != _Form.percent) percentStr, // wrote the percent number
    if (to != _Form.decimal) decimalStr, // wrote the decimal
    if (to != _Form.fraction) fractionStr, // wrote the fraction
  ];
  final distractors = <String>[];
  final seen = <String>{correct};
  for (final m in misconceptions) {
    if (distractors.length >= 3) break;
    if (seen.add(m)) distractors.add(m);
  }
  // Filler perturbations.
  for (var i = 1; distractors.length < 3 && i < 20; i++) {
    final v = '${percent + i * 5}';
    if (seen.add(v)) distractors.add(v);
    if (distractors.length >= 3) break;
    final v2 = '${(percent - i * 5).clamp(1, 99)}';
    if (seen.add(v2)) distractors.add(v2);
  }

  final steps = _convertSteps(
    from: from,
    to: to,
    percent: percent,
    fraction: fraction,
    shown: shown,
  );

  return GeneratedQuestion(
    conceptId: 'convert_fraction_decimal_percent',
    // The % stands in the question, so the answer is a bare number: 0.7 is
    // not 70, and the pad has no % key. The no-break space makes the voice
    // say "what percent".
    prompt: to == _Form.percent
        ? '$shown = ?\u00A0%'
        : 'Write $shown as $targetWord.',
    correctAnswer: correct,
    distractors: distractors.take(3).toList(),
    steps: steps,
    explanation: [
      'Three forms: $fractionStr = $decimalStr = $percentStr%.',
      'Answer: $correct${to == _Form.percent ? '%' : ''}.',
    ],
    answerFormat: answerFormat,
    answerShape: answerShape,
  );
}

enum _Form { fraction, decimal, percent }

/// Walk-through for the six conversions, each by way of hundredths.
List<WalkthroughStep> _convertSteps({
  required _Form from,
  required _Form to,
  required int percent,
  required Fraction fraction,
  required String shown,
}) {
  final top = fraction.numerator;
  final bottom = fraction.denominator;
  // What takes the lowest-terms bottom to 100, and back again.
  final times = 100 ~/ bottom;
  final decimalStr = Decimal(percent, 2).toCanonical();
  final target = switch (to) {
    _Form.fraction => 'a fraction',
    _Form.decimal => 'a decimal',
    _Form.percent => 'a percent',
  };
  final problem = WorkLine('$shown as $target');
  WorkBoardSpec board(List<WorkLine> done, String ask) =>
      _board([problem, ...done], ask);

  WalkthroughStep toDecimal(List<WorkLine> done) => WalkthroughStep(
    prompt: 'Write $percent hundredths as a decimal.',
    answer: decimalStr,
    distractors: [
      Decimal(percent, 1).toCanonical(),
      '$percent',
      Decimal(percent, 3).toCanonical(),
    ],
    answerFormat: AnswerFormat.decimal,
    diagram: board(done, '$percent/100 = ?'),
  );

  WalkthroughStep hundredths() => WalkthroughStep(
    prompt: 'How many hundredths is $shown?',
    answer: '$percent',
    distractors: stepDistractors([
      if (percent % 10 == 0) percent ~/ 10 else percent * 10,
      100 - percent,
      percent + 10,
    ], answer: percent),
    diagram: board(const [], '$shown = ?/100'),
  );

  WalkthroughStep outOf() => WalkthroughStep(
    prompt: '$percent% means $percent out of how many?',
    answer: '100',
    distractors: const ['10', '1000'],
    diagram: board(const [], '$percent% = $percent/?'),
  );

  /// [first] has just settled that the value is `percent/100`.
  List<WalkthroughStep> reduce(WalkthroughStep first, String settled) {
    final over = _done(settled);
    final by = _done('divide both by $times');
    return [
      first,
      WalkthroughStep(
        prompt: 'What is the biggest number that divides $percent and 100?',
        answer: '$times',
        // A number that divides both but is not the biggest, then one
        // that divides only the 100.
        distractors: stepDistractors([
          for (final d in const [10, 5, 2, 4])
            if (times % d == 0) d,
          ...const [10, 20, 25, 4],
        ], answer: times),
        diagram: board([over], 'divide both by ?'),
      ),
      WalkthroughStep(
        prompt: 'Divide the top, $percent, by $times.',
        answer: '$top',
        entry: StepEntry.inPlace,
        slot: FractionSlot.numerator,
        diagram: board([over, by], '$percent ÷ $times = ?'),
      ),
      WalkthroughStep(
        prompt: 'Now divide the bottom, 100, by $times.',
        answer: '$bottom',
        entry: StepEntry.inPlace,
        slot: FractionSlot.denominator,
        diagram: board([
          over,
          _done('$percent ÷ $times = $top'),
        ], '100 ÷ $times = ?'),
      ),
    ];
  }

  if (from == _Form.fraction) {
    final scale = _done('$bottom × $times = 100');
    final hundred = WalkthroughStep(
      prompt: 'What do you multiply the bottom, $bottom, by to get 100?',
      answer: '$times',
      distractors: stepDistractors([
        100 - bottom,
        bottom,
        times * 10,
      ], answer: times),
      diagram: board(const [], '$bottom × ? = 100'),
    );
    final scaled = WalkthroughStep(
      prompt: to == _Form.percent
          ? 'Do the same to the top. How many out of 100, as a percent?'
          : 'Do the same to the top. How many hundredths is that?',
      answer: '$percent',
      distractors: stepDistractors([
        top,
        top + times,
        percent + times,
      ], answer: percent),
      diagram: board([scale], '$top × $times = ?'),
    );
    return [
      hundred,
      scaled,
      if (to == _Form.decimal)
        toDecimal([scale, _done('$shown = $percent/100')]),
    ];
  }

  if (from == _Form.decimal) {
    if (to == _Form.fraction) {
      return reduce(hundredths(), '$shown = $percent/100');
    }
    return [
      hundredths(),
      WalkthroughStep(
        prompt: 'Percent means out of 100. What percent is $shown?',
        answer: '$percent',
        distractors: stepDistractors([
          if (percent % 10 == 0) percent ~/ 10 else percent * 10,
          100 - percent,
          percent + 5,
        ], answer: percent),
        diagram: board([_done('$shown = $percent/100')], '$shown = ?%'),
      ),
    ];
  }

  if (to == _Form.fraction) return reduce(outOf(), '$shown = $percent/100');
  return [
    outOf(),
    toDecimal([_done('$shown = $percent/100')]),
  ];
}

// ─────────────────────────────────────────────────────────────────────────

int _gcd(int a, int b) {
  var x = a.abs();
  var y = b.abs();
  while (y != 0) {
    final t = y;
    y = x % y;
    x = t;
  }
  return x;
}
