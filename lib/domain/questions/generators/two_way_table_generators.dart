import 'dart:math';

import 'package:math_city/domain/questions/diagram_spec.dart';
import 'package:math_city/domain/questions/distractors.dart';
import 'package:math_city/domain/questions/fraction.dart';
import 'package:math_city/domain/questions/generated_question.dart';

/// Two-way-table generators (Grade 8, `stats` category).
///
/// `two_way_table_construct` shows a filled 2×2 frequency table and
/// asks for a specific cell's count by row+column description.
/// `two_way_relative_frequency` asks for a within-row (or within-column)
/// fraction — a relative frequency that requires reading two cells and
/// reducing the resulting fraction.

class _TableTheme {
  const _TableTheme({
    required this.title,
    required this.rowLabels,
    required this.colLabels,
    required this.rowSubject,
    required this.colVerb,
    required this.colVerbNot,
  });

  final String title;
  final List<String> rowLabels; // e.g. ["Boys", "Girls"]
  final List<String> colLabels; // e.g. ["Plays sport", "Doesn't"]
  final String rowSubject; // "students" — used in prompts
  final String colVerb; // "play a sport" — used in prompts (cap-sensitive)
  final String colVerbNot; // "don't play a sport" — the second column

  /// Noun phrase for one row group: "Grade 6" needs the subject appended
  /// ("grade 6 students") while "Boys" is already a noun.
  String rowNoun(int r) {
    final label = rowLabels[r].toLowerCase();
    return label.startsWith('grade') ? '$label $rowSubject' : label;
  }
}

const _themes = <_TableTheme>[
  _TableTheme(
    title: 'Students surveyed: do you play a sport?',
    rowLabels: ['Boys', 'Girls'],
    colLabels: ['Plays', "Doesn't play"],
    rowSubject: 'students',
    colVerb: 'play a sport',
    colVerbNot: "don't play a sport",
  ),
  _TableTheme(
    title: 'Pet ownership',
    rowLabels: ['Adults', 'Kids'],
    colLabels: ['Has pet', 'No pet'],
    rowSubject: 'people',
    colVerb: 'have a pet',
    colVerbNot: "don't have a pet",
  ),
  _TableTheme(
    title: 'Did students walk to school?',
    rowLabels: ['Grade 5', 'Grade 6'],
    colLabels: ['Walked', 'Did not walk'],
    rowSubject: 'students',
    colVerb: 'walked to school',
    colVerbNot: "didn't walk to school",
  ),
];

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

/// Wrong choices for "write n/d in simplest form": shrank only the top,
/// shrank only the bottom, simplified the other part of the group, or
/// slipped by one. None equals n/d in value.
List<String> _simplifySlips(int n, int d) {
  final reduced = Fraction(n, d).reduce();
  final rn = reduced.numerator;
  final rd = reduced.denominator;
  final out = <String>[];
  for (final f in [
    Fraction(rn, d),
    if (n < rd) Fraction(n, rd),
    Fraction(d - n, d).reduce(),
    if (rn + 1 < rd) Fraction(rn + 1, rd).reduce(),
    Fraction(rn, rd + 1).reduce(),
  ]) {
    final s = '${f.numerator}/${f.denominator}';
    if (out.length < 3 && !f.equalsByValue(reduced) && !out.contains(s)) {
      out.add(s);
    }
  }
  return out;
}

/// Build a 2×2 count matrix with all 4 cells distinct in [3, 20] so
/// wrong-cell distractors don't accidentally match the answer.
List<List<int>> _buildCounts(Random rand) {
  for (var attempt = 0; attempt < 30; attempt++) {
    final pool = List.generate(18, (i) => i + 3)..shuffle(rand);
    final picks = pool.take(4).toList();
    if (picks.toSet().length == 4) {
      return [
        [picks[0], picks[1]],
        [picks[2], picks[3]],
      ];
    }
  }
  throw StateError('could not pick 4 distinct counts');
}

// ─────────────────────────────────────────────────────────────────────────
// two_way_table_construct (Grade 8)
// ─────────────────────────────────────────────────────────────────────────

/// "How many {row label} {column description}?" — read one cell of the
/// 2×2 table. The diagram shows the full table with row and column
/// totals; the kid has to identify the right cell.
GeneratedQuestion twoWayTableConstruct(Random rand) {
  final theme = _themes[rand.nextInt(_themes.length)];
  final counts = _buildCounts(rand);

  final r = rand.nextInt(2);
  final c = rand.nextInt(2);
  final correct = counts[r][c];

  // Grammatical sentence: "How many grade 6 students walk to school?"
  // (the old "How many grade 6 who walked" dropped the noun and the verb
  // never agreed).
  final positive = c == 0;
  final colPhrase = positive ? theme.colVerb : theme.colVerbNot;

  // Misconception distractors: counts at other cells + row total + col
  // total + grand total.
  final rowTotal = counts[r][0] + counts[r][1];
  final colTotal = counts[0][c] + counts[1][c];
  final grand = counts[0][0] + counts[0][1] + counts[1][0] + counts[1][1];
  final candidates = <String>[
    for (var rr = 0; rr < 2; rr++)
      for (var cc = 0; cc < 2; cc++)
        if (!(rr == r && cc == c)) '${counts[rr][cc]}',
    '$rowTotal',
    '$colTotal',
    '$grand',
  ];

  TwoWayTableSpec table({
    Map<int, DiagramMark> rowMarks = const {},
    Map<int, DiagramMark> colMarks = const {},
    List<TwoWayCellMark> cellMarks = const [],
  }) => TwoWayTableSpec(
    title: theme.title,
    rowLabels: theme.rowLabels,
    colLabels: theme.colLabels,
    counts: counts,
    rowMarks: rowMarks,
    colMarks: colMarks,
    cellMarks: cellMarks,
  );

  return GeneratedQuestion(
    conceptId: 'two_way_table_construct',
    prompt: 'How many ${theme.rowNoun(r)} $colPhrase?',
    diagram: table(),
    correctAnswer: '$correct',
    distractors: _distinctIntStrings(correct, candidates),
    explanation: [
      'Find the ${theme.rowLabels[r]} row and ${theme.colLabels[c]} column.',
      'That cell says $correct.',
    ],
    steps: [
      WalkthroughStep(
        prompt: 'Which row is for the ${theme.rowNoun(r)}?',
        // "The … row" keeps every choice on a line of its own: bare
        // labels ("Grade 5") go to the narrow two-column grid and clip.
        answer: 'The ${theme.rowLabels[r]} row',
        distractors: ['The ${theme.rowLabels[1 - r]} row', 'The Total row'],
        entry: StepEntry.choices,
        answerFormat: AnswerFormat.string,
        diagram: table(colMarks: const {-1: DiagramMark.asking}),
      ),
      WalkthroughStep(
        prompt: 'Which column is for those who $colPhrase?',
        answer: 'The "${theme.colLabels[c]}" column',
        distractors: [
          'The "${theme.colLabels[1 - c]}" column',
          'The "Total" column',
        ],
        entry: StepEntry.choices,
        answerFormat: AnswerFormat.string,
        diagram: table(
          rowMarks: {r: DiagramMark.worked, -1: DiagramMark.asking},
        ),
      ),
      WalkthroughStep(
        prompt:
            'Which number is in both the ${theme.rowLabels[r]} row '
            'and the ${theme.colLabels[c]} column?',
        answer: '$correct',
        // Right row but wrong column, right column but wrong row, or the
        // row's total.
        distractors: stepDistractors([
          counts[r][1 - c],
          counts[1 - r][c],
          rowTotal,
        ], answer: correct),
        diagram: table(
          rowMarks: {r: DiagramMark.worked},
          colMarks: {c: DiagramMark.worked},
          cellMarks: [TwoWayCellMark(r, c, DiagramMark.asking)],
        ),
      ),
    ],
  );
}

// ─────────────────────────────────────────────────────────────────────────
// two_way_relative_frequency (Grade 8)
// ─────────────────────────────────────────────────────────────────────────

/// "Of all {row}, what fraction {col}?" Reduces to numerator/denominator
/// where numerator = single cell, denominator = row total (or column
/// total — randomized 50/50).
GeneratedQuestion twoWayRelativeFrequency(Random rand) {
  final theme = _themes[rand.nextInt(_themes.length)];
  final counts = _buildCounts(rand);

  final r = rand.nextInt(2);
  final c = rand.nextInt(2);
  // 50% within-row, 50% within-column.
  final byRow = rand.nextBool();
  final numerator = counts[r][c];
  final denominator = byRow
      ? counts[r][0] + counts[r][1]
      : counts[0][c] + counts[1][c];

  final correctFrac = Fraction(numerator, denominator);
  final correct = correctFrac.toCanonical();

  // Misconception distractors: the OTHER axis fraction, numerator over
  // grand total, swapped fraction.
  final otherDenom = byRow
      ? counts[0][c] + counts[1][c]
      : counts[r][0] + counts[r][1];
  final grand = counts[0][0] + counts[0][1] + counts[1][0] + counts[1][1];
  final candidates = <String>[
    Fraction(numerator, otherDenom).toCanonical(),
    Fraction(numerator, grand).toCanonical(),
    Fraction(denominator, numerator + denominator).toCanonical(),
    Fraction(denominator - numerator, denominator).toCanonical(),
    Fraction(numerator + 1, denominator).toCanonical(),
  ];

  final positive = c == 0;
  final colPhrase = positive ? theme.colVerb : theme.colVerbNot;

  String prompt;
  if (byRow) {
    prompt = 'Of all ${theme.rowNoun(r)}, what fraction $colPhrase?';
  } else {
    final whoVerb = colPhrase;
    prompt =
        'Of all ${theme.rowSubject} who $whoVerb, '
        'what fraction are ${theme.rowLabels[r].toLowerCase()}?';
  }

  TwoWayTableSpec table({
    Map<int, DiagramMark> rowMarks = const {},
    Map<int, DiagramMark> colMarks = const {},
    List<TwoWayCellMark> cellMarks = const [],
  }) => TwoWayTableSpec(
    title: theme.title,
    rowLabels: theme.rowLabels,
    colLabels: theme.colLabels,
    counts: counts,
    rowMarks: rowMarks,
    colMarks: colMarks,
    cellMarks: cellMarks,
  );
  // The group's total sits at the end of its row (or foot of its column).
  final totalCell = byRow ? (r, 2) : (2, c);
  final rowLabelLower = theme.rowLabels[r].toLowerCase();

  return GeneratedQuestion(
    conceptId: 'two_way_relative_frequency',
    prompt: prompt,
    diagram: table(),
    correctAnswer: correct,
    distractors: _distinctStrings(correct, candidates),
    explanation: [
      'The ${theme.rowLabels[r]}–${theme.colLabels[c]} cell is $numerator.',
      'Total of the ${byRow ? "row" : "column"} = $denominator.',
      if (correct == '$numerator/$denominator')
        'Fraction: $correct.'
      else
        'Fraction: $numerator/$denominator = $correct.',
    ],
    answerFormat: AnswerFormat.fraction,
    // The two boxes of the fraction: the whole group on the bottom, the
    // part asked about on top.
    steps: [
      WalkthroughStep(
        prompt: byRow
            ? 'How many ${theme.rowNoun(r)} are there in all?'
            : 'How many ${theme.rowSubject} $colPhrase in all?',
        answer: '$denominator',
        entry: StepEntry.inPlace,
        slot: FractionSlot.denominator,
        diagram: byRow
            ? table(rowMarks: {r: DiagramMark.asking})
            : table(colMarks: {c: DiagramMark.asking}),
      ),
      WalkthroughStep(
        prompt: byRow
            ? 'How many of them $colPhrase?'
            : 'How many of them are '
                  '${rowLabelLower.startsWith('grade') ? 'in ' : ''}'
                  '$rowLabelLower?',
        answer: '$numerator',
        entry: StepEntry.inPlace,
        slot: FractionSlot.numerator,
        diagram: table(
          rowMarks: {r: DiagramMark.asking},
          colMarks: {c: DiagramMark.asking},
          cellMarks: [
            TwoWayCellMark(totalCell.$1, totalCell.$2, DiagramMark.worked),
          ],
        ),
      ),
      if (correct != '$numerator/$denominator')
        WalkthroughStep(
          prompt: 'Write $numerator/$denominator in simplest form.',
          answer: correct,
          distractors: _simplifySlips(numerator, denominator),
          answerFormat: AnswerFormat.fraction,
          answerShape: AnswerShape.exactString,
          diagram: table(
            cellMarks: [
              TwoWayCellMark(r, c, DiagramMark.worked),
              TwoWayCellMark(totalCell.$1, totalCell.$2, DiagramMark.worked),
            ],
          ),
          practices: 'simplify_fraction',
        ),
    ],
  );
}
