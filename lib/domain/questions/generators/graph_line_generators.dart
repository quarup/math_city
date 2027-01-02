import 'dart:math';

import 'package:math_city/domain/questions/diagram_spec.dart';
import 'package:math_city/domain/questions/generated_question.dart';

/// Linear-equation-on-a-grid generators (Grade 8, `prealgebra` and
/// `stats` categories).
///
/// `graph_linear_equation` draws one line with chosen slope/intercept on
/// a `CoordinatePlane` and asks the student to pick the matching
/// equation. `informal_line_of_fit` shows a scatter plot with a dashed
/// candidate line and asks for the line's slope.

const _minus = '−'; // U+2212

/// Format a signed integer with the kid-textbook minus sign.
String _signed(int n) => n >= 0 ? '$n' : '$_minus${-n}';

/// "y = mx + b" string with conventional formatting:
///   - m = 1 → "y = x + b" (drop the 1)
///   - m = -1 → "y = -x + b"
///   - b > 0 → "+ b"
///   - b < 0 → "- |b|"
///   - b = 0 → "y = mx"
String _equation(int m, int b) {
  final mPart = switch (m) {
    1 => 'x',
    -1 => '${_minus}x',
    _ => '${_signed(m)}x',
  };
  if (b == 0) return 'y = $mPart';
  final sign = b > 0 ? '+' : _minus;
  return 'y = $mPart $sign ${b.abs()}';
}

// ─────────────────────────────────────────────────────────────────────────
// graph_linear_equation (Grade 8)
// ─────────────────────────────────────────────────────────────────────────

/// Draw a line on a 4-quadrant `[-6, 6]` plane and ask which equation it
/// matches. Slope ∈ {±1, ±2}; intercept ∈ [-3, 3] excluding 0 so y = mx
/// (degenerate form) doesn't appear as the answer.
GeneratedQuestion graphLinearEquation(Random rand) {
  final m = const [-2, -1, 1, 2][rand.nextInt(4)];
  // Pick b ∈ [-3, 3] excluding 0.
  late int b;
  do {
    b = rand.nextInt(7) - 3;
  } while (b == 0);

  // Two anchor points on the line — pick any two distinct integer x
  // values where the line is in range. m·x + b for x = -2 and x = 2
  // always gives y ∈ [-3 + 2·(-2), 3 + 2·2] = [-7, 7], which is inside
  // [-6, 6] except for the extreme m=2,b=±3,x=±2 case (y=±7). Use x=-1
  // and x=1 instead — y stays in [-5, 5].
  final p1 = (x: -1, y: -m + b);
  final p2 = (x: 1, y: m + b);

  final correct = _equation(m, b);

  // Misconception distractors — each picks a common slope/intercept
  // confusion.
  final candidates = <String>[
    // Sign-flipped slope.
    _equation(-m, b),
    // Sign-flipped intercept.
    _equation(m, -b),
    // Off-by-one slope.
    _equation(m + 1, b),
    _equation(m - 1, b),
    // Swap m and b (only when both are non-zero and would yield a
    // distinct-looking equation).
    if (b != m && b != 0) _equation(b, m),
  ];

  // Walk-through picture: the crossing point on the y-axis, then one step
  // right (the run) and the rise back to the line.
  CoordinatePlaneSpec plane({
    required DiagramMark crossing,
    DiagramMark riseMark = DiagramMark.none,
  }) => CoordinatePlaneSpec(
    minX: -6,
    maxX: 6,
    minY: -6,
    maxY: 6,
    points: [
      CoordinatePlanePoint(
        x: 0,
        y: b,
        label: crossing == DiagramMark.worked ? '(0, ${_signed(b)})' : null,
        mark: crossing,
        guides: false,
      ),
    ],
    lines: [
      CoordinatePlaneLine(x1: p1.x, y1: p1.y, x2: p2.x, y2: p2.y),
    ],
    segments: [
      if (riseMark != DiagramMark.none) ...[
        CoordinatePlaneSegment(
          x1: 0,
          y1: b,
          x2: 1,
          y2: b,
          mark: DiagramMark.worked,
          label: '1',
          labelFlipped: m < 0,
        ),
        CoordinatePlaneSegment(
          x1: 1,
          y1: b,
          x2: 1,
          y2: b + m,
          mark: riseMark,
          label: riseMark == DiagramMark.worked ? _signed(m) : '?',
        ),
      ],
    ],
  );
  List<String> numberChoices(int right, List<int> wrong) {
    final out = <String>[];
    for (final w in wrong) {
      final s = _signed(w);
      if (w != right && !out.contains(s) && out.length < 3) out.add(s);
    }
    return out;
  }

  final questionDistractors = _distinctStrings(correct, candidates);
  final upOrDown = m > 0 ? 'up' : 'down';

  return GeneratedQuestion(
    conceptId: 'graph_linear_equation',
    prompt: 'Which equation does the line on this plane represent?',
    diagram: CoordinatePlaneSpec(
      minX: -6,
      maxX: 6,
      minY: -6,
      maxY: 6,
      lines: [
        CoordinatePlaneLine(
          x1: p1.x,
          y1: p1.y,
          x2: p2.x,
          y2: p2.y,
        ),
      ],
    ),
    correctAnswer: correct,
    distractors: questionDistractors,
    explanation: [
      'The slope is m = ${_signed(m)}: 1 right, ${m.abs()} $upOrDown.',
      'It crosses the y-axis at ${_signed(b)} (intercept b = ${_signed(b)}).',
      'So y = mx + b is $correct.',
    ],
    answerFormat: AnswerFormat.string,
    steps: [
      WalkthroughStep(
        prompt: 'At what y does the line cross the y-axis?',
        answer: _signed(b),
        distractors: numberChoices(b, [-b, b + 1, b - 1, m]),
        entry: StepEntry.choices,
        answerFormat: AnswerFormat.string,
        diagram: plane(crossing: DiagramMark.asking),
      ),
      WalkthroughStep(
        // Going down is a negative slope: say which way and ask for it.
        prompt: m > 0
            ? 'From there go 1 to the right. How far up is the line?'
            : 'Go 1 to the right and the line is ${-m} down. '
                  'What is the slope?',
        answer: _signed(m),
        distractors: numberChoices(m, [-m, b, m + 1, m - 1]),
        entry: StepEntry.choices,
        answerFormat: AnswerFormat.string,
        diagram: plane(
          crossing: DiagramMark.worked,
          riseMark: DiagramMark.asking,
        ),
      ),
      WalkthroughStep(
        prompt:
            'The slope is ${_signed(m)} and the line crosses the y-axis at '
            '${_signed(b)}. Which equation is it?',
        answer: correct,
        distractors: questionDistractors,
        entry: StepEntry.choices,
        answerFormat: AnswerFormat.string,
        diagram: plane(
          crossing: DiagramMark.worked,
          riseMark: DiagramMark.worked,
        ),
      ),
    ],
  );
}

// ─────────────────────────────────────────────────────────────────────────
// informal_line_of_fit (Grade 8)
// ─────────────────────────────────────────────────────────────────────────

/// Eight dots on or one square off y = [m]x + [b], all inside ±5, for
/// which that line is exactly the line of best fit: the gaps add up to
/// zero and do not lean to one side (Σe = 0 and Σxe = 0).
List<ScatterPlotPoint> _dotsAroundLine(int m, int b, Random rand) {
  final spots = [
    for (var x = -5; x <= 5; x++)
      for (final e in const [-1, 0, 1])
        if ((m * x + b + e).abs() <= 5) (x: x, e: e),
  ];
  // A steep line leaves the plot after 5 or 6 columns, so some columns
  // hold two dots there.
  final columns = {for (final s in spots) s.x}.length;
  final perColumn = columns >= 8 ? 1 : 2;
  while (true) {
    final used = <int, int>{};
    final pick = <({int x, int e})>[];
    for (final s in spots..shuffle(rand)) {
      if (pick.length == 8) break;
      if ((used[s.x] ?? 0) == perColumn) continue;
      used[s.x] = (used[s.x] ?? 0) + 1;
      pick.add(s);
    }
    final sum = pick.fold(0, (t, s) => t + s.e);
    final lean = pick.fold(0, (t, s) => t + s.x * s.e);
    final onLine = pick.where((s) => s.e == 0).length;
    if (pick.length < 8 || sum != 0 || lean != 0) continue;
    if (onLine > 4 || used.length < 5) continue;
    pick.sort((p, q) => p.x.compareTo(q.x));
    return [
      for (final s in pick) ScatterPlotPoint(x: s.x, y: m * s.x + b + s.e),
    ];
  }
}

/// Show 8 scatter-plot points along y ≈ mx + b plus a dashed "best fit"
/// line at the exact (m, b). Ask: "What is the slope of the dashed line
/// of best fit?" Slope is restricted to ±1 or ±2 for clean MC.
GeneratedQuestion informalLineOfFit(Random rand) {
  final m = const [-2, -1, 1, 2][rand.nextInt(4)];
  // Intercept chosen so the line passes near the centre of the visible
  // [-6, 6] × [-6, 6] plot at reasonable x values.
  final b = rand.nextInt(3) - 1; // -1, 0, 1
  final points = _dotsAroundLine(m, b, rand);
  // Two anchor points for the dashed best-fit line.
  final p1 = (x: -1, y: -m + b);
  final p2 = (x: 1, y: m + b);

  final pointA = '(${_signed(p1.x)}, ${_signed(p1.y)})';
  final pointB = '(${_signed(p2.x)}, ${_signed(p2.y)})';

  final correct = _signed(m);
  // MC over plausible-but-wrong slope guesses.
  final candidates = <String>[
    _signed(-m),
    _signed(m + 1),
    _signed(m - 1),
    '0',
  ];

  // Walk-through: two points on the dashed line, the rise and the run
  // between them, then rise ÷ run.
  final rise = p2.y - p1.y;
  const run = 2;
  ScatterPlotSpec stepPlot({
    required DiagramMark riseMark,
    DiagramMark runMark = DiagramMark.none,
  }) => ScatterPlotSpec(
    minX: -6,
    maxX: 6,
    minY: -6,
    maxY: 6,
    points: [
      // The data steps back: the steps are about the line, and a dot on
      // the rise would look like where it ends.
      for (final p in points) ScatterPlotPoint(x: p.x, y: p.y, faint: true),
      ScatterPlotPoint(x: p1.x, y: p1.y, label: 'A', ring: true),
      ScatterPlotPoint(x: p2.x, y: p2.y, label: 'B', ring: true),
    ],
    lineOfFit: ScatterPlotLineOfFit(
      x1: p1.x,
      y1: p1.y,
      x2: p2.x,
      y2: p2.y,
    ),
    segments: [
      // The run along A's height, then the rise up (or down) to B.
      // Until the run is asked about it is a plain guide, so the rise
      // is seen to start at A's height.
      ScatterPlotSegment(
        x1: p1.x,
        y1: p1.y,
        x2: p2.x,
        y2: p1.y,
        mark: runMark,
        label: switch (runMark) {
          DiagramMark.none => null,
          DiagramMark.asking => '?',
          DiagramMark.worked => '$run',
        },
      ),
      ScatterPlotSegment(
        x1: p2.x,
        y1: p1.y,
        x2: p2.x,
        y2: p2.y,
        mark: riseMark,
        label: riseMark == DiagramMark.worked ? _signed(rise) : '?',
      ),
    ],
  );
  final steps = <WalkthroughStep>[
    if (rise > 0)
      WalkthroughStep(
        prompt: 'From A to B, how far up do you go?',
        answer: '$rise',
        distractors: ['${rise * 2}', '${rise + 1}', '${rise - 1}'],
        // Choices here and for the run: the number pad would shrink the
        // plot too far to count squares on.
        entry: StepEntry.choices,
        diagram: stepPlot(riseMark: DiagramMark.asking),
      )
    else
      WalkthroughStep(
        // Going down is a negative rise: the step says which way and
        // asks for the sign.
        prompt: 'From A to B you go down ${-rise}. What is the rise?',
        answer: _signed(rise),
        distractors: _distinctStrings(_signed(rise), [
          _signed(-rise),
          _signed(run),
          _signed(rise - 1),
          _signed(rise + 1),
        ]),
        entry: StepEntry.choices,
        answerFormat: AnswerFormat.string,
        diagram: stepPlot(riseMark: DiagramMark.asking),
      ),
    WalkthroughStep(
      prompt: 'From A to B, how far across do you go?',
      answer: '$run',
      distractors: [if (rise.abs() != run) '${rise.abs()}' else '4', '1', '3'],
      entry: StepEntry.choices,
      diagram: stepPlot(
        riseMark: DiagramMark.worked,
        runMark: DiagramMark.asking,
      ),
    ),
    WalkthroughStep(
      prompt: 'Slope is rise ÷ run. What is the slope?',
      answer: correct,
      distractors: _distinctStrings(correct, [
        // Slips: did not divide, lost the sign, took the run.
        _signed(rise),
        _signed(-m),
        _signed(run),
        _signed(m + 1),
        _signed(m - 1),
      ]),
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: stepPlot(
        riseMark: DiagramMark.worked,
        runMark: DiagramMark.worked,
      ),
    ),
  ];

  return GeneratedQuestion(
    conceptId: 'informal_line_of_fit',
    prompt: 'What is the slope of the dashed line of best fit?',
    diagram: ScatterPlotSpec(
      minX: -6,
      maxX: 6,
      minY: -6,
      maxY: 6,
      points: points,
      lineOfFit: ScatterPlotLineOfFit(
        x1: p1.x,
        y1: p1.y,
        x2: p2.x,
        y2: p2.y,
      ),
    ),
    correctAnswer: correct,
    distractors: _distinctStrings(correct, candidates),
    explanation: [
      'Two points on the line: $pointA and $pointB.',
      'The rise is ${_signed(rise)} and the run is $run.',
      'Slope = rise ÷ run = ${_signed(rise)} ÷ $run = $correct.',
    ],
    answerFormat: AnswerFormat.string,
    steps: steps,
  );
}

/// Three unique string distractors that differ from [correct]. Throws
/// if the candidate pool exhausts (loud failure beats junk strings).
List<String> _distinctStrings(String correct, List<String> candidates) {
  final out = <String>[];
  final seen = <String>{correct};
  for (final c in candidates) {
    if (out.length >= 3) break;
    if (seen.add(c)) out.add(c);
  }
  if (out.length < 3) {
    throw StateError(
      'distractor pool exhausted: correct="$correct" candidates=$candidates',
    );
  }
  return out;
}
