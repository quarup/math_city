import 'dart:math';

import 'package:math_city/domain/questions/diagram_spec.dart';
import 'package:math_city/domain/questions/distractors.dart';
import 'package:math_city/domain/questions/generated_question.dart';

/// Ratio + proportion generators (Grades 6–7).
///
/// Notation conventions:
///   * `a:b` is the canonical ratio shape. The on-screen keypad surfaces
///     `:` automatically (it's derived from the canonical answer).
///   * For "Mia has N items" word problems, names are drawn from a small
///     curated pool to keep questions varied without going wild.

const _names = <String>[
  'Mia',
  'Leo',
  'Aria',
  'Noah',
  'Lila',
  'Kai',
  'Maya',
  'Theo',
  'Zoe',
  'Eli',
  'Ivy',
  'Owen',
];

const _itemPairs = <(String, String)>[
  ('apples', 'oranges'),
  ('cats', 'dogs'),
  ('red balloons', 'blue balloons'),
  ('books', 'magazines'),
  ('pens', 'pencils'),
  ('bricks', 'tiles'),
  ('roses', 'tulips'),
];

// ─────────────────────────────────────────────────────────────────────────
// Shared helpers
// ─────────────────────────────────────────────────────────────────────────

/// Returns three distinct whole-number-string distractors that differ
/// from [correct]. Seeds with [candidates], then walks outward.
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

/// String-distractor variant for ratio "a:b" answers.
List<String> _ratioStringDistractors(
  String correct,
  List<String> candidates,
) {
  final out = <String>[];
  final seen = <String>{correct};
  for (final c in candidates) {
    if (out.length >= 3) break;
    if (seen.add(c)) out.add(c);
  }
  return out.take(3).toList();
}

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

// ─────────────────────────────────────────────────────────────────────────
// ratio_intro (Grade 6)
// ─────────────────────────────────────────────────────────────────────────

/// "Mia has 3 apples and 5 oranges. What is the ratio of apples to
/// oranges?" → "3:5". Operands in [1, 9]; the answer is left
/// un-reduced because the lesson is "read off the count", not "simplify".
GeneratedQuestion ratioIntro(Random rand) {
  final name = _names[rand.nextInt(_names.length)];
  final pair = _itemPairs[rand.nextInt(_itemPairs.length)];
  int a;
  int b;
  do {
    a = rand.nextInt(8) + 2; // 2..9
    b = rand.nextInt(8) + 2;
  } while (a == b); // skip degenerate 1:1 ratios
  final correct = '$a:$b';

  // Misconception distractors: order swapped; counted only one side;
  // wrote the sum instead of the ratio.
  final distractors = _ratioStringDistractors(correct, <String>[
    '$b:$a', // swapped
    '$a:${a + b}', // ratio of a to total
    '${a + b}:$a', // total to a
    '$b:${a + b}',
  ]);

  // Walk-through: count each bar, then put the counts in the asked order.
  String? note(DiagramMark mark, int count) => switch (mark) {
    DiagramMark.none => null,
    DiagramMark.asking => '?',
    DiagramMark.worked => '$count',
  };
  TapeDiagramSpec tape(DiagramMark top, DiagramMark bottom) => TapeDiagramSpec(
    topUnits: a,
    bottomUnits: b,
    topLabel: pair.$1,
    bottomLabel: pair.$2,
    topMark: top,
    bottomMark: bottom,
    topNote: note(top, a),
    bottomNote: note(bottom, b),
  );
  final steps = [
    WalkthroughStep(
      prompt: 'How many boxes are in the ${pair.$1} bar?',
      answer: '$a',
      entry: StepEntry.keypad,
      diagram: tape(DiagramMark.asking, DiagramMark.none),
    ),
    WalkthroughStep(
      prompt: 'How many boxes are in the ${pair.$2} bar?',
      answer: '$b',
      entry: StepEntry.keypad,
      diagram: tape(DiagramMark.worked, DiagramMark.asking),
    ),
    WalkthroughStep(
      prompt:
          '"${pair.$1} to ${pair.$2}" means ${pair.$1} come first. '
          'What is the ratio?',
      answer: correct,
      // Swapped; compared with the total.
      distractors: ['$b:$a', '$a:${a + b}', '${a + b}:$b'],
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: tape(DiagramMark.worked, DiagramMark.worked),
    ),
  ];

  return GeneratedQuestion(
    conceptId: 'ratio_intro',
    prompt:
        '$name has $a ${pair.$1} and $b ${pair.$2}. '
        'What is the ratio of ${pair.$1} to ${pair.$2}?',
    diagram: TapeDiagramSpec(
      topUnits: a,
      bottomUnits: b,
      topLabel: pair.$1,
      bottomLabel: pair.$2,
    ),
    correctAnswer: correct,
    distractors: distractors,
    explanation: [
      '$a ${pair.$1} compared to $b ${pair.$2}.',
      'Ratio = $a to $b, written $a:$b.',
    ],
    answerFormat: AnswerFormat.string,
    steps: steps,
  );
}

// ─────────────────────────────────────────────────────────────────────────
// ratio_language (Grade 6)
// ─────────────────────────────────────────────────────────────────────────

/// "Which of these is the same as 3:5?" — multiple-choice that
/// teaches the equivalence among `a:b`, `a/b`, and `a to b` notations.
/// Answer is always the `a/b` form (the cross-notation kids tend to
/// miss first).
GeneratedQuestion ratioLanguage(Random rand) {
  int a;
  int b;
  do {
    a = rand.nextInt(8) + 2; // 2..9
    b = rand.nextInt(8) + 2;
  } while (a == b);
  final correct = '$a/$b';

  // Distractors mix correct and incorrect notation variants.
  final distractors = _ratioStringDistractors(correct, <String>[
    '$b/$a', // swapped
    '$a/${a + b}', // part-to-total mistake
    '${a + b}/$b', // total-to-part
    '${a - 1}/$b',
  ]);

  return GeneratedQuestion(
    conceptId: 'ratio_language',
    prompt: 'Which is the same as the ratio $a:$b?',
    correctAnswer: correct,
    distractors: distractors,
    explanation: [
      '$a:$b can also be written as $a to $b, or as the fraction $a/$b.',
      'All three notations mean the same comparison.',
    ],
    answerFormat: AnswerFormat.fraction,
    // exactString because the lesson IS the surface form; we don't want
    // to accept e.g. 6/10 as "equivalent to 3:5" — that's a different
    // lesson (equivalent_ratios).
    answerShape: AnswerShape.exactString,
    // Recognition task: the point is picking a/b out of the rival notations,
    // which needs them on screen. On a keypad the prompt never says fraction
    // form is wanted, and exactString then rejects 6/10 and 0.6 — both of
    // which genuinely are "the same as the ratio 3:5". The distractors are
    // what bound the answer space here.
    multipleChoiceOnly: true,
    steps: _ratioLanguageSteps(a, b, distractors),
  );
}

/// The ratio read out loud, then written as a fraction in the same order.
List<WalkthroughStep> _ratioLanguageSteps(
  int a,
  int b,
  List<String> distractors,
) => [
  WalkthroughStep(
    prompt: 'How do you say this ratio out loud?',
    answer: '$a to $b',
    distractors: ['$b to $a', '$a more than $b'],
    entry: StepEntry.choices,
    answerFormat: AnswerFormat.string,
    diagram: WorkBoardSpec(
      lines: [WorkLine('$a:$b = ?', mark: DiagramMark.asking)],
    ),
  ),
  WalkthroughStep(
    prompt: 'The first number goes on top. Which fraction is $a to $b?',
    answer: '$a/$b',
    distractors: distractors,
    entry: StepEntry.choices,
    answerFormat: AnswerFormat.fraction,
    diagram: WorkBoardSpec(
      lines: [
        WorkLine('$a:$b = $a to $b', mark: DiagramMark.worked),
        WorkLine('$a to $b = ?', mark: DiagramMark.asking),
      ],
    ),
  ),
];

// ─────────────────────────────────────────────────────────────────────────
// equivalent_ratios (Grade 6)
// ─────────────────────────────────────────────────────────────────────────

/// "Complete: 2:3 = ?:12" — given a base ratio and a target denominator,
/// ask for the numerator that makes the ratios equivalent. Multiplier
/// k in [2, 6] keeps numbers manageable.
GeneratedQuestion equivalentRatios(Random rand) {
  // Base ratio a:b in lowest terms (avoid 1:1 and equal values for variety).
  int a;
  int b;
  do {
    a = rand.nextInt(5) + 2; // 2..6
    b = rand.nextInt(5) + 2;
  } while (a == b || _gcd(a, b) != 1);
  final k = rand.nextInt(5) + 2; // 2..6
  final scaledA = a * k;
  final scaledB = b * k;
  // Randomise which side is the blank.
  final blankOnLeft = rand.nextBool();
  final prompt = blankOnLeft
      ? 'Complete: $a:$b = ?:$scaledB'
      : 'Complete: $a:$b = $scaledA:?';
  final answer = blankOnLeft ? scaledA : scaledB;
  final correct = '$answer';

  // Walk-through: find the number from the side that has both terms, then
  // do the same to the other side.
  final known = blankOnLeft ? b : a;
  final grown = blankOnLeft ? scaledB : scaledA;
  final other = blankOnLeft ? a : b;
  final goal = WorkLine(
    blankOnLeft ? '$a:$b = ?:$scaledB' : '$a:$b = $scaledA:?',
  );
  final steps = [
    WalkthroughStep(
      prompt: '$known grew into $grown. How many times as big is that?',
      answer: '$k',
      distractors: stepDistractors([grown - known, k + 1], answer: k),
      practices: 'div_as_unknown_factor',
      diagram: WorkBoardSpec(
        lines: [
          goal,
          WorkLine('$known × ? = $grown', mark: DiagramMark.asking),
        ],
      ),
    ),
    WalkthroughStep(
      prompt: 'Make $other grow the same way. What do you get?',
      answer: '$answer',
      distractors: stepDistractors([
        other + (grown - known),
        other + k,
      ], answer: answer),
      practices: 'mult_facts_within_100',
      diagram: WorkBoardSpec(
        lines: [
          goal,
          WorkLine('$known × $k = $grown', mark: DiagramMark.worked),
          WorkLine('$other × $k = ?', mark: DiagramMark.asking),
        ],
      ),
    ),
  ];

  final candidates = <String>[
    // Misconception: added the multiplier instead of multiplying.
    '${answer + 1}',
    // Misconception: used the other side's scaled value.
    '${blankOnLeft ? scaledB : scaledA}',
    // Misconception: kept the original term (forgot to scale).
    '${blankOnLeft ? a : b}',
  ];

  return GeneratedQuestion(
    conceptId: 'equivalent_ratios',
    prompt: prompt,
    correctAnswer: correct,
    distractors: _wholeDistractors(answer, candidates, rand),
    steps: steps,
    explanation: [
      '$a:$b scaled up by $k gives $scaledA:$scaledB.',
      'Both terms multiply by the same number.',
      'Answer: $correct.',
    ],
  );
}

// ─────────────────────────────────────────────────────────────────────────
// Walk-through helpers for the rate word problems
// ─────────────────────────────────────────────────────────────────────────

/// The first step of a rate word problem: pick the operation, with the
/// numbers it works on lit up in the story.
WalkthroughStep _chooseSumStep({
  required String prompt,
  required String story,
  required List<String> lit,
  required String answer,
  required List<String> others,
}) => WalkthroughStep(
  prompt: prompt,
  answer: answer,
  distractors: others,
  entry: StepEntry.choices,
  answerFormat: AnswerFormat.string,
  diagram: WorkBoardSpec(story: story, storyHighlights: lit),
);

/// One calculation of a rate word problem: the story, what is already worked
/// out, and the line being asked for.
WalkthroughStep _rateSumStep({
  required String prompt,
  required String story,
  required String ask,
  required int answer,
  required List<int> slips,
  List<String> done = const [],
  String? goal,
  String? practices,
}) => WalkthroughStep(
  prompt: prompt,
  answer: '$answer',
  distractors: stepDistractors(slips, answer: answer),
  practices: practices,
  diagram: WorkBoardSpec(
    story: story,
    lines: [
      if (goal != null) WorkLine(goal),
      for (final line in done) WorkLine(line, mark: DiagramMark.worked),
      WorkLine(ask, mark: DiagramMark.asking),
    ],
  ),
);

/// Shares [total] [unit] over [groups] [group]s. A share past the times
/// tables is handed out in two rounds: the tens first, then what is left.
List<WalkthroughStep> _shareSteps({
  required String story,
  required int total,
  required int groups,
  required String unit,
  required String group,
}) {
  final each = total ~/ groups;
  final goal = '$total ÷ $groups = ?';
  if (each <= 12 || each % 10 == 0) {
    return [
      _rateSumStep(
        prompt: 'How many $unit for each $group?',
        story: story,
        ask: goal,
        answer: each,
        slips: [each + 1, each - 1, total - groups],
        practices: total <= 100 ? 'div_facts_within_100' : null,
      ),
    ];
  }
  final tens = each - each % 10;
  final ones = each % 10;
  final used = tens * groups;
  final left = total - used;
  final handedOut = '$groups × $tens = $used';
  final remaining = '$total − $used = $left';
  final more = '$left ÷ $groups = $ones';
  return [
    _rateSumStep(
      prompt:
          'Try $tens $unit for each $group. '
          'How many $unit is that for $groups ${group}s?',
      story: story,
      goal: goal,
      ask: '$groups × $tens = ?',
      answer: used,
      slips: [tens + groups, used + tens, used - tens],
      practices: groups <= 9 ? 'mult_1digit_by_multiple_of_10' : null,
    ),
    _rateSumStep(
      prompt: 'How many $unit are still left over?',
      story: story,
      goal: goal,
      done: [handedOut],
      ask: '$total − $used = ?',
      answer: left,
      slips: [left + 10, total - tens, left + groups],
    ),
    _rateSumStep(
      prompt: 'Share those too. How many more for each $group?',
      story: story,
      goal: goal,
      done: [handedOut, remaining],
      ask: '$left ÷ $groups = ?',
      answer: ones,
      slips: [ones + 1, ones - 1, left - groups],
      practices: left <= 100 ? 'div_facts_within_100' : null,
    ),
    _rateSumStep(
      prompt: 'Put both rounds together. How many $unit for each $group?',
      story: story,
      goal: goal,
      done: [handedOut, remaining, more],
      ask: '$tens + $ones = ?',
      answer: each,
      slips: [tens, each + 10, used + ones],
    ),
  ];
}

// ─────────────────────────────────────────────────────────────────────────
// unit_rate (Grade 6)
// ─────────────────────────────────────────────────────────────────────────

/// "60 kilometers in 3 hours. What's the unit rate (kilometers per
/// hour)?" → 20.
/// Parameters picked so the unit rate is always a whole number.
GeneratedQuestion unitRate(Random rand) {
  // Pick rate (the unit-per-1 answer) in [2, 30] and divisor in [2, 12].
  final rate = rand.nextInt(29) + 2;
  final divisor = rand.nextInt(11) + 2;
  final total = rate * divisor;
  final correct = '$rate';

  // Choose a (unit, denom-noun) context for the prompt wording.
  const contexts = <(String, String, String)>[
    ('kilometers', 'hours', 'kilometers per hour'),
    ('words', 'minutes', 'words per minute'),
    ('pages', 'days', 'pages per day'),
    ('apples', 'baskets', 'apples per basket'),
    ('candies', 'kids', 'candies per kid'),
    ('cookies', 'plates', 'cookies per plate'),
  ];
  final ctx = contexts[rand.nextInt(contexts.length)];

  final candidates = <String>[
    // Misconception: gave the total.
    '$total',
    // Misconception: gave the divisor.
    '$divisor',
    // Misconception: subtracted instead of divided.
    '${total - divisor}',
  ];

  final prompt =
      '$total ${ctx.$1} in $divisor ${ctx.$2}. '
      'What is the unit rate (${ctx.$3})?';
  // "plates" → "plate": every group noun here pluralizes with an s.
  final group = ctx.$2.substring(0, ctx.$2.length - 1);
  final steps = [
    _chooseSumStep(
      prompt: 'How do you find the ${ctx.$1} for just 1 $group?',
      story: prompt,
      lit: ['$total ${ctx.$1}', '$divisor ${ctx.$2}'],
      answer: '$total ÷ $divisor',
      others: ['$total × $divisor', '$total − $divisor'],
    ),
    ..._shareSteps(
      story: prompt,
      total: total,
      groups: divisor,
      unit: ctx.$1,
      group: group,
    ),
  ];

  return GeneratedQuestion(
    conceptId: 'unit_rate',
    prompt: prompt,
    steps: steps,
    correctAnswer: correct,
    distractors: _wholeDistractors(rate, candidates, rand),
    explanation: [
      'Unit rate = total ÷ how many units.',
      '$total ÷ $divisor = $rate ${ctx.$3}.',
    ],
  );
}

// ─────────────────────────────────────────────────────────────────────────
// unit_pricing (Grade 6)
// ─────────────────────────────────────────────────────────────────────────

/// "3 apples cost 6 coins. What's the unit price (coins per apple)?"
/// → 2. Same arithmetic shape as `unit_rate`, framed as the game's coins.
/// Curriculum tags as dataset; implemented algorithmically per design
/// principle 4.
GeneratedQuestion unitPricing(Random rand) {
  final price = rand.nextInt(8) + 2; // 2..9 coins per item
  final count = rand.nextInt(8) + 2; // 2..9 items
  final total = price * count;

  const items = <String>[
    'apples',
    'oranges',
    'pens',
    'notebooks',
    'cookies',
    'candles',
    'magnets',
    'erasers',
  ];
  final item = items[rand.nextInt(items.length)];

  final correct = '$price';
  final candidates = <String>['$total', '$count', '${total - count}'];

  // "per notebook", not "per notebooks" — the item nouns all pluralise
  // with a trailing s.
  final single = item.substring(0, item.length - 1);
  final prompt =
      '$count $item cost $total coins. What is the unit price '
      '(coins per $single)?';
  final steps = [
    _chooseSumStep(
      prompt: 'How do you find the coins for just 1 $single?',
      story: prompt,
      lit: ['$count $item', '$total coins'],
      answer: '$total ÷ $count',
      others: ['$total × $count', '$total − $count'],
    ),
    _rateSumStep(
      prompt:
          'Share the coins equally among the $item. '
          'How many coins for each one?',
      story: prompt,
      ask: '$total ÷ $count = ?',
      answer: price,
      slips: [price + 1, price - 1, total - count],
      practices: 'div_facts_within_100',
    ),
  ];
  return GeneratedQuestion(
    conceptId: 'unit_pricing',
    prompt: prompt,
    steps: steps,
    correctAnswer: correct,
    distractors: _wholeDistractors(price, candidates, rand),
    explanation: [
      'Unit price = total ÷ how many items.',
      '$total ÷ $count = $price coins per $single.',
    ],
  );
}

// ─────────────────────────────────────────────────────────────────────────
// convert_units_using_ratio (Grade 6)
// ─────────────────────────────────────────────────────────────────────────

/// "1 meter = 100 centimeters. How many centimeters are in 4 meters?"
/// → 400. Uses small whole-number conversion factors so the answer is
/// always an integer.
GeneratedQuestion convertUnitsUsingRatio(Random rand) {
  // Curated (from-unit, to-unit, factor) triples; factor = to/from.
  const conversions = <(String, String, int)>[
    ('centimeter', 'millimeters', 10),
    ('liter', 'milliliters', 1000),
    ('meter', 'centimeters', 100),
    ('hour', 'minutes', 60),
    ('minute', 'seconds', 60),
    ('day', 'hours', 24),
    ('week', 'days', 7),
    ('kilogram', 'grams', 1000),
  ];
  final c = conversions[rand.nextInt(conversions.length)];
  final quantity = rand.nextInt(8) + 2; // 2..9
  // Cap big-factor conversions so the answer stays kid-tractable.
  final cappedQuantity = c.$3 >= 100 ? (rand.nextInt(4) + 2) : quantity;
  final answer = cappedQuantity * c.$3;
  final correct = '$answer';

  final candidates = <String>[
    '${cappedQuantity + c.$3}',
    '$cappedQuantity', // forgot to multiply
    '${c.$3}',
  ];

  final prompt =
      '1 ${c.$1} = ${c.$3} ${c.$2}. '
      'How many ${c.$2} are in $cappedQuantity ${c.$1}'
      '${cappedQuantity == 1 ? "" : "s"}?';

  final factor = c.$3;
  final many = '$cappedQuantity ${c.$1}s';
  final steps = [
    _chooseSumStep(
      prompt: 'How do you find the ${c.$2} in $many?',
      story: prompt,
      lit: ['$factor ${c.$2}', many],
      answer: '$factor × $cappedQuantity',
      others: [
        '$factor + $cappedQuantity',
        '$factor ÷ $cappedQuantity',
      ],
    ),
    // 24 is the one factor too awkward to multiply in one go.
    if (factor == 24) ...[
      _rateSumStep(
        prompt: 'Start with 20 of the 24 ${c.$2}. How many is that in $many?',
        story: prompt,
        ask: '20 × $cappedQuantity = ?',
        answer: 20 * cappedQuantity,
        slips: [20 + cappedQuantity, 2 * cappedQuantity],
        practices: 'mult_1digit_by_multiple_of_10',
      ),
      _rateSumStep(
        prompt: 'Now the other 4 ${c.$2} of each ${c.$1}. How many is that?',
        story: prompt,
        done: ['20 × $cappedQuantity = ${20 * cappedQuantity}'],
        ask: '4 × $cappedQuantity = ?',
        answer: 4 * cappedQuantity,
        slips: [4 + cappedQuantity, 4 * cappedQuantity + 4],
        practices: 'mult_facts_within_100',
      ),
      _rateSumStep(
        prompt: 'Put both parts together. How many ${c.$2} in all?',
        story: prompt,
        done: [
          '20 × $cappedQuantity = ${20 * cappedQuantity}',
          '4 × $cappedQuantity = ${4 * cappedQuantity}',
        ],
        ask: '${20 * cappedQuantity} + ${4 * cappedQuantity} = ?',
        answer: answer,
        slips: [answer - 10, answer + 10, 20 * cappedQuantity + 4],
      ),
    ] else
      _rateSumStep(
        prompt: '$many, with $factor ${c.$2} in each. How many ${c.$2}?',
        story: prompt,
        ask: '$factor × $cappedQuantity = ?',
        answer: answer,
        slips: [
          answer + factor,
          answer - factor,
          factor + cappedQuantity,
        ],
      ),
  ];

  return GeneratedQuestion(
    conceptId: 'convert_units_using_ratio',
    prompt: prompt,
    steps: steps,
    correctAnswer: correct,
    distractors: _wholeDistractors(answer, candidates, rand),
    explanation: [
      '1 ${c.$1} = ${c.$3} ${c.$2}.',
      'Multiply by $cappedQuantity: ${c.$3} × $cappedQuantity = $answer.',
    ],
  );
}

// ─────────────────────────────────────────────────────────────────────────
// proportional_relationship (Grade 7)
// ─────────────────────────────────────────────────────────────────────────

/// "Given x: 1, 2, 3; y: 4, 8, 12. Is this proportional?" → "Yes" / "No".
/// Verbal-table version (the curriculum.md row asks for a coordinate-
/// plane diagram, but the underlying lesson — "is y/x constant?" —
/// works fine with a typed mini-table). MC of {Yes, No}.
GeneratedQuestion proportionalRelationship(Random rand) {
  final isProportional = rand.nextBool();
  // Three x-values 1..5 (distinct, increasing).
  final xs = <int>[1, 2, 3];
  late final List<int> ys;
  if (isProportional) {
    final k = rand.nextInt(8) + 2; // 2..9
    ys = xs.map((x) => x * k).toList();
  } else {
    // Pick non-proportional: y = mx + b with b != 0.
    final m = rand.nextInt(5) + 1; // 1..5
    final b = rand.nextInt(8) + 1; // 1..8 (b != 0 breaks proportionality)
    ys = xs.map((x) => m * x + b).toList();
  }

  final tableX = xs.join(', ');
  final tableY = ys.join(', ');
  // Two reasoned choices instead of Yes/No plus never-correct fillers
  // ("Can't tell" / "Sometimes") that reduced the item to a coin flip.
  const yesChoice = 'Yes — y ÷ x is the same for every pair';
  const noChoice = 'No — y ÷ x changes between pairs';
  final correct = isProportional ? yesChoice : noChoice;
  final distractors = <String>[if (isProportional) noChoice else yesChoice];

  // Plot the (x, y) pairs so the kid can see whether they're collinear
  // through the origin. A ScatterPlot (independent y scale) rather than
  // the CoordinatePlane: square unit cells made a y-range of 40 into a
  // ~1000px-tall grid whose origin scrolled clean off the screen.
  final maxY = ys.reduce((a, b) => a > b ? a : b);
  final roundedMaxY = ((maxY / 5).ceil()) * 5;

  // Walk-through: y ÷ x at the first dot, what y that makes at x = 3,
  // then whether the dot at x = 3 is there. The plot is tall enough for
  // the expected point when the real dot falls short of it, and the
  // question has the same frame and numbers, so no dot ever moves.
  final k = ys.first;
  final expected = k * 3;
  final plotMaxY = expected > roundedMaxY
      ? ((expected / 5).ceil()) * 5
      : roundedMaxY;
  final yTickStep = plotMaxY <= 15 ? 2 : 5;
  ScatterPlotSpec stepPlot({
    required DiagramMark first,
    bool guide = false,
    bool check = false,
  }) => ScatterPlotSpec(
    minX: 0,
    maxX: 4,
    minY: 0,
    maxY: plotMaxY,
    axisNames: true,
    yTickStep: yTickStep,
    points: [
      ScatterPlotPoint(
        x: 1,
        y: k,
        mark: first,
        label: first == DiagramMark.asking ? '(1, $k)' : null,
      ),
      ScatterPlotPoint(x: 2, y: ys[1]),
      if (check)
        ScatterPlotPoint(
          x: 3,
          y: expected,
          mark: DiagramMark.worked,
          label: '$k × 3 = $expected',
          ring: true,
        ),
      ScatterPlotPoint(
        x: 3,
        y: ys[2],
        mark: check ? DiagramMark.asking : DiagramMark.none,
        label: check ? '(3, ${ys[2]})' : null,
      ),
    ],
    lineOfFit: first == DiagramMark.worked
        ? ScatterPlotLineOfFit(
            x1: 0,
            y1: 0,
            x2: 1,
            y2: k,
            mark: DiagramMark.worked,
            label: 'y ÷ x = $k',
            labelMark: DiagramMark.worked,
          )
        : null,
    segments: [
      if (guide) ScatterPlotSegment(x1: 3, y1: 0, x2: 3, y2: plotMaxY),
    ],
  );
  List<String> wrong(int answer, List<int> slips) => [
    for (final s in slips.toSet())
      if (s != answer && s > 0) '$s',
  ].take(3).toList();
  final steps = <WalkthroughStep>[
    WalkthroughStep(
      prompt: 'What is y ÷ x for the orange dot?',
      answer: '$k',
      distractors: wrong(k, [k + 1, k - 1, 1, k * 2]),
      // Choices, not auto: the question itself is never typed.
      entry: StepEntry.choices,
      diagram: stepPlot(first: DiagramMark.asking),
    ),
    WalkthroughStep(
      prompt: 'If y ÷ x is always $k, what is y when x is 3?',
      answer: '$expected',
      distractors: wrong(expected, [k + 3, k, k * 2, k * 4]),
      entry: StepEntry.choices,
      diagram: stepPlot(first: DiagramMark.worked, guide: true),
    ),
    WalkthroughStep(
      prompt:
          '$k\u00A0×\u00A03 = $expected, '
          '${ys[2] == expected ? "and" : "but"} '
          'the dot is at ${ys[2]}. Is y proportional to x?',
      answer: correct,
      distractors: distractors,
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: stepPlot(first: DiagramMark.worked, check: true),
    ),
  ];

  return GeneratedQuestion(
    conceptId: 'proportional_relationship',
    prompt: 'x: $tableX; y: $tableY. Is y proportional to x?',
    diagram: ScatterPlotSpec(
      minX: 0,
      maxX: 4,
      minY: 0,
      maxY: plotMaxY,
      axisNames: true,
      yTickStep: yTickStep,
      points: [
        for (var i = 0; i < xs.length; i++)
          ScatterPlotPoint(x: xs[i], y: ys[i]),
      ],
    ),
    correctAnswer: correct,
    distractors: distractors,
    explanation: [
      'Proportional means y ÷ x is the same constant for every pair.',
      if (isProportional)
        'Every y ÷ x = ${ys.first ~/ xs.first} here — same constant.'
      else
        'y ÷ x changes across rows — so it is not proportional.',
    ],
    answerFormat: AnswerFormat.string,
    steps: steps,
  );
}

// ─────────────────────────────────────────────────────────────────────────
// constant_of_proportionality (Grade 7)
// ─────────────────────────────────────────────────────────────────────────

/// "y = kx, and y = 12 when x = 3. What is k?" → 4. Always pick an
/// integer k.
GeneratedQuestion constantOfProportionality(Random rand) {
  final k = rand.nextInt(9) + 2; // 2..10
  final x = rand.nextInt(8) + 2; // 2..9
  final y = k * x;

  final correct = '$k';
  final candidates = <String>[
    '${y - x}', // subtracted instead of divided
    '$x',
    '$y',
    '${y + x}',
  ];

  final given = WorkLine('y = $y when x = $x');
  final steps = [
    WalkthroughStep(
      prompt: 'Put the two numbers into the rule. Which line is true?',
      answer: '$y = k × $x',
      distractors: ['$x = k × $y', '$y = k + $x'],
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: WorkBoardSpec(
        lines: [
          given,
          const WorkLine('y = k × x', mark: DiagramMark.asking),
        ],
      ),
    ),
    WalkthroughStep(
      prompt: 'What number times $x gives $y?',
      answer: '$k',
      distractors: stepDistractors([y - x, x, k + 1], answer: k),
      practices: 'div_as_unknown_factor',
      diagram: WorkBoardSpec(
        lines: [
          given,
          WorkLine('$y = k × $x', mark: DiagramMark.worked),
          const WorkLine('k = ?', mark: DiagramMark.asking),
        ],
      ),
    ),
  ];

  return GeneratedQuestion(
    conceptId: 'constant_of_proportionality',
    steps: steps,
    prompt: 'y = kx. If y = $y when x = $x, what is k?',
    correctAnswer: correct,
    distractors: _wholeDistractors(k, candidates, rand),
    explanation: [
      'k = y ÷ x.',
      '$y ÷ $x = $k.',
    ],
  );
}

// ─────────────────────────────────────────────────────────────────────────
// proportional_equation (Grade 7)
// ─────────────────────────────────────────────────────────────────────────

/// "y is proportional to x. y = 12 when x = 3. Pick the equation."
/// MC over four equation forms — the kid practises identifying the
/// proportional `y = kx` shape vs. additive, inverse, etc.
GeneratedQuestion proportionalEquation(Random rand) {
  final k = rand.nextInt(9) + 2; // 2..10
  final x = rand.nextInt(8) + 2; // 2..9
  final y = k * x;
  final correct = 'y = ${k}x';
  final distractors = <String>[
    'y = x + $k', // additive shift
    'y = $k/x', // inverse
    'y = ${k}x + 1', // linear with intercept
  ];

  // Walk-through: put the pair into y = kx, find k, write it back in.
  final given = WorkLine('x = $x, y = $y');
  final filled = WorkLine('$y = k × $x', mark: DiagramMark.worked);
  final steps = [
    WalkthroughStep(
      prompt: 'Put your x and y into the rule. Which line is true?',
      answer: '$y = k × $x',
      distractors: ['$x = k × $y', '$y = k + $x'],
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: WorkBoardSpec(
        lines: [
          given,
          const WorkLine('y = k × x', mark: DiagramMark.asking),
        ],
      ),
    ),
    WalkthroughStep(
      prompt: 'What number times $x gives $y?',
      answer: '$k',
      distractors: stepDistractors([y - x, x, k + 1], answer: k),
      // The question is answered by choosing, so no number pad here.
      entry: StepEntry.choices,
      practices: 'div_as_unknown_factor',
      diagram: WorkBoardSpec(
        lines: [
          given,
          filled,
          const WorkLine('k = ?', mark: DiagramMark.asking),
        ],
      ),
    ),
    WalkthroughStep(
      prompt: 'Write the rule with your k. Which equation is it?',
      answer: correct,
      distractors: distractors,
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: WorkBoardSpec(
        lines: [
          given,
          filled,
          WorkLine('k = $k', mark: DiagramMark.worked),
          const WorkLine('y = k × x', mark: DiagramMark.asking),
        ],
      ),
    ),
  ];

  return GeneratedQuestion(
    conceptId: 'proportional_equation',
    steps: steps,
    prompt: 'y is proportional to x. When x = $x, y = $y. Which equation fits?',
    correctAnswer: correct,
    distractors: distractors,
    explanation: [
      'For a proportional relationship: y = kx where k = y ÷ x.',
      'k = $y ÷ $x = $k.',
      'So y = ${k}x.',
    ],
    answerFormat: AnswerFormat.string,
  );
}

// ─────────────────────────────────────────────────────────────────────────
// constant_speed (Grade 6)
// ─────────────────────────────────────────────────────────────────────────

/// Distance = rate × time. Picks one of three blanks to fill so the
/// kid practises the same relationship from all three angles.
GeneratedQuestion constantSpeed(Random rand) {
  final rate = (rand.nextInt(9) + 2) * 5; // 10, 15, 20, …, 50
  final time = rand.nextInt(7) + 2; // 2..8 hours
  final distance = rate * time;
  const unit = 'kilometers';
  const speedUnit = 'km/h';

  final whichBlank = rand.nextInt(3); // 0 = distance, 1 = time, 2 = rate
  final String prompt;
  final int correctInt;
  switch (whichBlank) {
    case 0:
      prompt =
          'A car travels at $rate $speedUnit for $time hours. '
          'How far does it go (in $unit)?';
      correctInt = distance;
    case 1:
      prompt =
          'A car travels $distance $unit at $rate $speedUnit. '
          'How many hours does it take?';
      correctInt = time;
    default:
      prompt =
          'A car travels $distance $unit in $time hours. '
          'What is its speed (in $speedUnit)?';
      correctInt = rate;
  }
  final correct = '$correctInt';

  // Misconception distractors common to all three: confused inputs.
  final candidates = <String>[
    '$rate',
    '$time',
    '$distance',
    '${rate + time}',
  ]..remove(correct);

  final pace = '$rate $speedUnit';
  final List<WalkthroughStep> steps;
  switch (whichBlank) {
    case 0:
      final tens = rate - rate % 10;
      steps = [
        _chooseSumStep(
          prompt:
              'It goes $rate km every hour. '
              'How do you find the km for $time hours?',
          story: prompt,
          lit: [pace, '$time hours'],
          answer: '$rate × $time',
          others: ['$rate + $time', '$rate ÷ $time'],
        ),
        // 15, 25, 35, 45: the tens and the five, one at a time.
        if (rate % 10 == 5) ...[
          _rateSumStep(
            prompt:
                'Count $tens km of each hour first. How far in $time hours?',
            story: prompt,
            ask: '$tens × $time = ?',
            answer: tens * time,
            slips: [tens + time, tens * (time - 1), tens * (time + 1)],
            practices: 'mult_1digit_by_multiple_of_10',
          ),
          _rateSumStep(
            prompt: 'Now the other 5 km of each hour. How far is that?',
            story: prompt,
            done: ['$tens × $time = ${tens * time}'],
            ask: '5 × $time = ?',
            answer: 5 * time,
            slips: [5 + time, 5 * time + 5, 5 * time - 5],
            practices: 'mult_facts_within_100',
          ),
          _rateSumStep(
            prompt: 'Put both parts together. How many km does it go?',
            story: prompt,
            done: [
              '$tens × $time = ${tens * time}',
              '5 × $time = ${5 * time}',
            ],
            ask: '${tens * time} + ${5 * time} = ?',
            answer: distance,
            slips: [distance - 10, distance + 10, tens * time + 5],
          ),
        ] else
          _rateSumStep(
            prompt: 'How many km does it go in all?',
            story: prompt,
            ask: '$rate × $time = ?',
            answer: distance,
            slips: [distance + rate, distance - rate, rate + time],
          ),
      ];
    case 1:
      steps = [
        _chooseSumStep(
          prompt: 'It goes $rate km every hour. How do you find the hours?',
          story: prompt,
          lit: ['$distance $unit', pace],
          answer: '$distance ÷ $rate',
          others: ['$distance × $rate', '$distance − $rate'],
        ),
        // 15, 25, 35, 45 are past the times tables: count on, an hour at a
        // time, until the distance is reached.
        if (rate % 10 == 5)
          _rateSumStep(
            prompt:
                'Count on in ${rate}s, one for each hour. '
                'How many hours to reach $distance km?',
            story: prompt,
            goal: '$rate × ? = $distance',
            ask: [for (var h = 1; h <= time; h++) '${rate * h}'].join(', '),
            answer: time,
            slips: [time + 1, time - 1, time + 2],
          )
        else
          _rateSumStep(
            prompt: 'How many hours of $rate km each make $distance km?',
            story: prompt,
            ask: '$rate × ? = $distance',
            answer: time,
            slips: [time + 1, time - 1, time + 2],
          ),
      ];
    default:
      steps = [
        _chooseSumStep(
          prompt: 'How do you find how far it goes in 1 hour?',
          story: prompt,
          lit: ['$distance $unit', '$time hours'],
          answer: '$distance ÷ $time',
          others: ['$distance × $time', '$distance − $time'],
        ),
        ..._shareSteps(
          story: prompt,
          total: distance,
          groups: time,
          unit: 'km',
          group: 'hour',
        ),
      ];
  }

  return GeneratedQuestion(
    conceptId: 'constant_speed',
    steps: steps,
    prompt: prompt,
    correctAnswer: correct,
    distractors: _wholeDistractors(correctInt, candidates, rand),
    explanation: [
      'distance = rate × time.',
      '$distance = $rate × $time.',
      'Answer: $correct.',
    ],
  );
}
