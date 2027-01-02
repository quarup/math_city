import 'dart:math';

import 'package:math_city/domain/questions/diagram_spec.dart';
import 'package:math_city/domain/questions/distractors.dart';
import 'package:math_city/domain/questions/generated_question.dart';

/// K-G3 picture-graph generators sharing the new PictureGraph widget.
/// `classify_count_categories` (K), `three_category_data` (G1),
/// `picture_graph_read` (G2), `scaled_picture_graph` (G3).

/// Themed contexts: each context is a title + a list of
/// (label, plural, icon) rows. `label` is the short row header on the
/// chart; `plural` is the human-readable noun phrase used in prompts
/// ("How many {plural} are there?").
class _PictureContext {
  const _PictureContext({
    required this.title,
    required this.rows,
  });

  final String title;
  final List<(String label, String plural, String icon)> rows;
}

const _contexts = <_PictureContext>[
  _PictureContext(
    title: 'Favorite fruit',
    rows: [
      ('Apple', 'apples', '🍎'),
      ('Banana', 'bananas', '🍌'),
      ('Grape', 'grapes', '🍇'),
      ('Orange', 'oranges', '🍊'),
    ],
  ),
  _PictureContext(
    title: 'Pets at home',
    rows: [
      ('Dog', 'dogs', '🐶'),
      ('Cat', 'cats', '🐱'),
      ('Fish', 'fish', '🐟'),
      ('Bird', 'birds', '🐦'),
    ],
  ),
  _PictureContext(
    title: 'Cars on the street',
    rows: [
      ('Red', 'red cars', '🚗'),
      ('Blue', 'blue SUVs', '🚙'),
      ('Yellow', 'yellow taxis', '🚕'),
      ('White', 'white vans', '🚐'),
    ],
  ),
  _PictureContext(
    // Not "Today's …" — the graph counts days across a stretch of time,
    // and a single day can't have 7 sunny days.
    title: "This month's weather",
    rows: [
      ('Sunny', 'sunny days', '☀️'),
      ('Cloudy', 'cloudy days', '☁️'),
      ('Rainy', 'rainy days', '🌧️'),
      ('Snowy', 'snowy days', '❄️'),
    ],
  ),
];

// ─────────────────────────────────────────────────────────────────────────
// classify_count_categories (K) — "How many of <one category>?"
// ─────────────────────────────────────────────────────────────────────────

/// Show 2 categories with small counts (1..5 each, distinct); ask for
/// the count of one. CCSS K.MD.B.3.
GeneratedQuestion classifyCountCategories(Random rand) {
  final ctx = _contexts[rand.nextInt(_contexts.length)];
  // Use the first two rows of the context.
  final labels = [ctx.rows[0].$1, ctx.rows[1].$1];
  final plurals = [ctx.rows[0].$2, ctx.rows[1].$2];
  final icons = [ctx.rows[0].$3, ctx.rows[1].$3];
  // Counts in [1, 5], pairwise distinct so the wrong-row distractor is
  // unambiguous.
  late int a;
  late int b;
  do {
    a = rand.nextInt(5) + 1;
    b = rand.nextInt(5) + 1;
  } while (a == b);
  final values = [a, b];
  final askIdx = rand.nextInt(2);
  final correct = values[askIdx];
  final graph = PictureGraphSpec(
    title: ctx.title,
    rowLabels: labels,
    values: values,
    icons: icons,
  );
  return GeneratedQuestion(
    conceptId: 'classify_count_categories',
    prompt: 'How many ${plurals[askIdx]} are there?',
    diagram: graph,
    correctAnswer: '$correct',
    distractors: integerDistractorsWith(
      correct,
      rand,
      misconception: values[1 - askIdx], // read the wrong row
    ),
    explanation: ['Count the icons in the ${labels[askIdx]} row → $correct.'],
    // Find the row, then count it: the same two steps as the bigger graphs.
    steps: _oneRowSteps(
      graph,
      askIdx: askIdx,
      plural: plurals[askIdx],
      places: const ['Top row', 'Bottom row'],
      placePrompt: 'Which row shows the ${plurals[askIdx]}?',
    ),
  );
}

/// [base] with walk-through marks: [marks] and [notes] by row index, the
/// key's mark, and a line of working under the graph.
PictureGraphSpec _walkGraph(
  PictureGraphSpec base, {
  Map<int, DiagramMark> marks = const {},
  Map<int, String> notes = const {},
  DiagramMark keyMark = DiagramMark.none,
  String footer = '',
}) => PictureGraphSpec(
  title: base.title,
  rowLabels: base.rowLabels,
  values: base.values,
  icons: base.icons,
  scale: base.scale,
  rowMarks: [
    for (var i = 0; i < base.rowLabels.length; i++)
      marks[i] ?? DiagramMark.none,
  ],
  rowNotes: [for (var i = 0; i < base.rowLabels.length; i++) notes[i] ?? ''],
  keyMark: keyMark,
  footer: footer,
  footerMark: footer.isEmpty ? DiagramMark.none : DiagramMark.asking,
);

/// The two steps of "how many in one row": find the row, then count it.
/// [places] names each row's position from the top ("1st").
List<WalkthroughStep> _oneRowSteps(
  PictureGraphSpec graph, {
  required int askIdx,
  required String plural,
  required List<String> places,
  required String placePrompt,
}) {
  final correct = graph.values[askIdx];
  return [
    WalkthroughStep(
      prompt: placePrompt,
      answer: places[askIdx],
      distractors: [
        for (var i = 0; i < places.length; i++)
          if (i != askIdx) places[i],
      ],
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
    ),
    WalkthroughStep(
      prompt:
          'Count the pictures in the ${graph.rowLabels[askIdx]} row. '
          'How many $plural?',
      answer: '$correct',
      // The other rows' counts: the kid counted the wrong row.
      distractors: stepDistractors([
        for (var i = 0; i < graph.values.length; i++)
          if (i != askIdx) graph.values[i],
      ], answer: correct),
      diagram: _walkGraph(
        graph,
        marks: {askIdx: DiagramMark.asking},
        notes: {askIdx: '?'},
      ),
    ),
  ];
}

/// One typed step per row in [rows]: count it, with the rows counted
/// before it left green with their counts.
List<WalkthroughStep> _countRowsSteps(
  PictureGraphSpec graph,
  List<int> rows,
  List<String> plurals,
) => [
  for (final (n, r) in rows.indexed)
    WalkthroughStep(
      prompt:
          'Count the pictures in the ${graph.rowLabels[r]} row. '
          'How many ${plurals[r]}?',
      answer: '${graph.values[r]}',
      entry: StepEntry.keypad,
      diagram: _walkGraph(
        graph,
        marks: {
          for (final done in rows.take(n)) done: DiagramMark.worked,
          r: DiagramMark.asking,
        },
        notes: {
          for (final done in rows.take(n)) done: '${graph.values[done]}',
          r: '?',
        },
      ),
    ),
];

// ─────────────────────────────────────────────────────────────────────────
// three_category_data (G1)
// ─────────────────────────────────────────────────────────────────────────

/// Same shape as `classify_count_categories` but with 3 categories and
/// asks one of "how many of a row" or "how many in all". Counts in
/// `[1, 6]`, pairwise distinct. CCSS 1.MD.C.4.
GeneratedQuestion threeCategoryData(Random rand) {
  final ctx = _contexts[rand.nextInt(_contexts.length)];
  final labels = [ctx.rows[0].$1, ctx.rows[1].$1, ctx.rows[2].$1];
  final plurals = [ctx.rows[0].$2, ctx.rows[1].$2, ctx.rows[2].$2];
  final icons = [ctx.rows[0].$3, ctx.rows[1].$3, ctx.rows[2].$3];
  final values = <int>[];
  while (values.length < 3) {
    final v = rand.nextInt(6) + 1;
    if (!values.contains(v)) values.add(v);
  }
  // 50% asks one row, 50% asks the total.
  final askTotal = rand.nextBool();
  final graph = PictureGraphSpec(
    title: ctx.title,
    rowLabels: labels,
    values: values,
    icons: icons,
  );
  if (askTotal) {
    final total = values.reduce((a, b) => a + b);
    final firstTwo = values[0] + values[1];
    const allWorked = {
      0: DiagramMark.worked,
      1: DiagramMark.worked,
      2: DiagramMark.worked,
    };
    final allCounts = {for (var i = 0; i < 3; i++) i: '${values[i]}'};
    return GeneratedQuestion(
      conceptId: 'three_category_data',
      prompt:
          'How many ${plurals.take(plurals.length - 1).join(', ')}, '
          'and ${plurals.last} are there in all?',
      diagram: graph,
      correctAnswer: '$total',
      distractors: integerDistractorsWith(
        total,
        rand,
        // Misconception: gave one row's count.
        misconception: values[rand.nextInt(3)],
      ),
      explanation: ['${values.join(' + ')} = $total.'],
      steps: [
        ..._countRowsSteps(graph, const [0, 1, 2], plurals),
        WalkthroughStep(
          prompt: 'Put the ${plurals[0]} and ${plurals[1]} together. How many?',
          answer: '$firstTwo',
          distractors: stepDistractors([
            values[0],
            values[1],
            firstTwo + 1,
          ], answer: firstTwo),
          diagram: _walkGraph(
            graph,
            marks: allWorked,
            notes: allCounts,
            footer: '${values[0]} + ${values[1]} = ?',
          ),
          practices: firstTwo <= 10 ? 'add_within_10' : 'add_within_20',
        ),
        WalkthroughStep(
          prompt: 'Now add the ${plurals[2]}. How many in all?',
          answer: '$total',
          distractors: stepDistractors([
            firstTwo,
            total - 1,
            total + 1,
          ], answer: total),
          diagram: _walkGraph(
            graph,
            marks: allWorked,
            notes: allCounts,
            footer: '$firstTwo + ${values[2]} = ?',
          ),
          practices: total <= 10 ? 'add_within_10' : 'add_within_20',
        ),
      ],
    );
  } else {
    final askIdx = rand.nextInt(3);
    final correct = values[askIdx];
    return GeneratedQuestion(
      conceptId: 'three_category_data',
      prompt: 'How many ${plurals[askIdx]} are there?',
      diagram: graph,
      correctAnswer: '$correct',
      distractors: integerDistractorsWith(
        correct,
        rand,
        misconception: values[(askIdx + 1) % 3], // read wrong row
      ),
      explanation: [
        'Count the icons in the ${labels[askIdx]} row → $correct.',
      ],
      steps: _oneRowSteps(
        graph,
        askIdx: askIdx,
        plural: plurals[askIdx],
        places: const ['1st', '2nd', '3rd'],
        placePrompt:
            'Which row shows the ${plurals[askIdx]}? Count from the top.',
      ),
    );
  }
}
// ─────────────────────────────────────────────────────────────────────────
// picture_graph_read (G2)
// ─────────────────────────────────────────────────────────────────────────

/// 4 categories, scale = 1, counts in [2, 9]. Ask "How many X?" or
/// "How many more X than Y?". CCSS 2.MD.D.10.
GeneratedQuestion pictureGraphRead(Random rand) {
  final ctx = _contexts[rand.nextInt(_contexts.length)];
  final labels = ctx.rows.map((r) => r.$1).toList();
  final plurals = ctx.rows.map((r) => r.$2).toList();
  final icons = ctx.rows.map((r) => r.$3).toList();
  final values = <int>[];
  while (values.length < 4) {
    final v = rand.nextInt(8) + 2; // 2..9
    if (!values.contains(v)) values.add(v);
  }
  // 50% "how many X", 50% "how many more X than Y" (X > Y).
  final isCompare = rand.nextBool();
  final graph = PictureGraphSpec(
    title: ctx.title,
    rowLabels: labels,
    values: values,
    icons: icons,
  );
  if (!isCompare) {
    final askIdx = rand.nextInt(4);
    final correct = values[askIdx];
    return GeneratedQuestion(
      conceptId: 'picture_graph_read',
      prompt: 'How many ${plurals[askIdx]} are there?',
      diagram: graph,
      correctAnswer: '$correct',
      distractors: integerDistractorsWith(
        correct,
        rand,
        misconception: values[(askIdx + 1) % 4],
      ),
      explanation: [
        'Count the icons in the ${labels[askIdx]} row → $correct.',
      ],
      steps: _oneRowSteps(
        graph,
        askIdx: askIdx,
        plural: plurals[askIdx],
        places: const ['1st', '2nd', '3rd', '4th'],
        placePrompt:
            'Which row shows the ${plurals[askIdx]}? Count from the top.',
      ),
    );
  } else {
    // Find a pair (i, j) with values[i] > values[j].
    final pairs = <(int, int)>[];
    for (var i = 0; i < 4; i++) {
      for (var j = 0; j < 4; j++) {
        if (i != j && values[i] > values[j]) pairs.add((i, j));
      }
    }
    final (i, j) = pairs[rand.nextInt(pairs.length)];
    final correct = values[i] - values[j];
    return GeneratedQuestion(
      conceptId: 'picture_graph_read',
      prompt:
          'How many more ${plurals[i]} than '
          '${plurals[j]} are there?',
      diagram: graph,
      correctAnswer: '$correct',
      distractors: integerDistractorsWith(
        correct,
        rand,
        // Misconception: gave the sum instead of the difference.
        misconception: values[i] + values[j],
      ),
      explanation: [
        '${values[i]} − ${values[j]} = $correct.',
      ],
      steps: [
        ..._countRowsSteps(graph, [i, j], plurals),
        WalkthroughStep(
          prompt: 'How many more ${plurals[i]} than ${plurals[j]} are there?',
          answer: '$correct',
          distractors: stepDistractors([
            values[i] + values[j],
            values[i],
            values[j],
          ], answer: correct),
          diagram: _walkGraph(
            graph,
            marks: {i: DiagramMark.worked, j: DiagramMark.worked},
            notes: {i: '${values[i]}', j: '${values[j]}'},
            footer: '${values[i]} − ${values[j]} = ?',
          ),
          practices: 'sub_within_10',
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────
// scaled_picture_graph (G3) — "Each 🍎 = 2"
// ─────────────────────────────────────────────────────────────────────────

/// 4 categories, scale ∈ {2, 5, 10}, drawn-icon count in [1, 7],
/// real-value = drawnIcons × scale. CCSS 3.MD.B.3.
String _iconTimesScaleLine(int icons, int scale, int total) =>
    '$icons ${icons == 1 ? "icon" : "icons"} × $scale = $total.';

GeneratedQuestion scaledPictureGraph(Random rand) {
  final ctx = _contexts[rand.nextInt(_contexts.length)];
  final labels = ctx.rows.map((r) => r.$1).toList();
  final plurals = ctx.rows.map((r) => r.$2).toList();
  final icons = ctx.rows.map((r) => r.$3).toList();
  final scale = [2, 5, 10][rand.nextInt(3)];
  final iconCounts = <int>[];
  while (iconCounts.length < 4) {
    final v = rand.nextInt(7) + 1; // 1..7 icons drawn per row
    if (!iconCounts.contains(v)) iconCounts.add(v);
  }
  final values = iconCounts.map((n) => n * scale).toList();
  final askIdx = rand.nextInt(4);
  final correct = values[askIdx];
  final graph = PictureGraphSpec(
    title: ctx.title,
    rowLabels: labels,
    values: values,
    icons: icons,
    scale: scale,
  );
  final drawn = iconCounts[askIdx];
  // The fruit graph is a survey: its pictures stand for kids, not fruit.
  final question = ctx.title == 'Favorite fruit'
      ? 'How many kids chose ${plurals[askIdx]}?'
      : 'How many ${plurals[askIdx]} are there?';

  return GeneratedQuestion(
    conceptId: 'scaled_picture_graph',
    prompt: question,
    diagram: graph,
    correctAnswer: '$correct',
    distractors: integerDistractorsWith(
      correct,
      rand,
      // Misconception: gave the icon count without multiplying by scale.
      misconception: iconCounts[askIdx],
    ),
    explanation: [
      'Look at the ${labels[askIdx]} row.',
      _iconTimesScaleLine(iconCounts[askIdx], scale, correct),
    ],
    steps: [
      WalkthroughStep(
        prompt: 'Look at the key under the graph. How many is each picture?',
        answer: '$scale',
        // "One picture is one" is the slip this concept is about.
        distractors: stepDistractors(const [1, 2, 5, 10], answer: scale),
        diagram: _walkGraph(graph, keyMark: DiagramMark.asking),
      ),
      WalkthroughStep(
        prompt: 'How many pictures are in the ${labels[askIdx]} row?',
        answer: '$drawn',
        entry: StepEntry.keypad,
        diagram: _walkGraph(
          graph,
          marks: {askIdx: DiagramMark.asking},
          notes: {askIdx: '?'},
          keyMark: DiagramMark.worked,
        ),
      ),
      WalkthroughStep(
        prompt: 'So ${question.replaceFirst('How', 'how')}',
        answer: '$correct',
        distractors: stepDistractors([
          drawn,
          drawn + scale,
          (drawn + 1) * scale,
        ], answer: correct),
        diagram: _walkGraph(
          graph,
          marks: {askIdx: DiagramMark.worked},
          notes: {askIdx: '$drawn'},
          keyMark: DiagramMark.worked,
          footer: '$drawn × $scale = ?',
        ),
        practices: 'mult_facts_$scale',
      ),
    ],
  );
}
