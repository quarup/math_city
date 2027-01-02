import 'dart:math';

import 'package:math_city/domain/questions/diagram_spec.dart';
import 'package:math_city/domain/questions/generated_question.dart';

/// Bar-graph reading generators (Grade 2–3, `stats` category).
///
/// All three reuse a small pool of themed contexts (favorite fruit/color/
/// pet/sport + a city-builder construction-materials theme) so the chart
/// looks like a real survey or count rather than abstract category labels.
///
/// Convention: every chart has exactly 4 bars, picked from the chosen
/// theme. `bar_graph_read` / `bar_graph_compare` use scale = 1 so each
/// gridline is one unit; `scaled_bar_graph_read` uses scale ∈ {2, 5, 10}
/// and every bar value is an exact multiple of the scale.

// ─────────────────────────────────────────────────────────────────────────
// Themed contexts
// ─────────────────────────────────────────────────────────────────────────

class _ChartTheme {
  const _ChartTheme({
    required this.title,
    required this.categories,
    required this.readTemplate,
    required this.compareTemplate,
  });

  /// Header above the chart, e.g. "Favorite fruit".
  final String title;

  /// Four plural category labels (what each bar represents).
  final List<String> categories;

  /// Prompt for "read one bar", with `{c}` for the category. Per-theme
  /// because "How many items like signs?" — the survey phrasing applied
  /// to the materials chart — reads as nonsense.
  final String readTemplate;

  /// Prompt for "compare two bars", with `{a}` (bigger) and `{b}`.
  final String compareTemplate;

  String readPrompt(String c) => readTemplate.replaceAll('{c}', c);

  String comparePrompt(String a, String b) =>
      compareTemplate.replaceAll('{a}', a).replaceAll('{b}', b);
}

const _themes = <_ChartTheme>[
  _ChartTheme(
    title: 'Favorite fruit',
    categories: ['apples', 'bananas', 'grapes', 'oranges'],
    readTemplate: 'How many kids like {c}?',
    compareTemplate: 'How many more kids like {a} than {b}?',
  ),
  _ChartTheme(
    title: 'Favorite color',
    categories: ['red', 'blue', 'green', 'yellow'],
    readTemplate: 'How many kids like {c}?',
    compareTemplate: 'How many more kids like {a} than {b}?',
  ),
  _ChartTheme(
    title: 'Favorite pet',
    categories: ['dogs', 'cats', 'fish', 'birds'],
    readTemplate: 'How many kids like {c}?',
    compareTemplate: 'How many more kids like {a} than {b}?',
  ),
  _ChartTheme(
    title: 'Favorite sport',
    categories: ['soccer', 'basketball', 'swimming', 'tennis'],
    readTemplate: 'How many kids like {c}?',
    compareTemplate: 'How many more kids like {a} than {b}?',
  ),
  _ChartTheme(
    title: 'Materials at the site',
    categories: ['bricks', 'paint cans', 'cones', 'signs'],
    readTemplate: 'How many {c} are at the site?',
    compareTemplate: 'How many more {a} than {b} are at the site?',
  ),
];

// ─────────────────────────────────────────────────────────────────────────
// Shared helpers
// ─────────────────────────────────────────────────────────────────────────

/// Round `n` up to the next multiple of `step` (≥ 1). Used to pick a
/// nicely-sized y-axis top from the tallest bar.
int _roundUpTo(int n, int step) {
  if (n % step == 0) return n;
  return n + (step - n % step);
}

/// Three unique stringified-integer distractors that differ from
/// [correct]. Falls back to ±i bumps if the candidate pool dedupes
/// to fewer than 3.
List<String> _distinctIntStrings(int correct, List<String> candidates) {
  final out = <String>[];
  final seen = <String>{'$correct'};
  for (final c in candidates) {
    if (out.length >= 3) break;
    if (seen.add(c)) out.add(c);
  }
  for (var i = 1; out.length < 3 && i < 30; i++) {
    for (final delta in <int>[i, -i]) {
      final v = correct + delta;
      if (v < 0) continue;
      final s = '$v';
      if (seen.add(s)) out.add(s);
      if (out.length >= 3) break;
    }
  }
  return out.take(3).toList();
}

/// Where a bar stands, counted from the left (walk-through choices).
const _barPlaces = ['1st', '2nd', '3rd', '4th'];

/// [base] with walk-through marks: [marks] and [notes] by bar index, a
/// dashed level line from the top of each of the [guides] to the axis.
BarChartSpec _walkChart(
  BarChartSpec base, {
  Map<int, DiagramMark> marks = const {},
  Map<int, String> notes = const {},
  List<int> guides = const [],
  DiagramMark axisMark = DiagramMark.none,
  String axisNote = '',
  String footer = '',
}) => BarChartSpec(
  title: base.title,
  labels: base.labels,
  values: base.values,
  scale: base.scale,
  maxY: base.maxY,
  barMarks: [
    for (var i = 0; i < base.labels.length; i++) marks[i] ?? DiagramMark.none,
  ],
  barNotes: [for (var i = 0; i < base.labels.length; i++) notes[i] ?? ''],
  guideBars: guides,
  axisMark: axisMark,
  axisNote: axisNote,
  footer: footer,
  footerMark: footer.isEmpty ? DiagramMark.none : DiagramMark.asking,
);

// ─────────────────────────────────────────────────────────────────────────
// bar_graph_read (Grade 2)
// ─────────────────────────────────────────────────────────────────────────

/// "How many kids like apples?" with a 4-bar chart, scale = 1. Bar values
/// in [1, 10]; pairwise distinct so the wrong-bar misconception distractors
/// are unambiguous.
GeneratedQuestion barGraphRead(Random rand) {
  final theme = _themes[rand.nextInt(_themes.length)];

  // Pick 4 distinct values in 1..10.
  final pool = List.generate(10, (i) => i + 1)..shuffle(rand);
  final values = pool.take(4).toList();

  final askIndex = rand.nextInt(4);
  final askedLabel = theme.categories[askIndex];
  final correct = values[askIndex];

  // Misconception distractors: the OTHER three bar values (kid read the
  // wrong bar). _distinctIntStrings will fall back to ±i bumps if any
  // collide with `correct`, which can't happen here since values are
  // distinct.
  final otherValues = [
    for (var i = 0; i < 4; i++)
      if (i != askIndex) '${values[i]}',
  ];

  final maxV = values.reduce(max);
  final maxY = max(_roundUpTo(maxV, 2), maxV + 1);
  final chart = BarChartSpec(
    title: theme.title,
    labels: theme.categories,
    values: values,
    scale: 1,
    maxY: maxY,
  );

  return GeneratedQuestion(
    conceptId: 'bar_graph_read',
    prompt: theme.readPrompt(askedLabel),
    diagram: chart,
    correctAnswer: '$correct',
    distractors: _distinctIntStrings(correct, otherValues),
    explanation: [
      'Find the bar labeled "$askedLabel".',
      'Read its height from the y-axis: $correct.',
    ],
    steps: [
      WalkthroughStep(
        prompt: 'Which bar is labeled "$askedLabel"? Count from the left.',
        answer: _barPlaces[askIndex],
        distractors: [
          for (var i = 0; i < 4; i++)
            if (i != askIndex) _barPlaces[i],
        ],
        entry: StepEntry.choices,
        answerFormat: AnswerFormat.string,
      ),
      WalkthroughStep(
        prompt:
            'Follow the top of the $askedLabel bar across. '
            'What number does it reach?',
        answer: '$correct',
        // The other bars' heights: the kid read the wrong bar.
        distractors: _distinctIntStrings(correct, otherValues),
        diagram: _walkChart(
          chart,
          marks: {askIndex: DiagramMark.asking},
          notes: {askIndex: '?'},
          guides: [askIndex],
        ),
      ),
    ],
  );
}

// ─────────────────────────────────────────────────────────────────────────
// bar_graph_compare (Grade 2)
// ─────────────────────────────────────────────────────────────────────────

/// "How many more X than Y?" Picks two distinct categories with a positive
/// difference of at least 2, scale = 1. Difference always ≥ 2 so the
/// answer isn't trivially 1.
GeneratedQuestion barGraphCompare(Random rand) {
  final theme = _themes[rand.nextInt(_themes.length)];

  // Re-roll until the two indices we'll compare differ by ≥ 2.
  late List<int> values;
  late int hi;
  late int lo;
  do {
    final pool = List.generate(10, (i) => i + 1)..shuffle(rand);
    values = pool.take(4).toList();
    hi = rand.nextInt(4);
    do {
      lo = rand.nextInt(4);
    } while (lo == hi);
    if (values[hi] < values[lo]) {
      final tmp = hi;
      hi = lo;
      lo = tmp;
    }
  } while (values[hi] - values[lo] < 2);

  final correct = values[hi] - values[lo];
  final hiLabel = theme.categories[hi];
  final loLabel = theme.categories[lo];

  // Misconception distractors:
  //   - sum instead of difference
  //   - one of the two bar values (gave just one count)
  //   - difference using a wrong pair from the other two bars
  final others = [
    for (var i = 0; i < 4; i++)
      if (i != hi && i != lo) values[i],
  ];
  final wrongDiff = (others[0] - others[1]).abs();
  final candidates = <String>[
    '${values[hi] + values[lo]}',
    '${values[hi]}',
    '${values[lo]}',
    '$wrongDiff',
    '${correct + 1}',
    '${correct - 1}',
  ];

  final maxV = values.reduce(max);
  final maxY = max(_roundUpTo(maxV, 2), maxV + 1);
  final chart = BarChartSpec(
    title: theme.title,
    labels: theme.categories,
    values: values,
    scale: 1,
    maxY: maxY,
  );

  return GeneratedQuestion(
    conceptId: 'bar_graph_compare',
    prompt: theme.comparePrompt(hiLabel, loLabel),
    diagram: chart,
    correctAnswer: '$correct',
    distractors: _distinctIntStrings(correct, candidates),
    explanation: [
      '$hiLabel: ${values[hi]}. $loLabel: ${values[lo]}.',
      'Subtract: ${values[hi]} − ${values[lo]} = $correct.',
    ],
    steps: [
      WalkthroughStep(
        prompt: 'Read the $hiLabel bar. What number does its top reach?',
        answer: '${values[hi]}',
        entry: StepEntry.keypad,
        diagram: _walkChart(
          chart,
          marks: {hi: DiagramMark.asking},
          notes: {hi: '?'},
          guides: [hi],
        ),
        practices: 'bar_graph_read',
      ),
      WalkthroughStep(
        prompt: 'Read the $loLabel bar. What number does its top reach?',
        answer: '${values[lo]}',
        entry: StepEntry.keypad,
        diagram: _walkChart(
          chart,
          marks: {hi: DiagramMark.worked, lo: DiagramMark.asking},
          notes: {hi: '${values[hi]}', lo: '?'},
          guides: [lo],
        ),
        practices: 'bar_graph_read',
      ),
      WalkthroughStep(
        // The two numbers are on the bars; the prompt says what to do
        // with them in the question's own words.
        prompt: theme.comparePrompt(hiLabel, loLabel),
        answer: '$correct',
        distractors: _distinctIntStrings(correct, candidates),
        diagram: _walkChart(
          chart,
          marks: {hi: DiagramMark.worked, lo: DiagramMark.worked},
          notes: {hi: '${values[hi]}', lo: '${values[lo]}'},
          footer: '${values[hi]} − ${values[lo]} = ?',
        ),
      ),
    ],
  );
}

// ─────────────────────────────────────────────────────────────────────────
// scaled_bar_graph_read (Grade 3)
// ─────────────────────────────────────────────────────────────────────────

/// "How many kids like apples?" with a 4-bar chart whose y-axis ticks
/// every 2, 5, or 10 units. Each bar value is an exact multiple of the
/// scale and bars are pairwise distinct.
GeneratedQuestion scaledBarGraphRead(Random rand) {
  final theme = _themes[rand.nextInt(_themes.length)];
  final scale = const [2, 5, 10][rand.nextInt(3)];

  // Pick 4 distinct multipliers in 1..7, then bar values are
  // multiplier * scale. Bars therefore land in {scale, 2·scale, …, 7·scale}.
  final pool = List.generate(7, (i) => i + 1)..shuffle(rand);
  final multipliers = pool.take(4).toList();
  final values = multipliers.map((m) => m * scale).toList();

  final askIndex = rand.nextInt(4);
  final askedLabel = theme.categories[askIndex];
  final correct = values[askIndex];
  final correctMultiplier = multipliers[askIndex];

  // Misconception distractors:
  //   - forgot the scale: gave the gridline count (multiplier) only
  //   - wrong scale: used scale=1 (also covered by above) and value×scale²
  //   - other bar values (wrong-bar misconception)
  final candidates = <String>[
    '$correctMultiplier',
    '${correctMultiplier * scale * scale}',
    for (var i = 0; i < 4; i++)
      if (i != askIndex) '${values[i]}',
  ];

  final maxV = values.reduce(max);
  final maxY = _roundUpTo(maxV, scale);
  final paddedMaxY = maxY == maxV ? maxY + scale : maxY;
  final chart = BarChartSpec(
    title: theme.title,
    labels: theme.categories,
    values: values,
    scale: scale,
    maxY: paddedMaxY,
  );

  return GeneratedQuestion(
    conceptId: 'scaled_bar_graph_read',
    prompt: theme.readPrompt(askedLabel),
    diagram: chart,
    correctAnswer: '$correct',
    distractors: _distinctIntStrings(correct, candidates),
    explanation: [
      'Find the bar labeled "$askedLabel".',
      'Each gridline is worth $scale.',
      'The bar reaches $correctMultiplier gridlines.',
      '$correctMultiplier × $scale = $correct.',
    ],
    steps: [
      WalkthroughStep(
        prompt: 'Look at the numbers up the side. What do they count by?',
        answer: '$scale',
        // Counting by ones is the slip this concept is about.
        distractors: _distinctIntStrings(scale, const ['1', '2', '5', '10']),
        diagram: _walkChart(chart, axisMark: DiagramMark.asking),
      ),
      WalkthroughStep(
        prompt:
            'Follow the top of the $askedLabel bar across. '
            'What number does it reach?',
        answer: '$correct',
        distractors: _distinctIntStrings(correct, candidates),
        diagram: _walkChart(
          chart,
          marks: {askIndex: DiagramMark.asking},
          notes: {askIndex: '?'},
          guides: [askIndex],
          axisMark: DiagramMark.worked,
          axisNote: 'by ${scale}s',
        ),
      ),
    ],
  );
}
