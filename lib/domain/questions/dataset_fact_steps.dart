import 'package:math_city/domain/questions/dataset_question.dart';
import 'package:math_city/domain/questions/decimal.dart';
import 'package:math_city/domain/questions/diagram_spec.dart';
import 'package:math_city/domain/questions/distractors.dart';
import 'package:math_city/domain/questions/generated_question.dart';
import 'package:math_city/domain/questions/generators/add_sub_generators.dart';
import 'package:math_city/domain/questions/generators/decimal_generators.dart';
import 'package:math_city/domain/questions/generators/mult_fact_steps.dart';
import 'package:math_city/domain/questions/generators/mult_facts_extra_generators.dart';
import 'package:math_city/domain/questions/generators/place_value_generators.dart';

/// Walk-through steps for bundled questions with a fixed wording: sums and
/// differences, products, place value, rounding, clock times. The numbers
/// are read back from the prompt and given to the same step builders the
/// concept's generator uses, so a kid is taught the same way whichever side
/// of the mix served the question.
///
/// Null when the concept isn't one of these, the wording isn't known, or
/// the steps would not end at the item's own answer.
List<WalkthroughStep>? datasetFactSteps(DatasetQuestion q) {
  final steps = switch (q.conceptId) {
    'add_within_5' ||
    'add_within_10' ||
    'add_within_20' ||
    'add_within_100' => _sumSteps(q.prompt),
    'sub_within_5' ||
    'sub_within_10' ||
    'sub_within_20' ||
    'sub_within_100' ||
    'sub_2digit_borrow' => _differenceSteps(q),
    'mult_facts_within_100' ||
    'mult_1digit_by_multiple_of_10' => _productSteps(q.prompt),
    'place_value_2digit' ||
    'place_value_3digit' ||
    'place_value_multidigit' => _placeDigitSteps(q.prompt),
    'round_to_10' ||
    'round_to_100' ||
    'round_multidigit_any_place' => _roundWholeSteps(q),
    'round_decimals' => _roundDecimalSteps(q.prompt),
    'elapsed_time' => _elapsedSteps(q),
    _ => null,
  };
  return steps?.last.answer == q.correctAnswer ? steps : null;
}

const DiagramMark _asking = DiagramMark.asking;
const DiagramMark _worked = DiagramMark.worked;

// ─────────────────────────────────────────────────────────────────────────
// Sums, differences, products
// ─────────────────────────────────────────────────────────────────────────

final RegExp _sum = RegExp(r'^(\d+) \+ (\d+) = \?$');
final RegExp _difference = RegExp(r'^(\d+) − (\d+) = \?$');

(int, int)? _twoNumbers(RegExp wording, String prompt) {
  final m = wording.firstMatch(prompt);
  return m == null ? null : (int.parse(m[1]!), int.parse(m[2]!));
}

List<WalkthroughStep>? _sumSteps(String prompt) {
  final numbers = _twoNumbers(_sum, prompt);
  if (numbers == null) return null;
  final (a, b) = numbers;
  return a + b <= 100 ? additionFactSteps(a, b) : null;
}

List<WalkthroughStep>? _differenceSteps(DatasetQuestion q) {
  final numbers = _twoNumbers(_difference, q.prompt);
  if (numbers == null) return null;
  final (a, b) = numbers;
  if (b > a || a > 100) return null;
  if (q.conceptId != 'sub_2digit_borrow') return subtractionFactSteps(a, b);
  return b >= 10 && a % 10 < b % 10 ? borrowSteps(a, b) : null;
}

/// `5 × 4`, `Calculate 9 × 8.`, `Work out 5 × 8.`, `4 times 3`, `What is 7
/// times 1?`, `Product of 3 and 9.`, `What is the product of 7 and 5?`,
/// `Multiply 2 and 2.`
final _product = RegExp(
  '^(?:Calculate |Work out |What is |Product of |What is the product of '
  r'|Multiply )?(\d+) (?:×|times|and) (\d+)[.?]?$',
);

List<WalkthroughStep>? _productSteps(String prompt) {
  final numbers = _twoNumbers(_product, prompt);
  if (numbers == null) return null;
  final (a, b) = numbers;
  if (a < 1 || b < 1) return null;
  if (a <= 10 && b <= 10) {
    return a == 1 || b == 1 ? _timesOneSteps(a, b) : multFactSteps(a, b);
  }
  final one = a < b ? a : b;
  final tens = a < b ? b : a;
  if (one > 9 || tens % 10 != 0 || tens > 90) return null;
  return multByMultipleOf10Steps(one, tens ~/ 10, fact: '$a × $b');
}

/// `7 × 1`: a single row, which the times-table strategies never meet.
List<WalkthroughStep> _timesOneSteps(int a, int b) {
  final m = a * b;
  return [
    WalkthroughStep(
      prompt: '$a\u00A0×\u00A0$b is just 1 row. How many squares are in it?',
      answer: '$m',
      distractors: stepDistractors([
        m + 1, // added the 1
        if (m > 2) m - 1,
        m * 10 + 1,
      ], answer: m),
      diagram: AreaGridSpec(
        rows: 1,
        cols: m,
        shadedRows: 1,
        shadedCols: m,
        regions: [AreaGridRegion(rows: 1, cols: m, mark: _asking)],
      ),
    ),
  ];
}

// ─────────────────────────────────────────────────────────────────────────
// Place value and rounding
// ─────────────────────────────────────────────────────────────────────────

final _digitOf = RegExp(r'^What is the ([a-z ]+) digit of (\d+)\?$');

List<WalkthroughStep>? _placeDigitSteps(String prompt) {
  final m = _digitOf.firstMatch(prompt);
  if (m == null) return null;
  final sayUnits = m[1] == 'units';
  final place = placeNames.indexOf(sayUnits ? 'ones' : m[1]!);
  final n = int.parse(m[2]!);
  if (place < 0 || '$n'.length <= place) return null;
  // From the thousands on the way in is by the commas, which the question
  // leaves out.
  return [
    if (place >= 3) _putCommasStep(n),
    ...placeValueSteps(
      n,
      place >= 3 ? formatWithCommas(n) : '$n',
      place,
      sayUnits: sayUnits,
    ),
  ];
}

/// Put the commas into a big number written without them, the first step
/// wherever the working finds its places by the commas.
WalkthroughStep _putCommasStep(int n) {
  final digits = '$n';
  // Cut in threes, but starting [last] digits from the right end.
  String cut(int last) {
    final head = digits.substring(0, digits.length - last);
    return '${formatWithCommas(int.parse(head))},'
        '${digits.substring(digits.length - last)}';
  }

  return WalkthroughStep(
    prompt:
        'Put in the commas: one after every 3 digits, '
        'from the right. Which is it?',
    answer: formatWithCommas(n),
    distractors: [cut(1), cut(2)],
    entry: StepEntry.choices,
    answerFormat: AnswerFormat.string,
    diagram: WorkBoardSpec(lines: [WorkLine(digits, mark: _asking)]),
  );
}

/// `Round 548 to the nearest 10.`, `What is 46 rounded to the nearest ten?`
final _roundTo = RegExp(
  r'^(?:Round ([\d,]+(?:\.\d+)?) to|What is ([\d,]+) rounded to)'
  r' the nearest ([\d,]+|[a-z ]+)[.?]$',
);

const _roundPlaces = {
  '10': 1,
  'ten': 1,
  '100': 2,
  '1000': 3,
  'thousand': 3,
  '10000': 4,
  'ten thousand': 4,
  '100000': 5,
  '1000000': 6,
  'million': 6,
};

/// The numbers in a whole-number rounding question, or null when its
/// wording isn't known. `text` is the number as the question writes it,
/// `below` the multiple of `factor` it sits on or above, and `plain` says
/// the question writes all its numbers without commas.
({
  String text,
  int n,
  String label,
  int place,
  int factor,
  int below,
  int correct,
  bool plain,
})?
_readRounding(DatasetQuestion q) {
  final m = _roundTo.firstMatch(q.prompt);
  if (m == null) return null;
  final text = m[1] ?? m[2]!;
  final n = int.tryParse(text.replaceAll(',', ''));
  // "the nearest one million" counts by millions.
  final label = m[3]!.replaceFirst(RegExp('^one '), '');
  final place = _roundPlaces[label.replaceAll(',', '')];
  if (n == null || place == null) return null;
  final factor = int.parse('1${'0' * place}');
  final below = n - n % factor;
  return (
    text: text,
    n: n,
    label: label,
    place: place,
    factor: factor,
    below: below,
    correct: n % factor * 2 >= factor ? below + factor : below,
    plain: ![q.prompt, q.correctAnswer, ...q.distractors].any(
      (s) => s.contains(','),
    ),
  );
}

/// The red-screen lines for a bundled whole-number rounding question, whose
/// own line often only repeats the answer ("Round 9187 to the nearest 100
/// gives 9200."): the reason the concept's generator gives. Null for any
/// other question, which keeps its own lines.
List<String>? datasetRoundingReason(DatasetQuestion q) {
  final r = _readRounding(q);
  if (r == null) return _decimalRoundingReason(q);
  String show(int v) => r.plain ? '$v' : formatWithCommas(v);
  if (show(r.correct) != q.correctAnswer) return null;
  final factor = show(r.factor);
  if (r.correct == r.n) {
    return ['${r.text} is a multiple of $factor already, so it stays.'];
  }
  return roundingReason(
    n: r.n,
    place: r.place,
    placeLabel: factor,
    number: r.text,
    correct: q.correctAnswer,
    other: show(r.correct > r.n ? r.below : r.below + r.factor),
  );
}

List<String>? _decimalRoundingReason(DatasetQuestion q) {
  final m = _roundTo.firstMatch(q.prompt);
  final text = m?[1];
  final scale = _decimalPlaces[m?[3]];
  if (text == null || scale == null) return null;
  final point = text.indexOf('.');
  final next = point + 1 + scale;
  if (point < 0 || next >= text.length) return null;
  final way = '56789'.contains(text[next]) ? 'up' : 'down';
  final check = 'Look one place to the right of the ${m![3]}s';
  return [
    '$check: it is ${text[next]}, so round $way.',
    '$text rounds to ${q.correctAnswer}.',
  ];
}

List<WalkthroughStep>? _roundWholeSteps(DatasetQuestion q) {
  final r = _readRounding(q);
  if (r == null) return null;
  final (:text, :n, :label, :place, :factor, below: _, :correct, :plain) = r;
  if (correct == n) return _alreadyRoundSteps(text, n, label, factor);
  // The deciding digit of a big number is found by the commas.
  final needsCommas = plain && place >= 3 && n >= 10000;
  return [
    if (needsCommas) _putCommasStep(n),
    ...roundingSteps(
      n: n,
      place: place,
      placeLabel: needsCommas && !label.startsWith(RegExp('[a-z]'))
          ? formatWithCommas(factor)
          : label,
      correct: correct,
      numberText: needsCommas ? formatWithCommas(n) : text,
      plainAnswer: plain,
    ),
  ];
}

/// 1100 to the nearest 100: a multiple already, so nothing changes.
List<WalkthroughStep> _alreadyRoundSteps(
  String text,
  int n,
  String label,
  int factor,
) => [
  WalkthroughStep(
    prompt: 'Count by ${label}s. Do you say $text on the way?',
    answer: 'yes',
    distractors: const ['no'],
    entry: StepEntry.choices,
    answerFormat: AnswerFormat.string,
    diagram: WorkBoardSpec(
      lines: [
        WorkLine(text, mark: _asking),
        WorkLine('${n - 2 * factor}, ${n - factor}, …'),
      ],
    ),
  ),
  WalkthroughStep(
    prompt: 'You land right on $text. What does it round to?',
    answer: '$n',
    distractors: stepDistractors([
      n + factor,
      n - factor,
      n + 2 * factor,
    ], answer: n),
    diagram: WorkBoardSpec(
      lines: [
        WorkLine(
          '${n - 2 * factor}, ${n - factor}, $n',
          mark: _worked,
        ),
        WorkLine('$text rounds to ?', mark: _asking),
      ],
    ),
  ),
];

const _decimalPlaces = {'tenth': 1, 'hundredth': 2, 'thousandth': 3};

List<WalkthroughStep>? _roundDecimalSteps(String prompt) {
  final m = _roundTo.firstMatch(prompt);
  final text = m?[1];
  final scale = _decimalPlaces[m?[3]];
  if (text == null || scale == null) return null;
  final value = Decimal.tryParse(text);
  if (value == null || value.toCanonical() != text) return null;
  final name = m![3]!;
  // The answers keep their place, zeros and all: 0.10, 9.0.
  String fixed(int scaled, [int? digits]) {
    final d = digits ?? scale;
    final s = '$scaled'.padLeft(d + 1, '0');
    return '${s.substring(0, s.length - d)}.${s.substring(s.length - d)}';
  }

  if (value.scale < scale) return null;
  if (value.scale == scale) {
    return [
      WalkthroughStep(
        prompt: 'How many digits come after the point?',
        answer: '$scale',
        entry: StepEntry.keypad,
        diagram: WorkBoardSpec(
          lines: [
            WorkLine(text),
            const WorkLine('digits after the point: ?', mark: _asking),
          ],
        ),
      ),
      WalkthroughStep(
        prompt:
            'To the nearest $name, keep $scale '
            '${scale == 1 ? 'digit' : 'digits'} after the point. '
            'What does $text round to?',
        answer: text,
        distractors: [
          fixed(value.scaled + 1),
          fixed(value.scaled - 1),
          fixed(value.scaled ~/ 10 * 10),
        ],
        answerFormat: AnswerFormat.decimal,
        diagram: WorkBoardSpec(
          lines: [
            WorkLine('digits after the point: $scale', mark: _worked),
            WorkLine('$text ≈ ?', mark: _asking),
          ],
        ),
      ),
    ];
  }

  // Cut after the place, and one digit further on.
  final longer = int.parse('1${'0' * (value.scale - scale - 1)}');
  final cutLate = value.scaled ~/ longer;
  final cut = cutLate ~/ 10;
  final up = cutLate % 10 >= 5;
  final rounded = up ? cut + 1 : cut;
  final wrong = [
    // The wrong way, one digit too many, then a step too far.
    fixed(up ? cut : cut + 1),
    if (cutLate != rounded * 10) fixed(cutLate, scale + 1),
    fixed(rounded + (up ? 1 : 2)),
    fixed(rounded + 3),
  ];
  return roundDecimalSteps(
    value,
    scale: scale,
    placeName: name,
    correct: fixed(rounded),
    distractors: wrong.take(3).toList(),
  );
}

// ─────────────────────────────────────────────────────────────────────────
// Clock times
// ─────────────────────────────────────────────────────────────────────────

final _minutesFrom = RegExp(
  r'^What is (\d+) minutes (before|after) (\d+):(\d\d) ([AP])M\?$',
);

const int _day = 24 * 60;
const int _halfDay = 12 * 60;

/// [t] in minutes past midnight, as the questions write it: `12:05 AM`.
String _clockText(int t) {
  final at = t % _day;
  final minute = '${at % 60}'.padLeft(2, '0');
  return '${_clockHour(at)}:$minute ${at < _halfDay ? 'AM' : 'PM'}';
}

/// The hour a clock shows at [t]: 1 to 12.
int _clockHour(int t) => (t ~/ 60 + 11) % 12 + 1;

/// `528 minutes after 2:49 PM`: cut the minutes into full hours and the
/// rest, go the hours, then go the rest (stopping at the full hour when it
/// lies on the way).
List<WalkthroughStep>? _elapsedSteps(DatasetQuestion q) {
  final m = _minutesFrom.firstMatch(q.prompt);
  if (m == null) return null;
  final total = int.parse(m[1]!);
  final after = m[2] == 'after';
  final startMinutes = int.parse(m[3]!) % 12 * 60 + int.parse(m[4]!);
  // A day on top, so that going back never drops below zero.
  final start = _day + startMinutes + (m[5] == 'P' ? _halfDay : 0);
  if (total <= 0 || total >= _halfDay) return null;
  final end = after ? start + total : start - total;
  if (_clockText(end) != q.correctAnswer) return null;

  final hours = total ~/ 60;
  final left = total % 60;
  final mid = after ? start + hours * 60 : start - hours * 60;
  return [
    if (hours > 0) ..._fullHoursSteps(q, total),
    if (hours > 0)
      _goHoursStep(q, start: start, mid: mid, hours: hours, after: after),
    if (left > 0)
      ...(after
          ? _onwardSteps(q, mid: mid, left: left, alone: hours == 0)
          : _backSteps(q, mid: mid, left: left, alone: hours == 0)),
  ];
}

String _hoursWord(int n) => n == 1 ? '1 hour' : '$n hours';

String _minutesWord(int n) => n == 1 ? '1 minute' : '$n minutes';

String _moreMinutes(int n) => n == 1 ? '1 more minute' : '$n more minutes';

/// A full hour; the two 12s with the name that tells them apart.
String _fullHourName(int t) => switch (t % _day) {
  0 => 'midnight, 12:00 AM',
  _halfDay => 'noon, 12:00 PM',
  _ => _clockText(t),
};

/// 528 minutes is 8 full hours and 48 minutes.
List<WalkthroughStep> _fullHoursSteps(DatasetQuestion q, int total) {
  final hours = total ~/ 60;
  final left = total % 60;
  final asked = WorkLine(
    q.prompt.replaceFirst('What is ', '').replaceFirst('?', ''),
  );
  return [
    WalkthroughStep(
      prompt: 'Count by 60s. How many full hours fit in $total minutes?',
      answer: '$hours',
      distractors: stepDistractors([
        hours + 1,
        if (hours > 1) hours - 1,
        hours + 2,
      ], answer: hours),
      diagram: WorkBoardSpec(
        lines: [
          asked,
          const WorkLine('1 hour = 60 min'),
          WorkLine('$total min: ? full hours', mark: _asking),
        ],
      ),
    ),
    WalkthroughStep(
      prompt:
          '${_hoursWord(hours)} ${hours == 1 ? 'is' : 'are'} '
          '${hours * 60} minutes. How many minutes are left over?',
      answer: '$left',
      distractors: stepDistractors([
        // Took 100 minutes for an hour, then ten off either way.
        if (total >= 100) total % 100,
        left + 10,
        if (left >= 10) left - 10,
      ], answer: left),
      diagram: WorkBoardSpec(
        lines: [
          asked,
          WorkLine(
            '$total min: $hours full ${hours == 1 ? 'hour' : 'hours'}',
            mark: _worked,
          ),
          WorkLine('$total − ${hours * 60} = ?', mark: _asking),
        ],
      ),
    ),
  ];
}

/// The hour hand's part: only the hour changes, and AM/PM past the 12.
WalkthroughStep _goHoursStep(
  DatasetQuestion q, {
  required int start,
  required int mid,
  required int hours,
  required bool after,
}) {
  final from = after ? start : mid;
  final to = after ? mid : start;
  // The 12 lies strictly between the two times.
  final crossing = (to - 1) ~/ _halfDay * _halfDay;
  final past = crossing > from
      ? ', past ${crossing % _day == 0 ? 'midnight' : 'noon'}'
      : '';
  final label = '${_hoursWord(hours)} ${after ? 'later' : 'earlier'}';
  return WalkthroughStep(
    prompt: after
        ? 'Go on ${_hoursWord(hours)} from ${_clockText(start)}$past. '
              'What time is it?'
        : 'Go back ${_hoursWord(hours)} from ${_clockText(start)}$past. '
              'What time is it?',
    answer: _clockText(mid),
    distractors: [
      _clockText(mid + _halfDay),
      _clockText(mid + 60),
      _clockText(mid - 60),
    ],
    entry: StepEntry.choices,
    answerFormat: AnswerFormat.string,
    diagram: ClockSpec(
      hour: _clockHour(start),
      minute: start % 60,
      hourHandMark: _asking,
      notes: [ClockNote('$label: ?', mark: _asking)],
    ),
  );
}

ClockSpec _clockAt(
  int t, {
  List<ClockArc> arcs = const [],
  List<ClockNote> notes = const [],
}) => ClockSpec(
  hour: _clockHour(t),
  minute: t % 60,
  arcs: arcs,
  notes: notes,
);

WalkthroughStep _endStep(
  DatasetQuestion q, {
  required String prompt,
  required DiagramSpec diagram,
}) => WalkthroughStep(
  prompt: prompt,
  answer: q.correctAnswer,
  distractors: q.distractors,
  entry: StepEntry.choices,
  answerFormat: AnswerFormat.string,
  diagram: diagram,
);

/// The last [left] minutes (under an hour) on from [mid]. [alone]: there
/// were no hours before them.
List<WalkthroughStep> _onwardSteps(
  DatasetQuestion q, {
  required int mid,
  required int left,
  required bool alone,
}) {
  final minute = mid % 60;
  final now = _clockText(mid);
  final sum = minute + left;
  if (sum < 60) {
    return [
      if (alone)
        WalkthroughStep(
          prompt:
              'Count on ${_minutesWord(left)} from minute $minute. '
              'Which minute do you land on?',
          answer: '$sum',
          distractors: stepDistractors([left, sum + 1, sum - 1], answer: sum),
          entry: StepEntry.choices,
          diagram: _clockAt(
            mid,
            arcs: [ClockArc(fromMinute: minute, toMinute: sum)],
            notes: [
              ClockNote(now),
              const ClockNote('minute ?', mark: _asking),
            ],
          ),
        ),
      _endStep(
        q,
        prompt: alone
            ? 'So what time is it ${_minutesWord(left)} after $now?'
            : 'Now go on ${_moreMinutes(left)} from $now. '
                  'What time is it?',
        diagram: _clockAt(
          mid,
          arcs: [
            ClockArc(
              fromMinute: minute,
              toMinute: sum,
              mark: alone ? _worked : _asking,
            ),
          ],
          notes: [
            ClockNote(now),
            if (alone)
              ClockNote('minute $sum')
            else
              ClockNote('$left min later: ?', mark: _asking),
          ],
        ),
      ),
    ];
  }

  // The next full hour is on the way: stop there.
  final toHour = 60 - minute;
  final rest = left - toHour;
  final fullHour = _clockText(mid + toHour);
  return [
    WalkthroughStep(
      prompt:
          'It is $now. How many minutes until ${_fullHourName(mid + toHour)}?',
      answer: '$toHour',
      distractors: stepDistractors([
        minute,
        toHour + 10,
        toHour - 1,
      ], answer: toHour),
      entry: StepEntry.choices,
      diagram: _clockAt(
        mid,
        arcs: [ClockArc(fromMinute: minute, toMinute: 60)],
        notes: [ClockNote('? min to $fullHour', mark: _asking)],
      ),
    ),
    if (rest > 0)
      WalkthroughStep(
        prompt: '${_minutesWord(left)} is $toHour and how many more?',
        answer: '$rest',
        distractors: stepDistractors([
          left,
          rest + 10,
          if (rest > 10) rest - 10,
        ], answer: rest),
        entry: StepEntry.choices,
        diagram: _clockAt(
          mid,
          arcs: [ClockArc(fromMinute: minute, toMinute: 60, mark: _worked)],
          notes: [
            ClockNote('$toHour min to $fullHour'),
            const ClockNote('? more', mark: _asking),
          ],
        ),
      ),
    _endStep(
      q,
      prompt: rest > 0
          ? 'So what time is it ${_minutesWord(rest)} after $fullHour?'
          : 'So what time is it ${_minutesWord(left)} after $now?',
      diagram: _clockAt(
        mid,
        arcs: [
          ClockArc(fromMinute: minute, toMinute: 60, mark: _worked),
          if (rest > 0) ClockArc(fromMinute: 60, toMinute: 60 + rest),
        ],
        notes: [
          ClockNote('$toHour min to $fullHour'),
          if (rest > 0) ClockNote('$rest more'),
        ],
      ),
    ),
  ];
}

/// The last [left] minutes (under an hour) back from [mid]. [alone]: there
/// were no hours before them.
List<WalkthroughStep> _backSteps(
  DatasetQuestion q, {
  required int mid,
  required int left,
  required bool alone,
}) {
  final minute = mid % 60;
  final now = _clockText(mid);
  final difference = minute - left;
  if (difference >= 0) {
    return [
      if (alone)
        WalkthroughStep(
          prompt:
              'Count back ${_minutesWord(left)} from minute $minute. '
              'Which minute do you land on?',
          answer: '$difference',
          distractors: stepDistractors([
            minute + left,
            difference + 1,
            if (difference > 0) difference - 1,
          ], answer: difference),
          entry: StepEntry.choices,
          diagram: _clockAt(
            mid,
            arcs: [ClockArc(fromMinute: difference, toMinute: minute)],
            notes: [
              ClockNote(now),
              const ClockNote('minute ?', mark: _asking),
            ],
          ),
        ),
      _endStep(
        q,
        prompt: alone
            ? 'So what time is it ${_minutesWord(left)} before $now?'
            : 'Now go back ${_moreMinutes(left)} from $now. '
                  'What time is it?',
        diagram: _clockAt(
          mid,
          arcs: [
            ClockArc(
              fromMinute: difference,
              toMinute: minute,
              mark: alone ? _worked : _asking,
            ),
          ],
          notes: [
            ClockNote(now),
            if (alone)
              ClockNote('minute $difference')
            else
              ClockNote('$left min earlier: ?', mark: _asking),
          ],
        ),
      ),
    ];
  }

  // Back to the full hour, then the rest into the hour before it.
  final rest = -difference;
  final fullHour = _clockText(mid - minute);
  return [
    if (minute > 0) ...[
      WalkthroughStep(
        prompt:
            'It is $now. How many minutes '
            'back to ${_fullHourName(mid - minute)}?',
        answer: '$minute',
        distractors: stepDistractors([
          60 - minute,
          minute + 10,
          minute - 1,
        ], answer: minute),
        entry: StepEntry.choices,
        diagram: _clockAt(
          mid,
          arcs: [ClockArc(fromMinute: 0, toMinute: minute)],
          notes: [ClockNote('? min back to $fullHour', mark: _asking)],
        ),
      ),
      WalkthroughStep(
        prompt: '${_minutesWord(left)} is $minute and how many more?',
        answer: '$rest',
        distractors: stepDistractors([
          left,
          rest + 10,
          if (rest > 10) rest - 10,
        ], answer: rest),
        entry: StepEntry.choices,
        diagram: _clockAt(
          mid,
          arcs: [ClockArc(fromMinute: 0, toMinute: minute, mark: _worked)],
          notes: [
            ClockNote('$minute min back to $fullHour'),
            const ClockNote('? more', mark: _asking),
          ],
        ),
      ),
    ] else
      WalkthroughStep(
        prompt:
            'The hour before $fullHour has 60 minutes. '
            'Take away $left. How many are left?',
        answer: '${60 - left}',
        distractors: stepDistractors([
          left,
          70 - left, // forgot the ten it borrowed
          if (left <= 50) 50 - left,
        ], answer: 60 - left),
        entry: StepEntry.choices,
        diagram: _clockAt(
          mid,
          arcs: [ClockArc(fromMinute: 60 - left, toMinute: 60)],
          notes: [ClockNote('60 − $left = ?', mark: _asking)],
        ),
      ),
    _endStep(
      q,
      prompt: 'So what time is it ${_minutesWord(rest)} before $fullHour?',
      diagram: _clockAt(
        mid,
        arcs: [
          if (minute > 0)
            ClockArc(fromMinute: 0, toMinute: minute, mark: _worked),
          ClockArc(
            fromMinute: 60 - rest,
            toMinute: 60,
            mark: minute > 0 ? _asking : _worked,
          ),
        ],
        notes: [
          if (minute > 0) ClockNote('$minute min back to $fullHour'),
          ClockNote(minute > 0 ? '$rest more' : 'minute ${60 - left}'),
        ],
      ),
    ),
  ];
}
