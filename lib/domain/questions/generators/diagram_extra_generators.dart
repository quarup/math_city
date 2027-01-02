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
    explanation: _hopLines(a, b, isAdd: isAdd),
    steps: _hopSteps(a, b, isAdd: isAdd),
  );
}

/// The hops of [_hopSteps], one sum a line.
List<String> _hopLines(int a, int b, {required bool isAdd}) {
  var at = a;
  return [
    for (final hop in _hopParts(a, b, isAdd: isAdd))
      isAdd ? '$at + $hop = ${at += hop}' : '$at − $hop = ${at -= hop}',
  ];
}

/// The hops a teacher would make for `a ± b` on a number line: the tens
/// in one go (two hops of 10 for a bare 20), then the ones, broken at the
/// ten they cross (38 + 7 is 2 to reach 40, then 5).
List<int> _hopParts(int a, int b, {required bool isAdd}) {
  final tens = b - b % 10;
  final ones = b % 10;
  if (ones == 0) return tens == 20 ? [10, 10] : [tens];
  final at = isAdd ? a + tens : a - tens;
  final toTen = isAdd ? (10 - at % 10) % 10 : at % 10;
  return [
    if (tens > 0) tens,
    if (toTen > 0 && toTen < ones) ...[toTen, ones - toTen] else ones,
  ];
}

/// Walk-through of `number_line_add_sub`: read the start off the line,
/// then make the hops of [_hopParts] one at a time. Every landing stays on
/// the line in green.
List<WalkthroughStep> _hopSteps(
  int a,
  int b, {
  required bool isAdd,
}) {
  final parts = _hopParts(a, b, isAdd: isAdd);
  final stops = [a];
  for (final p in parts) {
    stops.add(isAdd ? stops.last + p : stops.last - p);
  }
  final sign = isAdd ? '+' : '−';
  final way = isAdd ? 'forward' : 'back';
  // The steps zoom in on the tens the hops pass through: on the
  // question's own line (0 to 70, a tick per number) the ticks are too
  // close to count.
  final first = isAdd ? stops.first : stops.last;
  final last = isAdd ? stops.last : stops.first;
  final lo = first ~/ 10 * 10;
  final hi = (last ~/ 10 + 1) * 10;

  // The line with the first [done] hops made and hop [done] being asked.
  NumberLineSpec line(int done) => NumberLineSpec(
    min: lo,
    max: hi,
    divisions: hi - lo,
    markedPoints: [a],
    hops: [
      for (var i = 0; i <= done && i < parts.length; i++)
        NumberLineHop(
          from: stops[i],
          to: stops[i + 1],
          label: '$sign${parts[i]}',
          mark: i < done ? DiagramMark.worked : DiagramMark.asking,
        ),
    ],
    ticks: [
      for (var i = 0; i <= done; i++)
        NumberLineTick(
          value: stops[i],
          mark: DiagramMark.worked,
          label: '${stops[i]}',
        ),
      // No `?` under the landing tick: it would hide the axis label
      // the kid counts from.
      NumberLineTick(value: stops[done + 1], mark: DiagramMark.asking),
    ],
  );

  return [
    WalkthroughStep(
      prompt: 'You start at the dot. What number is the dot on?',
      answer: '$a',
      entry: StepEntry.keypad,
      diagram: NumberLineSpec(
        min: lo,
        max: hi,
        divisions: hi - lo,
        markedPoints: [a],
        ticks: [NumberLineTick(value: a, mark: DiagramMark.asking)],
      ),
    ),
    for (final (i, p) in parts.indexed)
      WalkthroughStep(
        prompt: switch ((i, parts.length)) {
          (0, 1) =>
            'To ${isAdd ? 'add' : 'subtract'} $b, hop $way $p '
                'from ${stops[i]}. Where do you land?',
          (0, _) =>
            'To ${isAdd ? 'add' : 'subtract'} $b, hop $way $p first. '
                'Where do you land?',
          _ when i == parts.length - 1 =>
            'Now hop $way the last $p. Where do you land?',
          _ => 'Now hop $way $p more. Where do you land?',
        },
        answer: '${stops[i + 1]}',
        distractors: stepDistractors([
          // Hopped the wrong way.
          if (2 * stops[i] - stops[i + 1] >= 0) 2 * stops[i] - stops[i + 1],
          stops[i + 1] + 1,
          stops[i + 1] - 1,
        ], answer: stops[i + 1]),
        diagram: line(i),
      ),
  ];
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
    steps: divisions == 10
        ? _tenthsSteps(tick, value, correct)
        : _twentiethsSteps(tick, value, correct),
  );
}

const _countAll = NumberLineSpan(
  from: 0,
  to: 1,
  mark: DiagramMark.asking,
  label: '? parts',
);

/// Walk-through of `decimal_on_number_line` on a line cut into 10: count
/// the parts, name one part (0.1), count the parts up to the dot.
List<WalkthroughStep> _tenthsSteps(int tick, double value, String correct) {
  NumberLineSpec line({
    List<NumberLineSpan> spans = const [],
    List<NumberLineTick> ticks = const [],
  }) => NumberLineSpec(
    min: 0,
    max: 1,
    divisions: 10,
    markedPoints: [value],
    spans: spans,
    ticks: ticks,
  );
  const all = NumberLineSpan(
    from: 0,
    to: 1,
    mark: DiagramMark.worked,
    label: '10 parts',
  );
  const first = NumberLineTick(
    value: 0.1,
    mark: DiagramMark.worked,
    label: '0.1',
  );
  return [
    WalkthroughStep(
      prompt: 'How many equal parts from 0 to 1?',
      answer: '10',
      entry: StepEntry.keypad,
      diagram: line(spans: const [_countAll]),
    ),
    WalkthroughStep(
      prompt: tick == 1
          ? '10 parts make 1. What decimal is the first tick, at the dot?'
          : '10 parts make 1. What decimal is the first tick?',
      answer: '0.1',
      distractors: const ['0.01', '1', '10'],
      answerFormat: AnswerFormat.decimal,
      diagram: line(
        spans: const [all],
        ticks: const [
          NumberLineTick(value: 0.1, mark: DiagramMark.asking, label: '?'),
        ],
      ),
    ),
    if (tick > 1) ...[
      WalkthroughStep(
        prompt: 'How many parts from 0 to the dot?',
        answer: '$tick',
        entry: StepEntry.keypad,
        diagram: line(
          spans: [
            NumberLineSpan(
              from: 0,
              to: value,
              mark: DiagramMark.asking,
              label: '? parts',
            ),
            all,
          ],
          ticks: const [first],
        ),
      ),
      WalkthroughStep(
        prompt: '$tick parts of 0.1 each. What decimal is at the dot?',
        answer: correct,
        // Hundredths; the count itself; one part off.
        distractors: [
          '0.0$tick',
          '$tick',
          if (tick < 9) '0.${tick + 1}' else '0.${tick - 1}',
        ],
        answerFormat: AnswerFormat.decimal,
        diagram: line(
          spans: [
            NumberLineSpan(
              from: 0,
              to: value,
              mark: DiagramMark.worked,
              label: '$tick parts',
            ),
            all,
          ],
          ticks: [
            NumberLineTick(
              value: value,
              mark: DiagramMark.asking,
              label: '?',
            ),
            first,
          ],
        ),
      ),
    ],
  ];
}

/// Walk-through of `decimal_on_number_line` on a line cut into 20: count
/// the parts, see that two make a tenth, count tenths up to the dot, and
/// add the half tenth when the dot sits between two of them.
List<WalkthroughStep> _twentiethsSteps(int tick, double value, String correct) {
  final tenths = tick ~/ 2;
  final odd = tick.isOdd;
  NumberLineSpec line({
    List<NumberLineSpan> spans = const [],
    List<NumberLineTick> ticks = const [],
  }) => NumberLineSpec(
    min: 0,
    max: 1,
    divisions: 20,
    markedPoints: [value],
    spans: spans,
    ticks: ticks,
  );
  const all = NumberLineSpan(
    from: 0,
    to: 1,
    mark: DiagramMark.worked,
    label: '20 parts',
  );
  const firstTenth = NumberLineTick(value: 0.1, label: '0.1');
  final dot = NumberLineTick(
    value: value,
    mark: DiagramMark.asking,
    label: '?',
  );
  return [
    WalkthroughStep(
      prompt: 'How many small parts from 0 to 1?',
      answer: '20',
      entry: StepEntry.keypad,
      diagram: line(spans: const [_countAll]),
    ),
    WalkthroughStep(
      prompt: '10 tenths make 1. How many small parts make one tenth?',
      answer: '2',
      entry: StepEntry.keypad,
      diagram: line(
        spans: const [
          NumberLineSpan(
            from: 0,
            to: 0.1,
            mark: DiagramMark.asking,
            label: '?',
          ),
          all,
        ],
        ticks: const [firstTenth],
      ),
    ),
    if (tick == 1)
      WalkthroughStep(
        prompt: 'The dot is halfway to 0.1. What decimal is half of 0.1?',
        answer: correct,
        distractors: const ['0.5', '0.01', '0.2'],
        answerFormat: AnswerFormat.decimal,
        diagram: line(
          spans: const [
            NumberLineSpan(
              from: 0,
              to: 0.1,
              mark: DiagramMark.worked,
              label: '2 parts',
            ),
            all,
          ],
          ticks: [dot, firstTenth],
        ),
      )
    else ...[
      WalkthroughStep(
        prompt: odd
            ? '2 parts make a tenth. How many whole tenths fit before the dot?'
            : '2 parts make a tenth. How many tenths from 0 to the dot?',
        answer: '$tenths',
        entry: StepEntry.keypad,
        diagram: line(
          spans: [
            NumberLineSpan(
              from: 0,
              to: tenths / 10,
              mark: DiagramMark.asking,
              label: '? tenths',
            ),
            all,
          ],
          ticks: [
            firstTenth,
            for (var t = 1; t <= tenths; t++)
              NumberLineTick(value: t / 10, mark: DiagramMark.asking),
          ],
        ),
      ),
      WalkthroughStep(
        prompt: odd
            ? 'The dot is half a tenth (0.05) past 0.$tenths. '
                  'What decimal is it?'
            : '${tenths == 1 ? '1 tenth' : '$tenths tenths'}. '
                  'What decimal is at the dot?',
        answer: correct,
        distractors: odd
            // Stopped at the tenth; went on to the next; read the small
            // parts as hundredths.
            ? [
                '0.$tenths',
                if (tenths < 9) '0.${tenths + 1}' else '1.0',
                (tick / 100).toStringAsFixed(2),
              ]
            : ['0.0$tenths', (tick / 100).toStringAsFixed(2), '$tenths'],
        answerFormat: AnswerFormat.decimal,
        diagram: line(
          spans: [
            NumberLineSpan(
              from: 0,
              to: tenths / 10,
              mark: DiagramMark.worked,
              // On an odd tick the tenth's own label would sit under the
              // dot's `?`, so its decimal is written up here.
              label:
                  (tenths == 1 ? '1 tenth' : '$tenths tenths') +
                  (odd ? ' = 0.$tenths' : ''),
            ),
            all,
          ],
          ticks: [
            dot,
            if (odd)
              NumberLineTick(
                value: tenths / 10,
                mark: DiagramMark.worked,
              ),
          ],
        ),
      ),
    ],
  ];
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

  // Walk-through: what a tick is worth, how many ticks to the dot, how
  // far that is, and (left of 0) the sign.
  final dist = ticks * step;
  NumberLineSpec line({
    List<NumberLineSpan> spans = const [],
    bool askDot = false,
    bool stepFound = true,
  }) => NumberLineSpec(
    min: lo,
    max: hi,
    divisions: divisions,
    markedPoints: [value],
    labelledValues: [0, step],
    spans: spans,
    ticks: [
      if (askDot)
        NumberLineTick(value: value, mark: DiagramMark.asking, label: '?'),
      if (stepFound)
        NumberLineTick(value: step, mark: DiagramMark.worked, label: '$step'),
    ],
  );
  NumberLineSpan toDot(DiagramMark mark, String label) =>
      NumberLineSpan(from: 0, to: value, mark: mark, label: label);
  final walkSteps = [
    WalkthroughStep(
      prompt: 'Look at 0 and the tick after it. How much is one tick worth?',
      answer: '$step',
      entry: StepEntry.keypad,
      diagram: line(
        stepFound: false,
        spans: [
          NumberLineSpan(
            from: 0,
            to: step,
            mark: DiagramMark.asking,
            label: '?',
          ),
        ],
      ),
    ),
    if (ticks == 1)
      WalkthroughStep(
        prompt:
            'The dot is one tick of $step to the left of 0. '
            'What integer is it?',
        answer: correct,
        distractors: _distinctStrings(correct, [
          fmt(step),
          fmt(-1),
          fmt(-2 * step),
        ]),
        diagram: line(askDot: true),
      )
    else ...[
      WalkthroughStep(
        prompt: 'How many ticks from 0 to the dot?',
        answer: '$ticks',
        entry: StepEntry.keypad,
        diagram: line(spans: [toDot(DiagramMark.asking, '? ticks')]),
      ),
      WalkthroughStep(
        prompt: below
            ? '$ticks ticks of $step each. How far from 0 is the dot?'
            : '$ticks ticks of $step each. What integer is at the dot?',
        answer: '$dist',
        // Counted ticks as ones; one tick off.
        distractors: stepDistractors(
          [ticks, dist + step, dist - step],
          answer: dist,
        ),
        diagram: line(
          askDot: !below,
          spans: [toDot(DiagramMark.worked, '$ticks ticks')],
        ),
      ),
      if (below)
        WalkthroughStep(
          prompt: 'The dot is $dist to the left of 0. What integer is it?',
          answer: correct,
          distractors: _distinctStrings(correct, [
            fmt(dist), // dropped the sign
            fmt(-ticks),
            fmt(value - step),
          ]),
          diagram: line(
            askDot: true,
            spans: [toDot(DiagramMark.worked, '$dist')],
          ),
        ),
    ],
  ];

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
    steps: walkSteps,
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
  final prompt =
      'In a random sample of $sampleSize students at a school, '
      '$inSample reported they ride the bus. About how many of the '
      '$population students at the school ride the bus?';
  // Walk-through: how many samples fit in the school, what that does to the
  // riders, then the multiplication.
  final students = WorkLine(
    'Students: $sampleSize × $mult = $population',
    mark: DiagramMark.worked,
  );
  final steps = [
    WalkthroughStep(
      prompt: 'How many times as big as the sample is the whole school?',
      answer: '$mult',
      distractors: stepDistractors([
        population - sampleSize,
        mult + 1,
        mult - 1,
      ], answer: mult),
      diagram: WorkBoardSpec(
        story: prompt,
        storyHighlights: ['$sampleSize', '$population'],
        lines: [
          WorkLine(
            'Students: $sampleSize × ? = $population',
            mark: DiagramMark.asking,
          ),
        ],
      ),
    ),
    WalkthroughStep(
      prompt:
          'The school is $mult times as big as the sample. '
          'How do you find its bus riders?',
      answer: '$inSample × $mult',
      distractors: [
        '$inSample + $mult',
        '$inSample + ${population - sampleSize}',
      ],
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: WorkBoardSpec(
        story: prompt,
        storyHighlights: ['$inSample reported they ride the bus'],
        lines: [
          students,
          const WorkLine('Bus riders: ?', mark: DiagramMark.asking),
        ],
      ),
    ),
    WalkthroughStep(
      prompt: 'About how many students at the school ride the bus?',
      answer: '$correct',
      distractors: stepDistractors([
        inSample,
        inSample + population - sampleSize,
        correct + 10,
      ], answer: correct),
      diagram: WorkBoardSpec(
        story: prompt,
        lines: [
          students,
          WorkLine(
            'Bus riders: $inSample × $mult = ?',
            mark: DiagramMark.asking,
          ),
        ],
      ),
    ),
  ];
  return GeneratedQuestion(
    conceptId: 'inference_from_sample',
    prompt: prompt,
    correctAnswer: '$correct',
    distractors: integerDistractorsWith(
      correct,
      rand,
      // Misconception: used the sample count as-is.
      misconception: inSample,
    ),
    steps: steps,
    explanation: [
      'Proportion in sample: $inSample / $sampleSize.',
      'Scale up: $inSample × $mult = $correct.',
    ],
  );
}
