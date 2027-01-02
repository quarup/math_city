import 'dart:math';

import 'package:math_city/domain/questions/diagram_spec.dart';
import 'package:math_city/domain/questions/generated_question.dart';

/// Grade-6 generators that combine ratios with the coordinate plane.
///
/// `ratio_to_coordinate_pairs` plots a ratio's equivalent ordered pairs
/// `(k·a, k·b)` for `k = 1, 2, 3` and asks the kid to read off the
/// underlying ratio `a:b`.
///
/// `dependent_independent_vars` is text-only — picks a real-world
/// scenario (cost vs hours, distance vs time, …) and asks which of
/// the two named variables is the independent (or dependent) one.

// ─────────────────────────────────────────────────────────────────────────
// ratio_to_coordinate_pairs (Grade 6)
// ─────────────────────────────────────────────────────────────────────────

/// Pick a ratio `a:b` in lowest terms with `a, b ∈ [1, 4]` and `a != b`
/// (so the swap-distractor is meaningfully different). Plot
/// `(a, b)`, `(2a, 2b)`, `(3a, 3b)` on a Q1 plane. Ask: "What ratio do
/// these ordered pairs show?"
GeneratedQuestion ratioToCoordinatePairs(Random rand) {
  late int a;
  late int b;
  for (var attempt = 0; attempt < 30; attempt++) {
    a = rand.nextInt(4) + 1;
    b = rand.nextInt(4) + 1;
    if (a != b && _gcd(a, b) == 1) break;
  }

  final points = [
    CoordinatePlanePoint(x: a, y: b),
    CoordinatePlanePoint(x: 2 * a, y: 2 * b),
    CoordinatePlanePoint(x: 3 * a, y: 3 * b),
  ];

  final correct = '$a:$b';
  final candidates = <String>[
    '$b:$a', // swapped
    '${a + 1}:$b',
    '$a:${b + 1}',
    '${a + b}:$b',
  ];

  // Walk-through picture: the way from 0 to the first point, across and
  // then up.
  CoordinatePlaneSpec plane({
    required DiagramMark across,
    DiagramMark up = DiagramMark.none,
  }) => CoordinatePlaneSpec(
    minX: 0,
    maxX: 3 * a + 2,
    minY: 0,
    maxY: 3 * b + 2,
    axisNames: true,
    points: [
      CoordinatePlanePoint(
        x: a,
        y: b,
        mark: DiagramMark.asking,
        guides: false,
      ),
      CoordinatePlanePoint(x: 2 * a, y: 2 * b),
      CoordinatePlanePoint(x: 3 * a, y: 3 * b),
    ],
    segments: [
      CoordinatePlaneSegment(
        x1: 0,
        y1: 0,
        x2: a,
        y2: 0,
        mark: across,
        label: across == DiagramMark.worked ? '$a' : '?',
      ),
      if (up != DiagramMark.none)
        CoordinatePlaneSegment(
          x1: a,
          y1: 0,
          x2: a,
          y2: b,
          mark: up,
          label: up == DiagramMark.worked ? '$b' : '?',
        ),
    ],
  );
  List<String> numberChoices(int right, List<int> wrong) {
    final out = <String>[];
    for (final w in wrong) {
      if (w != right && !out.contains('$w') && out.length < 3) out.add('$w');
    }
    return out;
  }

  final questionDistractors = _distinctStrings(correct, candidates);

  return GeneratedQuestion(
    conceptId: 'ratio_to_coordinate_pairs',
    prompt:
        'These three plotted points all show the same ratio of '
        'x-value to y-value. What ratio is it?',
    diagram: CoordinatePlaneSpec(
      minX: 0,
      maxX: 3 * a + 2,
      minY: 0,
      maxY: 3 * b + 2,
      axisNames: true,
      points: points,
    ),
    correctAnswer: correct,
    distractors: questionDistractors,
    explanation: [
      'Read any plotted point: x = $a, y = $b.',
      'So the ratio of x to y is $a:$b.',
    ],
    answerFormat: AnswerFormat.string,
    steps: [
      WalkthroughStep(
        prompt: 'Look at the circled point. How far across from 0 is it?',
        answer: '$a',
        distractors: numberChoices(a, [b, 2 * a, a + 1, a - 1]),
        entry: StepEntry.choices,
        diagram: plane(across: DiagramMark.asking),
      ),
      WalkthroughStep(
        prompt: 'From there, how far up is the circled point?',
        answer: '$b',
        distractors: numberChoices(b, [a, 2 * b, b + 1, b - 1]),
        entry: StepEntry.choices,
        diagram: plane(across: DiagramMark.worked, up: DiagramMark.asking),
      ),
      WalkthroughStep(
        prompt: 'So x is $a and y is $b. What is the ratio of x to y?',
        answer: correct,
        distractors: questionDistractors,
        entry: StepEntry.choices,
        answerFormat: AnswerFormat.string,
        diagram: plane(across: DiagramMark.worked, up: DiagramMark.worked),
      ),
    ],
  );
}

int _gcd(int a, int b) => b == 0 ? a : _gcd(b, a % b);

// ─────────────────────────────────────────────────────────────────────────
// dependent_independent_vars (Grade 6)
// ─────────────────────────────────────────────────────────────────────────

class _Scenario {
  const _Scenario({
    required this.dependent,
    required this.independent,
    required this.context,
  });

  /// The variable that's CHANGED BY the other (the response).
  final String dependent;

  /// The variable you CHOOSE / the input.
  final String independent;

  /// One-sentence narrative pasted into the prompt.
  final String context;
}

const _scenarios = <_Scenario>[
  _Scenario(
    dependent: 'cost',
    independent: 'hours worked',
    context:
        'A handyman charges by the hour. Total cost depends on '
        'the hours worked.',
  ),
  _Scenario(
    dependent: 'distance traveled',
    independent: 'time',
    context:
        'A car drives at a steady speed. The distance traveled '
        'depends on the time elapsed.',
  ),
  _Scenario(
    dependent: 'height',
    independent: 'days since planting',
    context:
        'A bean plant grows a bit each day. Its height depends '
        'on how many days have passed since planting.',
  ),
  _Scenario(
    dependent: 'water in the tank',
    independent: 'minutes',
    context:
        'A tank is being filled at a constant rate. The amount '
        'of water depends on the minutes spent filling.',
  ),
  _Scenario(
    dependent: 'cost',
    independent: 'number of apples',
    context:
        'Apples cost 1 coin each. The total cost depends on the '
        'number of apples bought.',
  ),
];

/// "Which is the independent variable in this scenario?" — 50/50
/// between asking for the independent or dependent variable. 4-choice MC:
/// the two named variables + "Both vary together" + "Neither is a variable".
GeneratedQuestion dependentIndependentVars(Random rand) {
  final s = _scenarios[rand.nextInt(_scenarios.length)];
  final askIndependent = rand.nextBool();
  final correct = askIndependent ? s.independent : s.dependent;
  final wrong = askIndependent ? s.dependent : s.independent;

  // Walk-through: the story stays on the board with "depends on" lit up.
  // The one that depends is the dependent variable; the other is the
  // input. Asked for the dependent one, that single look is the answer.
  final steps = <WalkthroughStep>[
    if (askIndependent) ...[
      WalkthroughStep(
        prompt: 'Which one depends on the other?',
        answer: s.dependent,
        distractors: [s.independent],
        entry: StepEntry.choices,
        answerFormat: AnswerFormat.string,
        diagram: WorkBoardSpec(
          story: s.context,
          storyHighlights: const ['depends'],
        ),
      ),
      WalkthroughStep(
        prompt:
            'The other one is the input: it changes first. '
            'Which is the independent variable?',
        answer: correct,
        distractors: [wrong, 'Both vary together', 'Neither is a variable'],
        entry: StepEntry.choices,
        answerFormat: AnswerFormat.string,
        diagram: WorkBoardSpec(
          story: s.context,
          lines: [
            WorkLine('dependent: ${s.dependent}', mark: DiagramMark.worked),
          ],
        ),
      ),
    ] else
      WalkthroughStep(
        prompt: 'Dependent means it depends. Which one depends on the other?',
        answer: correct,
        distractors: [wrong, 'Both vary together', 'Neither is a variable'],
        entry: StepEntry.choices,
        answerFormat: AnswerFormat.string,
        diagram: WorkBoardSpec(
          story: s.context,
          storyHighlights: const ['depends'],
        ),
      ),
  ];

  return GeneratedQuestion(
    conceptId: 'dependent_independent_vars',
    prompt:
        '${s.context} Which is the '
        '${askIndependent ? "independent" : "dependent"} variable?',
    correctAnswer: correct,
    distractors: [
      wrong,
      'Both vary together',
      'Neither is a variable',
    ],
    explanation: [
      if (askIndependent)
        'The independent variable is the INPUT (chosen): ${s.independent}.'
      else
        'The dependent variable RESPONDS to the other: ${s.dependent}.',
    ],
    answerFormat: AnswerFormat.string,
    steps: steps,
  );
}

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
