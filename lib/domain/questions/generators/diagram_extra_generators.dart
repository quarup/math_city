import 'dart:math';

import 'package:math_city/domain/questions/diagram_spec.dart';
import 'package:math_city/domain/questions/distractors.dart';
import 'package:math_city/domain/questions/fraction.dart';
import 'package:math_city/domain/questions/generated_question.dart';
// AnswerFormat / AnswerShape live in generated_question.dart.

/// Diagram-using generators that ride on existing widgets (FractionBar,
/// NumberLine, AreaGrid) plus one text-only stats follow-up.

List<String> _distinctStrings(String correct, List<String> candidates) {
  final out = <String>[];
  final seen = <String>{correct};
  for (final c in candidates) {
    if (out.length >= 3) break;
    if (seen.add(c)) out.add(c);
  }
  return out.take(3).toList();
}

// ─────────────────────────────────────────────────────────────────────────
// partition_halves_fourths (G1) — FractionBar, denom ∈ {2, 4}
// ─────────────────────────────────────────────────────────────────────────

/// Walk-through of "what fraction of the bar is shaded?", typed into the
/// two boxes: count the parts (bottom), count the shaded ones (top).
List<WalkthroughStep> _shadedBarSteps(int n, int d) => [
  WalkthroughStep(
    prompt: 'How many equal parts does the bar have?',
    answer: '$d',
    entry: StepEntry.inPlace,
    slot: FractionSlot.denominator,
    diagram: FractionBarSpec(
      numerator: n,
      denominator: d,
      readShading: true,
      count: FractionBarCount.all,
    ),
  ),
  WalkthroughStep(
    prompt: 'How many parts are shaded?',
    answer: '$n',
    entry: StepEntry.inPlace,
    slot: FractionSlot.numerator,
    diagram: FractionBarSpec(
      numerator: n,
      denominator: d,
      readShading: true,
      count: FractionBarCount.shaded,
    ),
  ),
];

GeneratedQuestion partitionHalvesFourths(Random rand) {
  final d = rand.nextBool() ? 2 : 4;
  final n = rand.nextInt(d - 1) + 1; // 1..d-1
  final correct = '$n/$d';
  return GeneratedQuestion(
    conceptId: 'partition_halves_fourths',
    prompt: 'What fraction of the bar is shaded?',
    diagram: FractionBarSpec(
      numerator: n,
      denominator: d,
      readShading: true,
    ),
    correctAnswer: correct,
    distractors: fractionDistractors(Fraction(n, d), [
      '$d/$n',
      '${d - n}/$d',
      '${n + 1}/$d',
      '$n/${d + 1}',
    ], rand),
    explanation: ['$n out of $d equal parts → $n/$d.'],
    answerFormat: AnswerFormat.fraction,
    steps: _shadedBarSteps(n, d),
    // Graded by value: a bar shaded 2/4 really is shaded 1/2, so a kid who
    // names the simpler fraction has read the picture right. The result
    // screen nudges them toward the depicted form. (Default
    // answerShape.any does the value comparison.)
  );
}

// ─────────────────────────────────────────────────────────────────────────
// partition_thirds (G2) — FractionBar, denom = 3
// ─────────────────────────────────────────────────────────────────────────

GeneratedQuestion partitionThirds(Random rand) {
  const d = 3;
  final n = rand.nextInt(d - 1) + 1; // 1..2
  final correct = '$n/$d';
  return GeneratedQuestion(
    conceptId: 'partition_thirds',
    prompt: 'What fraction of the bar is shaded?',
    diagram: FractionBarSpec(
      numerator: n,
      denominator: d,
      readShading: true,
    ),
    correctAnswer: correct,
    distractors: fractionDistractors(Fraction(n, d), [
      '$d/$n',
      '${d - n}/$d',
      '$n/2',
      '$n/${d + 1}',
    ], rand),
    explanation: ['$n out of $d equal parts → $n/$d.'],
    answerFormat: AnswerFormat.fraction,
    steps: _shadedBarSteps(n, d),
    // Graded by value (see partition_halves_fourths): 2/6 is as true a
    // reading of a thirds bar as 1/3.
  );
}

// ─────────────────────────────────────────────────────────────────────────
// unit_fraction_intro (G3) — FractionBar, numerator = 1
// ─────────────────────────────────────────────────────────────────────────

GeneratedQuestion unitFractionIntro(Random rand) {
  final d = [2, 3, 4, 5, 6, 8][rand.nextInt(6)];
  const n = 1;
  final correct = '$n/$d';
  return GeneratedQuestion(
    conceptId: 'unit_fraction_intro',
    prompt: 'What fraction is shaded?',
    diagram: FractionBarSpec(
      numerator: n,
      denominator: d,
      readShading: true,
    ),
    correctAnswer: correct,
    distractors: fractionDistractors(Fraction(n, d), [
      '$d/$n', // "d out of 1"
      '${d - 1}/$d',
      '$n/${d - 1}',
      '$n/${d + 1}',
    ], rand),
    explanation: ['1 out of $d equal parts → 1/$d.'],
    answerFormat: AnswerFormat.fraction,
    steps: _shadedBarSteps(n, d),
    // Graded by value (see partition_halves_fourths). The answer is the
    // unit fraction, but a kid who types an equal non-unit form (2/8 for
    // 1/4) has still read the bar correctly — accept and nudge.
  );
}

// ─────────────────────────────────────────────────────────────────────────
// number_line_add_sub (G2) — NumberLine with a hop showing the action
// ─────────────────────────────────────────────────────────────────────────

GeneratedQuestion numberLineAddSub(Random rand) {
  final isAdd = rand.nextBool();
  late int a;
  late int b;
  late int correct;
  if (isAdd) {
    a = rand.nextInt(40) + 5; // 5..44
    b = rand.nextInt(20) + 5; // 5..24
    correct = a + b;
  } else {
    a = rand.nextInt(40) + 30; // 30..69
    b = rand.nextInt(a - 5) + 3; // 3..(a-3)
    if (b > 20) b = 20;
    correct = a - b;
  }
  final op = isAdd ? '+' : '−';
  // Choose plot range so both `a` and `correct` are visible.
  const lo = 0;
  final hi = ((isAdd ? correct : a) ~/ 10 + 1) * 10;
  return GeneratedQuestion(
    conceptId: 'number_line_add_sub',
    prompt: '$a $op $b = ?',
    diagram: NumberLineSpec(
      min: lo,
      max: hi,
      divisions: hi - lo,
      markedPoints: [a],
      hops: [
        NumberLineHop(from: a, to: correct, label: isAdd ? '+$b' : '−$b'),
      ],
    ),
    correctAnswer: '$correct',
    distractors: integerDistractorsWith(
      correct,
      rand,
      misconception: isAdd ? a - b : a + b,
    ),
    explanation: ['$a $op $b = $correct'],
  );
}

// ─────────────────────────────────────────────────────────────────────────
// decimal_on_number_line (G4) — NumberLine 0..1 with a marked decimal
// ─────────────────────────────────────────────────────────────────────────

GeneratedQuestion decimalOnNumberLine(Random rand) {
  // Pick divisions = 10 (tenths) or 20 (twentieths shows odd-tenths too).
  final divisions = rand.nextBool() ? 10 : 20;
  final tick = rand.nextInt(divisions - 1) + 1; // 1..(div-1)
  final value = tick / divisions;
  final correct = value.toStringAsFixed(divisions == 10 ? 1 : 2);
  // Distractors at neighboring ticks.
  String fmt(double v) => v.toStringAsFixed(divisions == 10 ? 1 : 2);
  return GeneratedQuestion(
    conceptId: 'decimal_on_number_line',
    prompt: 'What decimal is marked on the number line?',
    diagram: NumberLineSpec(
      min: 0,
      max: 1,
      divisions: divisions,
      markedPoints: [value],
    ),
    correctAnswer: correct,
    distractors: _distinctStrings(correct, [
      fmt((tick - 1) / divisions),
      fmt((tick + 1) / divisions),
      fmt((divisions - tick) / divisions), // complementary tick
      fmt((tick - 2).clamp(0, divisions) / divisions),
      fmt((tick + 2).clamp(0, divisions) / divisions),
      fmt(tick / 10), // mistook division as 10 even when 20
      fmt((tick * 10) / divisions / 10), // off-by-tenfold
    ]),
    explanation: ['The marked tick is at $tick/$divisions = $correct.'],
    answerFormat: AnswerFormat.decimal,
  );
}

// ─────────────────────────────────────────────────────────────────────────
// integers_on_number_line (G6) — NumberLine spanning negatives, counted
// ─────────────────────────────────────────────────────────────────────────

/// Ten ticks worth 2, 5, 10, 25 or 50 each, with 0 somewhere in the
/// middle. Only 0 and the tick after it are labelled, so the child reads
/// the scale off those two and counts ticks to the point — usually below
/// zero. Every integer labelled, as this once was, is a Grade 2 question
/// with a minus sign.
GeneratedQuestion integersOnNumberLine(Random rand) {
  const divisions = 10;
  const steps = [2, 5, 10, 25, 50];
  final step = steps[rand.nextInt(steps.length)];
  final zeroAt = 3 + rand.nextInt(5); // 0 sits at tick 3..7
  final lo = -zeroAt * step;
  final hi = (divisions - zeroAt) * step;
  // Any unlabelled tick; three in four below zero.
  final below = rand.nextInt(4) > 0;
  final ticks = below
      ? rand.nextInt(zeroAt) +
            1 // 1..zeroAt ticks left of 0
      : rand.nextInt(divisions - zeroAt - 1) + 2; // 2.. ticks right of 0
  final value = below ? -ticks * step : ticks * step;
  String fmt(int v) => v < 0 ? '−${-v}' : '$v';
  final correct = fmt(value);
  final side = below ? 'left of' : 'right of';
  final tickWord = ticks == 1 ? 'tick' : 'ticks';
  final product = '$ticks × $step = ${ticks * step}';
  return GeneratedQuestion(
    conceptId: 'integers_on_number_line',
    prompt: 'What integer is marked on the number line?',
    diagram: NumberLineSpec(
      min: lo,
      max: hi,
      divisions: divisions,
      markedPoints: [value],
      labelledValues: [0, step],
    ),
    correctAnswer: correct,
    distractors: _distinctStrings(correct, [
      fmt(-value), // sign error
      fmt(below ? -ticks : ticks), // counted ticks as ones
      fmt(value - step), // one tick off
      fmt(value + step),
    ]),
    explanation: [
      'From 0 to $step is one tick, so each tick is worth $step.',
      'The point is $ticks $tickWord $side 0: $product, so it is at $correct.',
    ],
  );
}

// ─────────────────────────────────────────────────────────────────────────
// area_rectangle_count_squares (G3) — AreaGrid fully shaded, count squares
// ─────────────────────────────────────────────────────────────────────────

/// The walk-through shared by the two rectangle-of-squares concepts: how
/// many rows, how many squares in each row, then the total. [lastPrompt]
/// is the sum or product that puts the two together.
List<WalkthroughStep> _rowsOfSquaresSteps(
  int rows,
  int cols, {
  required String lastPrompt,
}) {
  AreaGridSpec grid(DiagramMark rowsMark, DiagramMark colsMark) => AreaGridSpec(
    rows: rows,
    cols: cols,
    shadedRows: rows,
    shadedCols: cols,
    rowsMark: rowsMark,
    colsMark: colsMark,
  );
  final total = rows * cols;
  return [
    WalkthroughStep(
      prompt: 'How many rows of squares are there?',
      answer: '$rows',
      distractors: stepDistractors([cols, rows + 1, rows - 1], answer: rows),
      diagram: grid(DiagramMark.asking, DiagramMark.none),
    ),
    WalkthroughStep(
      prompt: 'How many squares are in each row?',
      answer: '$cols',
      distractors: stepDistractors([rows, cols + 1, cols - 1], answer: cols),
      diagram: grid(DiagramMark.worked, DiagramMark.asking),
    ),
    WalkthroughStep(
      prompt: lastPrompt,
      answer: '$total',
      distractors: stepDistractors([
        rows + cols, // added the two numbers instead
        total + cols, // one row too many
        total - cols, // one row too few
      ], answer: total),
      diagram: grid(DiagramMark.worked, DiagramMark.worked),
    ),
  ];
}

GeneratedQuestion areaRectangleCountSquares(Random rand) {
  final rows = rand.nextInt(5) + 2; // 2..6
  final cols = rand.nextInt(5) + 2; // 2..6
  final correct = rows * cols;
  return GeneratedQuestion(
    conceptId: 'area_rectangle_count_squares',
    prompt: 'How many unit squares are in this rectangle?',
    diagram: AreaGridSpec(
      rows: rows,
      cols: cols,
      shadedRows: rows,
      shadedCols: cols,
    ),
    correctAnswer: '$correct',
    distractors: integerDistractorsWith(
      correct,
      rand,
      misconception: rows + cols, // added instead of multiplied
    ),
    explanation: [
      '$rows rows × $cols columns = $correct squares.',
    ],
    steps: _rowsOfSquaresSteps(
      rows,
      cols,
      lastPrompt:
          '$rows rows of $cols squares. What is $rows\u00A0×\u00A0$cols?',
    ),
  );
}

// ─────────────────────────────────────────────────────────────────────────
// partition_into_rows_columns (G2) — AreaGrid; "rows × cols = ?"
// ─────────────────────────────────────────────────────────────────────────

GeneratedQuestion partitionIntoRowsColumns(Random rand) {
  final rows = rand.nextInt(4) + 2; // 2..5
  final cols = rand.nextInt(4) + 2;
  final correct = rows * cols;
  return GeneratedQuestion(
    conceptId: 'partition_into_rows_columns',
    prompt:
        'A rectangle is partitioned into $rows rows and $cols columns. '
        'How many squares is that in total?',
    diagram: AreaGridSpec(
      rows: rows,
      cols: cols,
      shadedRows: rows,
      shadedCols: cols,
    ),
    correctAnswer: '$correct',
    distractors: integerDistractorsWith(
      correct,
      rand,
      misconception: rows + cols,
    ),
    explanation: ['$rows × $cols = $correct.'],
    // Second graders add the rows up; they have no × yet.
    steps: _rowsOfSquaresSteps(
      rows,
      cols,
      lastPrompt:
          '$rows rows of $cols squares. '
          'What is ${List.filled(rows, '$cols').join('\u00A0+\u00A0')}?',
    ),
  );
}

// ─────────────────────────────────────────────────────────────────────────
// inference_from_sample (G7) — text-only proportional inference
// ─────────────────────────────────────────────────────────────────────────

GeneratedQuestion inferenceFromSample(Random rand) {
  // Sample size in {50, 100} for clean fractions.
  final sampleSize = rand.nextBool() ? 50 : 100;
  // Proportion expressed as count in [10, sampleSize - 10].
  final inSample = rand.nextInt(sampleSize - 19) + 10;
  // Population is a clean multiple of sampleSize.
  final mult = rand.nextInt(4) + 2; // 2..5
  final population = sampleSize * mult;
  final correct = inSample * mult;
  return GeneratedQuestion(
    conceptId: 'inference_from_sample',
    prompt:
        'In a random sample of $sampleSize students at a school, '
        '$inSample reported they ride the bus. About how many of the '
        '$population students at the school ride the bus?',
    correctAnswer: '$correct',
    distractors: integerDistractorsWith(
      correct,
      rand,
      // Misconception: used the sample count as-is.
      misconception: inSample,
    ),
    explanation: [
      'Proportion in sample: $inSample / $sampleSize.',
      'Scale up: $inSample × $mult = $correct.',
    ],
  );
}
