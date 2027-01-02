import 'dart:math';

import 'package:math_city/domain/questions/distractors.dart';
import 'package:math_city/domain/questions/generated_question.dart';
import 'package:math_city/domain/questions/superscripts.dart';

/// Late-grade generators: Pythagorean, volume formula, scientific
/// notation operations, rational ordering, rational-vs-irrational.
/// Kept in a separate file because they don't fit cleanly into one
/// existing category — they span geometry, number theory, and rationals.

// ─────────────────────────────────────────────────────────────────────────
// Shared helpers
// ─────────────────────────────────────────────────────────────────────────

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
// pythagorean_apply_2d (Grade 8)
// ─────────────────────────────────────────────────────────────────────────

/// One step of a Pythagorean walk-through: the story, the rule and what is
/// worked out so far, then the line asked about.
WalkthroughStep _pythagoreanStep({
  required String story,
  required String prompt,
  required String asking,
  required int answer,
  required List<int> slips,
  required List<WorkLine> done,
  String? practices,
}) => WalkthroughStep(
  prompt: prompt,
  answer: '$answer',
  distractors: stepDistractors(slips, answer: answer),
  diagram: WorkBoardSpec(
    // Once both squares are on the board it holds every number, and the
    // story would only squeeze the working small.
    story: done.length < 2 ? story : null,
    lines: [
      // Dropped at the last step: a fifth line would shrink the print.
      if (done.length < 3) const WorkLine('leg² + leg² = hypotenuse²'),
      ...done,
      WorkLine(asking, mark: DiagramMark.asking),
    ],
  ),
  practices: practices,
);

/// Pick a Pythagorean triple (a, b, c) where a² + b² = c². Randomly
/// ask for the hypotenuse OR one of the legs. Triples drawn from the
/// classic short list, optionally scaled by k ∈ {1, 2}.
GeneratedQuestion pythagoreanApply2d(Random rand) {
  const triples = <(int, int, int)>[
    (3, 4, 5),
    (5, 12, 13),
    (6, 8, 10),
    (8, 15, 17),
    (7, 24, 25),
    (9, 12, 15),
    (9, 40, 41),
  ];
  final base = triples[rand.nextInt(triples.length)];
  final k = rand.nextInt(2) + 1; // 1 or 2
  final a = base.$1 * k;
  final b = base.$2 * k;
  final c = base.$3 * k;
  // 70% ask for hypotenuse, 30% ask for a leg.
  final askHypotenuse = rand.nextDouble() < 0.7;
  final int correctInt;
  final String prompt;
  if (askHypotenuse) {
    correctInt = c;
    prompt =
        'A right triangle has legs $a and $b. '
        'What is the length of the hypotenuse?';
  } else {
    // Ask for leg b given a and c.
    correctInt = b;
    prompt =
        'A right triangle has hypotenuse $c and one leg $a. '
        'What is the other leg?';
  }
  final correct = '$correctInt';
  final candidates = <String>[
    // Misconception: added the two givens.
    if (askHypotenuse) '${a + b}' else '${c + a}',
    // Misconception: gave one of the given sides.
    '$a',
    if (askHypotenuse) '$b' else '$c',
  ];

  WorkLine worked(String text) => WorkLine(text, mark: DiagramMark.worked);
  // The two sides squared first, then what joins them: the sum for a
  // hypotenuse, the difference for a leg.
  final first = askHypotenuse ? a : c;
  final second = askHypotenuse ? b : a;
  final firstSquare = first * first;
  final secondSquare = second * second;
  final combined = correctInt * correctInt;
  final sign = askHypotenuse ? '+' : '−';
  final firstDone = worked('$first² = $firstSquare');
  final secondDone = worked('$second² = $secondSquare');
  final unknown = askHypotenuse ? 'hypotenuse' : 'other leg';
  final steps = [
    _pythagoreanStep(
      story: prompt,
      prompt: askHypotenuse
          ? 'Square one leg. What is $first times $first?'
          : 'Square the hypotenuse first. What is $first times $first?',
      asking: '$first² = ?',
      answer: firstSquare,
      slips: [2 * first, firstSquare + 10, firstSquare - first],
      done: const [],
    ),
    _pythagoreanStep(
      story: prompt,
      prompt: askHypotenuse
          ? 'Now square the other leg. What is $second times $second?'
          : 'Now square the leg you know. What is $second times $second?',
      asking: '$second² = ?',
      answer: secondSquare,
      slips: [2 * second, secondSquare + 10, secondSquare - second],
      done: [firstDone],
    ),
    _pythagoreanStep(
      story: prompt,
      prompt: askHypotenuse
          ? 'Add the two squares to get the hypotenuse squared.'
          : "Take the leg's square from the hypotenuse's. What is left?",
      asking: '$firstSquare $sign $secondSquare = ?',
      answer: combined,
      slips: [
        if (askHypotenuse)
          secondSquare - firstSquare
        else
          firstSquare + secondSquare,
        combined + 10,
        combined - 10,
      ],
      done: [firstDone, secondDone],
    ),
    _pythagoreanStep(
      story: prompt,
      prompt: 'What number times itself makes $combined?',
      asking: '$unknown = ?',
      answer: correctInt,
      slips: [
        if (askHypotenuse) a + b else c - a,
        combined ~/ 2,
        correctInt + 1,
      ],
      done: [
        firstDone,
        secondDone,
        worked('$firstSquare $sign $secondSquare = $combined'),
      ],
    ),
  ];

  return GeneratedQuestion(
    conceptId: 'pythagorean_apply_2d',
    prompt: prompt,
    correctAnswer: correct,
    distractors: _wholeDistractors(correctInt, candidates, rand),
    steps: steps,
    explanation: [
      'Pythagorean theorem: a² + b² = c².',
      if (askHypotenuse)
        '$a² + $b² = ${a * a + b * b} = $c² → c = $c.'
      else
        '$c² − $a² = ${c * c - a * a} = $b² → b = $b.',
    ],
  );
}

// ─────────────────────────────────────────────────────────────────────────
// volume_rect_prism_formula (Grade 5)
// ─────────────────────────────────────────────────────────────────────────

/// "A box has length 4, width 3, and height 5. What is its volume?"
/// → 60. Edge lengths in [2, 9].
GeneratedQuestion volumeRectPrismFormula(Random rand) {
  final l = rand.nextInt(8) + 2; // 2..9
  final w = rand.nextInt(8) + 2;
  final h = rand.nextInt(8) + 2;
  final volume = l * w * h;
  final correct = '$volume';

  final candidates = <String>[
    // Misconception: surface area-ish 2(lw + lh + wh).
    '${2 * (l * w + l * h + w * h)}',
    // Misconception: added edges instead of multiplying.
    '${l + w + h}',
    // Off by a factor.
    '${l * w}',
  ];

  final story =
      'A rectangular box has length $l, width $w, and height $h. '
      'What is its volume?';
  final layer = l * w;
  final layerDone = WorkLine('$l × $w = $layer', mark: DiagramMark.worked);
  final steps = [
    WalkthroughStep(
      prompt: 'The bottom layer has $w rows of $l cubes. How many cubes?',
      answer: '$layer',
      distractors: stepDistractors([
        l + w,
        2 * (l + w),
        layer + l,
      ], answer: layer),
      diagram: WorkBoardSpec(
        story: story,
        storyHighlights: ['length $l', 'width $w'],
        lines: [WorkLine('$l × $w = ?', mark: DiagramMark.asking)],
      ),
      practices: 'mult_facts_within_100',
    ),
    WalkthroughStep(
      prompt: 'The box is $h layers tall. What counts all the cubes?',
      answer: '$layer × $h',
      distractors: ['$layer + $h', '$l + $w + $h'],
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: WorkBoardSpec(
        story: story,
        storyHighlights: ['height $h'],
        lines: [layerDone],
      ),
    ),
    WalkthroughStep(
      prompt: '$h layers with $layer cubes in each. What is the volume?',
      answer: correct,
      distractors: stepDistractors([
        layer + h,
        volume - layer,
        volume + layer,
      ], answer: volume),
      diagram: WorkBoardSpec(
        story: story,
        lines: [
          layerDone,
          WorkLine('$layer × $h = ?', mark: DiagramMark.asking),
        ],
      ),
    ),
  ];

  return GeneratedQuestion(
    conceptId: 'volume_rect_prism_formula',
    prompt: story,
    correctAnswer: correct,
    distractors: _wholeDistractors(volume, candidates, rand),
    steps: steps,
    explanation: [
      'Volume = length × width × height.',
      '$l × $w × $h = $volume.',
    ],
  );
}

// ─────────────────────────────────────────────────────────────────────────
// scientific_notation_ops (Grade 8)
// ─────────────────────────────────────────────────────────────────────────

/// "(2 × 10³) × (3 × 10⁴)" → "6 × 10⁷". Coefficients chosen as small
/// whole numbers whose product stays in [2, 9] so the answer is
/// already in proper scientific notation form. MC over four answers.
GeneratedQuestion scientificNotationOps(Random rand) {
  // Pick coefficients a, b in [2, 9] with a·b ≤ 9.
  late int a;
  late int b;
  do {
    a = rand.nextInt(8) + 2;
    b = rand.nextInt(8) + 2;
  } while (a * b > 9);
  final p = rand.nextInt(4) + 2; // 2..5
  final q = rand.nextInt(4) + 2;
  final productCoeff = a * b;
  final productExp = p + q;
  final correct = '$productCoeff × 10${sup(productExp)}';

  // Build candidates that don't collide with the correct answer for any
  // (p, q) combination — the p×q variant collides when p+q == p·q (only
  // when both are 2). Several fallbacks keep the pool ≥ 3.
  final candidates = <String>[
    '$productCoeff × 10${sup(p * q)}',
    '${a + b} × 10${sup(productExp)}',
    '$productCoeff × 10${sup(p)}',
    '$productCoeff × 10${sup(q)}',
    '${productCoeff + 1} × 10${sup(productExp)}',
    '$productCoeff × 10${sup(productExp + 1)}',
  ];
  final distractors = <String>[];
  final seen = <String>{correct};
  for (final c in candidates) {
    if (distractors.length >= 3) break;
    if (seen.add(c)) distractors.add(c);
  }

  final problem = WorkLine('($a × 10${sup(p)}) × ($b × 10${sup(q)})');
  final front = WorkLine('$a × $b = $productCoeff', mark: DiagramMark.worked);
  final tens = WorkLine(
    '10${sup(p)} × 10${sup(q)} = 10${sup(productExp)}',
    mark: DiagramMark.worked,
  );
  final steps = [
    WalkthroughStep(
      prompt: 'Start with the two front numbers. What do they make?',
      answer: '$productCoeff',
      distractors: stepDistractors([
        a + b,
        productCoeff + 1,
        productCoeff - 1,
      ], answer: productCoeff),
      // The question is picked from choices, so its steps are too.
      entry: StepEntry.choices,
      diagram: WorkBoardSpec(
        lines: [
          problem,
          WorkLine('$a × $b = ?', mark: DiagramMark.asking),
        ],
      ),
      practices: 'mult_facts_within_100',
    ),
    WalkthroughStep(
      prompt:
          '10${sup(p)} is $p tens multiplied. 10${sup(q)} is $q more. '
          'How many tens in all?',
      answer: '$productExp',
      distractors: stepDistractors([
        p * q,
        productExp + 1,
        max(p, q),
      ], answer: productExp),
      entry: StepEntry.choices,
      diagram: WorkBoardSpec(
        lines: [
          problem,
          front,
          WorkLine(
            '10${sup(p)} × 10${sup(q)}: ? tens',
            mark: DiagramMark.asking,
          ),
        ],
      ),
    ),
    WalkthroughStep(
      prompt: 'Put the two parts together. What is the answer?',
      answer: correct,
      distractors: {
        '${a + b} × 10${sup(productExp)}',
        '$productCoeff × 10${sup(p * q)}',
        '$productCoeff × 10${sup(productExp + 1)}',
      }.where((d) => d != correct).toList(),
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: WorkBoardSpec(
        lines: [
          problem,
          front,
          tens,
          const WorkLine('answer = ?', mark: DiagramMark.asking),
        ],
      ),
    ),
  ];

  return GeneratedQuestion(
    conceptId: 'scientific_notation_ops',
    prompt: '($a × 10${sup(p)}) × ($b × 10${sup(q)}) = ?',
    correctAnswer: correct,
    distractors: distractors,
    steps: steps,
    explanation: [
      'Multiply the coefficients; add the exponents.',
      '$a × $b = $productCoeff;  $p + $q = $productExp.',
      '→ $correct.',
    ],
    answerFormat: AnswerFormat.string,
  );
}

// ─────────────────────────────────────────────────────────────────────────
// compare_order_rationals (Grade 6)
// ─────────────────────────────────────────────────────────────────────────

/// "Which is the greatest: −1.5, 0.5, −2, 1?" → "1". MC over the four
/// values shown in the prompt. Generates a mix of decimals and integers
/// (both signed) in [−5, 5].
GeneratedQuestion compareOrderRationals(Random rand) {
  // Pick 4 distinct values from a curated mix of fifths and tenths.
  // Values in [-5, 5] at scale 0 or 1; ensure 4 distinct picks.
  final pool = <num>[
    for (var i = -5; i <= 5; i++) ...<num>[i, i + 0.5],
  ]..shuffle(rand);
  final values = pool.take(4).toList();
  final maxV = values.reduce((a, b) => a > b ? a : b);

  // Typeset minus (−) everywhere — the ASCII hyphen is easy for a young
  // reader to miss in a compare-the-signs question.
  String format(num v) {
    final s = v == v.truncate() ? '${v.toInt()}' : '$v';
    return s.replaceAll('-', '−');
  }

  final strings = values.map(format).toList();
  final correct = format(maxV);
  final distractors = strings.where((s) => s != correct).take(3).toList();

  // Walk-through: two pairs, then the two winners.
  final list = WorkLine(strings.join(',   '));
  WalkthroughStep greater(num x, num y, List<WorkLine> done) {
    final win = x > y ? x : y;
    final lose = x > y ? y : x;
    final negatives = [x, y].where((v) => v < 0).length;
    return WalkthroughStep(
      prompt: switch (negatives) {
        0 => 'Which of these two is farther right on a number line?',
        1 => 'One of these is below 0 and one is not. Which is greater?',
        _ => 'Both are below 0. Which one is closer to 0?',
      },
      answer: format(win),
      distractors: [format(lose)],
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: WorkBoardSpec(
        lines: [
          list,
          ...done,
          WorkLine(
            '${format(x)}   or   ${format(y)}',
            mark: DiagramMark.asking,
          ),
        ],
      ),
    );
  }

  WorkLine beat(num x, num y) => WorkLine(
    '${format(max(x, y))} > ${format(min(x, y))}',
    mark: DiagramMark.worked,
  );
  final left = max(values[0], values[1]);
  final right = max(values[2], values[3]);
  final firstPair = beat(values[0], values[1]);
  final steps = [
    greater(values[0], values[1], const []),
    greater(values[2], values[3], [firstPair]),
    greater(left, right, [firstPair, beat(values[2], values[3])]),
  ];

  return GeneratedQuestion(
    conceptId: 'compare_order_rationals',
    prompt: 'Which is the greatest: ${strings.join(", ")}?',
    correctAnswer: correct,
    distractors: distractors,
    steps: steps,
    explanation: [
      'Order on the number line: more positive = greater.',
      'Greatest: $correct.',
    ],
    answerFormat: AnswerFormat.string,
  );
}

// ─────────────────────────────────────────────────────────────────────────
// irrational_recognize (Grade 8)
// ─────────────────────────────────────────────────────────────────────────

/// "Is √7 rational or irrational?" → MC over {rational, irrational}.
/// Curated cases mix obvious irrationals (√2, √3, √7, π) and obvious
/// rationals (√16 = 4, 3/5, 0.25, 0.333...).
GeneratedQuestion irrationalRecognize(Random rand) {
  const items = <(String, bool)>[
    ('√2', true),
    ('√3', true),
    ('√5', true),
    ('√7', true),
    ('√10', true),
    ('π', true),
    ('√16', false),
    ('√25', false),
    ('√100', false),
    ('3/5', false),
    ('0.25', false),
    ('0.333...', false),
    ('−7', false),
    ('1/9', false),
  ];
  final pick = items[rand.nextInt(items.length)];
  final isIrrational = pick.$2;
  // The prompt names exactly two options, so exactly two choices —
  // "integer" / "neither" were eliminable without any maths.
  final correct = isIrrational ? 'irrational' : 'rational';
  final distractors = <String>[if (isIrrational) 'rational' else 'irrational'];

  return GeneratedQuestion(
    conceptId: 'irrational_recognize',
    prompt: 'Is ${pick.$1} rational or irrational?',
    correctAnswer: correct,
    distractors: distractors,
    explanation: [
      if (isIrrational)
        '${pick.$1} cannot be written as a/b with integers — irrational.'
      else
        '${pick.$1} can be written as a fraction of integers — rational.',
    ],
    answerFormat: AnswerFormat.string,
    steps: _irrationalSteps(pick.$1, correct, distractors),
  );
}

/// Can this number be a fraction? First the one thing that settles it (a
/// whole root, a fraction it equals, a decimal with no pattern), then the
/// name. A number already written as a fraction only needs the name.
List<WalkthroughStep> _irrationalSteps(
  String number,
  String correct,
  List<String> distractors,
) {
  const asking = DiagramMark.asking;
  const worked = DiagramMark.worked;
  const decimals = {
    '√2': '1.41421356...',
    '√3': '1.73205080...',
    '√5': '2.23606797...',
    '√7': '2.64575131...',
    '√10': '3.16227766...',
    'π': '3.14159265...',
  };
  const fractions = {
    '0.25': ('25/100', ['2/5', '25/10', '1/25']),
    '0.333...': ('1/3', ['3/10', '33/100', '3/1']),
    '−7': ('−7/1', ['−1/7', '−7/10']),
  };

  WalkthroughStep verdict(String prompt, List<WorkLine> lines) =>
      WalkthroughStep(
        prompt: prompt,
        answer: correct,
        distractors: distractors,
        entry: StepEntry.choices,
        answerFormat: AnswerFormat.string,
        diagram: WorkBoardSpec(lines: lines),
      );
  const canBeFraction = 'It can be written as a fraction. So which is it?';
  const noFraction =
      'It never ends or repeats, so no fraction fits. Which is it?';

  if (number == 'π') {
    final digits = '$number = ${decimals[number]}';
    return [
      WalkthroughStep(
        prompt: 'The digits go on forever. Do you see a part that repeats?',
        answer: 'no',
        distractors: const ['yes'],
        entry: StepEntry.choices,
        answerFormat: AnswerFormat.string,
        diagram: WorkBoardSpec(lines: [WorkLine(digits, mark: asking)]),
      ),
      verdict(noFraction, [WorkLine(digits, mark: worked)]),
    ];
  }
  if (number.startsWith('√')) {
    final square = int.parse(number.substring(1));
    final below = sqrt(square).floor();
    final whole = below * below == square;
    return [
      WalkthroughStep(
        prompt: 'Which whole number times itself makes $square?',
        answer: whole ? '$below' : 'none',
        distractors: whole
            ? stepDistractors([
                square ~/ 2,
                below + 1,
                below - 1,
              ], answer: below)
            : ['$below', '${below + 1}'],
        entry: whole ? StepEntry.auto : StepEntry.choices,
        answerFormat: whole ? AnswerFormat.integer : AnswerFormat.string,
        diagram: WorkBoardSpec(
          lines: [
            WorkLine(number),
            if (!whole)
              for (final k in [below, below + 1])
                WorkLine('$k × $k = ${k * k}'),
            WorkLine('? × ? = $square', mark: asking),
          ],
        ),
      ),
      if (whole)
        verdict(canBeFraction, [
          WorkLine('$number = $below', mark: worked),
          WorkLine('$below = $below/1', mark: worked),
        ])
      else
        verdict(noFraction, [
          WorkLine('$number is not whole', mark: worked),
          WorkLine('$number = ${decimals[number]}'),
        ]),
    ];
  }
  if (fractions[number] case (final fraction, final slips)) {
    return [
      WalkthroughStep(
        prompt: 'Which fraction is the same number?',
        answer: fraction,
        distractors: slips,
        entry: StepEntry.choices,
        answerFormat: AnswerFormat.string,
        diagram: WorkBoardSpec(
          lines: [WorkLine('$number = ?', mark: asking)],
        ),
      ),
      verdict(canBeFraction, [
        WorkLine('$number = $fraction', mark: worked),
      ]),
    ];
  }
  return [
    verdict(
      'Rational means it can be a fraction. Which is this?',
      [WorkLine(number, mark: asking)],
    ),
  ];
}
