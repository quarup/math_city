import 'dart:math';

import 'package:math_city/domain/questions/diagram_spec.dart';
import 'package:math_city/domain/questions/distractors.dart';
import 'package:math_city/domain/questions/generated_question.dart';

/// G5-G8 graph-related concepts that ride on the existing CoordinatePlane
/// widget: two_pattern_relationships, graph_proportional_slope,
/// qualitative_graph_features, interpret_slope_intercept_data.
/// Plus the text-only simulate_compound stats item.

List<String> _distinctStrings(String correct, List<String> candidates) {
  final out = <String>[];
  final seen = <String>{correct};
  for (final c in candidates) {
    if (out.length >= 3) break;
    if (seen.add(c)) out.add(c);
  }
  return out.take(3).toList();
}

/// [n] with a true minus sign.
String _signed(int n) => n >= 0 ? '$n' : '−${-n}';

String _qualSlopeExplanation() =>
    'Positive slope → increasing; negative slope → decreasing; '
    'zero slope → constant.';

// ─────────────────────────────────────────────────────────────────────────
// two_pattern_relationships (G5)
// ─────────────────────────────────────────────────────────────────────────

/// "Pattern A starts at 0 and adds 2 each time. Pattern B starts at 0
/// and adds 3 each time. Which point is on pattern B at step 4?" → (4, 12).
/// Visualized as two sets of ordered pairs on a Q1 coordinate plane.
GeneratedQuestion twoPatternRelationships(Random rand) {
  final stepA = rand.nextInt(3) + 1; // 1..3
  late int stepB;
  do {
    stepB = rand.nextInt(3) + 1;
  } while (stepB == stepA);
  // Plot 4 points each.
  final pointsA = <CoordinatePlanePoint>[];
  final pointsB = <CoordinatePlanePoint>[];
  for (var x = 1; x <= 4; x++) {
    pointsA.add(CoordinatePlanePoint(x: x, y: x * stepA, label: 'A'));
    pointsB.add(CoordinatePlanePoint(x: x, y: x * stepB, label: 'B'));
  }
  final askStep = rand.nextInt(3) + 2; // 2..4
  final askA = rand.nextBool();
  final pattern = askA ? 'A' : 'B';
  final step = askA ? stepA : stepB;
  final correct = '($askStep, ${askStep * step})';
  final value = askStep * step;
  final otherValue = askStep * (askA ? stepB : stepA);
  final top = 5 * (stepA > stepB ? stepA : stepB);
  CoordinatePlaneSpec plane(List<CoordinatePlaneSegment> segments) =>
      CoordinatePlaneSpec(
        minX: 0,
        maxX: 5,
        minY: 0,
        maxY: top,
        points: [...pointsA, ...pointsB],
        segments: segments,
      );
  final questionDistractors = _distinctStrings(correct, [
    // The OTHER pattern at the same step.
    '($askStep, ${askStep * (askA ? stepB : stepA)})',
    '(${askStep + 1}, ${(askStep + 1) * step})',
    '(${askStep - 1}, ${(askStep - 1) * step})',
    '(${askStep * step}, $askStep)', // swapped coords
  ]);
  return GeneratedQuestion(
    conceptId: 'two_pattern_relationships',
    prompt:
        'Pattern A adds $stepA each step; Pattern B adds $stepB each step. '
        'What is the point on Pattern $pattern at step $askStep?',
    diagram: CoordinatePlaneSpec(
      minX: 0,
      maxX: 5,
      minY: 0,
      maxY: 5 * (stepA > stepB ? stepA : stepB),
      points: [...pointsA, ...pointsB],
    ),
    correctAnswer: correct,
    distractors: questionDistractors,
    explanation: [
      'At step $askStep: $askStep × $step = ${askStep * step}.',
      'So the point is ($askStep, ${askStep * step}).',
    ],
    answerFormat: AnswerFormat.string,
    steps: [
      WalkthroughStep(
        prompt:
            'Pattern $pattern adds $step each step. At step $askStep, '
            'what is $askStep\u00A0×\u00A0$step?',
        answer: '$value',
        distractors: stepDistractors([
          otherValue,
          askStep + step,
          value + step,
          value - step,
        ], answer: value),
        entry: StepEntry.choices,
        diagram: plane([
          CoordinatePlaneSegment(
            x1: askStep,
            y1: 0,
            x2: askStep,
            y2: top,
            mark: DiagramMark.asking,
          ),
        ]),
      ),
      WalkthroughStep(
        prompt:
            'Step $askStep is $askStep across. Pattern $pattern is $value '
            'up. What is the point?',
        answer: correct,
        distractors: questionDistractors,
        entry: StepEntry.choices,
        answerFormat: AnswerFormat.string,
        diagram: plane([
          CoordinatePlaneSegment(
            x1: 0,
            y1: 0,
            x2: askStep,
            y2: 0,
            mark: DiagramMark.worked,
            label: '$askStep',
          ),
          CoordinatePlaneSegment(
            x1: askStep,
            y1: 0,
            x2: askStep,
            y2: value,
            mark: DiagramMark.worked,
            label: '$value',
          ),
        ]),
      ),
    ],
  );
}

// ─────────────────────────────────────────────────────────────────────────
// graph_proportional_slope (G8)
// ─────────────────────────────────────────────────────────────────────────

/// "What is the slope of this proportional relationship?" The line passes
/// through the origin and (1, k). Slope = k. CCSS 8.EE.B.5.
GeneratedQuestion graphProportionalSlope(Random rand) {
  // k ∈ [2, 5] for clarity. Random sign 50/50.
  final magnitude = rand.nextInt(4) + 2; // 2..5
  final isNeg = rand.nextBool();
  final k = isNeg ? -magnitude : magnitude;
  // Two-point line: origin and (1, k) — for negative k extend to (-1, -k)
  // so the line is centered in the plane and clearly through the origin.
  const range = 6;
  // Walk-through picture: one step right from the origin (the run), then
  // the rise back to the line.
  CoordinatePlaneSpec plane(DiagramMark riseMark) => CoordinatePlaneSpec(
    minX: -range,
    maxX: range,
    minY: -range,
    maxY: range,
    lines: [
      CoordinatePlaneLine(x1: -1, y1: -k, x2: 1, y2: k),
    ],
    segments: [
      CoordinatePlaneSegment(
        x1: 0,
        y1: 0,
        x2: 1,
        y2: 0,
        mark: DiagramMark.worked,
        label: '1',
        labelFlipped: isNeg,
      ),
      CoordinatePlaneSegment(
        x1: 1,
        y1: 0,
        x2: 1,
        y2: k,
        mark: riseMark,
        label: riseMark == DiagramMark.worked ? _signed(k) : '?',
      ),
    ],
  );
  final questionDistractors = _distinctStrings(_signed(k), [
    _signed(-k), // sign flip
    _signed(k + 1),
    _signed(k - 1),
    '$magnitude', // dropped sign
    '0',
  ]);
  // Build a 4-quadrant plane.
  return GeneratedQuestion(
    conceptId: 'graph_proportional_slope',
    prompt:
        'This line shows a proportional relationship y = kx. '
        'What is the slope k?',
    diagram: CoordinatePlaneSpec(
      minX: -range,
      maxX: range,
      minY: -range,
      maxY: range,
      lines: [
        CoordinatePlaneLine(
          x1: -1,
          y1: -k,
          x2: 1,
          y2: k,
        ),
      ],
    ),
    correctAnswer: _signed(k),
    distractors: questionDistractors,
    explanation: [
      'When x = 1, y = ${_signed(k)}. So the slope is ${_signed(k)}.',
    ],
    // Always answered from choices (see multipleChoiceOnly below), so the
    // format says so too: nothing then expects a number pad here.
    answerFormat: AnswerFormat.string,
    steps: [
      WalkthroughStep(
        // Going down is a negative rise: say which way and ask for it.
        prompt: isNeg
            ? 'From 0, go 1 to the right. The line is $magnitude down. '
                  'What is the rise?'
            : 'From 0, go 1 to the right. How far up is the line?',
        answer: _signed(k),
        distractors: _distinctStrings(_signed(k), [
          _signed(-k),
          '1',
          _signed(k + 1),
          _signed(k - 1),
        ]),
        entry: StepEntry.choices,
        answerFormat: AnswerFormat.string,
        diagram: plane(DiagramMark.asking),
      ),
      WalkthroughStep(
        prompt:
            'The slope k is rise ÷ run. '
            'What is ${_signed(k)}\u00A0÷\u00A01?',
        answer: _signed(k),
        distractors: questionDistractors,
        entry: StepEntry.choices,
        answerFormat: AnswerFormat.string,
        diagram: plane(DiagramMark.worked),
      ),
    ],
    // The graph is the ONLY source of the slope, and the keypad band
    // leaves too little vertical space to render it readably — MC keeps
    // the plane large enough to read.
    multipleChoiceOnly: true,
  );
}

// ─────────────────────────────────────────────────────────────────────────
// qualitative_graph_features (G8)
// ─────────────────────────────────────────────────────────────────────────

/// Show a line and ask "Is this function increasing, decreasing, or
/// constant?" — three-way classification by sign of slope. CCSS 8.F.B.5.
GeneratedQuestion qualitativeGraphFeatures(Random rand) {
  final kind = rand.nextInt(3); // 0 = increasing, 1 = decreasing, 2 = constant
  late int slope;
  final intercept = rand.nextInt(5) - 2; // -2..2
  late String correct;
  switch (kind) {
    case 0:
      slope = rand.nextInt(3) + 1; // 1..3
      correct = 'Increasing';
    case 1:
      slope = -(rand.nextInt(3) + 1); // -1..-3
      correct = 'Decreasing';
    default:
      slope = 0;
      correct = 'Constant';
  }
  final distractors = [
    if (correct != 'Increasing') 'Increasing',
    if (correct != 'Decreasing') 'Decreasing',
    if (correct != 'Constant') 'Constant',
    'Nonlinear',
  ].take(3).toList();

  // Walk-through: two points of the line, A on the left and B on the
  // right. Which way the line goes from A to B decides the name.
  final reach = switch (slope.abs()) {
    0 => 3,
    1 => 2,
    _ => 1,
  };
  CoordinatePlaneSpec walk(DiagramMark mark) => CoordinatePlaneSpec(
    minX: -5,
    maxX: 5,
    minY: -5,
    maxY: 5,
    lines: [
      CoordinatePlaneLine(
        x1: -3,
        y1: -3 * slope + intercept,
        x2: 3,
        y2: 3 * slope + intercept,
      ),
    ],
    points: [
      CoordinatePlanePoint(
        x: -reach,
        y: -reach * slope + intercept,
        label: 'A',
        mark: mark,
        guides: false,
      ),
      CoordinatePlanePoint(
        x: reach,
        y: reach * slope + intercept,
        label: 'B',
        mark: mark,
        guides: false,
      ),
    ],
  );
  final way = switch (kind) {
    0 => 'Up',
    1 => 'Down',
    _ => 'Stays level',
  };
  final steps = <WalkthroughStep>[
    WalkthroughStep(
      prompt: 'Go left to right, from A to B. Which way does the line go?',
      answer: way,
      distractors: [
        for (final w in const ['Up', 'Down', 'Stays level'])
          if (w != way) w,
      ],
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: walk(DiagramMark.asking),
    ),
    WalkthroughStep(
      prompt: switch (kind) {
        0 => 'As x gets bigger, y goes up. Is the function:',
        1 => 'As x gets bigger, y goes down. Is the function:',
        _ => 'As x gets bigger, y stays the same. Is the function:',
      },
      answer: correct,
      distractors: distractors,
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: walk(DiagramMark.worked),
    ),
  ];

  return GeneratedQuestion(
    conceptId: 'qualitative_graph_features',
    prompt: 'Looking at the graph, is this function:',
    diagram: CoordinatePlaneSpec(
      minX: -5,
      maxX: 5,
      minY: -5,
      maxY: 5,
      lines: [
        CoordinatePlaneLine(
          x1: -3,
          y1: -3 * slope + intercept,
          x2: 3,
          y2: 3 * slope + intercept,
        ),
      ],
    ),
    correctAnswer: correct,
    distractors: distractors,
    explanation: [
      _qualSlopeExplanation(),
      'Here the slope is ${_signed(slope)}, so the function is $correct.',
    ],
    answerFormat: AnswerFormat.string,
    steps: steps,
  );
}

// ─────────────────────────────────────────────────────────────────────────
// interpret_slope_intercept_data (G8)
// ─────────────────────────────────────────────────────────────────────────

/// "The line of best fit has slope 2 and y-intercept 5. Predict y when
/// x = 10." → 25 = 2·10 + 5. Tests CCSS 8.SP.A.3.
GeneratedQuestion interpretSlopeInterceptData(Random rand) {
  final m = rand.nextInt(4) + 2; // 2..5
  final b = rand.nextInt(10) + 1; // 1..10
  // Generate sample scatter points along y ≈ mx + b with small noise.
  final points = <ScatterPlotPoint>[];
  for (var x = 1; x <= 8; x++) {
    final noise = rand.nextInt(3) - 1; // -1..1
    points.add(
      ScatterPlotPoint(x: x, y: m * x + b + noise),
    );
  }
  // Show the best-fit line as a dashed overlay.
  final askX = rand.nextInt(5) + 10; // 10..14 (extrapolation)
  final correct = m * askX + b;

  // Walk-through: the plot stretches out to the x asked about, the line
  // carries its equation, and the two sums are m × x, then + b. The
  // first prompt repeats the equation because beside the number pad the
  // plot is too small to read it from.
  final product = m * askX;
  ScatterPlotSpec stepPlot({required bool multiplied}) => ScatterPlotSpec(
    minX: 0,
    maxX: 15,
    minY: 0,
    maxY: m * 15 + b + 2,
    points: [
      ...points,
      ScatterPlotPoint(
        x: askX,
        y: correct,
        mark: DiagramMark.asking,
        label: '?',
        ring: true,
      ),
    ],
    lineOfFit: ScatterPlotLineOfFit(
      x1: 0,
      y1: b,
      x2: 8,
      y2: m * 8 + b,
      label: multiplied ? 'y = $product + $b' : 'y = ${m}x + $b',
      labelMark: multiplied ? DiagramMark.worked : DiagramMark.none,
    ),
    segments: [
      ScatterPlotSegment(x1: askX, y1: 0, x2: askX, y2: correct),
    ],
  );
  final steps = <WalkthroughStep>[
    WalkthroughStep(
      prompt: 'y = ${m}x + $b, and x is $askX. What is $m × $askX?',
      answer: '$product',
      distractors: stepDistractors([
        m + askX,
        m * (askX - 1),
        m * 10,
      ], answer: product),
      diagram: stepPlot(multiplied: false),
    ),
    WalkthroughStep(
      // The product is said again: beside the number pad the plot is
      // too small to read it from.
      prompt: 'Add $b to $product. What is y?',
      answer: '$correct',
      distractors: stepDistractors([
        // Slips: forgot the intercept, took it away.
        product,
        product - b,
        correct + 10,
      ], answer: correct),
      diagram: stepPlot(multiplied: true),
    ),
  ];

  return GeneratedQuestion(
    conceptId: 'interpret_slope_intercept_data',
    prompt:
        'The line of best fit for these data is y = ${m}x + $b. '
        'Predict y when x = $askX.',
    diagram: ScatterPlotSpec(
      minX: 0,
      maxX: 10,
      minY: 0,
      maxY: m * 10 + b + 2,
      points: points,
      lineOfFit: ScatterPlotLineOfFit(
        x1: 0,
        y1: b,
        x2: 8,
        y2: m * 8 + b,
      ),
    ),
    correctAnswer: '$correct',
    distractors: integerDistractorsWith(
      correct,
      rand,
      // Misconception: forgot the intercept.
      misconception: m * askX,
    ),
    explanation: [
      'y = ${m}x + $b at x = $askX:',
      '$m × $askX + $b = $correct.',
    ],
    steps: steps,
  );
}

// ─────────────────────────────────────────────────────────────────────────
// simulate_compound (G7) — text-only
// ─────────────────────────────────────────────────────────────────────────

/// "Sam flips two coins 50 times and gets HH 12 times. What is the
/// experimental P(HH)?" — gives count out of trials and asks for the
/// experimental probability as a fraction. CCSS 7.SP.C.8.
GeneratedQuestion simulateCompound(Random rand) {
  final trials = [50, 100][rand.nextInt(2)];
  final happened = rand.nextInt((trials * 4) ~/ 10 - 5) + 5; // 5..(0.4·trials)
  final correct = '$happened/$trials';
  final prompt =
      'In a simulation, two coins were flipped $trials times. '
      'Both came up heads $happened times. Based on this simulation, '
      'what is the experimental probability of getting two heads?';
  // Walk-through: find all the tries, then the successful ones, then put
  // one over the other.
  // The steps show only the two sentences with the numbers, so the story
  // stays readable above the keypad.
  final story =
      'In a simulation, two coins were flipped $trials times. '
      'Both came up heads $happened times.';
  final tries = WorkLine('All tries: $trials', mark: DiagramMark.worked);
  final steps = [
    WalkthroughStep(
      prompt: 'How many times were the two coins flipped in all?',
      answer: '$trials',
      entry: StepEntry.keypad,
      diagram: WorkBoardSpec(
        story: story,
        storyHighlights: ['flipped $trials times'],
        lines: const [WorkLine('All tries: ?', mark: DiagramMark.asking)],
      ),
    ),
    WalkthroughStep(
      prompt: 'How many of those tries gave two heads?',
      answer: '$happened',
      entry: StepEntry.keypad,
      diagram: WorkBoardSpec(
        story: story,
        storyHighlights: ['heads $happened times'],
        lines: [
          tries,
          const WorkLine('Two heads: ?', mark: DiagramMark.asking),
        ],
      ),
    ),
    WalkthroughStep(
      prompt: 'Two heads out of all the tries. What is the probability?',
      answer: correct,
      distractors: [
        '$trials/$happened',
        '$happened/${trials - happened}',
        '${trials - happened}/$trials',
      ],
      answerFormat: AnswerFormat.fraction,
      // Both numbers are on the board; without the story they stay large
      // above the keypad.
      diagram: WorkBoardSpec(
        lines: [
          tries,
          WorkLine('Two heads: $happened', mark: DiagramMark.worked),
          const WorkLine('Probability: ?', mark: DiagramMark.asking),
        ],
      ),
    ),
  ];
  return GeneratedQuestion(
    conceptId: 'simulate_compound',
    prompt: prompt,
    correctAnswer: correct,
    distractors: _distinctStrings(correct, [
      '$trials/$happened', // flipped
      '$happened/${trials - happened}', // hits-to-misses ratio
      '${happened + 1}/$trials',
      '${happened - 1}/$trials',
      '${trials - happened}/$trials', // P(not both heads)
    ]),
    steps: steps,
    explanation: [
      'Experimental P = successes / trials = $happened / $trials.',
    ],
    answerFormat: AnswerFormat.fraction,
    // Shape `any`: canonical is the un-reduced successes/trials, but a
    // reduced equivalent (2/5 for 20/50) is just as correct.
  );
}
