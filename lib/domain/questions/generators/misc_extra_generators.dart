import 'dart:math';

import 'package:math_city/domain/questions/diagram_spec.dart';
import 'package:math_city/domain/questions/distractors.dart';
import 'package:math_city/domain/questions/fraction.dart';
import 'package:math_city/domain/questions/generated_question.dart';

/// G2/G3/G7/G8 fill-in batch: am_pm, length_diff_units,
/// triangle_inequality_recognize, adjacent_angles, exterior_angle_triangle,
/// inspect_system_no_solution, unit_rate_with_fractions.

// ─────────────────────────────────────────────────────────────────────────
// am_pm (G2)
// ─────────────────────────────────────────────────────────────────────────

// Each context carries the clock-hour range it is plausible for —
// a random hour produced pairings like "5:15 at night", where the cue
// misleads more than it helps.
const _amContexts = <(String, int, int)>[
  ('in the morning', 6, 11),
  ('when the sun comes up', 5, 7),
  ('at sunrise', 5, 7),
  ('before lunch', 10, 11),
  ('at breakfast', 6, 9),
];
const _pmContexts = <(String, int, int)>[
  ('in the afternoon', 1, 4),
  ('in the evening', 5, 8),
  ('at night', 9, 11),
  ('after lunch', 1, 3),
  ('at sunset', 5, 8),
  ('at dinnertime', 5, 7),
];

/// "8:30 in the morning is ___" → a.m. (or p.m.). Context word
/// uniquely determines the period; the hour is drawn from the range
/// where the context is actually plausible.
GeneratedQuestion amPm(Random rand) {
  final isAm = rand.nextBool();
  final (ctx, hourLo, hourHi) = isAm
      ? _amContexts[rand.nextInt(_amContexts.length)]
      : _pmContexts[rand.nextInt(_pmContexts.length)];
  final hour = rand.nextInt(hourHi - hourLo + 1) + hourLo;
  final minute = rand.nextInt(60);
  final mm = minute.toString().padLeft(2, '0');
  final correct = isAm ? 'a.m.' : 'p.m.';
  final wrong = isAm ? 'p.m.' : 'a.m.';
  return GeneratedQuestion(
    conceptId: 'am_pm',
    prompt: '$hour:$mm $ctx is ___',
    correctAnswer: correct,
    answerFormat: AnswerFormat.string,
    distractors: [wrong],
    // Which half of the day the words point to, then its name.
    steps: [
      WalkthroughStep(
        prompt: 'Noon is the middle of the day. Is this before or after it?',
        answer: isAm ? 'Before noon' : 'After noon',
        distractors: [if (isAm) 'After noon' else 'Before noon'],
        entry: StepEntry.choices,
        answerFormat: AnswerFormat.string,
        diagram: WorkBoardSpec(
          story: '$hour:$mm $ctx',
          storyHighlights: [ctx],
        ),
      ),
      WalkthroughStep(
        prompt: isAm
            ? 'What do we call times before noon?'
            : 'What do we call times after noon?',
        answer: correct,
        distractors: [wrong],
        entry: StepEntry.choices,
        answerFormat: AnswerFormat.string,
        diagram: WorkBoardSpec(
          story: '$hour:$mm $ctx',
          lines: [
            WorkLine(
              isAm ? 'before noon' : 'after noon',
              mark: DiagramMark.worked,
            ),
          ],
        ),
      ),
    ],
    // No trailing period after "a.m." / "p.m." — it doubled up.
    explanation: ['"$ctx" tells you it is $correct'],
  );
}

// ─────────────────────────────────────────────────────────────────────────
// length_diff_units (G2)
// ─────────────────────────────────────────────────────────────────────────

const _lengthScenarios = [
  ('pencil', 'eraser', 'cm'),
  ('marker', 'crayon', 'cm'),
  ('book', 'notebook', 'cm'),
  ('rope', 'string', 'cm'),
  ('table', 'chair', 'cm'),
];

/// "A pencil is 17 cm long. An eraser is 4 cm long. How much longer is
/// the pencil than the eraser?" → 13. Length difference word problem.
GeneratedQuestion lengthDiffUnits(Random rand) {
  final scenario = _lengthScenarios[rand.nextInt(_lengthScenarios.length)];
  final longer = scenario.$1;
  final shorter = scenario.$2;
  final unit = scenario.$3;
  late int a;
  late int b;
  do {
    a = rand.nextInt(80) + 10; // 10..89
    b = rand.nextInt(80) + 10;
  } while (a <= b || a - b < 2); // gap ≥ 2 so off-by-one distractors stay clean
  final correct = a - b;
  final prompt =
      'A $longer is $a $unit long. A $shorter is $b $unit long. '
      'How much longer is the $longer than the $shorter?';
  final distractors = integerDistractorsWith(
    correct,
    rand,
    misconception: a + b, // added instead of subtracted
  );
  return GeneratedQuestion(
    conceptId: 'length_diff_units',
    prompt: prompt,
    correctAnswer: '$correct',
    distractors: distractors,
    explanation: ['$a − $b = $correct $unit'],
    steps: _lengthDiffSteps(prompt, a, b, unit),
  );
}

/// Walk-through: choose the sum that finds a difference, then take the
/// tens away before the ones.
List<WalkthroughStep> _lengthDiffSteps(
  String story,
  int a,
  int b,
  String unit,
) {
  WalkthroughStep take(
    String prompt,
    int from,
    int by,
    List<WorkLine> done,
  ) => WalkthroughStep(
    prompt: prompt,
    answer: '${from - by}',
    distractors: stepDistractors([
      from + by,
      from - by + 10,
      from - by - 1,
    ], answer: from - by),
    diagram: WorkBoardSpec(
      story: story,
      lines: [
        ...done,
        WorkLine('$from − $by = ?', mark: DiagramMark.asking),
      ],
    ),
    practices: from <= 20 ? 'sub_within_20' : 'sub_within_100',
  );

  final ones = b % 10;
  final tens = b - ones;
  return [
    WalkthroughStep(
      prompt: '“How much longer” asks for the gap. Which finds it?',
      answer: '$a − $b',
      distractors: ['$a + $b', '$a × $b'],
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: WorkBoardSpec(
        story: story,
        storyHighlights: ['$a $unit', '$b $unit'],
      ),
    ),
    if (ones > 0) ...[
      take('$b is $tens and $ones. First take away the $tens.', a, tens, []),
      take('Now take away the other $ones.', a - tens, ones, [
        WorkLine('$a − $tens = ${a - tens}', mark: DiagramMark.worked),
      ]),
    ] else
      take('Take $b $unit off $a $unit. How many $unit are left?', a, b, []),
  ];
}

// ─────────────────────────────────────────────────────────────────────────
// triangle_inequality_recognize (G7)
// ─────────────────────────────────────────────────────────────────────────

/// "Can a triangle have sides of 3, 4, and 5?" → Yes / No. Three sides
/// form a triangle iff each side is < sum of the other two. 50% valid,
/// 50% invalid (one side ≥ sum of others) with a re-roll guard.
GeneratedQuestion triangleInequalityRecognize(Random rand) {
  final wantValid = rand.nextBool();
  late int a;
  late int b;
  late int c;
  while (true) {
    a = rand.nextInt(11) + 2; // 2..12
    b = rand.nextInt(11) + 2;
    c = rand.nextInt(11) + 2;
    final sides = [a, b, c]..sort();
    final isValid = sides[0] + sides[1] > sides[2];
    if (isValid == wantValid) break;
  }
  final correct = wantValid ? 'Yes' : 'No';
  final distractors = [
    if (wantValid) 'No' else 'Yes',
    'Only if it is a right triangle',
    'Only if it is equilateral',
  ];
  // The test on these sides: the two shorter ones, end to end, have to be
  // longer than the longest or they cannot meet above it.
  final sorted = [a, b, c]..sort();
  final reach = sorted[0] + sorted[1];
  final longest = sorted[2];
  final sidesLine = WorkLine('Sides: $a, $b, $c');
  return GeneratedQuestion(
    conceptId: 'triangle_inequality_recognize',
    prompt: 'Can a triangle have sides of length $a, $b, and $c?',
    correctAnswer: correct,
    answerFormat: AnswerFormat.string,
    distractors: distractors,
    steps: [
      WalkthroughStep(
        prompt: 'Add the two shortest sides. How long are they together?',
        answer: '$reach',
        distractors: stepDistractors([
          sorted[1] + longest, // added the two longest
          a + b + c, // added all three
          longest, // gave the longest side
        ], answer: reach),
        diagram: WorkBoardSpec(
          lines: [
            sidesLine,
            WorkLine(
              '${sorted[0]} + ${sorted[1]} = ?',
              mark: DiagramMark.asking,
            ),
          ],
        ),
      ),
      WalkthroughStep(
        prompt:
            'Together they must be longer than $longest. '
            'Can this be a triangle?',
        answer: correct,
        distractors: distractors,
        entry: StepEntry.choices,
        answerFormat: AnswerFormat.string,
        diagram: WorkBoardSpec(
          lines: [
            sidesLine,
            WorkLine(
              'Two shortest: ${sorted[0]} + ${sorted[1]} = $reach',
              mark: DiagramMark.worked,
            ),
            WorkLine('Longest: $longest', mark: DiagramMark.asking),
          ],
        ),
      ),
    ],
    explanation: [
      'Each side must be less than the sum of the other two.',
      if (wantValid)
        '$a < ${b + c}, $b < ${a + c}, $c < ${a + b} ✓'
      else
        'One side is at least the sum of the other two — no triangle.',
    ],
  );
}

// ─────────────────────────────────────────────────────────────────────────
// adjacent_angles (G7)
// ─────────────────────────────────────────────────────────────────────────

/// "Two adjacent angles share a side and together form a right angle
/// (or a straight line). One measures $a°. What is the other?" → 90−a
/// (or 180−a). Same arithmetic as complementary / supplementary but
/// surfaces the "adjacent angles share a side" framing.
GeneratedQuestion adjacentAngles(Random rand) {
  final isRight = rand.nextBool();
  final total = isRight ? 90 : 180;
  late int a;
  do {
    a = rand.nextInt(total - 1) + 1; // 1..(total-1)
  } while (a == total ~/ 2); // skip a == total/2 so distractor variety holds
  final correct = total - a;
  final figure = isRight ? 'right angle' : 'straight line';
  // First an arc over the whole figure; then the whole named and the
  // unknown part asked about.
  AngleSpec picture({required bool wholeFound}) => AngleSpec(
    rayAnglesDeg: [0, a, total],
    wedgeLabels: [
      AngleWedgeLabel(rayIndex: 0, label: '$a°'),
      AngleWedgeLabel(
        rayIndex: 1,
        label: '?',
        mark: wholeFound ? DiagramMark.asking : DiagramMark.none,
      ),
      AngleWedgeLabel(
        rayIndex: 0,
        toRayIndex: 2,
        label: wholeFound ? '$total°' : '',
        mark: wholeFound ? DiagramMark.worked : DiagramMark.asking,
      ),
    ],
  );
  return GeneratedQuestion(
    conceptId: 'adjacent_angles',
    prompt:
        'Two adjacent angles share a side and together form a $figure. '
        'One angle measures $a°. What is the other angle in degrees?',
    diagram: AngleSpec(
      // Right angle: rays at 0°, 90°. Straight line: rays at 0°, 180°.
      // Divider ray at a° splits the full wedge into a° and (total − a)°.
      rayAnglesDeg: [0, a, total],
      wedgeLabels: [
        AngleWedgeLabel(rayIndex: 0, label: '$a°'),
        const AngleWedgeLabel(rayIndex: 1, label: '?'),
      ],
    ),
    correctAnswer: '$correct',
    distractors: integerDistractorsWith(
      correct,
      rand,
      // Misconception: used the other total (right vs straight).
      misconception: (isRight ? 180 : 90) - a,
    ),
    explanation: [
      'The two angles together equal $total°.',
      '$total − $a = $correct.',
    ],
    steps: [
      WalkthroughStep(
        prompt:
            'The two angles together make a $figure. '
            'How many degrees is that?',
        answer: '$total',
        distractors: stepDistractors([
          if (isRight) 180 else 90,
          360,
          100,
        ], answer: total),
        diagram: picture(wholeFound: false),
      ),
      WalkthroughStep(
        prompt: 'Take $a° away from $total°. How big is the other angle?',
        answer: '$correct',
        distractors: stepDistractors([
          // Gave the known angle back.
          a,
          // Slipped a ten in the subtraction.
          correct + 10,
          if (correct > 10) correct - 10,
          // Added instead of taking away.
          total + a,
        ], answer: correct),
        diagram: picture(wholeFound: true),
      ),
    ],
  );
}

// ─────────────────────────────────────────────────────────────────────────
// exterior_angle_triangle (G8)
// ─────────────────────────────────────────────────────────────────────────

/// "Two angles of a triangle are $a° and $b°. How big is the exterior
/// angle at C?" → a + b (exterior angle theorem). Misconception: third interior
/// angle (180 − a − b).
GeneratedQuestion exteriorAngleTriangle(Random rand) {
  late int a;
  late int b;
  do {
    a = rand.nextInt(81) + 20; // 20..100
    b = rand.nextInt(81) + 20;
    // A third angle under 20° is too thin to write in.
  } while (a + b > 160);
  final correct = a + b;
  final third = 180 - a - b;
  TriangleAnglesSpec triangle({
    String? caption,
    String labelC = '',
    String? exteriorLabel = '?',
    DiagramMark known = DiagramMark.none,
    DiagramMark markC = DiagramMark.none,
    DiagramMark exterior = DiagramMark.none,
  }) => TriangleAnglesSpec(
    angleDegA: a,
    angleDegB: b,
    angleDegC: third,
    labelA: '$a°',
    labelB: '$b°',
    labelC: labelC,
    showExteriorAtC: true,
    exteriorLabelC: exteriorLabel,
    markA: known,
    markB: known,
    markC: markC,
    exteriorMarkC: exterior,
    caption: caption,
  );
  return GeneratedQuestion(
    conceptId: 'exterior_angle_triangle',
    prompt:
        'Two angles of a triangle are $a° and $b°. '
        'How big is the exterior angle at C?',
    diagram: TriangleAnglesSpec(
      angleDegA: a,
      angleDegB: b,
      angleDegC: third,
      labelA: '$a°',
      labelB: '$b°',
      // Interior C stays unlabelled; the '?' marks the exterior wedge —
      // the angle actually being asked for.
      labelC: '',
      showExteriorAtC: true,
      exteriorLabelC: '?',
    ),
    correctAnswer: '$correct',
    distractors: integerDistractorsWith(
      correct,
      rand,
      misconception: third, // gave the third interior angle
    ),
    explanation: [
      'Exterior angle = sum of the two remote interior angles.',
      '$a + $b = $correct.',
    ],
    // The long way round, so the rule is seen rather than told: the two
    // known angles leave C, and C leaves the exterior angle, which comes
    // out as the sum from the first step (still on the picture).
    steps: [
      WalkthroughStep(
        // Names the numbers: in a thin triangle the two labels crowd.
        prompt: 'Add the two angles you know. What is $a° + $b°?',
        answer: '$correct',
        distractors: stepDistractors([
          // Slipped a ten in the addition.
          correct + 10,
          correct - 10,
          // Took one from the other.
          (a - b).abs(),
        ], answer: correct),
        diagram: triangle(known: DiagramMark.asking),
      ),
      WalkthroughStep(
        prompt: 'All three angles add up to 180°. How big is angle C?',
        answer: '$third',
        distractors: stepDistractors([
          // Gave the sum back.
          correct,
          // Slipped a ten in the subtraction.
          third + 10,
          if (third > 10) third - 10,
          180 - a,
        ], answer: third),
        diagram: triangle(
          caption: '$correct° + C = 180°',
          labelC: '?',
          exteriorLabel: null,
          markC: DiagramMark.asking,
        ),
      ),
      WalkthroughStep(
        prompt:
            'C and the ? angle make a straight line (180°). '
            'How big is the ? angle?',
        answer: '$correct',
        distractors: stepDistractors([
          // Gave angle C back.
          third,
          // Slipped a ten in the subtraction.
          correct + 10,
          correct - 10,
          180 + third,
        ], answer: correct),
        diagram: triangle(
          caption: 'A + B = $correct°',
          labelC: '$third°',
          markC: DiagramMark.worked,
          exterior: DiagramMark.asking,
        ),
      ),
    ],
  );
}

// ─────────────────────────────────────────────────────────────────────────
// inspect_system_no_solution (G8)
// ─────────────────────────────────────────────────────────────────────────

/// Three-way classification of a system of two linear equations into
/// "one solution" / "no solution" / "infinitely many". Same logic as
/// solve_linear_eq_no_or_inf but on a SYSTEM rather than a single
/// equation. Distinct test: same slope + same intercept → infinite;
/// same slope + diff intercept → none; diff slope → one.
GeneratedQuestion inspectSystemNoSolution(Random rand) {
  final outcome = rand.nextInt(3); // 0 = one, 1 = none, 2 = infinite
  late int m1;
  late int m2;
  late int b1;
  late int b2;
  switch (outcome) {
    case 0:
      do {
        m1 = rand.nextInt(7) - 3; // -3..3
        m2 = rand.nextInt(7) - 3;
      } while (m1 == m2);
      b1 = rand.nextInt(11) - 5;
      b2 = rand.nextInt(11) - 5;
    case 1:
      m1 = m2 = rand.nextInt(5) + 1; // 1..5
      do {
        b1 = rand.nextInt(11) - 5;
        b2 = rand.nextInt(11) - 5;
      } while (b1 == b2);
    default: // 2
      m1 = m2 = rand.nextInt(5) + 1;
      b1 = b2 = rand.nextInt(11) - 5;
  }
  final correct = switch (outcome) {
    0 => 'Exactly one solution',
    1 => 'No solution',
    _ => 'Infinitely many solutions',
  };
  final distractors = <String>[
    'Exactly one solution',
    'No solution',
    'Infinitely many solutions',
    'Cannot tell',
  ]..removeWhere((s) => s == correct);
  return GeneratedQuestion(
    conceptId: 'inspect_system_no_solution',
    prompt:
        'How many solutions does this system have?\n'
        '• ${_fmtLine(m1, b1)}\n'
        '• ${_fmtLine(m2, b2)}',
    correctAnswer: correct,
    answerFormat: AnswerFormat.string,
    distractors: distractors,
    steps: _inspectSystemSteps(
      first: _fmtLine(m1, b1),
      second: _fmtLine(m2, b2),
      flatLine: m1 == 0 || m2 == 0,
      throughOrigin: b1 == 0 || b2 == 0,
      sameSlope: m1 == m2,
      sameIntercept: b1 == b2,
      correct: correct,
      distractors: distractors,
    ),
    explanation: [
      switch (outcome) {
        0 => 'The slopes differ, so the lines cross exactly once.',
        1 =>
          'Same slope but different intercepts — parallel lines '
              'that never meet.',
        _ => 'Same slope AND same intercept — the same line twice.',
      },
      'So: $correct.',
    ],
  );
}

/// Walk-through of `inspect_system_no_solution`: compare the slopes, then
/// (only when they match) the intercepts, then say how often such lines
/// meet.
List<WalkthroughStep> _inspectSystemSteps({
  required String first,
  required String second,
  required bool flatLine, // one line has no x part
  required bool throughOrigin, // one line has nothing after the x part
  required bool sameSlope,
  required bool sameIntercept,
  required String correct,
  required List<String> distractors,
}) {
  const worked = DiagramMark.worked;
  final equations = [WorkLine(first), WorkLine(second)];
  // The three real outcomes only.
  final outcomes = [
    for (final d in distractors)
      if (!d.startsWith('Cannot')) d,
  ];
  WalkthroughStep choose(
    String prompt,
    String answer,
    List<String> wrong,
    List<WorkLine> found,
  ) => WalkthroughStep(
    prompt: prompt,
    answer: answer,
    distractors: wrong,
    entry: StepEntry.choices,
    answerFormat: AnswerFormat.string,
    diagram: WorkBoardSpec(lines: [...equations, ...found]),
  );
  final slopes = choose(
    flatLine
        ? 'The x part gives the slope. No x means slope 0. '
              'Is it the same in both lines?'
        : 'The x part gives the slope. Is it the same in both lines?',
    sameSlope ? 'Same slope' : 'Different slopes',
    [if (sameSlope) 'Different slopes' else 'Same slope'],
    const [],
  );
  if (!sameSlope) {
    return [
      slopes,
      choose(
        'Different slopes: the lines cross once. How many solutions?',
        correct,
        outcomes,
        const [WorkLine('different slopes', mark: worked)],
      ),
    ];
  }
  return [
    slopes,
    choose(
      throughOrigin
          ? 'The part after x is the y-intercept. Nothing there means 0. '
                'Is it the same in both?'
          : 'The part after x is the y-intercept. Is it the same in both?',
      sameIntercept ? 'Same y-intercept' : 'Different y-intercepts',
      [if (sameIntercept) 'Different y-intercepts' else 'Same y-intercept'],
      const [WorkLine('same slope', mark: worked)],
    ),
    choose(
      sameIntercept
          ? 'Both are the same line: every point fits. How many solutions?'
          : 'Parallel lines never meet. How many solutions?',
      correct,
      outcomes,
      [
        WorkLine(
          sameIntercept
              ? 'same slope, same y-intercept'
              : 'same slope, different y-intercepts',
          mark: worked,
        ),
      ],
    ),
  ];
}

/// `y = 2x − 3`, `y = 2x`, `y = −3`: a part that is 0 is left out, except
/// in `y = 0`.
String _fmtLine(int m, int b) {
  if (m == 0) return b < 0 ? 'y = −${-b}' : 'y = $b';
  return 'y = ${_fmtMx(m)} ${_fmtB(b)}'.trim();
}

String _fmtMx(int m) {
  if (m == 1) return 'x';
  if (m == -1) return '−x';
  return m < 0 ? '−${-m}x' : '${m}x';
}

String _fmtB(int b) {
  if (b == 0) return '';
  return b < 0 ? '− ${-b}' : '+ $b';
}

// ─────────────────────────────────────────────────────────────────────────
// unit_rate_with_fractions (G7)
// ─────────────────────────────────────────────────────────────────────────

/// "Sam ran 1/2 kilometre in 1/4 hour. How many kilometres per hour did
/// Sam run?"
/// → 2. Distance and time are both fractions; the quotient is forced to
/// a small whole number so the kid sees a clean unit-rate result.
GeneratedQuestion unitRateWithFractions(Random rand) {
  // Build the answer first: rate ∈ {2, 3, 4, 5} distance-units per hour.
  final rate = rand.nextInt(4) + 2;
  // Pick a time fraction t = p/q with q ∈ {2, 3, 4}, p ∈ [1, q-1].
  final q = [2, 3, 4][rand.nextInt(3)];
  final p = rand.nextInt(q - 1) + 1; // 1..(q-1)
  final time = Fraction(p, q);
  // distance = rate × time, kept as a fraction (always proper-or-improper
  // canonical) so the prompt feels natural.
  final distance = Fraction(rate * p, q).reduce();
  final correct = '$rate';
  final timeStr = _renderFraction(time);
  final distanceStr = _renderFraction(distance);
  const unit = 'kilometres';
  // The time fraction is always proper (< 1 hour), so singular "hour" —
  // "in 1/2 hours" read like a typo.
  final ran = distanceStr == '1' ? 'kilometre' : unit;
  final prompt =
      'Sam ran $distanceStr $ran in $timeStr hour. '
      'How many $unit per hour did Sam run?';
  final distractors = integerDistractorsWith(
    rate,
    rand,
    // Misconception: multiplied instead of divided.
    misconception: distance.numerator * time.numerator,
  );
  return GeneratedQuestion(
    conceptId: 'unit_rate_with_fractions',
    prompt: prompt,
    correctAnswer: correct,
    distractors: distractors,
    steps: _unitRateSteps(prompt, distance, time.reduce(), rate),
    explanation: [
      'rate = distance ÷ time = $distanceStr ÷ $timeStr = $rate.',
    ],
  );
}

/// Up to three of [candidates] that differ in value from [piece] and from
/// each other.
List<String> _pieceSlips(Fraction piece, List<Fraction> candidates) {
  final out = <Fraction>[];
  for (final c in candidates) {
    if (out.length == 3) break;
    if (c.equalsByValue(piece) || out.any(c.equalsByValue)) continue;
    out.add(c);
  }
  return [for (final f in out) f.toCanonical()];
}

/// Walk-through: count the pieces of an hour, find how far Sam runs in one
/// piece, then in all of them.
List<WalkthroughStep> _unitRateSteps(
  String story,
  Fraction distance,
  Fraction time,
  int rate,
) {
  final p = time.numerator;
  final q = time.denominator;
  final piece = Fraction(rate, q).reduce();
  final distanceStr = _renderFraction(distance);
  // Top over bottom, as the kid typed it and as it is easiest to multiply.
  final pieceStr = piece.toCanonical();
  final timeStr = '$p/$q';
  final highlight = ['$timeStr hour'];
  final count = WorkLine('1 hour = $q × 1/$q hour', mark: DiagramMark.worked);
  // A mixed number is split up more easily as a top over a bottom.
  final improper = distanceStr.contains(' ')
      ? '$distanceStr = ${distance.toCanonical()}'
      : null;
  return [
    WalkthroughStep(
      prompt: 'How many 1/$q hours make 1 whole hour?',
      answer: '$q',
      distractors: stepDistractors([p, q * 2, 60], answer: q),
      diagram: WorkBoardSpec(story: story, storyHighlights: highlight),
    ),
    if (p > 1)
      WalkthroughStep(
        prompt:
            'Sam’s $timeStr hour is $p of those. How far in just 1/$q hour?',
        answer: piece.toCanonical(),
        distractors: _pieceSlips(piece, [
          distance,
          (distance * Fraction(p, 1)),
          Fraction(rate, 1),
          piece + Fraction(1, q),
        ]),
        answerFormat: AnswerFormat.fraction,
        diagram: WorkBoardSpec(
          story: story,
          storyHighlights: [
            '$distanceStr ${distanceStr == '1' ? 'kilometre' : 'kilometres'}',
          ],
          lines: [
            count,
            if (improper != null) WorkLine(improper),
            WorkLine(
              '${improper != null ? distance.toCanonical() : distanceStr}'
              ' ÷ $p = ?',
              mark: DiagramMark.asking,
            ),
          ],
        ),
      ),
    WalkthroughStep(
      prompt: 'Sam runs $pieceStr km in each 1/$q hour. How far in 1 hour?',
      answer: '$rate',
      distractors: stepDistractors([
        rate + q,
        distance.numerator * p,
        rate + 1,
      ], answer: rate),
      diagram: WorkBoardSpec(
        story: story,
        lines: [
          count,
          if (p > 1)
            WorkLine('1/$q hour: $pieceStr km', mark: DiagramMark.worked)
          else if (improper != null)
            WorkLine(improper),
          WorkLine('$q × $pieceStr = ?', mark: DiagramMark.asking),
        ],
      ),
    ),
  ];
}

String _renderFraction(Fraction f) {
  final s = f.reduce();
  if (s.denominator == 1) return '${s.numerator}';
  // Render mixed for improper fractions to read naturally as "1 1/2".
  if (s.numerator.abs() > s.denominator) {
    final whole = s.numerator ~/ s.denominator;
    final rem = s.numerator.abs() - whole.abs() * s.denominator;
    if (rem == 0) return '$whole';
    return '$whole $rem/${s.denominator}';
  }
  return '${s.numerator}/${s.denominator}';
}
