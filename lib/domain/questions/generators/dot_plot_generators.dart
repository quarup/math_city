import 'dart:math';

import 'package:math_city/domain/questions/diagram_spec.dart';
import 'package:math_city/domain/questions/distractors.dart';
import 'package:math_city/domain/questions/fraction.dart';
import 'package:math_city/domain/questions/generated_question.dart';

/// Dot-plot / line-plot reading generators (`stats` category).
///
/// `line_plot_whole` (G2) asks "How many measured X?" — a literal read of
/// the dot stack above one tick. `dot_plot` (G6) asks "How many measured
/// at least X?" — a threshold filter across the whole dot plot.
///
/// Both reuse the same themed pool below; each theme carries plural-form
/// item + a prompt template so the question reads naturally.

// ─────────────────────────────────────────────────────────────────────────
// Themed contexts
// ─────────────────────────────────────────────────────────────────────────

class _DotPlotTheme {
  const _DotPlotTheme({
    required this.title,
    required this.axisLabel,
    required this.observationNoun,
    required this.exactPrompt,
    required this.atLeastPrompt,
  });

  /// Header above the plot.
  final String title;

  /// Caption under the x-axis (the units of measurement).
  final String axisLabel;

  /// Singular name for what one dot stands for, e.g. "family". Drawn as
  /// a key under the axis so the reader never has to infer it.
  final String observationNoun;

  /// Returns "How many shells are 6 centimetres long?" given `v`.
  final String Function(int v) exactPrompt;

  /// Returns "How many shells are at least 6 centimetres long?" given `v`.
  final String Function(int v) atLeastPrompt;
}

final _themes = <_DotPlotTheme>[
  _DotPlotTheme(
    title: 'Shell lengths',
    axisLabel: 'Length in centimetres',
    observationNoun: 'shell',
    exactPrompt: (v) => 'How many shells are $v centimetres long?',
    atLeastPrompt: (v) => 'How many shells are at least $v centimetres long?',
  ),
  _DotPlotTheme(
    title: 'Seedling heights',
    axisLabel: 'Height in centimetres',
    observationNoun: 'seedling',
    exactPrompt: (v) => 'How many seedlings are $v centimetres tall?',
    atLeastPrompt: (v) =>
        'How many seedlings are at least $v centimetres tall?',
  ),
  _DotPlotTheme(
    title: 'Books read',
    axisLabel: 'Number of books',
    observationNoun: 'kid',
    exactPrompt: (v) => 'How many kids read $v books?',
    atLeastPrompt: (v) => 'How many kids read at least $v books?',
  ),
  _DotPlotTheme(
    title: 'Pets per family',
    axisLabel: 'Number of pets',
    observationNoun: 'family',
    exactPrompt: (v) => 'How many families have $v pets?',
    atLeastPrompt: (v) => 'How many families have at least $v pets?',
  ),
];

// ─────────────────────────────────────────────────────────────────────────
// Shared helpers
// ─────────────────────────────────────────────────────────────────────────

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

Map<int, int> _countByValue(List<int> values) {
  final counts = <int, int>{};
  for (final v in values) {
    counts[v] = (counts[v] ?? 0) + 1;
  }
  return counts;
}

// ─────────────────────────────────────────────────────────────────────────
// line_plot_whole (Grade 2)
// ─────────────────────────────────────────────────────────────────────────

/// "How many shells are 6 centimetres long?" — count the dots above one
/// integer tick. Range 1..8, 10..15 measurements; the asked value is
/// guaranteed to occur in the data (so the answer is never 0).
GeneratedQuestion lineplotWhole(Random rand) {
  final theme = _themes[rand.nextInt(_themes.length)];
  const minX = 1;
  const maxX = 8;
  final n = rand.nextInt(6) + 10; // 10..15 measurements
  final values = List<int>.generate(n, (_) => rand.nextInt(maxX) + minX);
  final counts = _countByValue(values);

  // Pick the asked value from those that actually occur (so the answer
  // is ≥ 1, which makes for an interesting question).
  final occurred = counts.keys.toList()..sort();
  final askedV = occurred[rand.nextInt(occurred.length)];
  final correct = counts[askedV]!;

  // Misconception distractors:
  //   - count at neighbouring values (kid read the wrong column)
  //   - total count (kid summed instead of read the single column)
  //   - count at the modal value (kid read the tallest stack)
  final modeV = occurred.reduce(
    (a, b) => (counts[a] ?? 0) >= (counts[b] ?? 0) ? a : b,
  );
  final candidates = <String>[
    '${counts[askedV - 1] ?? 0}',
    '${counts[askedV + 1] ?? 0}',
    '${counts[modeV]}',
    '$n',
  ];

  final plot = DotPlotSpec(
    title: theme.title,
    axisLabel: theme.axisLabel,
    observationNoun: theme.observationNoun,
    values: values,
    minX: minX,
    maxX: maxX,
  );
  return GeneratedQuestion(
    conceptId: 'line_plot_whole',
    prompt: theme.exactPrompt(askedV),
    diagram: plot,
    correctAnswer: '$correct',
    distractors: _distinctIntStrings(correct, candidates),
    explanation: [
      'Find $askedV on the axis.',
      'Count the dots stacked above it: $correct.',
    ],
    // Walk-through: which number the stack stands on, then how many dots
    // are in it.
    steps: [
      WalkthroughStep(
        prompt: 'What number are the orange dots above?',
        answer: '$askedV',
        entry: StepEntry.keypad,
        diagram: plot.marked(
          columns: [
            DotPlotColumnMark(
              askedV,
              dots: DiagramMark.asking,
              tick: DiagramMark.asking,
            ),
          ],
        ),
      ),
      WalkthroughStep(
        prompt:
            'Each dot is one ${theme.observationNoun}. '
            'Count the orange dots.',
        answer: '$correct',
        entry: StepEntry.keypad,
        diagram: plot.marked(
          columns: [
            DotPlotColumnMark(
              askedV,
              dots: DiagramMark.asking,
              tick: DiagramMark.worked,
              label: '?',
            ),
          ],
        ),
      ),
    ],
  );
}

// ─────────────────────────────────────────────────────────────────────────
// dot_plot (Grade 6)
// ─────────────────────────────────────────────────────────────────────────

/// "How many shells are at least 6 centimetres long?" — count the dots from
/// the asked tick rightward. Same range and dataset size as the G2 case;
/// re-rolls until 1 ≤ correct ≤ n − 1 so the answer isn't trivially 0
/// (everyone shorter) or n (everyone taller).
GeneratedQuestion dotPlot(Random rand) {
  GeneratedQuestion attempt() {
    final theme = _themes[rand.nextInt(_themes.length)];
    const minX = 1;
    const maxX = 9;
    final n = rand.nextInt(6) + 10; // 10..15
    final values = List<int>.generate(n, (_) => rand.nextInt(maxX) + minX);
    final counts = _countByValue(values);

    // Pick a threshold inside [minX+1, maxX] so "at least askedV" excludes
    // at least the leftmost integer.
    final askedV = rand.nextInt(maxX - minX) + minX + 1;
    final atLeast = values.where((v) => v >= askedV).length;
    if (atLeast < 1 || atLeast > n - 1) return dotPlot(rand);

    // Misconception distractors:
    //   - strictly-greater-than (off by one — forgot "at least")
    //   - "at most askedV" (read the wrong direction)
    //   - "exactly askedV" (read just one column)
    //   - total count
    final strictlyGreater = values.where((v) => v > askedV).length;
    final atMost = values.where((v) => v <= askedV).length;
    final exact = counts[askedV] ?? 0;
    final candidates = <String>[
      '$strictlyGreater',
      '$atMost',
      '$exact',
      '$n',
    ];

    final plot = DotPlotSpec(
      title: theme.title,
      axisLabel: theme.axisLabel,
      observationNoun: theme.observationNoun,
      values: values,
      minX: minX,
      maxX: maxX,
    );
    return GeneratedQuestion(
      conceptId: 'dot_plot',
      prompt: theme.atLeastPrompt(askedV),
      diagram: plot,
      correctAnswer: '$atLeast',
      distractors: _distinctIntStrings(atLeast, candidates),
      explanation: [
        '"At least $askedV" means $askedV or more.',
        'Count all dots from $askedV rightward: $atLeast.',
      ],
      // Walk-through: what "at least" takes in, then count those dots.
      steps: [
        WalkthroughStep(
          prompt: '"At least $askedV" means which numbers?',
          answer: '$askedV or more',
          distractors: [
            'more than $askedV',
            '$askedV or less',
            'only $askedV',
          ],
          entry: StepEntry.choices,
          answerFormat: AnswerFormat.string,
          diagram: plot,
        ),
        WalkthroughStep(
          prompt: 'Count the orange dots: all at $askedV or more.',
          answer: '$atLeast',
          entry: StepEntry.keypad,
          diagram: plot.marked(
            columns: [
              for (var v = askedV; v <= maxX; v++)
                DotPlotColumnMark(
                  v,
                  dots: DiagramMark.asking,
                  tick: v == askedV ? DiagramMark.worked : DiagramMark.none,
                ),
            ],
          ),
        ),
      ],
    );
  }

  return attempt();
}

// ─────────────────────────────────────────────────────────────────────────
// Fractional line plots (G4–G5)
// ─────────────────────────────────────────────────────────────────────────

class _FractionalTheme {
  const _FractionalTheme({
    required this.title,
    required this.axisLabel,
    required this.itemPlural, // "pencils"
    required this.measureNoun, // "length"
    required this.measureUnit, // "centimetres"
  });

  final String title;
  final String axisLabel;
  final String itemPlural;
  final String measureNoun;
  final String measureUnit;

  /// What one dot stands for — the singular of [itemPlural].
  String get observationNoun => _singularize(itemPlural);
}

final _fractionalThemes = <_FractionalTheme>[
  // Values run 1..4 units in halves or quarters, so each theme pairs an
  // object with a unit that keeps those sizes realistic.
  const _FractionalTheme(
    title: 'Beetle lengths',
    axisLabel: 'Length in centimetres',
    itemPlural: 'beetles',
    measureNoun: 'length',
    measureUnit: 'centimetres',
  ),
  const _FractionalTheme(
    title: 'Ribbon lengths',
    axisLabel: 'Length in metres',
    itemPlural: 'ribbons',
    measureNoun: 'length',
    measureUnit: 'metres',
  ),
  const _FractionalTheme(
    title: 'Leaf lengths',
    axisLabel: 'Length in centimetres',
    itemPlural: 'leaves',
    measureNoun: 'length',
    measureUnit: 'centimetres',
  ),
  const _FractionalTheme(
    title: 'String lengths',
    axisLabel: 'Length in centimetres',
    itemPlural: 'strings',
    measureNoun: 'length',
    measureUnit: 'centimetres',
  ),
  const _FractionalTheme(
    title: 'Worm lengths',
    axisLabel: 'Length in centimetres',
    itemPlural: 'worms',
    measureNoun: 'length',
    measureUnit: 'centimetres',
  ),
];

/// Build a randomized fractional dot-plot dataset:
///   - denom ∈ {2, 4} (halves or quarters; eighths get visually crowded)
///   - display range 1..maxDisplay (no zero values)
///   - n measurements
/// Returns the chosen theme + internal values (numerators with shared denom)
/// + minX/maxX in internal units.
({_FractionalTheme theme, int denom, List<int> values, int minX, int maxX})
_buildFractionalDataset(Random rand) {
  final theme = _fractionalThemes[rand.nextInt(_fractionalThemes.length)];
  final denom = rand.nextBool() ? 2 : 4;
  final maxDisplay = rand.nextInt(2) + 3; // 3..4 whole units
  final minInternal = denom; // skip 0 — value ≥ 1 display unit
  final maxInternal = maxDisplay * denom;
  final n = rand.nextInt(5) + 8; // 8..12 measurements
  final values = List<int>.generate(
    n,
    (_) => rand.nextInt(maxInternal - minInternal + 1) + minInternal,
  );
  return (
    theme: theme,
    denom: denom,
    values: values,
    minX: 0,
    maxX: maxInternal,
  );
}

/// Internal-unit value → "1 1/4"-style string via [Fraction.toMixed].
String _formatInternal(int internal, int denom) =>
    Fraction(internal, denom).toMixed();

/// Prompt-display variant of a mixed number: the whole–fraction gap is
/// a no-break space so "1 1/4" can't wrap into "1 / 1/4" mid-number.
/// Display only — answers keep the plain space the keypad types.
String _noWrap(String mixed) => mixed.replaceAll(' ', ' ');

/// Wrong choices for a walk-through step that reads the tick [answer]
/// (internal units) off a fractional line plot: the [slips] worth
/// offering, topped up with the ticks next to it.
List<String> _tickStepDistractors(
  int answer,
  int denom,
  Iterable<int> slips,
) {
  final out = <int>[];
  for (final c in [...slips, answer - 1, answer + 1, answer + 2, answer + 3]) {
    if (out.length < 3 && c > 0 && c != answer && !out.contains(c)) out.add(c);
  }
  return [for (final c in out) _formatInternal(c, denom)];
}

/// "1/4" → "fourths": how a fractional line plot's small steps are named.
String _partName(int denom) => denom == 2 ? 'halves' : 'fourths';

// ─────────────────────────────────────────────────────────────────────────
// line_plot_fractional (Grade 4)
// ─────────────────────────────────────────────────────────────────────────

/// "How many beetles are 3 1/4 centimetres long?" — count dots above one
/// fractional tick on a line plot. Same shape as `line_plot_whole` but
/// values land on halves or quarters; the asked value is one that
/// actually occurs (so the answer is always ≥ 1).
GeneratedQuestion lineplotFractional(Random rand) {
  final d = _buildFractionalDataset(rand);
  final counts = _countByValue(d.values);
  final occurred = counts.keys.toList()..sort();
  final askedInternal = occurred[rand.nextInt(occurred.length)];
  final correct = counts[askedInternal]!;
  final askedDisplay = _formatInternal(askedInternal, d.denom);

  // Misconception distractors:
  //   - count at the nearest neighbour subticks (off by 1/denom)
  //   - total count (kid summed instead of read one column)
  //   - the modal count (kid read the tallest stack)
  final modeV = occurred.reduce(
    (a, b) => (counts[a] ?? 0) >= (counts[b] ?? 0) ? a : b,
  );
  final candidates = <String>[
    '${counts[askedInternal - 1] ?? 0}',
    '${counts[askedInternal + 1] ?? 0}',
    '${counts[modeV]}',
    '${d.values.length}',
  ];

  final plot = DotPlotSpec(
    title: d.theme.title,
    axisLabel: d.theme.axisLabel,
    observationNoun: d.theme.observationNoun,
    values: d.values,
    minX: d.minX,
    maxX: d.maxX,
    denominator: d.denom,
  );
  final prompt =
      'How many ${d.theme.itemPlural} are '
      '${_noWrap(askedDisplay)} ${d.theme.measureUnit} long?';
  final stepNote = DotPlotNote('the axis counts in ${_partName(d.denom)}');
  return GeneratedQuestion(
    conceptId: 'line_plot_fractional',
    prompt: prompt,
    diagram: plot,
    correctAnswer: '$correct',
    distractors: _distinctIntStrings(correct, candidates),
    explanation: [
      'Find $askedDisplay on the axis.',
      'Count the dots stacked above it: $correct.',
    ],
    // Walk-through: how the axis is split, which number the stack stands
    // on, then how many dots are in it.
    steps: [
      WalkthroughStep(
        prompt: 'Count the orange hops from 0 to 1. How many equal parts?',
        answer: '${d.denom}',
        entry: StepEntry.keypad,
        diagram: plot.marked(firstUnit: DiagramMark.asking),
      ),
      WalkthroughStep(
        prompt: 'What number are the orange dots above?',
        answer: askedDisplay,
        distractors: _tickStepDistractors(askedInternal, d.denom, [
          // The whole number before it: the small steps were skipped.
          askedInternal - askedInternal % d.denom,
        ]),
        // Always choices: the number pad of a step has the keys of the
        // question (a whole number here), so it cannot type "2 1/2".
        entry: StepEntry.choices,
        answerFormat: AnswerFormat.mixedNumber,
        diagram: plot.marked(
          columns: [
            DotPlotColumnMark(
              askedInternal,
              dots: DiagramMark.asking,
              tick: DiagramMark.asking,
            ),
          ],
          notes: [stepNote],
        ),
      ),
      WalkthroughStep(
        prompt:
            'Each dot is one ${d.theme.observationNoun}. '
            'Count the orange dots.',
        answer: '$correct',
        entry: StepEntry.keypad,
        diagram: plot.marked(
          columns: [
            DotPlotColumnMark(
              askedInternal,
              dots: DiagramMark.asking,
              tick: DiagramMark.worked,
              label: '?',
            ),
          ],
          notes: [stepNote],
        ),
      ),
    ],
  );
}

// ─────────────────────────────────────────────────────────────────────────
// line_plot_fraction_word (Grade 4)
// ─────────────────────────────────────────────────────────────────────────

/// "What is the total length of all ribbons that are 3 1/4 metres?"
/// — read the count above one tick, multiply by the tick's fractional
/// value, give the total as a mixed number. Re-rolls until the asked
/// value occurs ≥ 2 times so the multiplication is non-trivial.
GeneratedQuestion lineplotFractionWord(Random rand) {
  GeneratedQuestion attempt(int depth) {
    if (depth > 30) {
      // Pathological — fall back to line_plot_fractional shape (still a
      // valid line plot, just easier). Shouldn't happen in practice.
      return lineplotFractional(rand);
    }
    final d = _buildFractionalDataset(rand);
    final counts = _countByValue(d.values);
    // Asked value must (a) occur ≥ 2 times so the multiplication is
    // non-trivial, and (b) be a true fraction (not a whole-unit tick) —
    // otherwise the "just gave the count" distractor can collide with the
    // correct total (count × 1 == count, count × 2 == 2N can collide with
    // count "2" when count=2, etc.).
    final repeats =
        counts.entries
            .where((e) => e.value >= 2 && e.key % d.denom != 0)
            .map((e) => e.key)
            .toList()
          ..sort();
    if (repeats.isEmpty) return attempt(depth + 1);

    final askedInternal = repeats[rand.nextInt(repeats.length)];
    final count = counts[askedInternal]!;
    final askedDisplay = _formatInternal(askedInternal, d.denom);
    // Total = count × value (in internal units), formatted as mixed.
    final totalInternal = count * askedInternal;
    final correct = _formatInternal(totalInternal, d.denom);

    // Misconception distractors:
    //   - just the count (kid stopped after counting dots)
    //   - just the value (kid stopped after reading the tick)
    //   - (count + 1) × value (off-by-one count)
    //   - (count − 1) × value (other off-by-one)
    //   - count × (value with one extra subdivision) — confused with neighbour
    final candidates = <String>[
      '$count',
      askedDisplay,
      _formatInternal((count + 1) * askedInternal, d.denom),
      if (count >= 2) _formatInternal((count - 1) * askedInternal, d.denom),
      _formatInternal(count * (askedInternal + 1), d.denom),
    ];

    final plot = DotPlotSpec(
      title: d.theme.title,
      axisLabel: d.theme.axisLabel,
      observationNoun: d.theme.observationNoun,
      values: d.values,
      minX: d.minX,
      maxX: d.maxX,
      denominator: d.denom,
    );
    final distractors = _distinctStringDistractors(correct, candidates);
    final shown = _noWrap(askedDisplay);
    // The stack once its dots are counted: green, the count above it.
    final counted = plot.marked(
      columns: [
        DotPlotColumnMark(
          askedInternal,
          dots: DiagramMark.worked,
          tick: DiagramMark.worked,
          label: '$count',
        ),
      ],
    );
    // The product is worked out in two parts: the whole part of the
    // length, then its fraction part.
    final whole = askedInternal ~/ d.denom;
    final fracInternal = askedInternal % d.denom;
    final wholeTotal = count * whole;
    final fracShown = _formatInternal(fracInternal, d.denom);
    final fracTotal = _formatInternal(count * fracInternal, d.denom);
    final wholeNote = DotPlotNote('$count × $whole = $wholeTotal');
    return GeneratedQuestion(
      conceptId: 'line_plot_fraction_word',
      prompt:
          'What is the total ${d.theme.measureNoun} of all '
          '${d.theme.itemPlural} that are ${_noWrap(askedDisplay)} '
          '${d.theme.measureUnit}?',
      diagram: plot,
      correctAnswer: correct,
      distractors: distractors,
      explanation: [
        'Count the dots above $askedDisplay: $count.',
        'Total = $count × $askedDisplay = $correct ${d.theme.measureUnit}.',
      ],
      answerFormat: AnswerFormat.mixedNumber,
      // Walk-through: count the stack, choose the operation, then multiply
      // the whole part and the fraction part and add them.
      steps: [
        WalkthroughStep(
          prompt:
              'Each dot is one ${d.theme.observationNoun}. '
              'Count the orange dots.',
          answer: '$count',
          entry: StepEntry.keypad,
          diagram: plot.marked(
            columns: [
              DotPlotColumnMark(
                askedInternal,
                dots: DiagramMark.asking,
                tick: DiagramMark.worked,
                label: '?',
              ),
            ],
          ),
          practices: 'line_plot_fractional',
        ),
        WalkthroughStep(
          prompt:
              '$count ${d.theme.itemPlural}, each $shown '
              '${d.theme.measureUnit}. Which gives their total '
              '${d.theme.measureNoun}?',
          answer: '$count × $shown',
          distractors: [
            '$count + $shown',
            '$shown − $count',
            '$shown ÷ $count',
          ],
          entry: StepEntry.choices,
          answerFormat: AnswerFormat.string,
          diagram: counted,
        ),
        WalkthroughStep(
          prompt:
              'Multiply the whole part first. '
              'What is $count\u00A0×\u00A0$whole?',
          answer: '$wholeTotal',
          distractors: stepDistractors([
            count + whole,
            wholeTotal + count,
            wholeTotal - 1,
          ], answer: wholeTotal),
          diagram: counted,
        ),
        WalkthroughStep(
          prompt:
              'Now the fraction part. '
              'What is $count\u00A0×\u00A0$fracShown?',
          answer: fracTotal,
          distractors: _distinctStringDistractors(fracTotal, [
            // Forgot to multiply.
            fracShown,
            // One dot too many.
            _formatInternal((count + 1) * fracInternal, d.denom),
            // Multiplied the bottom instead of the top.
            Fraction(fracInternal, d.denom * count).toMixed(),
          ]),
          answerFormat: AnswerFormat.mixedNumber,
          diagram: counted.marked(
            columns: counted.columnMarks,
            notes: [wholeNote],
          ),
        ),
        WalkthroughStep(
          prompt:
              'Add the two parts. What is '
              '$wholeTotal\u00A0+\u00A0${_noWrap(fracTotal)}?',
          answer: correct,
          distractors: distractors,
          answerFormat: AnswerFormat.mixedNumber,
          diagram: counted.marked(
            columns: counted.columnMarks,
            notes: [wholeNote, DotPlotNote('$count × $fracShown = $fracTotal')],
          ),
        ),
      ],
    );
  }

  return attempt(0);
}

// ─────────────────────────────────────────────────────────────────────────
// line_plot_5th_grade_ops (Grade 5)
// ─────────────────────────────────────────────────────────────────────────

/// "What is the difference between the longest and shortest ribbon?"
/// — read the max and min from the line plot, subtract. Re-rolls until
/// the range (max − min) is ≥ 1 display unit so the subtraction is
/// substantive.
GeneratedQuestion lineplot5thGradeOps(Random rand) {
  GeneratedQuestion attempt(int depth) {
    if (depth > 30) return lineplotFractional(rand);
    final d = _buildFractionalDataset(rand);
    final maxV = d.values.reduce(max);
    final minV = d.values.reduce(min);
    if (maxV - minV < d.denom) return attempt(depth + 1); // ≥ 1 unit gap

    final maxDisplay = _formatInternal(maxV, d.denom);
    final minDisplay = _formatInternal(minV, d.denom);
    final rangeInternal = maxV - minV;
    final correct = _formatInternal(rangeInternal, d.denom);

    // Misconception distractors:
    //   - max + min (added instead of subtracted)
    //   - max alone (didn't subtract)
    //   - min alone (didn't subtract)
    //   - max − second-smallest (used the wrong "shortest")
    //   - off-by-one subdivision either way (counted ticks wrong)
    final sortedAscending = [...d.values]..sort();
    final secondSmallest = sortedAscending.firstWhere(
      (v) => v > minV,
      orElse: () => minV,
    );
    final candidates = <String>[
      _formatInternal(maxV + minV, d.denom),
      maxDisplay,
      minDisplay,
      if (secondSmallest != minV)
        _formatInternal(maxV - secondSmallest, d.denom),
      _formatInternal(rangeInternal + 1, d.denom),
      if (rangeInternal > 1) _formatInternal(rangeInternal - 1, d.denom),
    ];

    final plot = DotPlotSpec(
      title: d.theme.title,
      axisLabel: d.theme.axisLabel,
      observationNoun: d.theme.observationNoun,
      values: d.values,
      minX: d.minX,
      maxX: d.maxX,
      denominator: d.denom,
    );
    final distractors = _distinctStringDistractors(correct, candidates);
    final item = _singularize(d.theme.itemPlural);
    const asking = DiagramMark.asking;
    const worked = DiagramMark.worked;
    DotPlotColumnMark end(int v, DiagramMark mark) =>
        DotPlotColumnMark(v, dots: mark, tick: mark);
    return GeneratedQuestion(
      conceptId: 'line_plot_5th_grade_ops',
      prompt:
          'What is the difference between the longest and shortest '
          '${_singularize(d.theme.itemPlural)} ${d.theme.measureNoun}?',
      diagram: plot,
      correctAnswer: correct,
      distractors: distractors,
      explanation: [
        'Longest is $maxDisplay; shortest is $minDisplay.',
        'Difference: $maxDisplay − $minDisplay = $correct.',
      ],
      answerFormat: AnswerFormat.mixedNumber,
      // Walk-through: read the two ends off the axis, then subtract.
      steps: [
        WalkthroughStep(
          prompt:
              'The longest $item is the dot farthest right. '
              'How long is it?',
          answer: maxDisplay,
          distractors: _tickStepDistractors(maxV, d.denom, [
            maxV - maxV % d.denom,
            d.maxX,
          ]),
          // Choices, like the next step: a step's number pad has only
          // the keys the question's own answers need, which may leave
          // out the "/" this reading takes.
          entry: StepEntry.choices,
          answerFormat: AnswerFormat.mixedNumber,
          diagram: plot.marked(columns: [end(maxV, asking)]),
        ),
        WalkthroughStep(
          prompt:
              'The shortest $item is the dot farthest left. '
              'How long is it?',
          answer: minDisplay,
          distractors: _tickStepDistractors(minV, d.denom, [
            minV - minV % d.denom,
            minV + d.denom - minV % d.denom,
          ]),
          entry: StepEntry.choices,
          answerFormat: AnswerFormat.mixedNumber,
          diagram: plot.marked(
            columns: [end(maxV, worked), end(minV, asking)],
          ),
        ),
        WalkthroughStep(
          prompt:
              'The difference: what is '
              '${_noWrap(maxDisplay)}\u00A0−\u00A0${_noWrap(minDisplay)}?',
          answer: correct,
          distractors: distractors,
          answerFormat: AnswerFormat.mixedNumber,
          diagram: plot.marked(
            columns: [end(maxV, worked), end(minV, worked)],
          ),
        ),
      ],
    );
  }

  return attempt(0);
}

/// "pencils" → "pencil"; "leaves" → "leaf"; "ribbons" → "ribbon".
String _singularize(String plural) {
  if (plural == 'leaves') return 'leaf';
  if (plural.endsWith('s')) return plural.substring(0, plural.length - 1);
  return plural;
}

/// Three unique string distractors (any shape) that differ from
/// [correct]. Generators are responsible for supplying enough candidates
/// that at least 3 survive deduplication — this helper throws if not,
/// because silently padding with junk strings would ship a real bug.
List<String> _distinctStringDistractors(
  String correct,
  List<String> candidates,
) {
  final out = <String>[];
  final seen = <String>{correct};
  for (final c in candidates) {
    if (out.length >= 3) break;
    if (seen.add(c)) out.add(c);
  }
  if (out.length < 3) {
    throw StateError(
      'distractor pool exhausted: correct="$correct" '
      'candidates=$candidates remaining=${3 - out.length}',
    );
  }
  return out;
}
