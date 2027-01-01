import 'dart:math';

import 'package:math_city/domain/questions/diagram_spec.dart';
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
          'Say ${pair.$1} first, then ${pair.$2}. '
          'What is the ratio of ${pair.$1} to ${pair.$2}?',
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
  );
}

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
    explanation: [
      '$a:$b scaled up by $k gives $scaledA:$scaledB.',
      'Both terms multiply by the same number.',
      'Answer: $correct.',
    ],
  );
}

// ─────────────────────────────────────────────────────────────────────────
// unit_rate (Grade 6)
// ─────────────────────────────────────────────────────────────────────────

/// "60 kilometres in 3 hours. What's the unit rate (kilometres per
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
    ('kilometres', 'hours', 'kilometres per hour'),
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

  return GeneratedQuestion(
    conceptId: 'unit_rate',
    prompt:
        '$total ${ctx.$1} in $divisor ${ctx.$2}. '
        'What is the unit rate (${ctx.$3})?',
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
  return GeneratedQuestion(
    conceptId: 'unit_pricing',
    prompt:
        '$count $item cost $total coins. What is the unit price '
        '(coins per $single)?',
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

/// "1 metre = 100 centimetres. How many centimetres are in 4 metres?"
/// → 400. Uses small whole-number conversion factors so the answer is
/// always an integer.
GeneratedQuestion convertUnitsUsingRatio(Random rand) {
  // Curated (from-unit, to-unit, factor) triples; factor = to/from.
  const conversions = <(String, String, int)>[
    ('centimetre', 'millimetres', 10),
    ('litre', 'millilitres', 1000),
    ('metre', 'centimetres', 100),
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

  return GeneratedQuestion(
    conceptId: 'convert_units_using_ratio',
    prompt:
        '1 ${c.$1} = ${c.$3} ${c.$2}. '
        'How many ${c.$2} are in $cappedQuantity ${c.$1}'
        '${cappedQuantity == 1 ? "" : "s"}?',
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
  // then whether the dot at x = 3 is there. The plot grows to hold the
  // expected point when the real dot falls short of it, and sideways to
  // leave room for what was found: the line where y ÷ x stays the same.
  final k = ys.first;
  final expected = k * 3;
  final stepMaxY = expected > roundedMaxY
      ? ((expected / 5).ceil()) * 5
      : roundedMaxY;
  ScatterPlotSpec stepPlot({
    required DiagramMark first,
    bool guide = false,
    bool check = false,
  }) => ScatterPlotSpec(
    minX: 0,
    maxX: 7,
    minY: 0,
    maxY: stepMaxY,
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
      if (guide) ScatterPlotSegment(x1: 3, y1: 0, x2: 3, y2: stepMaxY),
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
      prompt: 'Is y proportional to x?',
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
      maxY: roundedMaxY,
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

  return GeneratedQuestion(
    conceptId: 'constant_of_proportionality',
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

  return GeneratedQuestion(
    conceptId: 'proportional_equation',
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
  const unit = 'kilometres';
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

  return GeneratedQuestion(
    conceptId: 'constant_speed',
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
