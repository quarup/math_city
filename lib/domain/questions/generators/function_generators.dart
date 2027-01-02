import 'dart:math';

import 'package:math_city/domain/questions/diagram_spec.dart';
import 'package:math_city/domain/questions/distractors.dart';
import 'package:math_city/domain/questions/generated_question.dart';

/// Function-family generators — slope, line construction, function
/// recognition (Grade 8).
///
/// All math is integer-only in v1. Slopes are non-zero integers in
/// [-3, 4]. `slope_from_two_points` and `linear_function_construct`
/// render a `CoordinatePlane` diagram showing the two labelled points
/// + the line through them — sampling is rejected when any coord
/// would fall outside the visible plot ([-8, 8] square).

const _minus = '−'; // U+2212

String _signed(int n) => n >= 0 ? '$n' : '$_minus${-n}';

/// [n] after a minus sign: a negative goes in parentheses, `2 − (−2)`.
String _takenAway(int n) => n < 0 ? '(${_signed(n)})' : '$n';

/// "(x, y)" coordinate string with signed components.
String _coord(int x, int y) => '(${_signed(x)}, ${_signed(y)})';

/// String-MC distractor helper that guarantees 3 unique strings ≠ correct.
List<String> _uniqueDistractors(
  String correct,
  List<String> candidates, [
  List<String> fallback = const [],
]) {
  final out = <String>[];
  final seen = <String>{correct};
  for (final c in candidates) {
    if (out.length >= 3) break;
    if (seen.add(c)) out.add(c);
  }
  for (final c in fallback) {
    if (out.length >= 3) break;
    if (seen.add(c)) out.add(c);
  }
  return out.take(3).toList();
}

// ─────────────────────────────────────────────────────────────────────────
// slope_from_two_points (Grade 8)
// ─────────────────────────────────────────────────────────────────────────

/// "What is the slope of the line through (3, 5) and (7, 13)?" → 2.
/// Integer slopes only in v1 — m ∈ {-3, -2, -1, 1, 2, 3, 4}. Coords
/// re-rolled until both points fit inside [-8, 8] so the diagram
/// renders cleanly on a fixed plot.
GeneratedQuestion slopeFromTwoPoints(Random rand) {
  const slopes = <int>[-3, -2, -1, 1, 2, 3, 4];
  late int m;
  late int run;
  late int x1;
  late int x2;
  late int y1;
  late int y2;
  for (var attempt = 0; attempt < 60; attempt++) {
    m = slopes[rand.nextInt(slopes.length)];
    run = rand.nextInt(4) + 1; // 1..4
    x1 = rand.nextInt(9) - 4; // -4..4
    x2 = x1 + run;
    y1 = rand.nextInt(15) - 5; // -5..9
    y2 = y1 + m * run;
    if (x1 >= -8 && x2 <= 8 && y1 >= -8 && y1 <= 8 && y2 >= -8 && y2 <= 8) {
      break;
    }
  }
  final correct = _signed(m);

  final candidates = <String>[
    // Misconception: wrong sign.
    _signed(-m),
    // Misconception: gave Δy itself (forgot to divide by Δx).
    if (y2 - y1 != m) _signed(y2 - y1),
    // Misconception: gave Δx itself (denominator instead of slope).
    _signed(run),
    // Off-by-one.
    _signed(m + 1),
    _signed(m - 1),
  ];

  final rise = y2 - y1;
  CoordinatePlaneSpec plane({
    DiagramMark a = DiagramMark.none,
    DiagramMark b = DiagramMark.none,
    DiagramMark riseMark = DiagramMark.none,
    DiagramMark runMark = DiagramMark.none,
  }) => CoordinatePlaneSpec(
    minX: -8,
    maxX: 8,
    minY: -8,
    maxY: 8,
    points: [
      CoordinatePlanePoint(
        x: x1,
        y: y1,
        label: a == DiagramMark.worked ? 'A ${_coord(x1, y1)}' : 'A',
        mark: a,
      ),
      CoordinatePlanePoint(
        x: x2,
        y: y2,
        label: b == DiagramMark.worked ? 'B ${_coord(x2, y2)}' : 'B',
        mark: b,
      ),
    ],
    lines: [
      CoordinatePlaneLine(x1: x1, y1: y1, x2: x2, y2: y2),
    ],
    segments: [
      // The run along A's height, then the rise up (or down) to B.
      if (runMark != DiagramMark.none)
        CoordinatePlaneSegment(
          x1: x1,
          y1: y1,
          x2: x2,
          y2: y1,
          mark: runMark,
          label: runMark == DiagramMark.worked ? '$run' : '?',
        ),
      if (riseMark != DiagramMark.none)
        CoordinatePlaneSegment(
          x1: x2,
          y1: y1,
          x2: x2,
          y2: y2,
          mark: riseMark,
          label: riseMark == DiagramMark.worked ? _signed(rise) : '?',
        ),
    ],
  );

  List<String> pointChoices(int x, int y) => _uniqueDistractors(
    _coord(x, y),
    [_coord(y, x), _coord(x + 1, y), _coord(x, y + 1), _coord(x - 1, y)],
  );
  List<String> numberChoices(int right, List<int> wrong) => _uniqueDistractors(
    _signed(right),
    [for (final w in wrong) _signed(w)],
    [_signed(right + 2), _signed(right - 2), _signed(right + 3)],
  );
  const worked = DiagramMark.worked;
  const asking = DiagramMark.asking;

  return GeneratedQuestion(
    conceptId: 'slope_from_two_points',
    prompt:
        'What is the slope of the line through '
        '${_coord(x1, y1)} and ${_coord(x2, y2)}?',
    diagram: plane(),
    correctAnswer: correct,
    distractors: _uniqueDistractors(correct, candidates),
    explanation: [
      'Slope = (y₂ − y₁) ÷ (x₂ − x₁).',
      'Δy = ${_signed(y2)} − ${_takenAway(y1)} = ${_signed(y2 - y1)}.',
      'Δx = ${_signed(x2)} − ${_takenAway(x1)} = ${_signed(run)}.',
      'Slope = ${_signed(y2 - y1)} ÷ ${_signed(run)} = ${_signed(m)}.',
    ],
    answerFormat: AnswerFormat.string,
    steps: [
      WalkthroughStep(
        prompt: 'Where is point A?',
        answer: _coord(x1, y1),
        distractors: pointChoices(x1, y1),
        entry: StepEntry.choices,
        answerFormat: AnswerFormat.string,
        diagram: plane(a: asking),
        practices: 'plot_four_quadrants',
      ),
      WalkthroughStep(
        prompt: 'Where is point B?',
        answer: _coord(x2, y2),
        distractors: pointChoices(x2, y2),
        entry: StepEntry.choices,
        answerFormat: AnswerFormat.string,
        diagram: plane(a: worked, b: asking),
        practices: 'plot_four_quadrants',
      ),
      WalkthroughStep(
        // Going down is a negative rise: the sign is the whole lesson of
        // a falling line, so the step says which way and asks for it.
        prompt: rise > 0
            ? 'From A to B, how far up do you go?'
            : 'From A to B you go down ${-rise}. What is the rise?',
        answer: _signed(rise),
        distractors: numberChoices(rise, [
          if (rise < 0) -rise,
          if (run != rise) run,
          y2,
          rise + 1,
          rise - 1,
        ]),
        entry: StepEntry.choices,
        answerFormat: AnswerFormat.string,
        diagram: plane(a: worked, b: worked, riseMark: asking),
      ),
      WalkthroughStep(
        prompt: 'From A to B, how far across do you go?',
        answer: '$run',
        distractors: numberChoices(run, [
          if (rise != run) rise,
          if (x2 != run) x2,
          run + 1,
          run - 1,
        ]),
        entry: StepEntry.choices,
        answerFormat: AnswerFormat.string,
        diagram: plane(a: worked, b: worked, riseMark: worked, runMark: asking),
      ),
      WalkthroughStep(
        // No-break spaces: the division never wraps mid-way.
        prompt:
            'Slope is rise ÷ run. What is '
            '${_signed(rise)}\u00A0÷\u00A0$run?',
        answer: correct,
        distractors: numberChoices(m, [
          -m,
          if (rise - run != m) rise - run,
          m + 1,
          m - 1,
        ]),
        entry: StepEntry.choices,
        answerFormat: AnswerFormat.string,
        diagram: plane(a: worked, b: worked, riseMark: worked, runMark: worked),
      ),
    ],
  );
}

// ─────────────────────────────────────────────────────────────────────────
// linear_function_construct (Grade 8)
// ─────────────────────────────────────────────────────────────────────────

/// "Find the equation of the line through (1, 5) and (3, 11)" →
/// "y = 3x + 2". Output is a slope-intercept string. m ∈ {-3..-1, 1..4}
/// integer; b sampled so both points fit inside [-8, 8] for the diagram.
GeneratedQuestion linearFunctionConstruct(Random rand) {
  const slopes = <int>[-3, -2, -1, 1, 2, 3, 4];
  late int m;
  late int b;
  late int x1;
  late int x2;
  late int run;
  late int y1;
  late int y2;
  for (var attempt = 0; attempt < 60; attempt++) {
    m = slopes[rand.nextInt(slopes.length)];
    b = rand.nextInt(20) - 7; // -7..12
    x1 = rand.nextInt(7) - 3; // -3..3
    run = rand.nextInt(4) + 1; // 1..4
    x2 = x1 + run;
    y1 = m * x1 + b;
    y2 = m * x2 + b;
    if (x1 >= -8 && x2 <= 8 && y1 >= -8 && y1 <= 8 && y2 >= -8 && y2 <= 8) {
      break;
    }
  }

  String eqn(int mm, int bb) {
    final mPart = mm == 1
        ? 'x'
        : mm == -1
        ? '${_minus}x'
        : '${_signed(mm)}x';
    if (bb == 0) return 'y = $mPart';
    if (bb > 0) return 'y = $mPart + $bb';
    return 'y = $mPart $_minus ${-bb}';
  }

  final correct = eqn(m, b);
  final candidates = <String>[
    // Misconception: wrong-sign slope.
    eqn(-m, b),
    // Misconception: used y1 as intercept (forgot to subtract m·x1).
    if (y1 != b) eqn(m, y1),
    // Misconception: dropped the constant.
    if (b != 0) eqn(m, 0),
    // Misconception: swapped m and b (only when distinct & nonzero).
    if (m != b && b != 0) eqn(b, m),
  ];
  // Fallback distractors guaranteed distinct from correct: tweak intercept.
  final fallback = <String>[
    eqn(m, b + 1),
    eqn(m, b + 2),
    eqn(m, b - 1),
    eqn(m, b - 2),
  ];

  final rise = y2 - y1;
  // The line crosses the y-axis at (0, b). When that is off the plot
  // (b > 8) the steps work b out from point A instead of reading it.
  final crossingOnPlot = b >= -8 && b <= 8;
  CoordinatePlaneSpec plane({
    DiagramMark riseMark = DiagramMark.none,
    DiagramMark runMark = DiagramMark.none,
    DiagramMark crossing = DiagramMark.none,
  }) {
    String name(String letter, int x, int y) => x == 0 && crossingOnPlot
        ? switch (crossing) {
            DiagramMark.worked => '$letter ${_coord(x, y)}',
            _ => letter,
          }
        : letter;
    DiagramMark markOf(int x) =>
        x == 0 && crossingOnPlot ? crossing : DiagramMark.none;
    return CoordinatePlaneSpec(
      minX: -8,
      maxX: 8,
      minY: -8,
      maxY: 8,
      points: [
        CoordinatePlanePoint(
          x: x1,
          y: y1,
          label: name('A', x1, y1),
          mark: markOf(x1),
          guides: false,
        ),
        CoordinatePlanePoint(
          x: x2,
          y: y2,
          label: name('B', x2, y2),
          mark: markOf(x2),
          guides: false,
        ),
        if (crossing != DiagramMark.none &&
            crossingOnPlot &&
            x1 != 0 &&
            x2 != 0)
          CoordinatePlanePoint(
            x: 0,
            y: b,
            label: crossing == DiagramMark.worked ? _coord(0, b) : null,
            mark: crossing,
            guides: false,
          ),
      ],
      lines: [
        CoordinatePlaneLine(x1: x1, y1: y1, x2: x2, y2: y2),
      ],
      segments: [
        // The run along A's height, then the rise up (or down) to B.
        if (runMark != DiagramMark.none)
          CoordinatePlaneSegment(
            x1: x1,
            y1: y1,
            x2: x2,
            y2: y1,
            mark: runMark,
            label: runMark == DiagramMark.worked ? '$run' : '?',
            // Over the run when the line falls, to stay outside the
            // triangle.
            labelFlipped: rise < 0,
          ),
        if (riseMark != DiagramMark.none)
          CoordinatePlaneSegment(
            x1: x2,
            y1: y1,
            x2: x2,
            y2: y2,
            mark: riseMark,
            label: riseMark == DiagramMark.worked ? _signed(rise) : '?',
          ),
      ],
    );
  }

  List<String> numberChoices(int right, List<int> wrong) => _uniqueDistractors(
    _signed(right),
    [for (final w in wrong) _signed(w)],
    [_signed(right + 2), _signed(right - 2), _signed(right + 3)],
  );
  const worked = DiagramMark.worked;
  const asking = DiagramMark.asking;
  final questionDistractors = _uniqueDistractors(correct, candidates, fallback);
  final mTimesX = m * x1;
  final x1Shown = x1 < 0 ? '(${_signed(x1)})' : '$x1';
  // "3x" with the 1 dropped, as in the answer.
  final mx = eqn(m, 0).substring(4);

  return GeneratedQuestion(
    conceptId: 'linear_function_construct',
    prompt:
        'Find the equation of the line through '
        '${_coord(x1, y1)} and ${_coord(x2, y2)}.',
    diagram: CoordinatePlaneSpec(
      minX: -8,
      maxX: 8,
      minY: -8,
      maxY: 8,
      points: [
        CoordinatePlanePoint(x: x1, y: y1, label: 'A'),
        CoordinatePlanePoint(x: x2, y: y2, label: 'B'),
      ],
      lines: [
        CoordinatePlaneLine(x1: x1, y1: y1, x2: x2, y2: y2),
      ],
    ),
    correctAnswer: correct,
    distractors: questionDistractors,
    explanation: [
      'Slope: m = Δy ÷ Δx = ${_signed(y2 - y1)} ÷ ${_signed(run)}.',
      'So m = ${_signed(m)}.',
      'Intercept: b = y₁ − m·x₁ = ${_signed(y1 - m * x1)}.',
      'Equation: $correct.',
    ],
    answerFormat: AnswerFormat.string,
    steps: [
      WalkthroughStep(
        prompt: rise > 0
            ? 'From A to B, how far up do you go?'
            : 'From A to B you go down ${-rise}. What is the rise?',
        answer: _signed(rise),
        distractors: numberChoices(rise, [
          if (rise < 0) -rise,
          if (run != rise) run,
          rise + 1,
          rise - 1,
        ]),
        entry: StepEntry.choices,
        answerFormat: AnswerFormat.string,
        diagram: plane(riseMark: asking),
      ),
      WalkthroughStep(
        prompt: 'From A to B, how far across do you go?',
        answer: '$run',
        distractors: numberChoices(run, [
          if (rise != run) rise,
          run + 1,
          run - 1,
        ]),
        entry: StepEntry.choices,
        answerFormat: AnswerFormat.string,
        diagram: plane(riseMark: worked, runMark: asking),
      ),
      WalkthroughStep(
        // No-break spaces: the division never wraps mid-way.
        prompt:
            'Slope is rise ÷ run. What is '
            '${_signed(rise)}\u00A0÷\u00A0$run?',
        answer: _signed(m),
        distractors: numberChoices(m, [
          -m,
          if (rise - run != m) rise - run,
          m + 1,
          m - 1,
        ]),
        entry: StepEntry.choices,
        answerFormat: AnswerFormat.string,
        diagram: plane(riseMark: worked, runMark: worked),
        practices: 'slope_from_two_points',
      ),
      if (crossingOnPlot)
        WalkthroughStep(
          prompt: 'At what y does the line cross the y-axis?',
          answer: _signed(b),
          distractors: numberChoices(b, [
            if (b != 0) -b,
            if (y1 != b) y1,
            if (y2 != b) y2,
            b + 1,
            b - 1,
          ]),
          entry: StepEntry.choices,
          answerFormat: AnswerFormat.string,
          diagram: plane(riseMark: worked, runMark: worked, crossing: asking),
        )
      else ...[
        WalkthroughStep(
          prompt:
              'So y = $mx + b. At A, x is ${_signed(x1)}. What is '
              '${_signed(m)}\u00A0×\u00A0$x1Shown?',
          answer: _signed(mTimesX),
          distractors: numberChoices(mTimesX, [
            -mTimesX,
            m + x1,
            mTimesX + m,
          ]),
          entry: StepEntry.choices,
          answerFormat: AnswerFormat.string,
          diagram: plane(riseMark: worked, runMark: worked),
        ),
        WalkthroughStep(
          prompt:
              'At A, y is ${_signed(y1)}. So '
              '${_signed(y1)}\u00A0=\u00A0${_signed(mTimesX)}\u00A0+\u00A0b. '
              'What is b?',
          answer: _signed(b),
          distractors: numberChoices(b, [
            y1 + mTimesX,
            y1,
            -b,
            b + 1,
          ]),
          entry: StepEntry.choices,
          answerFormat: AnswerFormat.string,
          diagram: plane(riseMark: worked, runMark: worked),
        ),
      ],
      WalkthroughStep(
        prompt:
            'The slope is ${_signed(m)} and the line crosses the y-axis at '
            '${_signed(b)}. Which equation is it?',
        answer: correct,
        distractors: questionDistractors,
        entry: StepEntry.choices,
        answerFormat: AnswerFormat.string,
        diagram: plane(riseMark: worked, runMark: worked, crossing: worked),
      ),
    ],
  );
}

// ─────────────────────────────────────────────────────────────────────────
// function_definition_check (Grade 8)
// ─────────────────────────────────────────────────────────────────────────

/// "Is this a function? {(1, 2), (3, 4), (5, 6)}" → "Yes".
/// "Is this a function? {(1, 2), (3, 4), (1, 5)}" → "No".
/// Half the questions are functions (distinct x's), half repeat an x
/// with a different y.
GeneratedQuestion functionDefinitionCheck(Random rand) {
  final isFunction = rand.nextBool();
  final n = rand.nextBool() ? 3 : 4;
  // Pool of distinct x candidates.
  final xs = (List<int>.generate(11, (i) => i - 2)..shuffle(rand)).take(n);
  final pairs = <List<int>>[];
  for (final x in xs) {
    final y = rand.nextInt(11); // 0..10
    pairs.add([x, y]);
  }

  if (!isFunction) {
    // Replace one x with a previously-used x (different index), assign a
    // different y so the relation is not a function.
    final dupTargetIdx = rand.nextInt(n - 1); // 0..n-2
    final dupSourceIdx = n - 1; // overwrite the last entry
    final repeatedX = pairs[dupTargetIdx][0];
    int newY;
    do {
      newY = rand.nextInt(11);
    } while (newY == pairs[dupTargetIdx][1]);
    pairs[dupSourceIdx] = [repeatedX, newY];
    pairs.shuffle(rand);
  }

  final setText = '{${pairs.map((p) => _coord(p[0], p[1])).join(', ')}}';
  final correct = isFunction ? 'Yes' : 'No';
  // Yes/No only — a fixed set of pairs is never 'Sometimes' a function,
  // and with the whole set shown "Can't tell" is never right either.
  final distractors = <String>[
    if (isFunction) 'No' else 'Yes',
  ];

  // Walk-through: one pair per line, so the inputs stack up. Look for an
  // x that shows up twice; the two pairs that share it turn green.
  final seenX = <int>{};
  final repeated = [
    for (final p in pairs)
      if (!seenX.add(p[0])) p[0],
  ];
  final repeatedX = repeated.isEmpty ? null : repeated.first;
  final repeatedYs = [
    for (final p in pairs)
      if (p[0] == repeatedX) _signed(p[1]),
  ];
  List<WorkLine> pairLines(DiagramMark mark) => [
    for (final p in pairs)
      WorkLine(
        _coord(p[0], p[1]),
        mark: p[0] == repeatedX ? mark : DiagramMark.none,
      ),
  ];
  final steps = <WalkthroughStep>[
    WalkthroughStep(
      prompt:
          'x is the first number in each pair. '
          'Which x shows up twice?',
      answer: repeatedX == null ? 'None' : _signed(repeatedX),
      distractors: [
        if (repeatedX != null) 'None',
        for (final x in seenX)
          if (x != repeatedX) _signed(x),
      ].take(3).toList(),
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: WorkBoardSpec(lines: pairLines(DiagramMark.none)),
    ),
    WalkthroughStep(
      prompt: repeatedX == null
          ? 'A function gives each x just one y. Is this a function?'
          : 'A function gives each x just one y. '
                'Here ${_signed(repeatedX)} goes to '
                '${repeatedYs.join(' and ')}. Is this a function?',
      answer: correct,
      distractors: distractors,
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: WorkBoardSpec(lines: pairLines(DiagramMark.worked)),
    ),
  ];

  return GeneratedQuestion(
    conceptId: 'function_definition_check',
    prompt: 'Is this a function?\n$setText',
    correctAnswer: correct,
    distractors: distractors,
    explanation: [
      'A function maps each input (x) to exactly one output (y).',
      if (isFunction)
        'Every x in the set appears once — this is a function.'
      else
        'The same x appears with two different y values — not a function.',
    ],
    answerFormat: AnswerFormat.string,
    steps: steps,
  );
}

// ─────────────────────────────────────────────────────────────────────────
// compare_functions_representations (Grade 8)
// ─────────────────────────────────────────────────────────────────────────

/// "Function f: y = 3x + 2. Function g: passes through (1, 7) and (3, 17).
/// Which has the greater rate of change?" → "Function g".
///
/// Both f and g are linear with distinct positive integer slopes; their
/// representations are randomly chosen distinct entries from {equation,
/// two points, table}. Restricting slopes to positives keeps "greater
/// rate of change" unambiguous for grade 8.
GeneratedQuestion compareFunctionsRepresentations(Random rand) {
  int mF;
  int mG;
  do {
    mF = rand.nextInt(5) + 2; // 2..6
    mG = rand.nextInt(5) + 2;
  } while (mF == mG);
  final bF = rand.nextInt(9) + 1; // 1..9
  final bG = rand.nextInt(9) + 1;

  const reps = <String>['equation', 'two_points', 'table'];
  // Pick two distinct rep types — one each for f and g.
  final order = List<int>.generate(reps.length, (i) => i)..shuffle(rand);
  final repF = reps[order[0]];
  final repG = reps[order[1]];

  final fDesc = _describeLinearFunction(mF, bF, repF);
  final gDesc = _describeLinearFunction(mG, bG, repG);

  final greater = mF > mG ? 'f' : 'g';
  final correct = 'Function $greater';
  final other = greater == 'f' ? 'g' : 'f';

  final distractors = <String>[
    'Function $other',
    'They have the same rate of change',
    "It can't be determined",
  ];

  // Walk-through: each function's rate of change in turn, then compare.
  final story = 'Function f: $fDesc.\nFunction g: $gDesc.';
  final fRate = WorkLine(
    'f: y goes up $mF when x goes up 1',
    mark: DiagramMark.worked,
  );
  final gRate = WorkLine(
    'g: y goes up $mG when x goes up 1',
    mark: DiagramMark.worked,
  );
  final steps = [
    ..._rateSteps('f', mF, bF, repF, story, fDesc, const []),
    ..._rateSteps('g', mG, bG, repG, story, gDesc, [fRate]),
    WalkthroughStep(
      prompt: 'Which has the greater rate of change?',
      answer: correct,
      distractors: ['Function $other', 'They have the same rate of change'],
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: WorkBoardSpec(story: story, lines: [fRate, gRate]),
    ),
  ];

  return GeneratedQuestion(
    conceptId: 'compare_functions_representations',
    prompt:
        '$story\n'
        'Which has the greater rate of change?',
    steps: steps,
    correctAnswer: correct,
    distractors: distractors,
    explanation: [
      'Find the slope of each function.',
      'Slope of f: $mF. Slope of g: $mG.',
      'Since $mF ${mF > mG ? '>' : '<'} $mG, Function $greater is greater.',
    ],
    answerFormat: AnswerFormat.string,
  );
}

/// Walk-through steps that find one function's rate of change from the way
/// it is written. [done] is what the board already holds.
List<WalkthroughStep> _rateSteps(
  String name,
  int m,
  int b,
  String rep,
  String story,
  String desc,
  List<WorkLine> done,
) {
  WalkthroughStep step(
    String prompt,
    int answer,
    List<int> slips,
    String asking, {
    List<WorkLine> more = const [],
  }) => WalkthroughStep(
    prompt: prompt,
    answer: '$answer',
    distractors: stepDistractors(slips, answer: answer),
    // Choices: on a question answered in words the number pad grows that
    // question's extra keys.
    entry: StepEntry.choices,
    diagram: WorkBoardSpec(
      story: story,
      storyHighlights: [desc],
      lines: [
        ...done,
        ...more,
        WorkLine(asking, mark: DiagramMark.asking),
      ],
    ),
  );

  return switch (rep) {
    'equation' => [
      step(
        'Function $name: when x goes up by 1, how much does y go up?',
        m,
        [b, m + b],
        '$name: y goes up ? when x goes up 1',
      ),
    ],
    'table' => [
      step(
        'Function $name: from x = 0 to x = 1, how much does y go up?',
        m,
        [b, m + b],
        '$name: y goes up ? when x goes up 1',
      ),
    ],
    _ => [
      step(
        'Function $name: from x = 1 to x = 3, how much does y go up?',
        2 * m,
        [3 * m + b, m + b, m],
        '$name: ${3 * m + b} − ${m + b} = ?',
      ),
      step(
        'That was 2 steps of x. How much does y go up in 1 step?',
        m,
        [2 * m, 4 * m],
        '$name: y goes up ? when x goes up 1',
        more: [
          WorkLine(
            '$name: ${3 * m + b} − ${m + b} = ${2 * m}',
            mark: DiagramMark.worked,
          ),
        ],
      ),
    ],
  };
}

String _describeLinearFunction(int m, int b, String rep) {
  switch (rep) {
    case 'equation':
      return 'y = ${m}x + $b';
    case 'two_points':
      // x = 1 and x = 3 chosen for legibility; with positive integer m and
      // b the resulting y values are also positive integers.
      return 'passes through (1, ${m + b}) and (3, ${3 * m + b})';
    case 'table':
      return 'x→y values {(0, $b), (1, ${m + b}), (2, ${2 * m + b})}';
  }
  throw ArgumentError('Unknown representation: $rep');
}
