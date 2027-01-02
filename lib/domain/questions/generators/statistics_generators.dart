import 'dart:math';

import 'package:math_city/domain/questions/diagram_spec.dart';
import 'package:math_city/domain/questions/distractors.dart';
import 'package:math_city/domain/questions/generated_question.dart';

/// Statistics generators (Grade 6 — `statistics` category).
///
/// All four answers are integers. The data list is shown verbatim in the
/// prompt as a comma-separated sequence — no diagram widget needed for
/// the basic measures (those come later via `BarChart`, `DotPlot`, etc.).

// ─────────────────────────────────────────────────────────────────────────
// Shared helpers
// ─────────────────────────────────────────────────────────────────────────

/// Three distinct whole-number-string distractors that differ from
/// [correct]. Seeds with [candidates] then walks outward.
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
      if (v < 0) continue;
      final s = '$v';
      if (seen.add(s)) out.add(s);
      if (out.length >= 3) break;
    }
  }
  return out.take(3).toList();
}

/// [n] different whole numbers in 1..50 that lie within 20 of each other,
/// so that each can be read off the axis of a phone-wide dot plot.
List<int> _readableValues(int n, Random rand) {
  final start = rand.nextInt(31) + 1; // 1..31
  final pool = List.generate(20, (i) => start + i)..shuffle(rand);
  return pool.take(n).toList();
}

String _formatList(List<int> xs) => xs.join(', ');

/// A walk-through picture of [plot]: every data value written above its
/// stack (the axis of a wide data set is too squeezed to read a value
/// off), with [marks] coloring single columns, [labels] replacing a
/// column's value with something worked out about it, and [notes] under
/// the plot. [meanAt] writes a worked-out mean on the axis.
DotPlotSpec _statsStepPlot(
  DotPlotSpec plot, {
  Map<int, DiagramMark> marks = const {},
  Map<int, String> labels = const {},
  List<DotPlotNote> notes = const [],
  DiagramMark all = DiagramMark.none,
  int? meanAt,
}) {
  final distinct = plot.values.toSet().toList()..sort();
  return plot.marked(
    columns: [
      for (final v in distinct)
        DotPlotColumnMark(
          v,
          dots: marks[v] ?? all,
          label: labels[v] ?? '$v',
          tick: v == meanAt ? DiagramMark.worked : DiagramMark.none,
        ),
      if (meanAt != null && !distinct.contains(meanAt))
        DotPlotColumnMark(meanAt, tick: DiagramMark.worked),
    ],
    notes: notes,
  );
}

// ─────────────────────────────────────────────────────────────────────────
// mean (Grade 6)
// ─────────────────────────────────────────────────────────────────────────

/// "Find the mean: 4, 6, 8, 10" → 7. Picks the mean first (1..20) and
/// the count (4..6), then generates a list with that mean by perturbing
/// the values symmetrically — guarantees an integer result.
GeneratedQuestion meanGenerator(Random rand) {
  final mean = rand.nextInt(20) + 1; // 1..20
  final n = rand.nextInt(3) + 4; // 4..6 values
  // Pick perturbations that sum to 0, then offset each value by `mean`.
  final perturbations = <int>[];
  for (var i = 0; i < n; i++) {
    perturbations.add((rand.nextInt(7)) - 3); // -3..3
  }
  // Force sum to 0 by adjusting the last value.
  final adjust = -perturbations.take(n - 1).fold<int>(0, (a, b) => a + b);
  perturbations[n - 1] = adjust;
  // Build values; re-roll if any goes below 1 or above 50.
  final values = perturbations.map((d) => mean + d).toList();
  if (values.any((v) => v < 1 || v > 50)) return meanGenerator(rand);
  // Shuffle so the list isn't sorted (which would give it away).
  values.shuffle(rand);

  final correct = '$mean';
  final candidates = <String>[
    '${values.reduce((a, b) => a + b)}', // forgot to divide
    '${values.reduce((a, b) => a + b) ~/ (n + 1)}', // wrong count
    '${values.reduce((a, b) => a + b) - n}',
  ];

  final minVal = values.reduce((a, b) => a < b ? a : b);
  final maxVal = values.reduce((a, b) => a > b ? a : b);
  final plot = DotPlotSpec(
    title: 'Data',
    axisLabel: 'Value',
    observationNoun: 'value',
    values: values,
    minX: (minVal - 1).clamp(0, 1 << 30),
    maxX: maxVal + 1,
  );

  // Walk-through: add the values, count them, share the total out. The
  // sum is written under the plot in the order the dots stand in, so a
  // stack of two reads as the same value twice.
  final sorted = [...values]..sort();
  final sum = sorted.reduce((a, b) => a + b);
  final sumLine = sorted.join(' + ');
  final sumDone = DotPlotNote('$sumLine = $sum');
  return GeneratedQuestion(
    conceptId: 'mean',
    prompt: 'Find the mean of the data shown.',
    diagram: plot,
    correctAnswer: correct,
    distractors: _wholeDistractors(mean, candidates, rand),
    explanation: [
      'Add them: ${values.join(' + ')} = ${values.reduce((a, b) => a + b)}.',
      'Divide by how many: $n values.',
      '${values.reduce((a, b) => a + b)} ÷ $n = $mean.',
    ],
    steps: [
      WalkthroughStep(
        prompt: 'Each dot is one value. Add them all. What is the total?',
        answer: '$sum',
        distractors: stepDistractors([
          // A stack counted once.
          sorted.toSet().reduce((a, b) => a + b),
          sum + 10,
          sum - 10,
        ], answer: sum),
        diagram: _statsStepPlot(
          plot,
          all: DiagramMark.asking,
          notes: [DotPlotNote('$sumLine = ?', mark: DiagramMark.asking)],
        ),
      ),
      WalkthroughStep(
        prompt: 'How many values are there? Count the dots.',
        answer: '$n',
        entry: StepEntry.keypad,
        diagram: _statsStepPlot(
          plot,
          all: DiagramMark.asking,
          notes: [sumDone],
        ),
      ),
      WalkthroughStep(
        prompt:
            'Share $sum equally among the $n values. '
            'What is $sum\u00A0÷\u00A0$n?',
        answer: correct,
        distractors: stepDistractors([
          sum - n,
          sum ~/ (n + 1),
          sum ~/ (n - 1),
        ], answer: mean),
        diagram: _statsStepPlot(
          plot,
          notes: [sumDone, DotPlotNote('$n values')],
        ),
      ),
    ],
  );
}

// ─────────────────────────────────────────────────────────────────────────
// median (Grade 6)
// ─────────────────────────────────────────────────────────────────────────

/// "Find the median: 3, 7, 2, 8, 5" → 5. Always odd count so the
/// median is the exact middle value (no averaging step needed).
GeneratedQuestion medianGenerator(Random rand) {
  final n = [5, 7][rand.nextInt(2)]; // 5 or 7 values
  // Generate distinct values 1..30, then take the n.
  final pool = List.generate(30, (i) => i + 1)..shuffle(rand);
  final values = pool.take(n).toList();
  final sorted = [...values]..sort();
  final median = sorted[n ~/ 2];
  final correct = '$median';

  final candidates = <String>[
    // Misconception: took the middle of the *original* (unsorted) list.
    '${values[n ~/ 2]}',
    // Misconception: took the min or max.
    '${sorted.first}',
    '${sorted.last}',
    // Misconception: took the mean.
    '${values.reduce((a, b) => a + b) ~/ n}',
  ];

  final minVal = sorted.first;
  final maxVal = sorted.last;
  final plot = DotPlotSpec(
    title: 'Data',
    axisLabel: 'Value',
    observationNoun: 'value',
    values: values,
    minX: (minVal - 1).clamp(0, 1 << 30),
    maxX: maxVal + 1,
  );

  // Walk-through: the dots already stand in order, so the median is the
  // middle dot counting from the left.
  final mid = n ~/ 2; // index of the middle value
  String nth(int k) => switch (k) {
    1 => '1st',
    2 => '2nd',
    3 => '3rd',
    _ => '${k}th',
  };
  return GeneratedQuestion(
    conceptId: 'median',
    prompt: 'Find the median of the data shown.',
    diagram: plot,
    correctAnswer: correct,
    distractors: _wholeDistractors(median, candidates, rand),
    explanation: [
      'Sort the values: ${_formatList(sorted)}.',
      'Middle of $n values is position ${n ~/ 2 + 1}.',
      'Median = $median.',
    ],
    steps: [
      WalkthroughStep(
        prompt: 'How many values are there? Count the dots.',
        answer: '$n',
        entry: StepEntry.keypad,
        diagram: _statsStepPlot(plot, all: DiagramMark.asking),
      ),
      WalkthroughStep(
        prompt:
            'The median is the middle dot. Counting from the left, '
            'which dot is the middle of $n?',
        answer: nth(mid + 1),
        distractors: [nth(mid), nth(mid + 2), nth(n)],
        entry: StepEntry.choices,
        answerFormat: AnswerFormat.string,
        diagram: _statsStepPlot(plot, notes: [DotPlotNote('$n values')]),
      ),
      WalkthroughStep(
        prompt:
            'Count the dots from the left. '
            'What value is the ${nth(mid + 1)} dot?',
        answer: correct,
        distractors: stepDistractors([
          sorted[mid - 1],
          sorted[mid + 1],
          sorted.first,
        ], answer: median),
        diagram: _statsStepPlot(
          plot,
          notes: [
            DotPlotNote('$n values'),
            DotPlotNote('middle: ${nth(mid + 1)} dot'),
          ],
        ),
      ),
    ],
  );
}

// ─────────────────────────────────────────────────────────────────────────
// mode (Grade 6)
// ─────────────────────────────────────────────────────────────────────────

/// "Find the mode: 2, 3, 3, 5, 7" → 3. Generates a list with exactly
/// one most-frequent value (no ties).
GeneratedQuestion modeGenerator(Random rand) {
  final modeVal = rand.nextInt(19) + 1; // 1..19
  final repeats = rand.nextInt(2) + 2; // 2 or 3 occurrences of mode
  final others = rand.nextInt(2) + 3; // 3 or 4 other distinct values
  // Pick `others` distinct values from 1..20 excluding modeVal.
  final pool = List.generate(20, (i) => i + 1)
    ..remove(modeVal)
    ..shuffle(rand);
  final otherValues = pool.take(others).toList();
  // Build the list: `repeats` copies of mode + the other distinct values.
  final values = <int>[
    ...List.filled(repeats, modeVal),
    ...otherValues,
  ]..shuffle(rand);

  final correct = '$modeVal';
  final candidates = <String>[
    // Misconception: gave the mean.
    '${values.reduce((a, b) => a + b) ~/ values.length}',
    // Misconception: gave one of the other values.
    '${otherValues.first}',
    '${otherValues.last}',
  ];

  final minVal = values.reduce((a, b) => a < b ? a : b);
  final maxVal = values.reduce((a, b) => a > b ? a : b);
  final plot = DotPlotSpec(
    title: 'Data',
    axisLabel: 'Value',
    observationNoun: 'value',
    values: values,
    minX: (minVal - 1).clamp(0, 1 << 30),
    maxX: maxVal + 1,
  );
  return GeneratedQuestion(
    conceptId: 'mode',
    prompt: 'Find the mode of the data shown.',
    diagram: plot,
    correctAnswer: correct,
    distractors: _wholeDistractors(modeVal, candidates, rand),
    explanation: [
      'Mode = value that appears most often.',
      '$modeVal appears $repeats times — more than any other.',
    ],
    // Walk-through: a value that appears more often is a taller stack, so
    // find the tallest stack, then read its value.
    steps: [
      WalkthroughStep(
        prompt: 'How many dots are in the tallest stack?',
        answer: '$repeats',
        entry: StepEntry.keypad,
        diagram: _statsStepPlot(plot),
      ),
      WalkthroughStep(
        prompt:
            'The mode is the value with the most dots. '
            'What value is the tallest stack at?',
        answer: correct,
        distractors: stepDistractors([
          repeats,
          otherValues.first,
          otherValues.last,
        ], answer: modeVal),
        diagram: _statsStepPlot(
          plot,
          marks: {modeVal: DiagramMark.asking},
          notes: [DotPlotNote('tallest stack: $repeats dots')],
        ),
      ),
    ],
  );
}

// ─────────────────────────────────────────────────────────────────────────
// iqr (Grade 6)
// ─────────────────────────────────────────────────────────────────────────

/// "Find the IQR: 2, 5, 7, 9, 11, 14, 18" → 9. Fixed at n=7 so the
/// lower half is exactly 3 values (Q1 = middle of {a,b,c} = b) and the
/// upper half is exactly 3 (Q3 = middle of {e,f,g} = f). Both Q1 and
/// Q3 are always integers; IQR = Q3 − Q1.
GeneratedQuestion iqrGenerator(Random rand) {
  const n = 7;
  final values = _readableValues(n, rand);
  final sorted = [...values]..sort();
  final q1 = sorted[1]; // median of lower half {sorted[0..2]}
  final q3 = sorted[5]; // median of upper half {sorted[4..6]}
  final iqr = q3 - q1;
  final correct = '$iqr';

  final candidates = <String>[
    // Misconception: gave the full range instead.
    '${sorted.last - sorted.first}',
    // Misconception: used the wrong quartile pair.
    '${sorted[5] - sorted[0]}',
    '${sorted[6] - sorted[1]}',
    // Misconception: gave the median.
    '${sorted[3]}',
  ];

  final plot = DotPlotSpec(
    title: 'Data',
    axisLabel: 'Value',
    observationNoun: 'value',
    values: values,
    minX: (sorted.first - 1).clamp(0, 1 << 30),
    maxX: sorted.last + 1,
  );

  // Walk-through: the dots stand in order, so the median is the 4th dot
  // and each quartile the middle of the three dots on one side of it.
  final median = sorted[3];
  const asking = DiagramMark.asking;
  const worked = DiagramMark.worked;
  return GeneratedQuestion(
    conceptId: 'iqr',
    prompt: 'Find the IQR of the data shown.',
    diagram: plot,
    correctAnswer: correct,
    distractors: _wholeDistractors(iqr, candidates, rand),
    explanation: [
      'Sort: ${_formatList(sorted)}.',
      'Median is ${sorted[3]} — splits the list in two halves.',
      'Q1 = $q1 (middle of lower half); Q3 = $q3 (middle of upper half).',
      'IQR = Q3 − Q1 = $q3 − $q1 = $iqr.',
    ],
    steps: [
      WalkthroughStep(
        prompt:
            'The median is the middle dot: the 4th of the 7, '
            'counting from the left. What value is it?',
        answer: '$median',
        distractors: stepDistractors([
          sorted[2],
          sorted[4],
          sorted[1],
        ], answer: median),
        diagram: _statsStepPlot(plot),
        practices: 'median',
      ),
      WalkthroughStep(
        prompt:
            'Q1 is the middle of the 3 dots left of the median. '
            'What is Q1?',
        answer: '$q1',
        distractors: stepDistractors([
          sorted[0],
          sorted[2],
          median,
        ], answer: q1),
        diagram: _statsStepPlot(
          plot,
          marks: {
            sorted[0]: asking,
            sorted[1]: asking,
            sorted[2]: asking,
            median: worked,
          },
          notes: [DotPlotNote('median = $median')],
        ),
      ),
      WalkthroughStep(
        prompt:
            'Q3 is the middle of the 3 dots right of the median. '
            'What is Q3?',
        answer: '$q3',
        distractors: stepDistractors([
          sorted[4],
          sorted[6],
          median,
        ], answer: q3),
        diagram: _statsStepPlot(
          plot,
          marks: {
            q1: worked,
            median: worked,
            sorted[4]: asking,
            sorted[5]: asking,
            sorted[6]: asking,
          },
          notes: [DotPlotNote('median = $median'), DotPlotNote('Q1 = $q1')],
        ),
      ),
      WalkthroughStep(
        prompt: 'The IQR is Q3 − Q1. What is $q3\u00A0−\u00A0$q1?',
        answer: correct,
        distractors: stepDistractors([
          q3 + q1,
          sorted.last - sorted.first,
          q3 - median,
        ], answer: iqr),
        diagram: _statsStepPlot(
          plot,
          marks: {q1: worked, q3: worked},
          notes: [DotPlotNote('Q1 = $q1'), DotPlotNote('Q3 = $q3')],
        ),
      ),
    ],
  );
}

// ─────────────────────────────────────────────────────────────────────────
// mad (Grade 6)
// ─────────────────────────────────────────────────────────────────────────

/// "Find the mean absolute deviation: 8, 10, 14, 16" → 3.
/// Generated as `{mean − 2d, mean − d, mean + d, mean + 2d}` so all
/// values are distinct, the mean is exactly `mean`, and MAD = 1.5·d.
/// Uses d ∈ {2, 4} only, giving integer MAD of 3 or 6.
GeneratedQuestion madGenerator(Random rand) {
  final d = rand.nextBool() ? 2 : 4; // → MAD = 3 or 6
  final mean = rand.nextInt(11) + (2 * d) + 1; // mean ≥ 2d+1 so values ≥ 1
  final values = <int>[mean - 2 * d, mean - d, mean + d, mean + 2 * d]
    ..shuffle(rand);
  const n = 4;
  final mad = (3 * d) ~/ 2; // == 1.5·d when d is even
  final absDevs = values.map((v) => (v - mean).abs()).toList();
  final sumAbsDevs = absDevs.reduce((a, b) => a + b);
  final correct = '$mad';

  final candidates = <String>[
    // Misconception: gave the mean instead.
    '$mean',
    // Misconception: forgot to take absolute values (sum of devs = 0).
    '0',
    // Misconception: gave the range.
    '${4 * d}',
    // Misconception: gave 2d (one of the deviations).
    '${2 * d}',
  ];

  final minVal = values.reduce((a, b) => a < b ? a : b);
  final maxVal = values.reduce((a, b) => a > b ? a : b);
  final plot = DotPlotSpec(
    title: 'Data',
    axisLabel: 'Value',
    observationNoun: 'value',
    values: values,
    minX: (minVal - 1).clamp(0, 1 << 30),
    maxX: maxVal + 1,
  );

  // Walk-through: find the mean, then how far each value is from it (one
  // below the mean and one above are asked; the other two are the same
  // distances and are filled in), then the mean of those distances.
  final sorted = [...values]..sort();
  final sum = n * mean;
  final low = sorted[0]; // 2d below the mean
  final high = sorted[2]; // d above the mean
  final meanNote = DotPlotNote('mean = $mean');
  final away = {for (final v in sorted) v: '${(v - mean).abs()} away'};
  const asking = DiagramMark.asking;
  const worked = DiagramMark.worked;
  return GeneratedQuestion(
    conceptId: 'mad',
    prompt: 'Find the mean absolute deviation of the data shown.',
    diagram: plot,
    correctAnswer: correct,
    distractors: _wholeDistractors(mad, candidates, rand),
    explanation: [
      'Mean = $mean.',
      'Absolute deviations: ${absDevs.join(", ")}.',
      'Total $sumAbsDevs ÷ $n = $mad.',
    ],
    steps: [
      WalkthroughStep(
        prompt: 'Start with the mean. Add the $n values. What is the total?',
        answer: '$sum',
        distractors: stepDistractors([
          sum + 10,
          sum - 10,
          sum + 2,
        ], answer: sum),
        diagram: _statsStepPlot(
          plot,
          all: asking,
          notes: [DotPlotNote('${sorted.join(' + ')} = ?', mark: asking)],
        ),
      ),
      WalkthroughStep(
        prompt:
            'Share $sum equally among the $n values. '
            'What is the mean?',
        answer: '$mean',
        distractors: stepDistractors([
          sum - n,
          sorted[1],
          sorted[2],
        ], answer: mean),
        diagram: _statsStepPlot(
          plot,
          notes: [DotPlotNote('${sorted.join(' + ')} = $sum')],
        ),
      ),
      WalkthroughStep(
        prompt: 'How far is $low from the mean, $mean?',
        answer: '${mean - low}',
        distractors: stepDistractors([
          mean + low,
          d,
          low,
        ], answer: mean - low),
        diagram: _statsStepPlot(
          plot,
          marks: {low: asking},
          meanAt: mean,
          notes: [meanNote],
        ),
      ),
      WalkthroughStep(
        prompt: 'How far is $high from the mean, $mean?',
        answer: '${high - mean}',
        distractors: stepDistractors([
          high + mean,
          2 * d,
          high,
        ], answer: high - mean),
        diagram: _statsStepPlot(
          plot,
          marks: {low: worked, high: asking},
          labels: {low: away[low]!},
          meanAt: mean,
          notes: [meanNote],
        ),
      ),
      WalkthroughStep(
        prompt:
            'The other two values are just as far away. '
            'Add the four distances. What is the total?',
        answer: '$sumAbsDevs',
        distractors: stepDistractors([
          3 * d, // a pair counted once
          0, // below the mean counted as negative
          sumAbsDevs + 2,
        ], answer: sumAbsDevs),
        diagram: _statsStepPlot(
          plot,
          all: worked,
          labels: away,
          meanAt: mean,
          notes: [
            meanNote,
            DotPlotNote(
              '${[for (final v in sorted) (v - mean).abs()].join(' + ')} = ?',
              mark: asking,
            ),
          ],
        ),
      ),
      WalkthroughStep(
        prompt:
            'The mean absolute deviation is the mean distance. '
            'What is $sumAbsDevs\u00A0÷\u00A0$n?',
        answer: correct,
        distractors: stepDistractors([
          sumAbsDevs - n,
          2 * d,
          mean,
        ], answer: mad),
        diagram: _statsStepPlot(
          plot,
          all: worked,
          labels: away,
          meanAt: mean,
          notes: [meanNote, DotPlotNote('distances add to $sumAbsDevs')],
        ),
      ),
    ],
  );
}

// ─────────────────────────────────────────────────────────────────────────
// range_data (Grade 6)
// ─────────────────────────────────────────────────────────────────────────

/// "Find the range: 4, 7, 1, 9, 3" → 8. Range = max − min.
GeneratedQuestion rangeDataGenerator(Random rand) {
  final n = rand.nextInt(3) + 5; // 5..7
  final values = _readableValues(n, rand);
  final maxV = values.reduce((a, b) => a > b ? a : b);
  final minV = values.reduce((a, b) => a < b ? a : b);
  final range = maxV - minV;
  final correct = '$range';

  final candidates = <String>[
    // Misconception: max + min.
    '${maxV + minV}',
    // Misconception: just the max.
    '$maxV',
    // Misconception: just the min.
    '$minV',
  ];

  final plot = DotPlotSpec(
    title: 'Data',
    axisLabel: 'Value',
    observationNoun: 'value',
    values: values,
    minX: (minV - 1).clamp(0, 1 << 30),
    maxX: maxV + 1,
  );
  final sorted = [...values]..sort();
  return GeneratedQuestion(
    conceptId: 'range_data',
    prompt: 'Find the range of the data shown.',
    diagram: plot,
    correctAnswer: correct,
    distractors: _wholeDistractors(range, candidates, rand),
    explanation: [
      'Range = highest value − lowest value.',
      '$maxV − $minV = $range.',
    ],
    // Walk-through: the two end dots, then the distance between them.
    steps: [
      WalkthroughStep(
        prompt: 'The highest value is the dot farthest right. What is it?',
        answer: '$maxV',
        distractors: stepDistractors([
          sorted[n - 2],
          minV,
          n,
        ], answer: maxV),
        diagram: _statsStepPlot(plot, marks: {maxV: DiagramMark.asking}),
      ),
      WalkthroughStep(
        prompt: 'The lowest value is the dot farthest left. What is it?',
        answer: '$minV',
        distractors: stepDistractors([
          sorted[1],
          maxV,
          n,
        ], answer: minV),
        diagram: _statsStepPlot(
          plot,
          marks: {maxV: DiagramMark.worked, minV: DiagramMark.asking},
          notes: [DotPlotNote('highest = $maxV')],
        ),
      ),
      WalkthroughStep(
        prompt:
            'The range is highest − lowest. '
            'What is $maxV\u00A0−\u00A0$minV?',
        answer: correct,
        distractors: stepDistractors([
          maxV + minV,
          maxV,
          minV,
        ], answer: range),
        diagram: _statsStepPlot(
          plot,
          marks: {maxV: DiagramMark.worked, minV: DiagramMark.worked},
          notes: [
            DotPlotNote('highest = $maxV'),
            DotPlotNote('lowest = $minV'),
          ],
        ),
      ),
    ],
  );
}
