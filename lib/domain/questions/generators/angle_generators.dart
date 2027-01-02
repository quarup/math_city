import 'dart:math';

import 'package:math_city/domain/questions/diagram_spec.dart';
import 'package:math_city/domain/questions/distractors.dart';
import 'package:math_city/domain/questions/fraction.dart';
import 'package:math_city/domain/questions/generated_question.dart';

/// G4 angle generators built on the new Angle widget:
/// right_acute_obtuse_angle, angle_addition.
/// Plus the G3 `fraction_on_number_line` follow-up which rides on
/// the existing NumberLine widget.

List<String> _distinctStringDistractors(
  String correct,
  List<String> candidates,
) {
  final out = <String>[];
  final seen = <String>{correct};
  for (final c in candidates) {
    if (out.length >= 3) break;
    if (seen.add(c)) out.add(c);
  }
  if (out.length < 3) {
    throw StateError(
      'distractor pool exhausted; need 3 distinct vs "$correct", '
      'got ${out.length}: $out',
    );
  }
  return out.take(3).toList();
}

// ─────────────────────────────────────────────────────────────────────────
// right_acute_obtuse_angle (G4)
// ─────────────────────────────────────────────────────────────────────────

/// Classify a drawn angle as acute (< 90°), right (= 90°), or obtuse
/// (> 90°). CCSS 4.G.A.1.
///
/// Three classes drawn uniformly: acute ∈ [15, 85], right = 90, obtuse
/// ∈ [95, 165]. Reflex angles (> 180°) intentionally skipped — G4 doesn't
/// formally include them and the visual gets confusing.
GeneratedQuestion rightAcuteObtuseAngle(Random rand) {
  final kind = rand.nextInt(3); // 0 = acute, 1 = right, 2 = obtuse
  late int a;
  late String correct;
  switch (kind) {
    case 0:
      a = rand.nextInt(71) + 15; // 15..85
      correct = 'Acute';
    case 1:
      a = 90;
      correct = 'Right';
    default:
      a = rand.nextInt(71) + 95; // 95..165
      correct = 'Obtuse';
  }
  final questionDistractors = _distinctStringDistractors(correct, [
    if (correct != 'Acute') 'Acute',
    if (correct != 'Right') 'Right',
    if (correct != 'Obtuse') 'Obtuse',
    'Straight',
  ]);
  // Walk-through: hold the angle against a square corner. A third line
  // straight up makes the 90° corner to compare with.
  const smaller = 'Smaller than 90°';
  const exactly = 'Exactly 90°';
  const bigger = 'Bigger than 90°';
  final compared = switch (kind) {
    0 => smaller,
    1 => exactly,
    _ => bigger,
  };
  final againstCorner = switch (kind) {
    0 => AngleSpec(
      rayAnglesDeg: [0, a, 90],
      wedgeLabels: const [
        AngleWedgeLabel(rayIndex: 0, label: '?', mark: DiagramMark.asking),
        AngleWedgeLabel(rayIndex: 0, toRayIndex: 2, label: '90°'),
      ],
    ),
    1 => AngleSpec(
      rayAnglesDeg: [0, a],
      wedgeLabels: const [
        AngleWedgeLabel(rayIndex: 0, label: '?', mark: DiagramMark.asking),
      ],
    ),
    _ => AngleSpec(
      rayAnglesDeg: [0, 90, a],
      wedgeLabels: const [
        AngleWedgeLabel(rayIndex: 0, label: '90°'),
        AngleWedgeLabel(
          rayIndex: 0,
          toRayIndex: 2,
          label: '?',
          mark: DiagramMark.asking,
        ),
      ],
    ),
  };
  return GeneratedQuestion(
    conceptId: 'right_acute_obtuse_angle',
    prompt: 'How would you classify this angle?',
    diagram: AngleSpec(
      rayAnglesDeg: [0, a],
      wedgeLabels: const [AngleWedgeLabel(rayIndex: 0, label: '?')],
    ),
    correctAnswer: correct,
    distractors: questionDistractors,
    steps: [
      WalkthroughStep(
        prompt: 'A square corner is 90°. How big is the orange angle?',
        answer: compared,
        distractors: [
          for (final c in const [smaller, exactly, bigger])
            if (c != compared) c,
        ],
        entry: StepEntry.choices,
        answerFormat: AnswerFormat.string,
        diagram: againstCorner,
      ),
      WalkthroughStep(
        prompt: switch (kind) {
          0 => 'It is smaller than a square corner. What is it called?',
          1 => 'It is exactly a square corner. What is it called?',
          _ =>
            'It is bigger than a square corner, but not a straight line. '
                'What is it called?',
        },
        answer: correct,
        distractors: questionDistractors,
        entry: StepEntry.choices,
        answerFormat: AnswerFormat.string,
        diagram: AngleSpec(
          rayAnglesDeg: [0, a],
          wedgeLabels: [
            AngleWedgeLabel(
              rayIndex: 0,
              label: switch (kind) {
                0 => '< 90°',
                1 => '90°',
                _ => '> 90°',
              },
              mark: DiagramMark.worked,
            ),
          ],
        ),
      ),
    ],
    explanation: [
      'Acute: less than 90°. Right: exactly 90°. Obtuse: more than 90°.',
      'This angle measures $a°, so it is $correct.',
    ],
    answerFormat: AnswerFormat.string,
  );
}

// ─────────────────────────────────────────────────────────────────────────
// angle_addition (G4)
// ─────────────────────────────────────────────────────────────────────────

/// "An angle has been split into two adjacent angles measuring $a° and
/// $b°. What is the total angle measure?" → a + b. CCSS 4.MD.C.7.
GeneratedQuestion angleAddition(Random rand) {
  // a + b in [20, 170] so the total fits comfortably under a straight line
  // and both sub-angles are visibly non-trivial (≥ 10°).
  int a;
  int b;
  do {
    a = rand.nextInt(80) + 10; // 10..89
    b = rand.nextInt(80) + 10; // 10..89
  } while (a + b > 170 || a + b < 30 || (a + b) == 90 || (a + b) == 180);
  final correct = a + b;
  // The two parts as in the question, with the whole angle asked about on
  // an arc round both.
  final wholeAsked = AngleSpec(
    rayAnglesDeg: [0, a, a + b],
    wedgeLabels: [
      AngleWedgeLabel(rayIndex: 0, label: '$a°'),
      AngleWedgeLabel(rayIndex: 1, label: '$b°'),
      const AngleWedgeLabel(
        rayIndex: 0,
        toRayIndex: 2,
        label: '?',
        mark: DiagramMark.asking,
      ),
    ],
  );
  final hi = a > b ? a : b;
  final lo = a > b ? b : a;
  return GeneratedQuestion(
    conceptId: 'angle_addition',
    prompt:
        'An angle has been split into two adjacent angles measuring '
        '$a° and $b°. What is the total angle measure?',
    diagram: AngleSpec(
      rayAnglesDeg: [0, a, a + b],
      wedgeLabels: [
        AngleWedgeLabel(rayIndex: 0, label: '$a°'),
        AngleWedgeLabel(rayIndex: 1, label: '$b°'),
      ],
    ),
    correctAnswer: '$correct',
    distractors: integerDistractorsWith(
      correct,
      rand,
      // Misconception: subtracted instead of adding.
      misconception: (a - b).abs(),
    ),
    explanation: [
      'When two adjacent angles share a side, their measures add.',
      '$a° + $b° = $correct°.',
    ],
    steps: [
      WalkthroughStep(
        prompt: 'The ? angle is both parts together. How do you find it?',
        answer: '$a° + $b°',
        distractors: ['$hi° − $lo°', '$a° × $b°', '180° − $hi°'],
        entry: StepEntry.choices,
        answerFormat: AnswerFormat.string,
        diagram: wholeAsked,
      ),
      WalkthroughStep(
        prompt: 'What is $a° + $b°?',
        answer: '$correct',
        distractors: stepDistractors([
          // Slipped a ten in the addition.
          correct + 10,
          correct - 10,
          // Took one from the other.
          hi - lo,
        ], answer: correct),
        diagram: wholeAsked,
      ),
    ],
  );
}

// ─────────────────────────────────────────────────────────────────────────
// fraction_on_number_line (G3)
// ─────────────────────────────────────────────────────────────────────────

/// "What fraction is marked on the number line?" Number line spans 0..1
/// with the denominator as the number of divisions; the numerator marks
/// the highlighted tick. CCSS 3.NF.A.2.
///
/// Excludes numerator = denominator (= 1) and numerator = 0 so the
/// answer is a non-trivial proper fraction.
GeneratedQuestion fractionOnNumberLine(Random rand) {
  // Pick denom ∈ {2, 3, 4, 5, 6, 8}; numerator in [1, denom - 1].
  final d = [2, 3, 4, 5, 6, 8][rand.nextInt(6)];
  final n = rand.nextInt(d - 1) + 1; // 1..(d-1)
  final correct = '$n/$d';
  final value = n / d;
  return GeneratedQuestion(
    conceptId: 'fraction_on_number_line',
    prompt: 'What fraction is marked on the number line?',
    diagram: NumberLineSpec(
      min: 0,
      max: 1,
      divisions: d,
      markedPoints: [value],
    ),
    correctAnswer: correct,
    distractors: fractionDistractors(Fraction(n, d), [
      // Misconception: swapped numerator and denominator (only when n != d-n
      // so it doesn't collide with correct).
      if (n != d - n) '$d/$n',
      // Misconception: counted the wrong tick (read complementary). Only
      // when n != d/2 to avoid collision with correct.
      if (2 * n != d) '${d - n}/$d',
      // Misconception: counted from 1 instead of 0 (off-by-one).
      if (n + 1 < d) '${n + 1}/$d',
      if (n - 1 >= 1) '${n - 1}/$d',
      // Misconception: thought there are d±1 / d±2 divisions.
      '$n/${d + 1}',
      if (n < d - 1) '$n/${d - 1}',
      '$n/${d + 2}',
      // Last-resort fallbacks for degenerate cases (e.g. n=1, d=2).
      '${n + 2}/$d',
      '${n + 1}/${d + 1}',
      if (n - 1 >= 1) '${n - 1}/${d - 1}',
    ], rand),
    explanation: [
      'The line 0 to 1 is divided into $d equal parts.',
      'The mark is at the ${_ordinal(n)} tick → $n/$d.',
    ],
    answerFormat: AnswerFormat.fraction,
    // Graded by value: the 2nd tick of 4 is 2/4 and 1/2 alike, so a kid
    // naming the simpler fraction has read the line right. fractionDistractors
    // keeps every choice a distinct value, so no distractor grades correct.
    // (Default answerShape.any does the value comparison.)
    //
    // Walk-through: the two counts are typed straight into the fraction,
    // bottom first, as for `fraction_a_over_b`.
    steps: [
      WalkthroughStep(
        prompt: 'How many equal parts from 0 to 1?',
        answer: '$d',
        entry: StepEntry.inPlace,
        slot: FractionSlot.denominator,
        diagram: NumberLineSpec(
          min: 0,
          max: 1,
          divisions: d,
          markedPoints: [value],
          spans: const [
            NumberLineSpan(
              from: 0,
              to: 1,
              mark: DiagramMark.asking,
              label: '? parts',
            ),
          ],
        ),
      ),
      WalkthroughStep(
        prompt: 'How many of those parts from 0 to the dot?',
        answer: '$n',
        entry: StepEntry.inPlace,
        slot: FractionSlot.numerator,
        diagram: NumberLineSpec(
          min: 0,
          max: 1,
          divisions: d,
          markedPoints: [value],
          spans: [
            NumberLineSpan(
              from: 0,
              to: value,
              mark: DiagramMark.asking,
              label: '?',
            ),
            NumberLineSpan(
              from: 0,
              to: 1,
              mark: DiagramMark.worked,
              label: '$d parts',
            ),
          ],
        ),
      ),
    ],
  );
}

String _ordinal(int n) {
  if (n == 1) return '1st';
  if (n == 2) return '2nd';
  if (n == 3) return '3rd';
  return '${n}th';
}
