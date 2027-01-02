import 'dart:math';

import 'package:math_city/domain/questions/decimal.dart';
import 'package:math_city/domain/questions/diagram_spec.dart';
import 'package:math_city/domain/questions/distractors.dart';
import 'package:math_city/domain/questions/generated_question.dart';

/// Geometry generators — area + perimeter (Grades 3 & 6), angle
/// relationships (Grade 7 & 8), and π-bearing circles + 3D volumes.
///
/// Area/perimeter and circle/volume generators still work text-only —
/// the visual `Shape` / `Circle` widgets are follow-ups. Angle-relationship
/// generators (supplementary / complementary / vertical / triangle-angle-
/// sum) emit `AngleSpec` / `TriangleAnglesSpec` so the figure is shown.
/// `parallel_lines_transversal` still text-only pending a parallel-lines
/// widget.
///
/// **π convention (locked).** π is approximated as **3.14** (the K–8
/// CCSS standard). Generators that use π emit the answer as a
/// [Decimal] (canonical form, ≤ 2 fractional digits) and constrain
/// parameters so the exact computation with π = 3.14 terminates. The
/// "coefficient-of-π" form (`10π`) is high-school-and-up — out of
/// scope for v1.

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
// area_rectangle_formula (Grade 3)
// ─────────────────────────────────────────────────────────────────────────

/// A walk-through board for these text-only questions: the question stays
/// on top, then what the formula gave ([given]), what has been worked out
/// ([done]) and the line being asked about ([ask]).
WorkBoardSpec _geometryBoard(
  String story, {
  List<String> lit = const [],
  List<String> given = const [],
  List<String> done = const [],
  String? ask,
}) => WorkBoardSpec(
  story: story,
  storyHighlights: lit,
  lines: [
    for (final text in given) WorkLine(text),
    for (final text in done) WorkLine(text, mark: DiagramMark.worked),
    if (ask != null) WorkLine(ask, mark: DiagramMark.asking),
  ],
);

/// "A rectangle has length 7 and width 5. What is its area?" → 35.
/// Sides chosen so the product fits in [4, 144].
GeneratedQuestion areaRectangleFormula(Random rand) {
  final l = rand.nextInt(11) + 2; // 2..12
  final w = rand.nextInt(11) + 2; // 2..12
  final area = l * w;
  final correct = '$area';

  final candidates = <String>[
    // Misconception: perimeter (2l + 2w).
    '${2 * (l + w)}',
    // Misconception: l + w (semi-perimeter).
    '${l + w}',
    // Off-by-one in one dimension.
    '${(l + 1) * w}',
  ];

  final story = 'A rectangle has length $l and width $w. What is its area?';
  final steps = [
    WalkthroughStep(
      prompt:
          'Area is the squares that fill the inside. How do you count them?',
      answer: '$l × $w',
      // A wrong choice must not also count the squares: for 2 by 2,
      // "2 + 2" does, and for 4 by 4 (or 3 by 6) so does the perimeter sum.
      distractors: [
        if (l + w == area) '$l − $w' else '$l + $w',
        if (2 * (l + w) == area) '$l + $w + $l' else '$l + $w + $l + $w',
      ],
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: _geometryBoard(story, lit: ['length $l', 'width $w']),
    ),
    WalkthroughStep(
      prompt: '$w rows with $l squares in each. How many squares is that?',
      answer: correct,
      distractors: stepDistractors([
        2 * (l + w),
        l + w,
        area + l,
      ], answer: area),
      diagram: _geometryBoard(story, ask: '$l × $w = ?'),
      practices: l <= 10 && w <= 10 ? 'mult_facts_within_100' : null,
    ),
  ];

  return GeneratedQuestion(
    conceptId: 'area_rectangle_formula',
    prompt: story,
    correctAnswer: correct,
    distractors: _wholeDistractors(area, candidates, rand),
    steps: steps,
    explanation: [
      'Area = length × width.',
      '$l × $w = $area.',
    ],
  );
}

// ─────────────────────────────────────────────────────────────────────────
// perimeter_polygon (Grade 3)
// ─────────────────────────────────────────────────────────────────────────

/// Half the time: square (4 sides equal). Half the time: rectangle.
/// "A rectangle has length 7 and width 5. What is its perimeter?" → 24.
GeneratedQuestion perimeterPolygon(Random rand) {
  final isSquare = rand.nextBool();
  if (isSquare) {
    final s = rand.nextInt(19) + 2; // 2..20
    final p = 4 * s;
    final correct = '$p';
    final candidates = <String>[
      // Misconception: gave the side length.
      '$s',
      // Misconception: gave area (s²).
      '${s * s}',
      // Misconception: 3s.
      '${3 * s}',
    ];
    final story = 'A square has side length $s. What is its perimeter?';
    final around = '$s + $s + $s + $s';
    final steps = [
      WalkthroughStep(
        prompt: 'Perimeter is the walk all the way around. Which one is that?',
        answer: around,
        // For side 4, "4 × 4" (4 sides of 4) is the perimeter too.
        distractors: [
          if (s == 4) '$s + $s + $s' else '$s × $s',
          '$s + $s',
        ],
        entry: StepEntry.choices,
        answerFormat: AnswerFormat.string,
        diagram: _geometryBoard(story, lit: ['square', 'side length $s']),
      ),
      if (s <= 10)
        WalkthroughStep(
          prompt: 'Add up all 4 sides. How far around is the square?',
          answer: correct,
          distractors: stepDistractors([3 * s, 2 * s, s * s], answer: p),
          diagram: _geometryBoard(story, ask: '$around = ?'),
        )
      else ...[
        // Four two-digit numbers is too much for one step: two sides
        // first, then double.
        WalkthroughStep(
          prompt: 'Start with two of the sides. How far is that?',
          answer: '${2 * s}',
          distractors: stepDistractors([
            2 * s + 10,
            2 * s - 10,
            2 * s + 1,
          ], answer: 2 * s),
          diagram: _geometryBoard(
            story,
            given: ['$around = ?'],
            ask: '$s + $s = ?',
          ),
        ),
        WalkthroughStep(
          prompt: 'The other two sides are just as long. How far all the way?',
          answer: correct,
          distractors: stepDistractors([3 * s, 2 * s, p + 10], answer: p),
          diagram: _geometryBoard(
            story,
            done: ['$s + $s = ${2 * s}'],
            ask: '${2 * s} + ${2 * s} = ?',
          ),
        ),
      ],
    ];
    return GeneratedQuestion(
      conceptId: 'perimeter_polygon',
      prompt: story,
      steps: steps,
      correctAnswer: correct,
      distractors: _wholeDistractors(p, candidates, rand),
      explanation: [
        'Perimeter of a square = 4 × side.',
        '4 × $s = $p.',
      ],
    );
  } else {
    final l = rand.nextInt(15) + 2;
    final w = rand.nextInt(15) + 2;
    final p = 2 * (l + w);
    final correct = '$p';
    final candidates = <String>[
      // Misconception: l × w (area).
      '${l * w}',
      // Misconception: l + w (semi-perimeter).
      '${l + w}',
      // Off by 2.
      '${p + 2}',
    ];
    final story =
        'A rectangle has length $l and width $w. What is its perimeter?';
    final half = l + w;
    final steps = [
      WalkthroughStep(
        prompt: 'Perimeter is the walk all the way around. Which one is that?',
        answer: '$l + $w + $l + $w',
        // Where the area happens to equal the perimeter, "l × w" would
        // give the right number, so it is not offered as wrong.
        distractors: [
          if (l * w == p) '$l + $w + $l' else '$l × $w',
          '$l + $w',
        ],
        entry: StepEntry.choices,
        answerFormat: AnswerFormat.string,
        diagram: _geometryBoard(story, lit: ['length $l', 'width $w']),
      ),
      WalkthroughStep(
        prompt: 'Start with one long side and one short side. How far is that?',
        answer: '$half',
        distractors: stepDistractors([l * w, half + 1, half - 1], answer: half),
        diagram: _geometryBoard(story, ask: '$l + $w = ?'),
        practices: half <= 20 ? 'add_within_20' : null,
      ),
      WalkthroughStep(
        prompt: 'The other two sides are just as long. How far all the way?',
        answer: correct,
        distractors: stepDistractors([half, l * w, p + 2], answer: p),
        diagram: _geometryBoard(
          story,
          done: ['$l + $w = $half'],
          ask: '$half + $half = ?',
        ),
      ),
    ];
    return GeneratedQuestion(
      conceptId: 'perimeter_polygon',
      prompt: story,
      steps: steps,
      correctAnswer: correct,
      distractors: _wholeDistractors(p, candidates, rand),
      explanation: [
        'Perimeter = 2 × (length + width).',
        '2 × ($l + $w) = 2 × ${l + w} = $p.',
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────
// area_parallelogram (Grade 6)
// ─────────────────────────────────────────────────────────────────────────

/// "A parallelogram has base 6 and height 4. What is its area?" → 24.
/// Same formula as rectangle (base × height) but with the geometric
/// reminder that the side length is NOT what counts.
GeneratedQuestion areaParallelogram(Random rand) {
  final base = rand.nextInt(11) + 2; // 2..12
  final height = rand.nextInt(11) + 2;
  final area = base * height;
  final correct = '$area';

  final candidates = <String>[
    // Misconception: ½ × b × h (confused with triangle).
    '${(base * height) ~/ 2}',
    // Misconception: base + height.
    '${base + height}',
    // Misconception: 2 × (b + h) (perimeter-style).
    '${2 * (base + height)}',
  ];

  final story =
      'A parallelogram has base $base and height $height. '
      'What is its area?';
  final steps = [
    WalkthroughStep(
      prompt:
          'Cut off the orange piece and slide it to the other side. '
          'What shape do you get?',
      answer: 'a rectangle',
      distractors: const ['a triangle', 'a circle'],
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: _parallelogramSketch(base, height, slid: false),
    ),
    WalkthroughStep(
      prompt: 'Nothing was added or lost. What is the area of that rectangle?',
      answer: correct,
      distractors: stepDistractors([
        (base * height) ~/ 2,
        base + height,
        2 * (base + height),
      ], answer: area),
      diagram: _parallelogramSketch(
        base,
        height,
        slid: true,
        caption: [
          WorkLine('$base × $height = ?', mark: DiagramMark.asking),
        ],
      ),
      practices: 'area_rectangle_formula',
    ),
  ];

  return GeneratedQuestion(
    conceptId: 'area_parallelogram',
    prompt: story,
    correctAnswer: correct,
    distractors: _wholeDistractors(area, candidates, rand),
    steps: steps,
    explanation: [
      'Area of a parallelogram = base × height.',
      '$base × $height = $area.',
    ],
  );
}

// ─────────────────────────────────────────────────────────────────────────
// area_trapezoid (Grade 6)
// ─────────────────────────────────────────────────────────────────────────

/// "A trapezoid has parallel sides 4 and 6, and height 8. Area?" → 40.
/// Formula: ½ × (b1 + b2) × h. Generator re-rolls until (b1+b2)×h is
/// even, guaranteeing an integer answer.
GeneratedQuestion areaTrapezoid(Random rand) {
  late int b1;
  late int b2;
  late int h;
  do {
    b1 = rand.nextInt(9) + 2; // 2..10
    b2 = rand.nextInt(9) + 2;
    h = rand.nextInt(9) + 2;
  } while (b1 == b2 || ((b1 + b2) * h).isOdd);
  final area = ((b1 + b2) * h) ~/ 2;
  final correct = '$area';

  final candidates = <String>[
    // Misconception: (b1 + b2) × h (forgot the ½).
    '${(b1 + b2) * h}',
    // Misconception: b1 × b2 (wrong formula entirely).
    '${b1 * b2}',
    // Misconception: only one base.
    '${b1 * h}',
  ];

  final story =
      'A trapezoid has parallel sides of length $b1 and $b2, and '
      'height $h. What is its area?';
  final long = b1 + b2;
  final both = long * h;
  final steps = [
    WalkthroughStep(
      prompt:
          'Flip a copy and join it on. '
          'How long is the orange side, $b1 + $b2?',
      answer: '$long',
      distractors: stepDistractors([
        b1 * b2,
        max(b1, b2),
        long + 1,
      ], answer: long),
      diagram: _trapezoidSketch(b1, b2, h, side: DiagramMark.asking),
      practices: 'add_within_20',
    ),
    WalkthroughStep(
      prompt: 'The two make a parallelogram. What is its area?',
      answer: '$both',
      distractors: stepDistractors([
        long + h,
        area,
        both + h,
      ], answer: both),
      diagram: _trapezoidSketch(
        b1,
        b2,
        h,
        side: DiagramMark.worked,
        both: DiagramMark.asking,
        caption: [
          WorkLine('both: $long × $h = ?', mark: DiagramMark.asking),
        ],
      ),
      practices: 'area_parallelogram',
    ),
    WalkthroughStep(
      prompt: 'That is two trapezoids. What is the area of just one?',
      answer: correct,
      distractors: stepDistractors([both, b1 * h, area + 1], answer: area),
      diagram: _trapezoidSketch(
        b1,
        b2,
        h,
        side: DiagramMark.worked,
        one: DiagramMark.asking,
        caption: [
          WorkLine('both: $long × $h = $both', mark: DiagramMark.worked),
          WorkLine('half of $both = ?', mark: DiagramMark.asking),
        ],
      ),
    ),
  ];

  return GeneratedQuestion(
    conceptId: 'area_trapezoid',
    prompt: story,
    correctAnswer: correct,
    distractors: _wholeDistractors(area, candidates, rand),
    steps: steps,
    explanation: [
      'Area of a trapezoid = ½ × (b₁ + b₂) × h.',
      '½ × ($b1 + $b2) × $h = ½ × ${b1 + b2} × $h = $area.',
    ],
  );
}

// ─────────────────────────────────────────────────────────────────────────
// perimeter_unknown_side (Grade 3)
// ─────────────────────────────────────────────────────────────────────────

/// "A rectangle has perimeter 24 and length 8. What is its width?"
/// → 4. Given P and one side, recover the other.
GeneratedQuestion perimeterUnknownSide(Random rand) {
  final l = rand.nextInt(11) + 2; // 2..12
  final w = rand.nextInt(11) + 2;
  final p = 2 * (l + w);
  final correct = '$w';

  final candidates = <String>[
    // Misconception: gave the perimeter directly.
    '$p',
    // Misconception: gave the given side.
    '$l',
    // Misconception: subtracted but didn't ÷ 2.
    '${p - 2 * l}',
  ];

  final story =
      'A rectangle has perimeter $p and length $l. What is its width?';
  final half = p ~/ 2;
  final all = '$l + __ + $l + __ = $p';
  final steps = [
    WalkthroughStep(
      prompt:
          'Going around is 2 lengths and 2 widths. '
          'How much is 1 length and 1 width?',
      answer: '$half',
      distractors: stepDistractors([p - l, p - 2 * l, p], answer: half),
      diagram: _geometryBoard(
        story,
        lit: ['perimeter $p'],
        given: [all],
        ask: 'half of $p = ?',
      ),
    ),
    WalkthroughStep(
      prompt: 'One length and one width make $half. How wide is it?',
      answer: correct,
      distractors: stepDistractors([half + l, half, l], answer: w),
      diagram: _geometryBoard(
        story,
        lit: ['length $l'],
        given: [all],
        done: ['half of $p = $half'],
        ask: '$l + ? = $half',
      ),
      practices: half <= 20 ? 'sub_within_20' : null,
    ),
  ];

  return GeneratedQuestion(
    conceptId: 'perimeter_unknown_side',
    prompt: story,
    correctAnswer: correct,
    distractors: _wholeDistractors(w, candidates, rand),
    steps: steps,
    explanation: [
      'Perimeter = 2 × (length + width).',
      'So length + width = $p ÷ 2 = ${p ~/ 2}.',
      'Width = ${p ~/ 2} − $l = $w.',
    ],
  );
}

// ─────────────────────────────────────────────────────────────────────────
// area_triangle (Grade 6)
// ─────────────────────────────────────────────────────────────────────────

/// "A triangle has base 8 and height 5. What is its area?" → 20.
/// Base × height is always even so the ÷2 is exact.
GeneratedQuestion areaTriangle(Random rand) {
  // Need base × height to be even. Force at least one of them to be even.
  late int base;
  late int height;
  do {
    base = rand.nextInt(11) + 2; // 2..12
    height = rand.nextInt(11) + 2;
  } while ((base * height).isOdd);
  final area = (base * height) ~/ 2;
  final correct = '$area';

  final candidates = <String>[
    // Misconception: forgot to divide by 2 (full rectangle).
    '${base * height}',
    // Misconception: added base + height.
    '${base + height}',
    // Off-by-one.
    '${area + 1}',
  ];

  final story =
      'A triangle has base $base and height $height. What is its area?';
  final box = base * height;
  final boxLine = 'rectangle: $base × $height = $box';
  final steps = [
    WalkthroughStep(
      prompt:
          'This rectangle just fits around the triangle. '
          'What is its area?',
      answer: '$box',
      distractors: stepDistractors([
        base + height,
        2 * (base + height),
        area,
      ], answer: box),
      diagram: _triangleSketch(
        base,
        height,
        box: DiagramMark.asking,
        caption: [
          WorkLine(
            'rectangle: $base × $height = ?',
            mark: DiagramMark.asking,
          ),
        ],
      ),
      practices: 'area_rectangle_formula',
    ),
    WalkthroughStep(
      prompt: 'How much of that rectangle does the triangle fill?',
      answer: 'half of it',
      distractors: const ['all of it', 'twice as much'],
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: _triangleSketch(
        base,
        height,
        box: DiagramMark.worked,
        triangle: DiagramMark.asking,
        caption: [WorkLine(boxLine, mark: DiagramMark.worked)],
      ),
    ),
    WalkthroughStep(
      prompt: 'So what is the area of the triangle?',
      answer: correct,
      distractors: stepDistractors([
        box,
        base + height,
        area + 1,
      ], answer: area),
      diagram: _triangleSketch(
        base,
        height,
        box: DiagramMark.worked,
        triangle: DiagramMark.asking,
        caption: [
          WorkLine(boxLine, mark: DiagramMark.worked),
          WorkLine('half of $box = ?', mark: DiagramMark.asking),
        ],
      ),
    ),
  ];

  return GeneratedQuestion(
    conceptId: 'area_triangle',
    prompt: story,
    correctAnswer: correct,
    distractors: _wholeDistractors(area, candidates, rand),
    steps: steps,
    explanation: [
      'Area of a triangle = ½ × base × height.',
      '½ × $base × $height = ${base * height} ÷ 2 = $area.',
    ],
  );
}

// ─────────────────────────────────────────────────────────────────────────
// supplementary_angles (Grade 7)
// ─────────────────────────────────────────────────────────────────────────

/// "Two angles are supplementary. One is 65°. What is the other?" → 115°.
/// Diagram: three rays from a vertex forming a straight line, the
/// adjacent pair labelled `a°` and `?`.
/// Walk-through for "two angles fill a straight line or a right angle, one
/// is [a]°": name the whole ([total]°), then take the known part away. The
/// question's `?` sits after ray [unknownRay] of [rays]; the part worked
/// out is always the one after the second ray.
List<WalkthroughStep> _anglePartSteps({
  required int a,
  required int total,
  required List<int> rays,
  required String wholePrompt,
  required String partPrompt,
  // Only handed on to `_wholeDistractors`, which draws nothing from it.
  required Random rand,
  int unknownRay = 1,
}) {
  final b = total - a;
  // First the question's own picture with an arc over the whole; then the
  // whole named and the part next to the known angle asked about.
  AngleSpec picture({required bool wholeFound}) => AngleSpec(
    rayAnglesDeg: rays,
    wedgeLabels: [
      AngleWedgeLabel(rayIndex: 0, label: '$a°'),
      if (wholeFound)
        const AngleWedgeLabel(
          rayIndex: 1,
          label: '?',
          mark: DiagramMark.asking,
        )
      else
        AngleWedgeLabel(rayIndex: unknownRay, label: '?'),
      AngleWedgeLabel(
        rayIndex: 0,
        toRayIndex: 2,
        label: wholeFound ? '$total°' : '',
        mark: wholeFound ? DiagramMark.worked : DiagramMark.asking,
      ),
    ],
  );
  return [
    WalkthroughStep(
      prompt: wholePrompt,
      answer: '$total',
      distractors: _wholeDistractors(total, [
        '${total == 180 ? 90 : 180}',
        '360',
        '100',
      ], rand),
      diagram: picture(wholeFound: false),
    ),
    WalkthroughStep(
      prompt: partPrompt,
      answer: '$b',
      distractors: _wholeDistractors(b, [
        // Gave the known angle back.
        '$a',
        // Slipped a ten in the subtraction.
        '${b + 10}',
        if (b > 10) '${b - 10}',
        // Added instead of taking away.
        '${total + a}',
      ], rand),
      diagram: picture(wholeFound: true),
    ),
  ];
}

GeneratedQuestion supplementaryAngles(Random rand) {
  // Pick angle1 in [10, 170] excluding 90 (would give a == b = 90°).
  int a;
  do {
    a = rand.nextInt(161) + 10; // 10..170
  } while (a == 90);
  final b = 180 - a;
  final correct = '$b';

  final candidates = <String>[
    // Misconception: used complementary (90 − a) — only valid when a < 90.
    if (a < 90) '${90 - a}',
    // Misconception: gave the same angle back.
    '$a',
    // Misconception: used 360 (angles around a point).
    '${360 - a}',
    // Misconception: doubled the original.
    '${2 * a}',
  ];

  return GeneratedQuestion(
    conceptId: 'supplementary_angles',
    prompt: 'Two angles are supplementary. One is $a°. What is the other?',
    diagram: AngleSpec(
      // Straight line: ray at 0° + ray at 180°; the divider ray at a°
      // splits it into the known angle (left wedge, a°) and the unknown
      // angle (right wedge, ?).
      rayAnglesDeg: [0, a, 180],
      wedgeLabels: [
        AngleWedgeLabel(rayIndex: 0, label: '$a°'),
        const AngleWedgeLabel(rayIndex: 1, label: '?'),
      ],
    ),
    correctAnswer: correct,
    distractors: _wholeDistractors(b, candidates, rand),
    explanation: [
      'Supplementary angles add up to 180°.',
      'Other = 180° − $a° = $b°.',
    ],
    steps: _anglePartSteps(
      a: a,
      total: 180,
      rays: [0, a, 180],
      wholePrompt:
          'Supplementary angles make a straight line. '
          'How many degrees is a straight line?',
      partPrompt: 'Take $a° away from 180°. How big is the other angle?',
      rand: rand,
    ),
  );
}

// ─────────────────────────────────────────────────────────────────────────
// complementary_angles (Grade 7)
// ─────────────────────────────────────────────────────────────────────────

/// "Two angles are complementary. One is 35°. What is the other?" → 55°.
GeneratedQuestion complementaryAngles(Random rand) {
  // Pick angle1 in [10, 80] excluding 45 (would give a == b = 45°).
  int a;
  do {
    a = rand.nextInt(71) + 10; // 10..80
  } while (a == 45);
  final b = 90 - a;
  final correct = '$b';

  final candidates = <String>[
    // Misconception: used supplementary (180 − a).
    '${180 - a}',
    // Misconception: gave the same angle back.
    '$a',
    // Misconception: added instead of subtracted.
    '${90 + a}',
  ];

  return GeneratedQuestion(
    conceptId: 'complementary_angles',
    prompt: 'Two angles are complementary. One is $a°. What is the other?',
    diagram: AngleSpec(
      // Right angle: ray at 0° + ray at 90°; the divider ray at a°
      // splits the 90° wedge into a° and (90 − a)°.
      rayAnglesDeg: [0, a, 90],
      wedgeLabels: [
        AngleWedgeLabel(rayIndex: 0, label: '$a°'),
        const AngleWedgeLabel(rayIndex: 1, label: '?'),
      ],
    ),
    correctAnswer: correct,
    distractors: _wholeDistractors(b, candidates, rand),
    explanation: [
      'Complementary angles add up to 90°.',
      'Other = 90° − $a° = $b°.',
    ],
    steps: _anglePartSteps(
      a: a,
      total: 90,
      rays: [0, a, 90],
      wholePrompt:
          'Complementary angles make a right angle. '
          'How many degrees is a right angle?',
      partPrompt: 'Take $a° away from 90°. How big is the other angle?',
      rand: rand,
    ),
  );
}

// ─────────────────────────────────────────────────────────────────────────
// vertical_angles (Grade 7)
// ─────────────────────────────────────────────────────────────────────────

/// Two intersecting lines form four angles. Two adjacent angles form a
/// linear pair (sum to 180°); two opposite (vertical) angles are equal.
/// Half the questions ask for the vertical angle (= a); half ask for an
/// adjacent angle (= 180° − a).
/// Walk-through for two crossing lines with one angle of [a]°. The angle
/// next to it is what is left of a straight line. The vertical angle is
/// found the same way once more, from the other line, so the kid sees why
/// it comes out equal instead of being told.
List<WalkthroughStep> _verticalAngleSteps({
  required int a,
  required bool askVertical,
  required Random rand,
}) {
  final rays = [0, a, 180, (a + 180) % 360];
  final next = 180 - a;
  final first = _anglePartSteps(
    a: a,
    total: 180,
    rays: rays,
    wholePrompt: askVertical
        ? '$a° and the angle next to it make a straight line. '
              'How many degrees is that?'
        : '$a° and the ? angle make a straight line. '
              'How many degrees is that?',
    partPrompt: askVertical
        ? 'Take $a° away from 180°. How big is the angle next to $a°?'
        : 'Take $a° away from 180°. How big is the ? angle?',
    rand: rand,
    unknownRay: askVertical ? 2 : 1,
  );
  if (!askVertical) return first;
  return [
    ...first,
    WalkthroughStep(
      prompt:
          '$next° + ? = 180° too, so vertical (opposite) angles are equal. '
          'How big is the ? angle?',
      answer: '$a',
      distractors: _wholeDistractors(a, [
        // Stopped at the angle next to it.
        '$next',
        // Slipped a ten in the subtraction.
        '${a + 10}',
        if (a > 10) '${a - 10}',
        '${180 + next}',
      ], rand),
      diagram: AngleSpec(
        rayAnglesDeg: rays,
        wedgeLabels: [
          AngleWedgeLabel(rayIndex: 0, label: '$a°'),
          AngleWedgeLabel(
            rayIndex: 1,
            label: '$next°',
            mark: DiagramMark.worked,
          ),
          const AngleWedgeLabel(
            rayIndex: 2,
            label: '?',
            mark: DiagramMark.asking,
          ),
          // The other line: from the second ray round to the fourth.
          const AngleWedgeLabel(
            rayIndex: 1,
            toRayIndex: 3,
            label: '180°',
            mark: DiagramMark.worked,
          ),
        ],
      ),
    ),
  ];
}

GeneratedQuestion verticalAngles(Random rand) {
  int a;
  do {
    a = rand.nextInt(161) + 10; // 10..170
  } while (a == 90);
  final askVertical = rand.nextBool();
  final answer = askVertical ? a : 180 - a;
  final relation = askVertical ? 'vertical to' : 'adjacent to';
  final correct = '$answer';

  final candidates = <String>[
    // Misconception: confused vertical and adjacent — gave the *other* answer.
    '${askVertical ? 180 - a : a}',
    // Misconception: used 360 (whole turn).
    '${360 - a}',
    // Misconception: used 90 (right angle).
    '${(90 - a).abs()}',
  ];

  return GeneratedQuestion(
    conceptId: 'vertical_angles',
    prompt:
        'One angle is $a°. What is the angle '
        '$relation it?',
    diagram: AngleSpec(
      // Two crossing lines = 4 rays. The east-going ray at 0° and the
      // ray at a° form the "given" wedge (a°). The vertical wedge is
      // between rays 2 and 3 (opposite); the adjacent wedges are 1 and 3.
      rayAnglesDeg: [0, a, 180, (a + 180) % 360],
      wedgeLabels: [
        AngleWedgeLabel(rayIndex: 0, label: '$a°'),
        AngleWedgeLabel(rayIndex: askVertical ? 2 : 1, label: '?'),
      ],
    ),
    correctAnswer: correct,
    distractors: _wholeDistractors(answer, candidates, rand),
    explanation: [
      'Vertical (opposite) angles are equal.',
      'Adjacent angles on a straight line add to 180°.',
      if (askVertical)
        'The vertical angle equals $a°.'
      else
        'The adjacent angle is 180° − $a° = ${180 - a}°.',
    ],
    steps: _verticalAngleSteps(a: a, askVertical: askVertical, rand: rand),
  );
}

// ─────────────────────────────────────────────────────────────────────────
// triangle_angle_sum (Grade 8)
// ─────────────────────────────────────────────────────────────────────────

/// "A triangle has angles 35° and 75°. What is the third angle?" → 70°.
GeneratedQuestion triangleAngleSum(Random rand) {
  int a;
  int b;
  do {
    a = rand.nextInt(151) + 10; // 10..160
    b = rand.nextInt(151) + 10;
    // Under 20° a corner is too thin to write its angle in.
  } while (a < 20 || b < 20 || a + b > 160 || a + b == 90);
  final c = 180 - a - b;
  final correct = '$c';

  final candidates = <String>[
    // Misconception: used 90° sum.
    if (a + b < 90) '${90 - a - b}',
    // Misconception: used 360° sum.
    '${360 - a - b}',
    // Misconception: gave a + b (sum, not third angle).
    '${a + b}',
    // Misconception: 180 - max(a, b) only.
    '${180 - (a > b ? a : b)}',
  ];

  TriangleAnglesSpec triangle({
    String? caption,
    DiagramMark captionMark = DiagramMark.worked,
    DiagramMark markA = DiagramMark.none,
    DiagramMark markB = DiagramMark.none,
    DiagramMark markC = DiagramMark.none,
  }) => TriangleAnglesSpec(
    angleDegA: a,
    angleDegB: b,
    angleDegC: c,
    labelA: '$a°',
    labelB: '$b°',
    labelC: '?',
    markA: markA,
    markB: markB,
    markC: markC,
    caption: caption,
    captionMark: captionMark,
  );

  return GeneratedQuestion(
    conceptId: 'triangle_angle_sum',
    prompt: 'A triangle has angles $a° and $b°. What is the third angle?',
    diagram: triangle(),
    correctAnswer: correct,
    distractors: _wholeDistractors(c, candidates, rand),
    explanation: [
      'The three angles of a triangle add up to 180°.',
      'Third = 180° − $a° − $b° = $c°.',
    ],
    steps: [
      WalkthroughStep(
        prompt: 'What do the three angles of a triangle add up to?',
        answer: '180',
        distractors: const ['90', '360', '100'],
        diagram: triangle(
          caption: 'A + B + C = ?',
          captionMark: DiagramMark.asking,
        ),
      ),
      WalkthroughStep(
        // Names the numbers: in a thin triangle the two labels crowd.
        prompt: 'Add the two angles you know. What is $a° + $b°?',
        answer: '${a + b}',
        distractors: _wholeDistractors(a + b, [
          // Slipped a ten in the addition.
          '${a + b + 10}',
          '${a + b - 10}',
          // Took one from the other.
          '${(a - b).abs()}',
        ], rand),
        diagram: triangle(
          caption: 'A + B + C = 180°',
          markA: DiagramMark.asking,
          markB: DiagramMark.asking,
        ),
      ),
      WalkthroughStep(
        prompt: 'Take ${a + b}° away from 180°. How big is angle C?',
        answer: correct,
        distractors: _wholeDistractors(c, [
          // Gave the sum of the two known angles back.
          '${a + b}',
          // Slipped a ten in the subtraction.
          '${c + 10}',
          if (c > 10) '${c - 10}',
          '${180 - (a > b ? a : b)}',
        ], rand),
        diagram: triangle(
          caption: '${a + b}° + C = 180°',
          markC: DiagramMark.asking,
        ),
      ),
    ],
  );
}

// ─────────────────────────────────────────────────────────────────────────
// parallel_lines_transversal (Grade 8)
// ─────────────────────────────────────────────────────────────────────────

/// "Two parallel lines are cut by a transversal. One angle is 65°. What
/// is the *corresponding* angle?" → 65°.
///
/// Four relationship types are sampled uniformly. Three are equal-angle
/// (corresponding, alternate interior, alternate exterior); one is
/// supplementary (co-interior / same-side interior).
GeneratedQuestion parallelLinesTransversal(Random rand) {
  int a;
  do {
    a = rand.nextInt(141) + 20; // 20..160
  } while (a == 90);
  const relations = <String>[
    'corresponding',
    'alternate interior',
    'alternate exterior',
    'co-interior',
  ];
  final relation = relations[rand.nextInt(relations.length)];
  final isSupplementary = relation == 'co-interior';
  final answer = isSupplementary ? 180 - a : a;
  final correct = '$answer';

  final candidates = <String>[
    // Misconception: applied the *other* rule.
    '${isSupplementary ? a : 180 - a}',
    // Misconception: complementary.
    if (a < 90) '${90 - a}',
    // Near-misses. (360 − a was here once, but no angle at a
    // transversal crossing exceeds 180° — it was eliminable on sight.)
    '${answer + 10}',
    '${answer - 10}',
  ];

  final story =
      'Two parallel lines are cut by a transversal. One angle is $a°. '
      'What is the $relation angle?';
  final where = switch (relation) {
    'corresponding' =>
      'Corresponding angles sit in the same spot at each crossing.',
    'alternate interior' =>
      'Alternate interior angles are between the lines, on opposite sides.',
    'alternate exterior' =>
      'Alternate exterior angles are outside the lines, on opposite sides.',
    _ => 'Co-interior angles are between the lines, on the same side.',
  };
  final rule = isSupplementary ? 'add to 180°' : 'are equal';
  final steps = [
    WalkthroughStep(
      prompt: '$where How are they related?',
      answer: isSupplementary ? 'they add to 180°' : 'they are equal',
      distractors: [
        if (isSupplementary) 'they are equal' else 'they add to 180°',
        'they add to 90°',
      ],
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: _transversalSketch(a, relation),
    ),
    WalkthroughStep(
      prompt: 'So how many degrees is the other angle?',
      answer: correct,
      distractors: stepDistractors([
        if (isSupplementary) a else 180 - a,
        if (a < 90) 90 - a,
        answer + 10,
      ], answer: answer),
      diagram: _transversalSketch(
        a,
        relation,
        caption: [WorkLine('the two angles $rule', mark: DiagramMark.worked)],
      ),
    ),
  ];

  return GeneratedQuestion(
    conceptId: 'parallel_lines_transversal',
    prompt: story,
    correctAnswer: correct,
    distractors: _wholeDistractors(answer, candidates, rand),
    steps: steps,
    explanation: [
      if (isSupplementary)
        'Co-interior (same-side interior) angles add up to 180°.'
      else
        'When lines are parallel, $relation angles are equal.',
      if (isSupplementary)
        'Other = 180° − $a° = ${180 - a}°.'
      else
        'Other = $a°.',
    ],
  );
}

// ─────────────────────────────────────────────────────────────────────────
// π-bearing generators — shared helpers
// ─────────────────────────────────────────────────────────────────────────

// π = 3.14 represented as a (scaled, scale) pair so all arithmetic stays
// in integers and the answer is always an exact terminating decimal.
const _piScaled = 314; // 3.14
const _piScale = 2;

/// Three distinct decimal-canonical-string distractors that differ from
/// [correct]. Falls back to nudging [correct] by ±i × 0.01.
List<String> _decimalDistractors(
  Decimal correct,
  List<Decimal> candidates,
) {
  final out = <String>[];
  final correctStr = correct.toCanonical();
  final seen = <String>{correctStr};
  for (final c in candidates) {
    if (out.length >= 3) break;
    final s = c.toCanonical();
    if (seen.add(s)) out.add(s);
  }
  // Fallback: tweak the scaled value by ±i so the magnitude differs.
  for (var i = 1; out.length < 3 && i < 50; i++) {
    for (final delta in <int>[i, -i]) {
      final tweaked = Decimal(correct.scaled + delta, correct.scale);
      if (tweaked.scaled <= 0) continue;
      final s = tweaked.toCanonical();
      if (seen.add(s)) out.add(s);
      if (out.length >= 3) break;
    }
  }
  return out.take(3).toList();
}

/// The last steps of a circle's walk-through: 3.14 × [n], one digit of
/// 3.14 at a time, so that no step needs paper, then the parts together.
/// Times 1, 10 or 100 is a single step. [slips] are the wrong answers of
/// the question itself.
List<WalkthroughStep> _timesPiSteps(
  int n,
  Decimal correct,
  List<Decimal> slips,
) {
  const asking = DiagramMark.asking;
  const worked = DiagramMark.worked;
  final problem = WorkLine('3.14 × $n');
  WalkthroughStep last(String prompt, List<WorkLine> lines) => WalkthroughStep(
    prompt: prompt,
    answer: correct.toCanonical(),
    distractors: _decimalDistractors(correct, slips),
    answerFormat: AnswerFormat.decimal,
    diagram: WorkBoardSpec(lines: lines),
  );
  if (n == 1 || n == 10 || n == 100) {
    return [
      last('Now times π, which is about 3.14. What do you get?', [
        WorkLine('3.14 × $n = ?', mark: asking),
      ]),
    ];
  }

  // 3.14 is 3, 0.1 and 0.04; times a one-digit number, 0.14 in one go.
  final parts = [
    Decimal(3, 0),
    if (n < 10) Decimal(14, 2) else ...[Decimal(1, 1), Decimal(4, 2)],
  ];
  final done = <WorkLine>[];
  final products = <String>[];
  final steps = <WalkthroughStep>[];
  for (final (i, part) in parts.indexed) {
    final product = part * Decimal(n, 0);
    steps.add(
      WalkthroughStep(
        prompt: i == 0
            ? 'π is about 3.14. Times it in parts: first the 3.'
            : 'Now times the $part. What is that?',
        answer: product.toCanonical(),
        distractors: _decimalDistractors(product, [
          // The point one place out, either way.
          Decimal(product.scaled, product.scale + 1),
          Decimal(product.scaled * 10, product.scale),
          part + Decimal(n, 0), // added
        ]),
        answerFormat: AnswerFormat.decimal,
        diagram: WorkBoardSpec(
          lines: [
            problem,
            ...done,
            WorkLine('$part × $n = ?', mark: asking),
          ],
        ),
      ),
    );
    done.add(WorkLine('$part × $n = $product', mark: worked));
    products.add('$product');
  }
  return [
    ...steps,
    last('Put the parts together. What is the answer?', [
      ...done,
      WorkLine('${products.join(' + ')} = ?', mark: asking),
    ]),
  ];
}

// ─────────────────────────────────────────────────────────────────────────
// circle_circumference (Grade 7)
// ─────────────────────────────────────────────────────────────────────────

/// "What is the circumference of a circle with radius 5? Use π ≈ 3.14."
/// → 31.4. C = 2πr; with r ∈ [1, 12] and π = 3.14 the answer always
/// terminates at ≤ 1 decimal place.
GeneratedQuestion circleCircumference(Random rand) {
  final r = rand.nextInt(12) + 1; // 1..12
  // C = 2πr → scaled = 2 × 314 × r at scale 2
  final correct = Decimal(2 * _piScaled * r, _piScale);

  final candidates = <Decimal>[
    // Misconception: forgot ×2 — used πr (treated diameter as circumference).
    Decimal(_piScaled * r, _piScale),
    // Misconception: confused with area πr².
    Decimal(_piScaled * r * r, _piScale),
    // Misconception: dropped π entirely — gave 2r (diameter).
    Decimal(2 * r, 0),
    // Misconception: used 4πr.
    Decimal(4 * _piScaled * r, _piScale),
  ];

  return GeneratedQuestion(
    conceptId: 'circle_circumference',
    prompt: 'What is the circumference of this circle? Use π ≈ 3.14.',
    diagram: CircleSpec(radius: r),
    correctAnswer: correct.toCanonical(),
    distractors: _decimalDistractors(correct, candidates),
    explanation: [
      'Circumference = 2 × π × r.',
      '2 × 3.14 × $r = ${correct.toCanonical()}.',
    ],
    answerFormat: AnswerFormat.decimal,
    steps: [
      WalkthroughStep(
        prompt:
            'The circumference is the distance around. Which rule finds it?',
        answer: '2 × π × r',
        distractors: const ['π × r × r', '2 × r', 'π × r'],
        entry: StepEntry.choices,
        answerFormat: AnswerFormat.string,
        diagram: CircleSpec(radius: r, rimMark: DiagramMark.asking),
      ),
      WalkthroughStep(
        prompt:
            'Start with 2 × r, the line all the way across. What is 2 × $r?',
        answer: '${2 * r}',
        // Slips: took r itself, added 2 instead, doubled twice.
        distractors: [
          '$r',
          '${r == 2 ? 5 : r + 2}',
          '${4 * r}',
        ],
        diagram: CircleSpec(radius: r, diameterMark: DiagramMark.asking),
      ),
      ..._timesPiSteps(2 * r, correct, candidates),
    ],
  );
}

// ─────────────────────────────────────────────────────────────────────────
// area_circle (Grade 7)
// ─────────────────────────────────────────────────────────────────────────

/// "What is the area of a circle with radius 5? Use π ≈ 3.14." → 78.5.
/// A = πr²; with r ∈ [1, 12] and π = 3.14 the answer always terminates.
GeneratedQuestion areaCircle(Random rand) {
  final r = rand.nextInt(12) + 1; // 1..12
  // A = πr² → scaled = 314 × r × r at scale 2
  final correct = Decimal(_piScaled * r * r, _piScale);

  final candidates = <Decimal>[
    // Misconception: confused with circumference 2πr.
    Decimal(2 * _piScaled * r, _piScale),
    // Misconception: forgot to square — used πr.
    Decimal(_piScaled * r, _piScale),
    // Misconception: used π × d² = π × (2r)² = 4πr².
    Decimal(4 * _piScaled * r * r, _piScale),
    // Misconception: used π × (2r) = πd (circumference variant).
    Decimal(_piScaled * 2 * r, _piScale),
  ];

  return GeneratedQuestion(
    conceptId: 'area_circle',
    prompt: 'What is the area of this circle? Use π ≈ 3.14.',
    diagram: CircleSpec(radius: r),
    correctAnswer: correct.toCanonical(),
    distractors: _decimalDistractors(correct, candidates),
    explanation: [
      'Area = π × r².',
      '3.14 × $r × $r = ${correct.toCanonical()}.',
    ],
    answerFormat: AnswerFormat.decimal,
    steps: [
      WalkthroughStep(
        prompt: 'The area is the space inside. Which rule finds it?',
        answer: 'π × r × r',
        distractors: const ['2 × π × r', 'π × r', '2 × r'],
        entry: StepEntry.choices,
        answerFormat: AnswerFormat.string,
        diagram: CircleSpec(radius: r, insideMark: DiagramMark.asking),
      ),
      WalkthroughStep(
        prompt: 'Start with r × r. What is $r\u00A0×\u00A0$r?',
        answer: '${r * r}',
        // Slips: doubled instead of squaring, squared the line across.
        distractors: [
          '${r == 2 ? 5 : 2 * r}',
          '${4 * r * r}',
        ],
        diagram: CircleSpec(radius: r, radiusMark: DiagramMark.asking),
      ),
      ..._timesPiSteps(r * r, correct, candidates),
    ],
  );
}

// ─────────────────────────────────────────────────────────────────────────
// volume_cylinder (Grade 8)
// ─────────────────────────────────────────────────────────────────────────

/// "A cylinder has radius 2 and height 5. Volume?" → 62.8.
/// V = πr²h with π ≈ 3.14.
GeneratedQuestion volumeCylinder(Random rand) {
  final r = rand.nextInt(8) + 1; // 1..8
  final h = rand.nextInt(10) + 1; // 1..10
  final correct = Decimal(_piScaled * r * r * h, _piScale);

  final candidates = <Decimal>[
    // Misconception: forgot to square r — used πrh.
    Decimal(_piScaled * r * h, _piScale),
    // Misconception: gave area πr² instead of volume.
    Decimal(_piScaled * r * r, _piScale),
    // Misconception: used cone formula (1/3)πr²h.
    // Only added if it gives an exact answer (r²·h divisible by 3).
    if ((r * r * h) % 3 == 0) Decimal(_piScaled * r * r * h ~/ 3, _piScale),
    // Misconception: used 2πrh (lateral surface area).
    Decimal(2 * _piScaled * r * h, _piScale),
  ];

  final story =
      'A cylinder has radius $r and height $h. What is its volume? '
      'Use π ≈ 3.14.';
  final rr = r * r;
  final stacked = rr * h;
  final squareLine = '$r × $r = $rr';
  final steps = [
    WalkthroughStep(
      prompt: 'The bottom is a circle. Start with radius × radius. What is it?',
      answer: '$rr',
      distractors: stepDistractors([2 * r, r, rr + r], answer: rr),
      diagram: _geometryBoard(story, lit: ['radius $r'], ask: '$r × $r = ?'),
    ),
    if (h > 1)
      WalkthroughStep(
        prompt: 'Stack that $h high, as tall as the cylinder. What do you get?',
        answer: '$stacked',
        distractors: stepDistractors([
          rr + h,
          r * h,
          stacked + rr,
        ], answer: stacked),
        diagram: _geometryBoard(
          story,
          lit: ['height $h'],
          done: [squareLine],
          ask: '$rr × $h = ?',
        ),
      ),
    WalkthroughStep(
      prompt: 'It is round, so now times π. What is the volume?',
      answer: correct.toCanonical(),
      distractors: _decimalDistractors(correct, candidates),
      answerFormat: AnswerFormat.decimal,
      diagram: _geometryBoard(
        story,
        lit: ['π ≈ 3.14'],
        // Both multiplications on one line, to keep the board short.
        done: [if (h > 1) '$r × $r × $h = $stacked' else squareLine],
        ask: '3.14 × $stacked = ?',
      ),
      practices: 'mult_decimal_by_whole',
    ),
  ];

  return GeneratedQuestion(
    conceptId: 'volume_cylinder',
    prompt: story,
    correctAnswer: correct.toCanonical(),
    distractors: _decimalDistractors(correct, candidates),
    steps: steps,
    explanation: [
      'Volume of a cylinder = π × r² × height.',
      '3.14 × $r × $r × $h = ${correct.toCanonical()}.',
    ],
    answerFormat: AnswerFormat.decimal,
  );
}

// ─────────────────────────────────────────────────────────────────────────
// volume_cone (Grade 8)
// ─────────────────────────────────────────────────────────────────────────

/// "A cone has radius 3 and height 4. Volume?" → 37.68.
/// V = (1/3)πr²h. Re-rolls until r²·h is divisible by 3 so the exact
/// decimal terminates.
GeneratedQuestion volumeCone(Random rand) {
  int r;
  int h;
  do {
    r = rand.nextInt(6) + 1; // 1..6
    h = rand.nextInt(9) + 1; // 1..9
  } while ((r * r * h) % 3 != 0);
  final correct = Decimal(_piScaled * r * r * h ~/ 3, _piScale);

  final candidates = <Decimal>[
    // Misconception: cylinder formula (forgot the 1/3).
    Decimal(_piScaled * r * r * h, _piScale),
    // Misconception: dropped the squaring on r → (1/3)πrh.
    if ((r * h) % 3 == 0) Decimal(_piScaled * r * h ~/ 3, _piScale),
    // Misconception: used (1/2)πr²h.
    if ((_piScaled * r * r * h).isEven)
      Decimal(_piScaled * r * r * h ~/ 2, _piScale),
    // Misconception: forgot height (gave area).
    Decimal(_piScaled * r * r, _piScale),
  ];

  final story =
      'A cone has radius $r and height $h. What is its volume? '
      'Use π ≈ 3.14.';
  final rr = r * r;
  final stacked = rr * h;
  final third = stacked ~/ 3;
  final squareLine = '$r × $r = $rr';
  // Both multiplications on one line once done, to keep the board short.
  final stackedLine = h > 1 ? '$r × $r × $h = $stacked' : squareLine;
  final steps = [
    WalkthroughStep(
      prompt: 'The bottom is a circle. Start with radius × radius. What is it?',
      answer: '$rr',
      distractors: stepDistractors([2 * r, r, rr + r], answer: rr),
      diagram: _geometryBoard(story, lit: ['radius $r'], ask: '$r × $r = ?'),
    ),
    if (h > 1)
      WalkthroughStep(
        prompt: 'Now times the height, as for a cylinder. What do you get?',
        answer: '$stacked',
        distractors: stepDistractors([
          rr + h,
          r * h,
          stacked + rr,
        ], answer: stacked),
        diagram: _geometryBoard(
          story,
          lit: ['height $h'],
          done: [squareLine],
          ask: '$rr × $h = ?',
        ),
      ),
    WalkthroughStep(
      prompt: 'A cone holds only a third of a cylinder. What is a third?',
      answer: '$third',
      distractors: stepDistractors([
        stacked * 3,
        stacked ~/ 2,
        stacked,
      ], answer: third),
      diagram: _geometryBoard(
        story,
        lit: ['cone'],
        done: [stackedLine],
        ask: '$stacked ÷ 3 = ?',
      ),
    ),
    WalkthroughStep(
      prompt: 'It is round, so now times π. What is the volume?',
      answer: correct.toCanonical(),
      distractors: _decimalDistractors(correct, candidates),
      answerFormat: AnswerFormat.decimal,
      diagram: _geometryBoard(
        story,
        lit: ['π ≈ 3.14'],
        // Two lines at most under the story, or a typing block shrinks
        // the board too far; the line kept still shows $stacked.
        done: ['$stacked ÷ 3 = $third'],
        ask: '3.14 × $third = ?',
      ),
      practices: 'mult_decimal_by_whole',
    ),
  ];

  return GeneratedQuestion(
    conceptId: 'volume_cone',
    prompt: story,
    correctAnswer: correct.toCanonical(),
    distractors: _decimalDistractors(correct, candidates),
    steps: steps,
    explanation: [
      'Volume of a cone = ⅓ × π × r² × height.',
      '⅓ × 3.14 × $r × $r × $h = ${correct.toCanonical()}.',
    ],
    answerFormat: AnswerFormat.decimal,
  );
}

// ─────────────────────────────────────────────────────────────────────────
// volume_sphere (Grade 8)
// ─────────────────────────────────────────────────────────────────────────

/// "A sphere has radius 3. Volume?" → 113.04.
/// V = (4/3)πr³. With π = 3.14, restricts r to multiples of 3 so the
/// answer is an exact terminating decimal (4 × 314 ≡ 2 mod 3, so r³
/// must absorb the factor of 3).
GeneratedQuestion volumeSphere(Random rand) {
  // r ∈ {3, 6, 9} so r³ is divisible by 3.
  final r = (rand.nextInt(3) + 1) * 3;
  final correct = Decimal(4 * _piScaled * r * r * r ~/ 3, _piScale);

  final candidates = <Decimal>[
    // Misconception: forgot the 4/3 — used πr³.
    Decimal(_piScaled * r * r * r, _piScale),
    // Misconception: forgot the cube — used (4/3)πr² (gave 4×lateral?).
    if ((4 * _piScaled * r * r) % 3 == 0)
      Decimal(4 * _piScaled * r * r ~/ 3, _piScale),
    // Misconception: used 4πr³ (forgot to divide by 3).
    Decimal(4 * _piScaled * r * r * r, _piScale),
    // Misconception: used cylinder-ish πr³ × something off.
    Decimal(2 * _piScaled * r * r * r, _piScale),
  ];

  final story = 'A sphere has radius $r. What is its volume? Use π ≈ 3.14.';
  final rr = r * r;
  final cube = rr * r;
  final third = cube ~/ 3;
  final fourThirds = 4 * third;
  final squareLine = '$r × $r = $rr';
  final cubeLine = '$r × $r × $r = $cube';
  final steps = [
    WalkthroughStep(
      prompt: 'A sphere uses radius × radius × radius. What are the first two?',
      answer: '$rr',
      distractors: stepDistractors([2 * r, 3 * r, rr + r], answer: rr),
      diagram: _geometryBoard(story, lit: ['radius $r'], ask: '$r × $r = ?'),
    ),
    WalkthroughStep(
      prompt: 'Now times the radius a third time. What do you get?',
      answer: '$cube',
      distractors: stepDistractors([rr + r, 3 * r, rr * 2], answer: cube),
      diagram: _geometryBoard(
        story,
        lit: ['radius $r'],
        done: [squareLine],
        ask: '$rr × $r = ?',
      ),
    ),
    WalkthroughStep(
      prompt: 'A sphere takes four thirds of that. First, what is one third?',
      answer: '$third',
      distractors: stepDistractors([cube * 3, cube, third + 3], answer: third),
      diagram: _geometryBoard(
        story,
        done: [cubeLine],
        ask: '$cube ÷ 3 = ?',
      ),
    ),
    WalkthroughStep(
      prompt: 'You need four of those thirds. What is that?',
      answer: '$fourThirds',
      distractors: stepDistractors([
        third + 4,
        3 * third,
        2 * third,
      ], answer: fourThirds),
      diagram: _geometryBoard(
        story,
        done: ['$cube ÷ 3 = $third'],
        ask: '4 × $third = ?',
      ),
    ),
    WalkthroughStep(
      prompt: 'It is round, so now times π. What is the volume?',
      answer: correct.toCanonical(),
      distractors: _decimalDistractors(correct, candidates),
      answerFormat: AnswerFormat.decimal,
      diagram: _geometryBoard(
        story,
        lit: ['π ≈ 3.14'],
        done: ['4/3 of $cube = $fourThirds'],
        ask: '3.14 × $fourThirds = ?',
      ),
      practices: 'mult_decimal_by_whole',
    ),
  ];

  return GeneratedQuestion(
    conceptId: 'volume_sphere',
    prompt: story,
    correctAnswer: correct.toCanonical(),
    distractors: _decimalDistractors(correct, candidates),
    steps: steps,
    explanation: [
      'Volume of a sphere = ⁴⁄₃ × π × r³.',
      '⁴⁄₃ × 3.14 × $r × $r × $r = ${correct.toCanonical()}.',
    ],
    answerFormat: AnswerFormat.decimal,
  );
}

// ─────────────────────────────────────────────────────────────────────────
// Walk-through sketches for the questions that have no picture
// ─────────────────────────────────────────────────────────────────────────

/// How wide to draw something [width] long that is drawn 1 tall, so that
/// the long and the flat ones stay readable. The labels carry the numbers.
double _drawnWidth(
  int width,
  int height, {
  required double min,
  double max = 2.2,
}) => (width / height).clamp(min, max);

/// The triangle inside the rectangle that just fits around it, with the
/// height dropped from its top: each side of that line is a rectangle cut
/// in half.
SketchSpec _triangleSketch(
  int base,
  int height, {
  required DiagramMark box,
  required List<WorkLine> caption,
  DiagramMark triangle = DiagramMark.none,
}) {
  final w = _drawnWidth(base, height, min: 0.65);
  final top = SketchPoint(w * 0.35, 1);
  return SketchSpec(
    shapes: [
      SketchShape(
        [
          const SketchPoint(0, 0),
          SketchPoint(w, 0),
          SketchPoint(w, 1),
          const SketchPoint(0, 1),
        ],
        mark: box,
        filled: false,
      ),
      SketchShape(
        [const SketchPoint(0, 0), SketchPoint(w, 0), top],
        mark: triangle,
      ),
    ],
    lines: [
      if (triangle != DiagramMark.none)
        SketchLine(top, SketchPoint(top.x, 0), dashed: true),
    ],
    labels: [
      SketchLabel('$base', SketchPoint(w / 2, 0), side: SketchSide.below),
      SketchLabel('$height', SketchPoint(w, 0.5), side: SketchSide.right),
    ],
    caption: caption,
  );
}

/// The parallelogram with its slanted end cut off and the place where that
/// piece goes ([slid] false), then the rectangle it makes ([slid] true).
SketchSpec _parallelogramSketch(
  int base,
  int height, {
  required bool slid,
  List<WorkLine> caption = const [],
}) {
  final w = _drawnWidth(base, height, min: 0.85);
  const s = 0.5; // how far the top leans over
  final movedPiece = [
    SketchPoint(w, 0),
    SketchPoint(w + s, 0),
    SketchPoint(w + s, 1),
  ];
  const leftCorner = SketchPoint(0, 0);
  const cutFoot = SketchPoint(s, 0);
  const cutTop = SketchPoint(s, 1);
  final right = SketchPoint(w + s, 1);
  return SketchSpec(
    shapes: slid
        ? [
            SketchShape(
              [cutFoot, SketchPoint(w + s, 0), right, cutTop],
              mark: DiagramMark.worked,
            ),
          ]
        : [
            SketchShape([leftCorner, SketchPoint(w, 0), right, cutTop]),
            const SketchShape(
              [leftCorner, cutFoot, cutTop],
              mark: DiagramMark.asking,
            ),
            SketchShape(
              movedPiece,
              mark: DiagramMark.asking,
              filled: false,
              dashed: true,
            ),
          ],
    lines: slid
        ? [
            // Where the piece was joined on.
            SketchLine(SketchPoint(w, 0), right, dashed: true),
          ]
        : [
            SketchLine(
              const SketchPoint(s * 0.7, 0.3),
              SketchPoint(w + s * 0.7, 0.3),
              mark: DiagramMark.asking,
              arrow: true,
            ),
          ],
    labels: [
      SketchLabel(
        '$base',
        SketchPoint(slid ? s + w / 2 : w / 2, 0),
        side: SketchSide.below,
      ),
      SketchLabel(
        '$height',
        slid ? const SketchPoint(s, 0.5) : const SketchPoint(s, 0.65),
        side: slid ? SketchSide.left : SketchSide.right,
      ),
    ],
    caption: caption,
  );
}

/// The trapezoid with its copy, turned upside down and joined on to the
/// right, so that the two make a parallelogram.
SketchSpec _trapezoidSketch(
  int b1,
  int b2,
  int height, {
  required DiagramMark side,
  DiagramMark both = DiagramMark.none,
  DiagramMark one = DiagramMark.none,
  List<WorkLine> caption = const [],
}) {
  final long = max(b1, b2);
  final short = min(b1, b2);
  // Both shapes together are this wide (each of the sides is its share).
  final w = _drawnWidth(b1 + b2, height, min: 1.8, max: 2.6);
  final l = w * long / (long + short);
  final lean = (l - (w - l)) * 0.35;
  final topRight = SketchPoint(lean + w - l, 1);
  final foot = SketchPoint(l, 0);
  final found = side == DiagramMark.worked;
  return SketchSpec(
    shapes: [
      SketchShape(
        [foot, SketchPoint(w, 0), SketchPoint(w + lean, 1), topRight],
        mark: both,
        dashed: both == DiagramMark.none,
      ),
      SketchShape(
        [const SketchPoint(0, 0), foot, topRight, SketchPoint(lean, 1)],
        mark: one == DiagramMark.none ? both : one,
      ),
    ],
    lines: [
      SketchLine(const SketchPoint(0, 0), SketchPoint(w, 0), mark: side),
      // The height, dropped from the top left corner.
      SketchLine(SketchPoint(lean, 1), SketchPoint(lean, 0), dashed: true),
    ],
    labels: [
      if (found)
        SketchLabel(
          '${b1 + b2}',
          SketchPoint(w / 2, 0),
          side: SketchSide.below,
          mark: DiagramMark.worked,
        )
      else ...[
        SketchLabel('$long', SketchPoint(l / 2, 0), side: SketchSide.below),
        SketchLabel(
          '$short',
          SketchPoint((l + w) / 2, 0),
          side: SketchSide.below,
        ),
        SketchLabel(
          '$short',
          SketchPoint(lean + (w - l) / 2, 1),
          side: SketchSide.above,
        ),
        SketchLabel(
          '$long',
          SketchPoint(lean + w - l / 2, 1),
          side: SketchSide.above,
        ),
      ],
      SketchLabel('$height', SketchPoint(lean, 0.5), side: SketchSide.right),
    ],
    caption: caption,
  );
}

/// Two parallel lines and the line across them, with the angle of [a]°
/// and the [relation] angle the question asks for.
SketchSpec _transversalSketch(
  int a,
  String relation, {
  List<WorkLine> caption = const [],
}) {
  // Going up by 1 from the lower line to the upper one moves this far.
  final across = 1 / tan(a * pi / 180);
  final upper = SketchPoint(across / 2, 1);
  final lower = SketchPoint(-across / 2, 0);
  const past = 0.5; // how far the crossing line goes on
  final dx = cos(a * pi / 180) * past;
  final dy = sin(a * pi / 180) * past;
  final end = across.abs() / 2 + 1.2;
  // The four angles at a crossing, counterclockwise from the right.
  SketchAngle angle(
    SketchPoint at,
    int spot,
    String label, [
    DiagramMark mark = DiagramMark.none,
  ]) => SketchAngle(
    at: at,
    startDeg: const [0, 0, 180, 180][spot] + (spot.isOdd ? a : 0),
    sweepDeg: spot.isEven ? a : 180 - a,
    label: label,
    mark: mark,
  );
  // Above right, above left, below left, below right.
  final (known, asked) = switch (relation) {
    'corresponding' => (0, 0),
    'alternate interior' => (2, 0),
    'alternate exterior' => (0, 2),
    _ => (2, 1),
  };
  return SketchSpec(
    lines: [
      SketchLine(SketchPoint(-end, 1), SketchPoint(end, 1)),
      SketchLine(SketchPoint(-end, 0), SketchPoint(end, 0)),
      SketchLine(
        SketchPoint(lower.x - dx, -dy),
        SketchPoint(upper.x + dx, 1 + dy),
      ),
    ],
    angles: [
      angle(upper, known, '$a°'),
      angle(lower, asked, '?', DiagramMark.asking),
    ],
    caption: caption,
  );
}
