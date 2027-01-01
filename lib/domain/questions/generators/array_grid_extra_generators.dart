import 'dart:math';

import 'package:math_city/domain/questions/diagram_spec.dart';
import 'package:math_city/domain/questions/distractors.dart';
import 'package:math_city/domain/questions/generated_question.dart';

/// Diagram-using generators that ride on AreaGrid (array_grid),
/// Clock (clock_analog), FractionBar (fraction_bar at tenths/hundredths),
/// and NumberLine (irrational approximation).

List<String> _distinctStrings(String correct, List<String> candidates) {
  final out = <String>[];
  final seen = <String>{correct};
  for (final c in candidates) {
    if (out.length >= 3) break;
    if (seen.add(c)) out.add(c);
  }
  return out.take(3).toList();
}

// ─────────────────────────────────────────────────────────────────────────
// count_objects_to_10 (K) — count shaded cells (≤ 10)
// ─────────────────────────────────────────────────────────────────────────

/// Walk-through for the two counting concepts: count the first [first]
/// objects, then count on to all [n]. Counted objects keep their numbers.
List<WalkthroughStep> _countingSteps({
  required int n,
  required int cols,
  required int first,
  required String firstPrompt,
}) => [
  WalkthroughStep(
    prompt: firstPrompt,
    answer: '$first',
    distractors: stepDistractors([first + 1, first - 1, n], answer: first),
    diagram: AreaGridSpec.count(cols: cols, count: n, askingObjects: first),
  ),
  WalkthroughStep(
    prompt: n - first == 1
        ? 'One more than $first. How many objects in all?'
        : 'Count on from $first. How many objects in all?',
    answer: '$n',
    distractors: stepDistractors([n + 1, n - 1, first], answer: n),
    diagram: AreaGridSpec.count(
      cols: cols,
      count: n,
      countedObjects: first,
      askingObjects: n - first,
    ),
  ),
];

/// A full [rows] × [cols] array with the walk-through brackets: down the
/// side for how many rows, across the top for how many in a row.
AreaGridSpec _arrayWithMarks(
  int rows,
  int cols, {
  required bool separateRows,
  DiagramMark rowsMark = DiagramMark.none,
  DiagramMark colsMark = DiagramMark.none,
}) => AreaGridSpec(
  rows: rows,
  cols: cols,
  shadedRows: rows,
  shadedCols: cols,
  separateRows: separateRows,
  rowsMark: rowsMark,
  colsMark: colsMark,
);

/// The two steps that read an array: how many rows (or groups), then how
/// many in each. A question answered by picking an expression is never
/// typed, so its steps pass [StepEntry.choices].
List<WalkthroughStep> _readArraySteps(
  int rows,
  int cols, {
  required bool separateRows,
  required String rowsPrompt,
  required String colsPrompt,
  StepEntry entry = StepEntry.auto,
}) => [
  WalkthroughStep(
    prompt: rowsPrompt,
    answer: '$rows',
    entry: entry,
    distractors: stepDistractors([cols, rows + 1, rows - 1], answer: rows),
    diagram: _arrayWithMarks(
      rows,
      cols,
      separateRows: separateRows,
      rowsMark: DiagramMark.asking,
    ),
  ),
  WalkthroughStep(
    prompt: colsPrompt,
    answer: '$cols',
    entry: entry,
    distractors: stepDistractors([rows, cols + 1, cols - 1], answer: cols),
    diagram: _arrayWithMarks(
      rows,
      cols,
      separateRows: separateRows,
      rowsMark: DiagramMark.worked,
      colsMark: DiagramMark.asking,
    ),
  ),
];

GeneratedQuestion countObjectsTo10(Random rand) {
  final n = rand.nextInt(9) + 2; // 2..10
  // Single row if n ≤ 5, else two rows (the second is short for odd n).
  final cols = n <= 5 ? n : (n + 1) ~/ 2;
  final correct = n;
  return GeneratedQuestion(
    conceptId: 'count_objects_to_10',
    prompt: 'How many objects are shown?',
    diagram: AreaGridSpec.count(cols: cols, count: n),
    correctAnswer: '$correct',
    distractors: integerDistractorsWith(
      correct,
      rand,
      misconception: correct + 1, // counted one twice
    ),
    explanation: ['There are $correct objects shown.'],
    // Two rows: count the top row, then count on through the bottom one.
    // One row: count all but the last, then one more.
    steps: _countingSteps(
      n: n,
      cols: cols,
      first: n <= 5 ? n - 1 : cols,
      firstPrompt: n <= 5
          ? 'How many objects have an orange ring?'
          : 'How many objects are in the top row?',
    ),
  );
}

// ─────────────────────────────────────────────────────────────────────────
// count_objects_to_20 (K) — same layout, 11..20
// ─────────────────────────────────────────────────────────────────────────

GeneratedQuestion countObjectsTo20(Random rand) {
  final n = rand.nextInt(10) + 11; // 11..20
  // Two rows, the second one short for odd n.
  final cols = (n + 1) ~/ 2;
  final correct = n;
  return GeneratedQuestion(
    conceptId: 'count_objects_to_20',
    prompt: 'How many objects are shown?',
    diagram: AreaGridSpec.count(cols: cols, count: n),
    correctAnswer: '$correct',
    distractors: integerDistractorsWith(
      correct,
      rand,
      misconception: correct + 1, // counted one twice
    ),
    explanation: ['There are $correct objects shown.'],
    steps: _countingSteps(
      n: n,
      cols: cols,
      first: cols,
      firstPrompt: 'How many objects are in the top row?',
    ),
  );
}

// ─────────────────────────────────────────────────────────────────────────
// equal_groups_intro (G2)
// ─────────────────────────────────────────────────────────────────────────

GeneratedQuestion equalGroupsIntro(Random rand) {
  final rows = rand.nextInt(4) + 2; // 2..5
  final cols = rand.nextInt(4) + 2;
  final correct = rows * cols;
  return GeneratedQuestion(
    conceptId: 'equal_groups_intro',
    prompt:
        'There are $rows equal groups, with $cols objects in each group. '
        'How many objects in all?',
    // separateRows: each row renders as its own group, matching the
    // "$rows equal groups" the prompt describes.
    diagram: AreaGridSpec(
      rows: rows,
      cols: cols,
      shadedRows: rows,
      shadedCols: cols,
      separateRows: true,
    ),
    correctAnswer: '$correct',
    distractors: integerDistractorsWith(
      correct,
      rand,
      misconception: rows + cols,
    ),
    explanation: ['$rows × $cols = $correct.'],
    steps: [
      ..._readArraySteps(
        rows,
        cols,
        separateRows: true,
        rowsPrompt: 'How many groups are there?',
        colsPrompt: 'How many objects are in each group?',
      ),
      WalkthroughStep(
        // Second graders add the groups up; they have no × yet.
        prompt:
            '$rows groups of $cols. '
            'What is ${List.filled(rows, '$cols').join('\u00A0+\u00A0')}?',
        answer: '$correct',
        distractors: stepDistractors([
          rows + cols,
          correct + cols,
          correct - cols,
        ], answer: correct),
        diagram: _arrayWithMarks(
          rows,
          cols,
          separateRows: true,
          rowsMark: DiagramMark.worked,
          colsMark: DiagramMark.worked,
        ),
      ),
    ],
  );
}

// ─────────────────────────────────────────────────────────────────────────
// array_repeated_addition (G2)
// ─────────────────────────────────────────────────────────────────────────

GeneratedQuestion arrayRepeatedAddition(Random rand) {
  final rows = rand.nextInt(4) + 2; // 2..5
  final cols = rand.nextInt(4) + 2;
  String sum(int count, int addend) =>
      List.filled(count, '$addend').join(' + ');
  final correct = sum(rows, cols);
  return GeneratedQuestion(
    conceptId: 'array_repeated_addition',
    // No "rows" / "columns": second graders don't have the words yet. The
    // rows are drawn apart, so the picture reads as $rows groups of $cols —
    // and the transposed sum ($cols groups of $rows, same total) is never
    // offered, so the one choice that adds up to the picture is the answer.
    prompt: 'Choose the right addition for this picture.',
    diagram: AreaGridSpec(
      rows: rows,
      cols: cols,
      shadedRows: rows,
      shadedCols: cols,
      separateRows: true,
    ),
    correctAnswer: correct,
    distractors: _distinctStrings(
      correct,
      [
        sum(rows, cols + 1), // one too many in each group
        sum(rows, cols - 1), // one too few in each group
        sum(rows + 1, cols), // one group too many
        // One group too few — unless that leaves a lone number, not a sum.
        if (rows > 2) sum(rows - 1, cols),
        '$rows + $cols',
      ]..shuffle(rand),
    ),
    explanation: [
      'There are $rows groups of $cols: $correct.',
    ],
    answerFormat: AnswerFormat.string,
    steps: [
      ..._readArraySteps(
        rows,
        cols,
        separateRows: true,
        rowsPrompt: 'How many groups are there?',
        colsPrompt: 'How many objects are in each group?',
        entry: StepEntry.choices,
      ),
      WalkthroughStep(
        prompt: 'Which addition is $rows groups of $cols?',
        answer: correct,
        distractors: _distinctStrings(correct, [
          sum(rows + 1, cols), // one group too many
          sum(rows, cols + 1), // one too many in each group
          '$rows + $cols', // added the two numbers it just found
        ]),
        entry: StepEntry.choices,
        answerFormat: AnswerFormat.string,
        diagram: _arrayWithMarks(
          rows,
          cols,
          separateRows: true,
          rowsMark: DiagramMark.worked,
          colsMark: DiagramMark.worked,
        ),
      ),
    ],
  );
}

// ─────────────────────────────────────────────────────────────────────────
// mult_meaning_groups (G3)
// ─────────────────────────────────────────────────────────────────────────

GeneratedQuestion multMeaningGroups(Random rand) {
  final rows = rand.nextInt(7) + 3; // 3..9
  final cols = rand.nextInt(7) + 3;
  final correct = '$rows × $cols';
  return GeneratedQuestion(
    conceptId: 'mult_meaning_groups',
    prompt: 'Which multiplication describes this array (rows × columns)?',
    diagram: AreaGridSpec(
      rows: rows,
      cols: cols,
      shadedRows: rows,
      shadedCols: cols,
    ),
    correctAnswer: correct,
    distractors: _distinctStrings(correct, [
      '${rows + 1} × $cols',
      '$rows × ${cols + 1}',
      '${rows + cols} × 1',
      '${rows * cols} × 1', // total × 1
    ]),
    explanation: [
      '$rows rows of $cols each → $rows × $cols.',
    ],
    answerFormat: AnswerFormat.string,
    steps: [
      ..._readArraySteps(
        rows,
        cols,
        separateRows: false,
        rowsPrompt: 'How many rows are there?',
        colsPrompt: 'How many squares are in each row?',
        entry: StepEntry.choices,
      ),
      WalkthroughStep(
        prompt: 'Which multiplication is $rows rows of $cols?',
        answer: correct,
        distractors: _distinctStrings(correct, [
          '$rows + $cols', // added instead
          '${rows + 1} × $cols',
          '$rows × ${cols + 1}',
        ]),
        entry: StepEntry.choices,
        answerFormat: AnswerFormat.string,
        diagram: _arrayWithMarks(
          rows,
          cols,
          separateRows: false,
          rowsMark: DiagramMark.worked,
          colsMark: DiagramMark.worked,
        ),
      ),
    ],
  );
}

// ─────────────────────────────────────────────────────────────────────────
// div_meaning_share (G3)
// ─────────────────────────────────────────────────────────────────────────

GeneratedQuestion divMeaningShare(Random rand) {
  final rows = rand.nextInt(5) + 2; // 2..6 (groups)
  final cols = rand.nextInt(5) + 2; // 2..6 (per group)
  final total = rows * cols;
  return GeneratedQuestion(
    conceptId: 'div_meaning_share',
    prompt:
        '$total objects are shared equally into $rows groups. '
        'How many objects per group?',
    // separateRows: the $rows groups are visible as distinct rows, so
    // the diagram supports the question instead of reading equally as
    // "$cols groups of $rows" (a distractor).
    diagram: AreaGridSpec(
      rows: rows,
      cols: cols,
      shadedRows: rows,
      shadedCols: cols,
      separateRows: true,
    ),
    correctAnswer: '$cols',
    distractors: integerDistractorsWith(
      cols,
      rand,
      misconception: rows,
    ),
    explanation: ['$total ÷ $rows = $cols.'],
    steps: [
      WalkthroughStep(
        prompt: 'Each row is one group. How many groups are there?',
        answer: '$rows',
        distractors: stepDistractors([cols, rows + 1, rows - 1], answer: rows),
        diagram: _arrayWithMarks(
          rows,
          cols,
          separateRows: true,
          rowsMark: DiagramMark.asking,
        ),
      ),
      WalkthroughStep(
        prompt: '$total ÷ $rows: how many objects are in one group?',
        answer: '$cols',
        distractors: stepDistractors([rows, cols + 1, cols - 1], answer: cols),
        diagram: _arrayWithMarks(
          rows,
          cols,
          separateRows: true,
          rowsMark: DiagramMark.worked,
          colsMark: DiagramMark.asking,
        ),
      ),
    ],
  );
}

// ─────────────────────────────────────────────────────────────────────────
// div_meaning_grouping (G3)
// ─────────────────────────────────────────────────────────────────────────

GeneratedQuestion divMeaningGrouping(Random rand) {
  final rows = rand.nextInt(5) + 2; // 2..6 (groups)
  final cols = rand.nextInt(5) + 2; // 2..6 (per group)
  final total = rows * cols;
  return GeneratedQuestion(
    conceptId: 'div_meaning_grouping',
    prompt:
        '$total objects are put into groups of $cols. '
        'How many groups are there?',
    // separateRows: each row IS one group of $cols, so counting rows
    // answers the question — the fused block steered kids to read
    // columns and pick $cols.
    diagram: AreaGridSpec(
      rows: rows,
      cols: cols,
      shadedRows: rows,
      shadedCols: cols,
      separateRows: true,
    ),
    correctAnswer: '$rows',
    distractors: integerDistractorsWith(
      rows,
      rand,
      misconception: cols,
    ),
    explanation: ['$total ÷ $cols = $rows.'],
    steps: [
      WalkthroughStep(
        prompt: 'Each row is one group. How many objects are in one group?',
        answer: '$cols',
        distractors: stepDistractors([rows, cols + 1, cols - 1], answer: cols),
        diagram: _arrayWithMarks(
          rows,
          cols,
          separateRows: true,
          colsMark: DiagramMark.asking,
        ),
      ),
      WalkthroughStep(
        prompt: '$total ÷ $cols: how many groups are there?',
        answer: '$rows',
        distractors: stepDistractors([cols, rows + 1, rows - 1], answer: rows),
        diagram: _arrayWithMarks(
          rows,
          cols,
          separateRows: true,
          rowsMark: DiagramMark.asking,
          colsMark: DiagramMark.worked,
        ),
      ),
    ],
  );
}

// ─────────────────────────────────────────────────────────────────────────
// distributive_mult_over_add (G3)
// ─────────────────────────────────────────────────────────────────────────

/// "4 × 7 = 4 × (5 + 2). What is 4 × 5 + 4 × 2?" → 28. Visualizes the
/// split of a (rows × cols) array into (rows × splitL) + (rows × splitR).
/// AreaGrid here renders the *full* array; the prompt names the split.
GeneratedQuestion distributiveMultOverAdd(Random rand) {
  final a = rand.nextInt(7) + 3; // 3..9
  final c = rand.nextInt(7) + 3; // 3..9 (whole second factor)
  // Split c into two positives.
  late int x;
  late int y;
  do {
    x = rand.nextInt(c - 1) + 1; // 1..c-1
    y = c - x;
  } while (x == 0 || y == 0);
  final correct = a * c;
  // The split array for a walk-through step: the left a × x block and the
  // right a × y block, each outlined with what is known about it.
  AreaGridSpec split({
    required DiagramMark left,
    DiagramMark right = DiagramMark.none,
  }) => AreaGridSpec(
    rows: a,
    cols: c,
    shadedRows: a,
    shadedCols: x,
    regions: [
      AreaGridRegion(
        rows: a,
        cols: x,
        mark: left,
        label: left == DiagramMark.worked ? '${a * x}' : '?',
      ),
      if (right != DiagramMark.none)
        AreaGridRegion(
          col: x,
          rows: a,
          cols: y,
          mark: right,
          label: right == DiagramMark.worked ? '${a * y}' : '?',
        ),
    ],
  );
  return GeneratedQuestion(
    conceptId: 'distributive_mult_over_add',
    // One step per line with the ___ gap at the end; the single-line
    // chain wrapped awkwardly and ended in a bare '?'.
    prompt: '$a × $c\n= $a × ($x + $y)\n= $a × $x + $a × $y\n= ___',
    // shadedCols = x highlights the left a×x block against the a×y rest,
    // so the grid actually SHOWS the split the prompt describes instead
    // of one undifferentiated block.
    diagram: AreaGridSpec(
      rows: a,
      cols: c,
      shadedRows: a,
      shadedCols: x,
    ),
    correctAnswer: '$correct',
    distractors: integerDistractorsWith(
      correct,
      rand,
      misconception: a * x + y, // only multiplied the first part
    ),
    explanation: [
      '$a × $x = ${a * x}',
      '$a × $y = ${a * y}',
      '${a * x} + ${a * y} = $correct',
    ],
    steps: [
      WalkthroughStep(
        prompt: 'The left part is $a rows of $x. What is $a\u00A0×\u00A0$x?',
        answer: '${a * x}',
        distractors: stepDistractors([
          a + x,
          a * (x + 1),
          a * x + 1,
        ], answer: a * x),
        diagram: split(left: DiagramMark.asking),
        practices: 'mult_facts_within_100',
      ),
      WalkthroughStep(
        prompt: 'The right part is $a rows of $y. What is $a\u00A0×\u00A0$y?',
        answer: '${a * y}',
        distractors: stepDistractors([
          a + y,
          a * (y + 1),
          a * y + 1,
        ], answer: a * y),
        diagram: split(left: DiagramMark.worked, right: DiagramMark.asking),
        practices: 'mult_facts_within_100',
      ),
      WalkthroughStep(
        prompt: 'Add the two parts. What is ${a * x}\u00A0+\u00A0${a * y}?',
        answer: '$correct',
        distractors: stepDistractors([
          a * x + y, // only multiplied the first part
          correct + 10,
          // 3 × 3 is 9: ten less would be below zero.
          if (correct > 10) correct - 10 else correct + 1,
        ], answer: correct),
        diagram: split(left: DiagramMark.worked, right: DiagramMark.worked),
        practices: 'add_within_100',
      ),
    ],
  );
}

// ─────────────────────────────────────────────────────────────────────────
// time_to_minute (G3) — Clock, all 60 minutes
// ─────────────────────────────────────────────────────────────────────────

GeneratedQuestion timeToMinute(Random rand) {
  final hour = rand.nextInt(12) + 1; // 1..12
  final minute = rand.nextInt(60); // 0..59
  final correct = _formatClockTime(hour, minute);
  // No ±1-minute distractors: on a ~200px face, choosing between 7:32
  // and 7:33 is a pixel-perception test, not clock-reading. Use ±5, the
  // hour-hand slips, and the half-hour flip instead.
  final altMinutes = <int>{
    (minute + 5) % 60,
    (minute - 5 + 60) % 60,
    (minute + 30) % 60,
  }..remove(minute);
  final pool = <String>[
    for (final m in altMinutes) _formatClockTime(hour, m),
    _formatClockTime((hour % 12) + 1, minute),
    _formatClockTime(hour == 1 ? 12 : hour - 1, minute),
  ];
  final distractors = _distinctStrings(correct, pool);

  // Walk-through: the hour, the minutes (by 5s to the last number, then
  // the small marks), then the time.
  const asking = DiagramMark.asking;
  const worked = DiagramMark.worked;
  final nextHour = (hour % 12) + 1;
  final prevHour = hour == 1 ? 12 : hour - 1;
  final fives = minute - minute % 5; // minutes at the last number passed
  final extra = minute % 5; // small marks past it
  final numeral = fives == 0 ? 12 : fives ~/ 5;
  ClockSpec minuteClock({required int countedTo}) => ClockSpec(
    hour: hour,
    minute: minute,
    hourHandMark: worked,
    minuteHandMark: asking,
    arcs: [
      if (countedTo > 0)
        ClockArc(fromMinute: 0, toMinute: countedTo, mark: worked),
      ClockArc(
        fromMinute: countedTo,
        toMinute: countedTo == 0 && extra > 0 && fives > 0 ? fives : minute,
      ),
    ],
    notes: [
      ClockNote('hour $hour'),
      ClockNote(
        countedTo > 0 ? 'minutes $countedTo + ?' : 'minutes ?',
        mark: asking,
      ),
    ],
  );
  final steps = [
    WalkthroughStep(
      prompt: minute == 0
          ? 'Which number does the short hour hand point at?'
          : 'Which number did the short hour hand pass last?',
      answer: '$hour',
      distractors: stepDistractors([nextHour, numeral, prevHour], answer: hour),
      entry: StepEntry.choices,
      diagram: ClockSpec(
        hour: hour,
        minute: minute,
        hourHandMark: asking,
        notes: const [ClockNote('hour ?', mark: asking)],
      ),
    ),
    if (minute == 0)
      WalkthroughStep(
        prompt: 'The long hand is at 12. How many minutes have passed?',
        answer: '0',
        distractors: stepDistractors([12, 30, 5], answer: 0),
        entry: StepEntry.choices,
        diagram: minuteClock(countedTo: 0),
      )
    else if (fives == 0)
      WalkthroughStep(
        prompt:
            'Count the small marks from 12 to the long minute hand. '
            'How many minutes?',
        answer: '$minute',
        distractors: stepDistractors([
          minute + 5,
          12,
          minute * 5,
        ], answer: minute),
        entry: StepEntry.choices,
        diagram: minuteClock(countedTo: 0),
      )
    else ...[
      WalkthroughStep(
        prompt: 'Count by 5s from 12 to the $numeral. How many minutes?',
        answer: '$fives',
        distractors: stepDistractors(
          [numeral, fives + 5, fives - 5],
          answer: fives,
        ),
        entry: StepEntry.choices,
        diagram: minuteClock(countedTo: 0),
      ),
      if (extra > 0)
        WalkthroughStep(
          prompt:
              'Count on from $fives: one more for each small mark. '
              'How many minutes?',
          answer: '$minute',
          distractors: stepDistractors(
            [fives, fives + 5, extra],
            answer: minute,
          ),
          entry: StepEntry.choices,
          diagram: minuteClock(countedTo: fives),
        ),
    ],
    WalkthroughStep(
      prompt: 'Write the hour, then the minutes. What time is it?',
      answer: correct,
      distractors: distractors,
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: ClockSpec(
        hour: hour,
        minute: minute,
        hourHandMark: worked,
        minuteHandMark: worked,
        arcs: [
          if (minute > 0)
            ClockArc(fromMinute: 0, toMinute: minute, mark: worked),
        ],
        notes: [
          ClockNote('hour $hour'),
          ClockNote('minutes ${minute.toString().padLeft(2, '0')}'),
        ],
      ),
    ),
  ];
  return GeneratedQuestion(
    conceptId: 'time_to_minute',
    prompt: 'What time is it?',
    diagram: ClockSpec(hour: hour, minute: minute),
    correctAnswer: correct,
    distractors: distractors,
    explanation: [
      'The hour hand has passed $hour, so the hour is $hour.',
      'Count the minute marks from 12: the long hand points at $minute.',
      'It is $correct.',
    ],
    answerFormat: AnswerFormat.string,
    steps: steps,
  );
}

String _formatClockTime(int h, int m) {
  final mm = m.toString().padLeft(2, '0');
  return '$h:$mm';
}

String _elapsedExplanation(
  int startHour,
  int startMin,
  int deltaHr,
  int deltaMin,
  String correct,
) {
  final hourPart = deltaHr == 0 ? '' : '$deltaHr h and ';
  final start = _formatClockTime(startHour, startMin);
  return 'Add $hourPart$deltaMin min to $start → $correct.';
}

// ─────────────────────────────────────────────────────────────────────────
// elapsed_time (G3) — Clock, "what time will it be in N hours/minutes"
// ─────────────────────────────────────────────────────────────────────────

GeneratedQuestion elapsedTime(Random rand) {
  final startHour = rand.nextInt(11) + 1; // 1..11
  final startMin = rand.nextInt(12) * 5; // 0, 5, ..., 55
  final deltaHr = rand.nextInt(2); // 0..1 hours added
  final deltaMin = (rand.nextInt(5) + 1) * 5; // 5, 10, ..., 25 minutes
  final totalMinutes = (startHour * 60 + startMin) + deltaHr * 60 + deltaMin;
  // Keep the result within a sensible 12-hour clock range.
  final endHour = ((totalMinutes ~/ 60 - 1) % 12) + 1;
  final endMin = totalMinutes % 60;
  final correct = _formatClockTime(endHour, endMin);
  final distractors = _distinctStrings(correct, [
    _formatClockTime(endHour, (endMin - 5 + 60) % 60),
    _formatClockTime(endHour, (endMin + 5) % 60),
    _formatClockTime((endHour % 12) + 1, endMin),
    _formatClockTime(endHour == 1 ? 12 : endHour - 1, endMin),
  ]);

  // Walk-through: add the hour, then the minutes. When the minutes pass
  // the 12, go to the next hour first and add what is left.
  const asking = DiagramMark.asking;
  const worked = DiagramMark.worked;
  final start = _formatClockTime(startHour, startMin);
  final midHour = startHour + deltaHr; // at most 12
  final mid = _formatClockTime(midHour, startMin);
  final sumMin = startMin + deltaMin;
  final toNextHour = 60 - startMin;
  final rest = sumMin - 60; // minutes past the next hour (when crossing)
  final nextHourTime = _formatClockTime((midHour % 12) + 1, 0);
  final hourNotes = [if (deltaHr > 0) ClockNote('1 hour later: $mid')];
  ClockSpec midClock({
    List<ClockArc> arcs = const [],
    List<ClockNote> notes = const [],
  }) => ClockSpec(
    hour: midHour,
    minute: startMin,
    arcs: arcs,
    notes: [...hourNotes, ...notes],
  );
  final steps = [
    if (deltaHr > 0)
      WalkthroughStep(
        prompt: 'It is $start. What time is it 1 hour later?',
        answer: mid,
        distractors: _distinctStrings(mid, [
          start,
          _formatClockTime(startHour, startMin + 1),
          _formatClockTime((midHour % 12) + 1, startMin),
        ]),
        entry: StepEntry.choices,
        answerFormat: AnswerFormat.string,
        diagram: ClockSpec(
          hour: startHour,
          minute: startMin,
          hourHandMark: asking,
          notes: const [ClockNote('1 hour later: ?', mark: asking)],
        ),
      ),
    if (sumMin < 60) ...[
      WalkthroughStep(
        prompt: startMin == 0
            ? 'Count on $deltaMin minutes from the 12. How many minutes?'
            : 'Count on $deltaMin minutes from $startMin. How many minutes?',
        answer: '$sumMin',
        distractors: stepDistractors(
          [deltaMin, sumMin + 5, sumMin - 5, sumMin + 10],
          answer: sumMin,
        ),
        entry: StepEntry.choices,
        diagram: midClock(
          arcs: [ClockArc(fromMinute: startMin, toMinute: sumMin)],
          notes: const [ClockNote('minutes ?', mark: asking)],
        ),
      ),
      WalkthroughStep(
        prompt: 'So what time is it $deltaMin minutes after $mid?',
        answer: correct,
        distractors: distractors,
        entry: StepEntry.choices,
        answerFormat: AnswerFormat.string,
        diagram: midClock(
          arcs: [
            ClockArc(fromMinute: startMin, toMinute: sumMin, mark: worked),
          ],
          notes: [ClockNote('minutes $sumMin')],
        ),
      ),
    ] else ...[
      WalkthroughStep(
        prompt: 'It is $mid. How many minutes until $nextHourTime?',
        answer: '$toNextHour',
        distractors: stepDistractors(
          [startMin, toNextHour + 5, toNextHour - 5, toNextHour + 10],
          answer: toNextHour,
        ),
        entry: StepEntry.choices,
        diagram: midClock(
          arcs: [ClockArc(fromMinute: startMin, toMinute: 60)],
          notes: [ClockNote('? min to $nextHourTime', mark: asking)],
        ),
      ),
      if (rest > 0)
        WalkthroughStep(
          prompt: '$deltaMin minutes is $toNextHour minutes and how many more?',
          answer: '$rest',
          distractors: stepDistractors(
            [deltaMin, toNextHour, rest + 5, rest + 10],
            answer: rest,
          ),
          entry: StepEntry.choices,
          diagram: midClock(
            arcs: [
              ClockArc(fromMinute: startMin, toMinute: 60, mark: worked),
            ],
            notes: [
              ClockNote('$toNextHour min to $nextHourTime'),
              const ClockNote('? more', mark: asking),
            ],
          ),
        ),
      WalkthroughStep(
        prompt: rest > 0
            ? 'So what time is it $rest minutes after $nextHourTime?'
            : 'So what time is it $deltaMin minutes after $mid?',
        answer: correct,
        distractors: distractors,
        entry: StepEntry.choices,
        answerFormat: AnswerFormat.string,
        diagram: midClock(
          arcs: [
            ClockArc(fromMinute: startMin, toMinute: 60, mark: worked),
            if (rest > 0) ClockArc(fromMinute: 60, toMinute: sumMin),
          ],
          notes: [
            ClockNote('$toNextHour min to $nextHourTime'),
            if (rest > 0) ClockNote('$rest more'),
          ],
        ),
      ),
    ],
  ];
  return GeneratedQuestion(
    conceptId: 'elapsed_time',
    prompt:
        'It is ${_formatClockTime(startHour, startMin)}. '
        'What time will it be in '
        '${deltaHr == 0 ? "" : "$deltaHr hour${deltaHr > 1 ? "s" : ""} and "}'
        '$deltaMin minutes?',
    diagram: ClockSpec(hour: startHour, minute: startMin),
    correctAnswer: correct,
    distractors: distractors,
    explanation: [
      _elapsedExplanation(
        startHour,
        startMin,
        deltaHr,
        deltaMin,
        correct,
      ),
    ],
    answerFormat: AnswerFormat.string,
    steps: steps,
  );
}

// ─────────────────────────────────────────────────────────────────────────
// fraction_denom_10_100 (G4) — FractionBar with denom = 10
// ─────────────────────────────────────────────────────────────────────────

GeneratedQuestion fractionDenom10_100(Random rand) {
  // Denominator restricted to 10 (visually readable; 100 would be too
  // dense to count). Numerator ∈ [1, 9].
  const d = 10;
  final n = rand.nextInt(d - 1) + 1; // 1..9
  return GeneratedQuestion(
    conceptId: 'fraction_denom_10_100',
    // The template shows the answer's shape instead of describing it in a
    // parenthetical — and the blank is the numerator alone, so a typed
    // bare count grades right (same pattern as equivalent_fractions_compute).
    prompt: 'What fraction is shaded?\n___/$d',
    diagram: FractionBarSpec(
      numerator: n,
      denominator: d,
      readShading: true,
    ),
    correctAnswer: '$n',
    distractors: integerDistractorsWith(
      n,
      rand,
      // Complement: counted the un-shaded cells.
      misconception: d - n,
    ),
    explanation: ['$n out of $d equal parts → $n/$d.'],
    // The bottom is printed; the steps say what it counts, then count the
    // top.
    steps: [
      WalkthroughStep(
        prompt: 'How many equal parts does the bar have?',
        answer: '$d',
        entry: StepEntry.keypad,
        diagram: FractionBarSpec(
          numerator: n,
          denominator: d,
          readShading: true,
          count: FractionBarCount.all,
        ),
      ),
      WalkthroughStep(
        prompt: 'How many parts are shaded? That is the top.',
        answer: '$n',
        entry: StepEntry.keypad,
        diagram: FractionBarSpec(
          numerator: n,
          denominator: d,
          readShading: true,
          count: FractionBarCount.shaded,
          found: '$d parts',
        ),
      ),
    ],
  );
}

// ─────────────────────────────────────────────────────────────────────────
// approximate_irrational (G8) — NumberLine with marked irrational
// ─────────────────────────────────────────────────────────────────────────

/// "Between which two integers is √7?" → 2 and 3. Text-only: marking
/// √n's position on a number line handed the answer over — the whole
/// skill is estimating where it lands.
GeneratedQuestion approximateIrrational(Random rand) {
  // Pick a non-perfect-square radicand in [2, 60].
  late int n;
  late int floor;
  do {
    n = rand.nextInt(59) + 2; // 2..60
    floor = sqrt(n).floor();
  } while (floor * floor == n); // skip perfect squares
  final lo = floor;
  final hi = floor + 1;
  final correct = '$lo and $hi';
  // Walk-through: trap n between two square numbers, then take their roots.
  final below = lo * lo;
  final above = hi * hi;
  final trapped = WorkLine('$below < $n < $above', mark: DiagramMark.worked);
  final steps = [
    WalkthroughStep(
      prompt: 'What is the biggest square number below $n?',
      answer: '$below',
      distractors: stepDistractors([
        above,
        lo,
        (lo - 1) * (lo - 1),
      ], answer: below),
      entry: StepEntry.choices,
      diagram: WorkBoardSpec(
        lines: [
          WorkLine('√$n'),
          WorkLine('? < $n', mark: DiagramMark.asking),
        ],
      ),
    ),
    WalkthroughStep(
      prompt: 'What is the smallest square number above $n?',
      answer: '$above',
      distractors: stepDistractors([
        below,
        (hi + 1) * (hi + 1),
        n + 1,
      ], answer: above),
      entry: StepEntry.choices,
      diagram: WorkBoardSpec(
        lines: [
          WorkLine('√$n'),
          WorkLine('$below < $n < ?', mark: DiagramMark.asking),
        ],
      ),
    ),
    WalkthroughStep(
      prompt: 'Which integer times itself makes $below?',
      answer: '$lo',
      distractors: stepDistractors([hi, below ~/ 2, lo - 1], answer: lo),
      entry: StepEntry.choices,
      practices: 'sqrt_perfect_squares',
      diagram: WorkBoardSpec(
        lines: [
          WorkLine('√$n'),
          trapped,
          WorkLine('√$below = ?', mark: DiagramMark.asking),
        ],
      ),
    ),
    WalkthroughStep(
      prompt: 'The root of $n is between which two integers?',
      answer: correct,
      distractors: [
        '${lo - 1} and $lo',
        '$hi and ${hi + 1}',
        // The squares, not their roots. Worded out so the choices stack:
        // two by two is too narrow for '4 and 5' beside its speaker.
        'between $below and $above',
      ],
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: WorkBoardSpec(
        lines: [
          trapped,
          WorkLine('√$below = $lo', mark: DiagramMark.worked),
          // Handed over: the same fact as the line above, one square up.
          WorkLine('√$above = $hi', mark: DiagramMark.worked),
          WorkLine('? < √$n < ?', mark: DiagramMark.asking),
        ],
      ),
    ),
  ];
  return GeneratedQuestion(
    conceptId: 'approximate_irrational',
    prompt: 'Between which two consecutive integers does √$n lie?',
    correctAnswer: correct,
    distractors: _distinctStrings(correct, [
      '${lo - 1} and $lo',
      '$hi and ${hi + 1}',
      '$lo and ${hi + 1}',
    ]),
    steps: steps,
    explanation: [
      '$lo² = ${lo * lo}, $hi² = ${hi * hi}.',
      '${lo * lo} < $n < ${hi * hi}, so $lo < √$n < $hi.',
    ],
    answerFormat: AnswerFormat.string,
  );
}
