import 'dart:math';

import 'package:math_city/domain/questions/diagram_spec.dart';
import 'package:math_city/domain/questions/generated_question.dart';

/// Scatter-plot generators (Grade 8, `stats` category).
///
/// Both generators use the `ScatterPlot` widget — a coordinate-plot
/// variant with lighter grid, optional axis labels, and no per-point
/// letter labels.
///
/// `scatter_plot_construct` (G8): a small table of (x, y) pairs is shown
/// in the prompt; the diagram is a scatter plot with all but one point
/// plotted. The student picks the missing point from 4 coordinate-string
/// MC options.
///
/// `scatter_plot_describe` (G8): the diagram is a scatter plot whose
/// points follow one of four patterns (positive linear, negative linear,
/// no association, nonlinear); the student picks the matching name.

const _minus = '−'; // U+2212

String _coord(int x, int y) {
  String fmt(int n) => n >= 0 ? '$n' : '$_minus${-n}';
  return '(${fmt(x)}, ${fmt(y)})';
}

// ─────────────────────────────────────────────────────────────────────────
// scatter_plot_construct (Grade 8)
// ─────────────────────────────────────────────────────────────────────────

/// Show a 5-row table of (x, y) pairs in the prompt + a scatter plot
/// with 4 of the 5 points already plotted. Ask which point is missing.
/// All x-values distinct in [1, 10]; all y-values distinct in [1, 10] so
/// the swap-distractor `(y, x)` is a genuinely different point.
GeneratedQuestion scatterPlotConstruct(Random rand) {
  // Pick 5 distinct x-values and 5 distinct y-values in [1, 10], pair
  // them up by shuffling y against x. Re-roll if any pair has x == y
  // (which would make the swap-distractor identical to the answer).
  late List<List<int>> pairs;
  for (var attempt = 0; attempt < 30; attempt++) {
    final xs = (List.generate(10, (i) => i + 1)..shuffle(rand)).take(5).toList()
      ..sort();
    final ys = (List.generate(
      10,
      (i) => i + 1,
    )..shuffle(rand)).take(5).toList();
    pairs = [
      for (var i = 0; i < 5; i++) [xs[i], ys[i]],
    ];
    if (pairs.every((p) => p[0] != p[1])) break;
  }

  final missingIdx = rand.nextInt(5);
  final missing = pairs[missingIdx];
  final mx = missing[0];
  final my = missing[1];

  final plotted = [
    for (var i = 0; i < 5; i++)
      if (i != missingIdx) ScatterPlotPoint(x: pairs[i][0], y: pairs[i][1]),
  ];

  // Distractors are three of the four pairs that ARE plotted. Every
  // choice then appears in the listed pairs, so the kid must check the
  // plot dot-by-dot — off-by-one coordinates that never appeared in
  // the list let the answer be deduced without looking at the plot.
  final distractorPairs = <List<int>>[
    for (var i = 0; i < pairs.length; i++)
      if (i != missingIdx) pairs[i],
  ]..shuffle(rand);
  distractorPairs.removeRange(3, distractorPairs.length);

  final tableRows = pairs.map((p) => '(${p[0]}, ${p[1]})').join('; ');

  // Walk-through: count the dots (one short), read one dot, then with
  // every dot read, find the listed pair that has none.
  final read = plotted.first;
  ScatterPlotSpec stepPlot(DiagramMark firstDot, {bool allRead = false}) =>
      ScatterPlotSpec(
        minX: 0,
        maxX: 11,
        minY: 0,
        maxY: 11,
        points: [
          for (final p in plotted)
            if (allRead)
              ScatterPlotPoint(
                x: p.x,
                y: p.y,
                mark: DiagramMark.worked,
                label: _coord(p.x, p.y),
              )
            else if (p == read)
              ScatterPlotPoint(
                x: p.x,
                y: p.y,
                mark: firstDot,
                label: firstDot == DiagramMark.asking ? '?' : null,
              )
            else
              p,
        ],
      );
  final readChoices = <String>{
    // Slip: x and y swapped.
    _coord(read.y, read.x),
    _coord(mx, my),
    for (final p in plotted.skip(1)) _coord(p.x, p.y),
  }.take(3).toList();
  final steps = <WalkthroughStep>[
    WalkthroughStep(
      prompt: '5 pairs are listed. How many dots are on the plot?',
      answer: '4',
      distractors: const ['5', '3', '6'],
      // Choices: the number pad would shrink the plot too far to count on.
      entry: StepEntry.choices,
      diagram: stepPlot(DiagramMark.none),
    ),
    WalkthroughStep(
      prompt: 'Which pair is the orange dot?',
      answer: _coord(read.x, read.y),
      distractors: readChoices,
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: stepPlot(DiagramMark.asking),
      practices: 'read_first_quadrant',
    ),
    WalkthroughStep(
      prompt: 'List: $tableRows. Which pair has no dot?',
      answer: _coord(mx, my),
      distractors: distractorPairs.map((p) => _coord(p[0], p[1])).toList(),
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: stepPlot(DiagramMark.worked, allRead: true),
    ),
  ];

  return GeneratedQuestion(
    conceptId: 'scatter_plot_construct',
    prompt:
        'These ordered pairs should all be plotted: $tableRows. '
        'Which point is missing from the diagram?',
    diagram: ScatterPlotSpec(
      minX: 0,
      maxX: 11,
      minY: 0,
      maxY: 11,
      points: plotted,
    ),
    correctAnswer: _coord(mx, my),
    distractors: distractorPairs.map((p) => _coord(p[0], p[1])).toList(),
    explanation: [
      "Read the listed pairs and find the one whose dot isn't on the plot yet.",
      "It's ${_coord(mx, my)}.",
    ],
    answerFormat: AnswerFormat.string,
    steps: steps,
  );
}

// ─────────────────────────────────────────────────────────────────────────
// scatter_plot_describe (Grade 8)
// ─────────────────────────────────────────────────────────────────────────

/// Whether [points] could be taken for a straight trend or for a V (or an
/// upside-down V) around x = 6.
bool _showsTrend(List<ScatterPlotPoint> points) {
  double correlation(num Function(int x) f) {
    final n = points.length;
    final us = [for (final p in points) f(p.x)];
    final meanU = us.reduce((a, b) => a + b) / n;
    final meanY = points.map((p) => p.y).reduce((a, b) => a + b) / n;
    var uy = 0.0;
    var uu = 0.0;
    var yy = 0.0;
    for (var i = 0; i < n; i++) {
      final du = us[i] - meanU;
      final dy = points[i].y - meanY;
      uy += du * dy;
      uu += du * du;
      yy += dy * dy;
    }
    // A flat row of dots has no spread at all: count it as a pattern.
    return yy == 0 ? 1 : uy / sqrt(uu * yy);
  }

  return correlation((x) => x).abs() > 0.3 ||
      correlation((x) => (x - 6).abs()).abs() > 0.5;
}

/// "What pattern does this scatter plot show?" 4-choice MC over Positive
/// association / Negative association / No association / Nonlinear. The
/// generator picks a pattern uniformly, then synthesises 8 points that
/// visibly follow it (with small jitter).
GeneratedQuestion scatterPlotDescribe(Random rand) {
  const patterns = <String>[
    'Positive association',
    'Negative association',
    'No association',
    'Nonlinear',
  ];
  final pattern = patterns[rand.nextInt(patterns.length)];
  const xs = [1, 2, 3, 4, 6, 8, 10, 11];
  final points = <ScatterPlotPoint>[];

  for (final x in xs) {
    int y;
    switch (pattern) {
      case 'Positive association':
        // y ≈ x + small jitter
        y = (x + rand.nextInt(3) - 1).clamp(1, 11);
      case 'Negative association':
        // y ≈ 12 - x + small jitter
        y = (12 - x + rand.nextInt(3) - 1).clamp(1, 11);
      case 'No association':
        // y is random independent of x
        y = rand.nextInt(11) + 1; // 1..11
      case 'Nonlinear':
        // V-shape: y ≈ |x - 6| + 1 + jitter
        y = ((x - 6).abs() + 1 + rand.nextInt(2)).clamp(1, 11);
      default:
        throw StateError('unknown pattern $pattern');
    }
    points.add(ScatterPlotPoint(x: x, y: y));
  }
  // Random dots sometimes line up by chance: re-roll those, or the plot
  // shows a trend while the answer says there is none.
  while (pattern == 'No association' && _showsTrend(points)) {
    for (var i = 0; i < points.length; i++) {
      points[i] = ScatterPlotPoint(x: points[i].x, y: rand.nextInt(11) + 1);
    }
  }

  // Walk-through: which way the dots go from left to right, then the name
  // of that pattern. A straight trend gets its line drawn in; the V gets
  // its lowest dot picked out.
  const ways = <String, String>{
    'Positive association': 'Up',
    'Negative association': 'Down',
    'No association': 'No clear way',
    'Nonlinear': 'Down, then up',
  };
  final lowest = points.reduce((a, b) => b.y < a.y ? b : a);
  final found = ScatterPlotSpec(
    minX: 0,
    maxX: 12,
    minY: 0,
    maxY: 12,
    points: [
      for (final p in points)
        if (pattern == 'Nonlinear' && identical(p, lowest))
          ScatterPlotPoint(x: p.x, y: p.y, mark: DiagramMark.worked)
        else
          p,
    ],
    lineOfFit: switch (pattern) {
      'Positive association' => const ScatterPlotLineOfFit(
        x1: 1,
        y1: 1,
        x2: 11,
        y2: 11,
        mark: DiagramMark.worked,
      ),
      'Negative association' => const ScatterPlotLineOfFit(
        x1: 1,
        y1: 11,
        x2: 11,
        y2: 1,
        mark: DiagramMark.worked,
      ),
      _ => null,
    },
  );
  final steps = <WalkthroughStep>[
    WalkthroughStep(
      prompt: 'Go from left to right. Which way do the dots go?',
      answer: ways[pattern]!,
      distractors: [
        for (final w in ways.values)
          if (w != ways[pattern]) w,
      ],
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
    ),
    WalkthroughStep(
      prompt: switch (pattern) {
        'Positive association' =>
          'As x gets bigger, so does y. What is that called?',
        'Negative association' =>
          'As x gets bigger, y gets smaller. What is that called?',
        'No association' =>
          'Knowing x tells you nothing about y. What is that called?',
        _ => 'The dots make a bend, not a line. What is that called?',
      },
      answer: pattern,
      distractors: patterns.where((p) => p != pattern).toList(),
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: found,
    ),
  ];

  return GeneratedQuestion(
    conceptId: 'scatter_plot_describe',
    prompt: 'What pattern does this scatter plot show?',
    diagram: ScatterPlotSpec(
      minX: 0,
      maxX: 12,
      minY: 0,
      maxY: 12,
      points: points,
    ),
    correctAnswer: pattern,
    distractors: patterns.where((p) => p != pattern).toList(),
    explanation: [_explanationFor(pattern)],
    answerFormat: AnswerFormat.string,
    steps: steps,
  );
}

String _explanationFor(String pattern) {
  switch (pattern) {
    case 'Positive association':
      return 'As x increases, y also tends to increase — points climb '
          'from lower-left to upper-right.';
    case 'Negative association':
      return 'As x increases, y tends to decrease — points fall from '
          'upper-left to lower-right.';
    case 'No association':
      return "y doesn't change in a clear direction as x increases — "
          'points scatter without a trend.';
    case 'Nonlinear':
      return 'Points follow a curve rather than a straight line.';
  }
  return '';
}
