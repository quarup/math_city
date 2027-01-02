import 'package:math_city/domain/questions/diagram_spec.dart';
import 'package:math_city/domain/questions/distractors.dart';
import 'package:math_city/domain/questions/walkthrough.dart';

/// Walk-through steps for written (column) arithmetic: the kid writes on
/// the sum itself, one column at a time, as in a notebook (plan.md
/// Phase 15). Shared by every generator that sets a sum out in columns,
/// and by the bundled dataset items of those concepts, so the two halves
/// of a concept's mix walk through the same way.

const _placeNames = [
  'ones',
  'tens',
  'hundreds',
  'thousands',
  'ten thousands',
  'hundred thousands',
];

int _digitAt(int value, int place) {
  var v = value;
  for (var i = 0; i < place; i++) {
    v ~/= 10;
  }
  return v % 10;
}

int _digitCount(int value) => value.toString().length;

/// Steps for `operands[0] + operands[1] + …` written in columns, or null
/// when it has more columns than a walk-through has steps
/// ([kMaxWalkthroughSteps]).
///
/// One step per column, right to left. A column that carries is written
/// as two digits: the carry above the next column, then the digit under
/// this one. The last column writes whatever is left of the total.
List<WalkthroughStep>? columnAdditionSteps(List<int> operands) {
  final places = operands.map(_digitCount).reduce((a, b) => a > b ? a : b);
  if (places > kMaxWalkthroughSteps) return null;

  final steps = <WalkthroughStep>[];
  final carries = <int>[]; // carries[i] = carry out of place i
  final worked = <int, int>{};
  var carryIn = 0;
  for (var p = 0; p < places; p++) {
    final sum = operands.fold<int>(carryIn, (s, v) => s + _digitAt(v, p));
    final isLast = p == places - 1;
    final digit = sum % 10;
    final carryOut = sum ~/ 10;
    final cells = <ColumnCell>[
      if (isLast && carryOut > 0)
        ColumnCell(ColumnRow.result, p + 1)
      else if (carryOut > 0)
        ColumnCell(ColumnRow.carry, p + 1),
      ColumnCell(ColumnRow.result, p),
    ];
    final name = _placeNames[p];
    final buf = StringBuffer(p == 0 ? 'Add the $name.' : 'Now add the $name.');
    if (carryIn > 0) buf.write(' Remember the $carryIn on top.');
    if (cells.length == 2) buf.write(' Write both digits.');
    steps.add(
      WalkthroughStep(
        prompt: buf.toString(),
        answer: cells.length == 2 ? '$carryOut$digit' : '$digit',
        entry: StepEntry.inPlace,
        diagram: ColumnArithmeticSpec(
          operands: operands,
          op: ColumnArithmeticOp.add,
          result: null,
          carries: List.of(carries),
          highlightPlace: p,
          workedResult: Map.of(worked),
          entryCells: cells,
        ),
        // One column of a two-number sum is a single-digit fact.
        practices: operands.length > 2
            ? null
            : sum <= 10
            ? 'add_within_10'
            : 'add_within_20',
      ),
    );
    worked[p] = digit;
    if (!isLast) carries.add(carryOut);
    carryIn = carryOut;
  }
  return steps;
}

int _pow10(int n) {
  var v = 1;
  for (var i = 0; i < n; i++) {
    v *= 10;
  }
  return v;
}

/// "5 tens", "1 hundred".
String _countOf(int count, int place) {
  final name = _placeNames[place];
  return '$count ${count == 1 ? name.substring(0, name.length - 1) : name}';
}

/// Steps for `operands[0] − operands[1]` written in columns, or null when
/// it is not a two-number subtraction with a non-negative answer, or has
/// more columns than a walk-through has steps.
///
/// One step per column, right to left. A column whose top digit is too
/// small regroups first: the kid writes what is left of the column it
/// takes from above that column (through any zeros on the way: 50 tens
/// become 49), then the digit under this one: two steps while there are
/// steps to spare, one after that. The regrouped values stay above the top
/// number, as in a notebook.
List<WalkthroughStep>? columnSubtractionSteps(List<int> operands) {
  if (operands.length != 2) return null;
  final [a, b] = operands;
  if (b > a) return null;
  final places = _digitCount(a);
  if (places > kMaxWalkthroughSteps) return null;
  var spare = kMaxWalkthroughSteps - places;

  final steps = <WalkthroughStep>[];
  // What each column of the top number holds right now.
  final top = [for (var p = 0; p < places; p++) _digitAt(a, p)];
  final regrouped = <int, int>{};
  final worked = <int, int>{};
  for (var p = 0; p < places; p++) {
    final bottom = _digitAt(b, p);
    final had = top[p];
    final name = _placeNames[p];
    final borrows = had < bottom;
    final buf = StringBuffer();
    if (borrows) {
      // The regrouping is the step; the column is lit on the picture.
    } else if (p >= _digitCount(b)) {
      buf.write('Now the $name: $had take away nothing. What is left?');
    } else {
      buf.write(p == 0 ? 'Subtract the $name.' : 'Now subtract the $name.');
    }
    final cells = <ColumnCell>[];
    final answer = StringBuffer();
    if (borrows) {
      // Take 1 from the nearest column that has something to give.
      var from = p + 1;
      while (top[from] == 0) {
        from++;
      }
      var lender = 0;
      for (var k = from; k > p; k--) {
        lender = lender * 10 + top[k];
      }
      top[from] -= 1;
      for (var k = from - 1; k > p; k--) {
        top[k] = 9;
      }
      top[p] += 10;
      for (var k = from; k > p; k--) {
        regrouped[k] = top[k];
        cells.add(ColumnCell(ColumnRow.carry, k));
        answer.write(top[k]);
      }
      final regroup =
          '$had is less than $bottom. Take 1 from the '
          '${_countOf(lender, p + 1)}.';
      if (spare > 0) {
        spare--;
        steps.add(
          WalkthroughStep(
            prompt: '$regroup How many are left?',
            answer: answer.toString(),
            entry: StepEntry.inPlace,
            diagram: ColumnArithmeticSpec(
              operands: operands,
              op: ColumnArithmeticOp.sub,
              result: null,
              highlightPlace: p + 1,
              // The two digits that do not subtract.
              askingDigits: [ColumnDigit(0, p), ColumnDigit(1, p)],
              workedResult: Map.of(worked),
              entryCells: List.of(cells),
              regrouped: Map.of(regrouped),
            ),
          ),
        );
        cells.clear();
        answer.clear();
        buf.write(
          'Now there are ${top[p]} $name. '
          'What is ${top[p]}\u00A0−\u00A0$bottom?',
        );
      } else {
        buf.write(
          '$regroup Write what is left, then ${top[p]}\u00A0−\u00A0$bottom.',
        );
      }
      regrouped[p] = top[p];
    } else if (p >= _digitCount(b)) {
      // Whatever is on top comes straight down.
    } else if (regrouped.containsKey(p)) {
      buf.write(' Use the $had on top.');
    }
    final digit = top[p] - bottom;
    cells.add(ColumnCell(ColumnRow.result, p));
    answer.write(digit);
    steps.add(
      WalkthroughStep(
        prompt: buf.toString(),
        answer: answer.toString(),
        entry: StepEntry.inPlace,
        diagram: ColumnArithmeticSpec(
          operands: operands,
          op: ColumnArithmeticOp.sub,
          result: null,
          highlightPlace: p,
          workedResult: Map.of(worked),
          entryCells: cells,
          regrouped: Map.of(regrouped),
        ),
        // One column is a single-digit (or teen) subtraction fact.
        practices: top[p] <= 10 ? 'sub_within_10' : 'sub_within_20',
      ),
    );
    worked[p] = digit;
  }
  return steps;
}

/// Steps for `operands[0] × operands[1]` written in columns, or null when
/// it takes more steps than a walk-through has.
///
/// By a single digit, the kid writes on the product itself, one column at
/// a time with the carry above the next column, as for addition. By a
/// longer number there is one row per digit of the bottom number (the
/// partial products), each found in one step or two (the digit alone,
/// then with its zeros), and a last step that adds the rows.
List<WalkthroughStep>? columnMultiplicationSteps(List<int> operands) {
  if (operands.length != 2) return null;
  final [a, b] = operands;
  return b < 10 ? _multiplyByDigit(a, b) : _multiplyByRows(a, b);
}

List<WalkthroughStep>? _multiplyByDigit(int a, int b) {
  final places = _digitCount(a);
  if (places > kMaxWalkthroughSteps) return null;
  final steps = <WalkthroughStep>[];
  final carries = <int>[];
  final worked = <int, int>{};
  var carryIn = 0;
  for (var p = 0; p < places; p++) {
    final d = _digitAt(a, p);
    final product = d * b + carryIn;
    final isLast = p == places - 1;
    final digit = product % 10;
    final carryOut = product ~/ 10;
    final cells = <ColumnCell>[
      if (isLast && carryOut > 0)
        ColumnCell(ColumnRow.result, p + 1)
      else if (carryOut > 0)
        ColumnCell(ColumnRow.carry, p + 1),
      ColumnCell(ColumnRow.result, p),
    ];
    final name = _placeNames[p];
    final buf = StringBuffer(
      p == 0 ? 'Multiply the $name by $b.' : 'Now multiply the $name by $b.',
    );
    if (carryIn > 0) buf.write(' Then add the $carryIn on top.');
    if (cells.length == 2) buf.write(' Write both digits.');
    steps.add(
      WalkthroughStep(
        prompt: buf.toString(),
        answer: cells.length == 2 ? '$carryOut$digit' : '$digit',
        entry: StepEntry.inPlace,
        diagram: ColumnArithmeticSpec(
          operands: [a, b],
          op: ColumnArithmeticOp.mul,
          result: null,
          carries: List.of(carries),
          highlightPlace: p,
          workedResult: Map.of(worked),
          entryCells: cells,
          askingDigits: const [ColumnDigit(1, 0)],
        ),
        practices: carryIn == 0 && d >= 2 && b >= 2
            ? 'mult_facts_within_100'
            : null,
      ),
    );
    worked[p] = digit;
    if (!isLast) carries.add(carryOut);
    carryIn = carryOut;
  }
  return steps;
}

/// `a × m` with every carry forgotten: the slip to offer as a wrong choice.
int _withoutCarries(int a, int m) {
  final places = _digitCount(a);
  var v = 0;
  for (var p = 0; p < places; p++) {
    final product = _digitAt(a, p) * m;
    v += (p == places - 1 ? product : product % 10) * _pow10(p);
  }
  return v;
}

List<WalkthroughStep>? _multiplyByRows(int a, int b) {
  // One row per digit of b that is not 0.
  final rows = [
    for (var j = 0; j < _digitCount(b); j++)
      if (_digitAt(b, j) != 0) j,
  ];
  final addStep = rows.length > 1 ? 1 : 0;
  // Times 1 is not worth a step of its own (unless it is the only row).
  bool timesOne(int j) => _digitAt(b, j) == 1 && rows.length > 1;
  // Two steps for a row with zeros (the digit alone, then with its zeros)
  // while they fit; one if they do not.
  final splitCount = rows.fold<int>(
    0,
    (n, j) => n + (j == 0 || timesOne(j) ? 1 : 2),
  );
  final allSplit = splitCount + addStep <= kMaxWalkthroughSteps;
  if (!allSplit && rows.length + addStep > kMaxWalkthroughSteps) return null;

  final total = a * b;
  final width = _digitCount(total);
  // Leading spaces keep the figure as wide as the total from the start.
  ColumnWorkLine line(String digits, {int place = 0, String? sign}) =>
      ColumnWorkLine(
        digits.padLeft(width - place),
        place: place,
        sign: sign,
      );
  final topDigits = [
    for (var p = 0; p < _digitCount(a); p++) ColumnDigit(0, p),
  ];
  ColumnArithmeticSpec picture(List<ColumnWorkLine> lines, {int? by}) =>
      ColumnArithmeticSpec(
        operands: [a, b],
        op: ColumnArithmeticOp.mul,
        result: null,
        askingDigits: by == null
            ? const []
            : [...topDigits, ColumnDigit(1, by)],
        workLines: lines,
      );

  final steps = <WalkthroughStep>[];
  final done = <ColumnWorkLine>[];
  for (final j in rows) {
    final m = _digitAt(b, j);
    final part = a * m;
    final worth = m * _pow10(j);
    final shifted = a * worth;
    final lead = steps.isEmpty ? 'Start with the' : 'Now the';
    final split = allSplit && !timesOne(j);
    final digitStep = WalkthroughStep(
      prompt: '$lead ${_placeNames[j]} digit, $m. What is $a × $m?',
      answer: '$part',
      distractors: stepDistractors([
        _withoutCarries(a, m),
        a * (m + 1),
        a * (m - 1),
      ], answer: part),
      diagram: picture([...done, line('?', place: j)], by: j),
      practices: a >= 1000 && a <= 9999 && m >= 2
          ? 'mult_4digit_by_1digit'
          : null,
    );
    final zerosStep = WalkthroughStep(
      prompt: split
          ? '$a × $m = $part, and that $m is worth $worth. '
                'What is $a\u00A0×\u00A0$worth?'
          : '${steps.isEmpty ? 'The' : 'Now the'} ${_placeNames[j]} digit, '
                '$m, is worth $worth. '
                'What is $a × $worth?',
      answer: '$shifted',
      distractors: stepDistractors([
        part,
        shifted * 10,
        if (j > 1) part * 10,
        shifted + part,
      ], answer: shifted),
      // One `?` for the whole row: all of it is typed, not just the zeros.
      diagram: picture([...done, line('?')], by: j),
    );
    if (j == 0) {
      steps.add(digitStep);
    } else if (split) {
      steps
        ..add(digitStep)
        ..add(zerosStep);
    } else {
      steps.add(zerosStep);
    }
    done.add(line('$shifted'));
  }
  if (rows.length > 1) {
    final last = done.removeLast();
    done.add(ColumnWorkLine(last.digits, sign: '+'));
    // The classic slip: the rows added without their zeros.
    final unshifted = rows.fold<int>(0, (s, j) => s + a * _digitAt(b, j));
    steps.add(
      WalkthroughStep(
        prompt: rows.length == 2 ? 'Add the two rows.' : 'Add all the rows.',
        answer: '$total',
        distractors: stepDistractors([
          unshifted,
          total + _pow10(width - 2),
          total - 10,
        ], answer: total),
        diagram: picture([
          ...done,
          line('?'),
        ]),
      ),
    );
  }
  return steps;
}

/// Steps for `dividend ÷ divisor` on the long-division house, or null
/// when the quotient has more digits than a walk-through has steps.
///
/// One step per digit of the quotient, written above the bar: "how many
/// 6s fit in 51?". What that digit takes away is then written under the
/// dividend, and while there are steps to spare the kid subtracts it
/// ("what is left?"); after that the subtraction is shown done. A
/// division inside the times tables (43 ÷ 6) is one look-up, not long
/// division. A remainder adds a last step that writes `7R1`.
List<WalkthroughStep>? columnDivisionSteps(int dividend, int divisor) {
  if (divisor <= 0 || dividend < divisor) return null;
  final quotient = dividend ~/ divisor;
  final remainder = dividend % divisor;
  final places = _digitCount(dividend);
  final lookUp = divisor <= 12 && quotient <= 12;

  // Each round finds one digit of the quotient (or all of it, for a
  // look-up): the place it is written at, the number being divided, the
  // digit and what is left.
  final rounds = <({int place, int value, int digit, int left})>[];
  if (lookUp) {
    rounds.add((place: 0, value: dividend, digit: quotient, left: remainder));
  } else {
    var value = 0;
    for (var p = places - 1; p >= 0; p--) {
      value = value * 10 + _digitAt(dividend, p);
      if (rounds.isEmpty && value < divisor) continue;
      final digit = value ~/ divisor;
      value -= digit * divisor;
      rounds.add((
        place: p,
        value: value + digit * divisor,
        digit: digit,
        left: value,
      ));
    }
  }
  // A remainder is always subtracted out by the kid, then written as qRr.
  final hasRemainder = remainder > 0;
  final lastSubtracts = hasRemainder && rounds.last.digit > 0;
  final fixed =
      rounds.length + (hasRemainder ? 1 : 0) + (lastSubtracts ? 1 : 0);
  if (fixed > kMaxWalkthroughSteps) return null;
  var spare = kMaxWalkthroughSteps - fixed;

  final steps = <WalkthroughStep>[];
  final lines = <ColumnWorkLine>[];
  final written = <int, int>{};
  ColumnArithmeticSpec picture({
    List<ColumnWorkLine> more = const [],
    List<ColumnCell> cells = const [],
    List<ColumnDigit> asking = const [],
    List<String> notes = const [],
  }) => ColumnArithmeticSpec(
    operands: [dividend, divisor],
    op: ColumnArithmeticOp.div,
    result: null,
    workedResult: Map.of(written),
    entryCells: cells,
    askingDigits: asking,
    workLines: [...lines, ...more],
    notes: notes,
  );

  // Past the times tables, half of ten and ten of them to estimate from.
  final multiples = [
    if (divisor > 12)
      for (final k in const [5, 10])
        '$k\u00A0×\u00A0$divisor\u00A0=\u00A0${k * divisor}',
  ];

  for (final (i, r) in rounds.indexed) {
    final isLast = i == rounds.length - 1;
    final answer = '${r.digit}';
    final fit = 'How many ${divisor}s fit in ${r.value}?';
    final String prompt;
    if (i > 0) {
      prompt = 'Bring down the ${_digitAt(dividend, r.place)}. $fit';
    } else if (!lookUp && _digitCount(r.value) > _digitCount(divisor)) {
      prompt =
          '${r.value ~/ 10} is less than $divisor, so use ${r.value}. $fit';
    } else {
      prompt = fit;
    }
    steps.add(
      WalkthroughStep(
        prompt: prompt,
        answer: answer,
        entry: StepEntry.inPlace,
        diagram: picture(
          notes: r.value < divisor ? const [] : multiples,
          more: [
            if (i > 0)
              ColumnWorkLine(
                '${r.value}',
                place: r.place,
                mark: DiagramMark.asking,
              ),
          ],
          cells: [
            for (var k = answer.length - 1; k >= 0; k--)
              ColumnCell(ColumnRow.result, r.place + k),
          ],
          asking: [
            if (i == 0)
              for (var p = places - 1; p >= r.place; p--) ColumnDigit(0, p),
          ],
        ),
        practices:
            divisor >= 2 &&
                divisor <= 9 &&
                r.digit >= 2 &&
                r.digit <= 9 &&
                r.left == 0
            ? 'div_facts_within_100'
            : null,
      ),
    );
    for (var k = 0; k < answer.length; k++) {
      written[r.place + answer.length - 1 - k] = int.parse(answer[k]);
    }
    if (r.digit == 0) {
      // Nothing to take away: the next digit is brought down beside it.
      if (isLast && i > 0) {
        lines.add(ColumnWorkLine('${r.value}', place: r.place));
      }
      continue;
    }
    if (i > 0) lines.add(ColumnWorkLine('${r.value}', place: r.place));
    final taken = r.digit * divisor;
    lines.add(ColumnWorkLine('$taken', place: r.place, sign: '−'));
    final mustAsk = isLast && hasRemainder;
    if (mustAsk || (!isLast && spare > 0)) {
      if (!mustAsk) spare--;
      final left = '${r.left}';
      steps.add(
        WalkthroughStep(
          prompt: '${r.digit} × $divisor = $taken. Subtract. What is left?',
          answer: left,
          entry: StepEntry.inPlace,
          diagram: picture(
            cells: [
              for (var k = left.length - 1; k >= 0; k--)
                ColumnCell(ColumnRow.work, r.place + k),
            ],
          ),
          practices: r.value <= 20
              ? 'sub_within_20'
              : r.value <= 100
              ? 'sub_within_100'
              : null,
        ),
      );
    }
    if (isLast) lines.add(ColumnWorkLine('${r.left}', place: r.place));
  }

  if (hasRemainder) {
    final answer = '${quotient}R$remainder';
    final wrong = <String>[];
    for (final w in [
      '${remainder}R$quotient', // the two swapped
      '${quotient}R0', // the remainder dropped
      '${quotient + 1}R$remainder',
      '${quotient}R${remainder + 1}',
    ]) {
      if (w != answer && !wrong.contains(w) && wrong.length < 3) wrong.add(w);
    }
    steps.add(
      WalkthroughStep(
        prompt:
            '$quotient on top, $remainder left over. '
            'Write the answer with an R.',
        answer: answer,
        distractors: wrong,
        diagram: picture(),
      ),
    );
  }
  return steps;
}
