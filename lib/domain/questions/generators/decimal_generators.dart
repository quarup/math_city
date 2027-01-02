import 'dart:math';

import 'package:math_city/domain/questions/decimal.dart';
import 'package:math_city/domain/questions/distractors.dart';
import 'package:math_city/domain/questions/fraction.dart';
import 'package:math_city/domain/questions/generated_question.dart';

/// Decimal generators (Grades 4–5).
///
/// All math is done in scaled-integer form via [Decimal] — never as
/// `double` — so `0.1 + 0.2` is exactly `0.3` and answers are bit-stable.
/// Canonical answer strings have no trailing zeros: `0.5`, not `0.50`.
/// The answer-checker accepts equivalent forms (player typing `1.50` for
/// canonical `1.5`) as `equivalentNonCanonical`.

// ─────────────────────────────────────────────────────────────────────────
// Shared helpers
// ─────────────────────────────────────────────────────────────────────────

/// Returns three distinct decimal-string distractors that don't equal
/// [correct] by value. Tries [candidates] first, then falls back to
/// nearby values.
List<String> _decimalDistractors(
  Decimal correct,
  List<String> candidates,
  Random rand,
) {
  final out = <String>[];
  final seen = <String>{correct.toCanonical()};
  bool tryAdd(String s) {
    if (seen.contains(s)) return false;
    final d = Decimal.tryParse(s);
    if (d != null && d.equalsByValue(correct)) return false;
    seen.add(s);
    out.add(s);
    return true;
  }

  for (final c in candidates) {
    if (out.length >= 3) break;
    tryAdd(c);
  }
  // Fallback: perturb the scaled value by ±1..±9 at the answer's own
  // scale. Stays in the same scale so the distractor "looks like" the
  // answer. Never dips below zero when the answer is non-negative —
  // '−0.3' as a choice for grade-4 tenths pre-dates negative numbers.
  for (var i = 0; i < 30 && out.length < 3; i++) {
    final delta = (rand.nextInt(9) + 1) * (rand.nextBool() ? 1 : -1);
    final scaled = correct.scaled + delta;
    if (correct.scaled >= 0 && scaled < 0) continue;
    tryAdd(Decimal(scaled, correct.scale).toCanonical());
  }
  // Extreme fallback so the contract is never violated.
  while (out.length < 3) {
    out.add('${out.length + 7}.${out.length + 1}');
  }
  return out.take(3).toList();
}

/// Returns three distinct whole-number-string distractors that differ
/// from [correct]. Used by generators (like `div_by_decimal`) whose
/// canonical answer is always a whole integer rendered as a bare string.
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
      if (v < 1) continue;
      final s = '$v';
      if (seen.add(s)) out.add(s);
      if (out.length >= 3) break;
    }
  }
  return out.take(3).toList();
}

/// Shifts [d]'s decimal point by [places] (positive = left, i.e. divide
/// by 10^places; negative = right, multiply). Used to build "wrong place
/// value" misconception distractors.
Decimal _shiftPoint(Decimal d, int places) {
  if (places >= 0) {
    return Decimal(d.scaled, d.scale + places);
  }
  // places < 0: multiply by 10^|places|.
  var v = d.scaled;
  for (var i = 0; i < -places; i++) {
    v *= 10;
  }
  return Decimal(v, d.scale);
}

// ─────────────────────────────────────────────────────────────────────────
// Notation generators (Grade 4)
// ─────────────────────────────────────────────────────────────────────────

/// Wrong decimal choices for a walk-through step: the [slips] that differ
/// from [answer] by value, at most three. Draws nothing from the `Random`,
/// so the question a seed produces stays the same.
List<String> _stepDecimalSlips(Decimal answer, List<String> slips) {
  final out = <String>[];
  final seen = <Decimal>[answer];
  for (final s in slips) {
    final d = Decimal.tryParse(s);
    if (out.length == 3 || d == null || seen.any(d.equalsByValue)) continue;
    seen.add(d);
    out.add(s);
  }
  return out;
}

/// "Write N tenths as a decimal." → e.g. 7 → "0.7".
GeneratedQuestion decimalNotationTenths(Random rand) {
  final n = rand.nextInt(9) + 1; // 1..9
  final answer = Decimal(n, 1); // 0.n
  final correct = answer.toCanonical();

  final distractors = _decimalDistractors(
    answer,
    [
      // Misconception: wrote N as a whole number.
      '$n',
      // Misconception: treated as hundredths (off by one place).
      _shiftPoint(answer, 1).toCanonical(),
      // Shift the other way.
      _shiftPoint(answer, -1).toCanonical(),
    ],
    rand,
  );

  const asking = DiagramMark.asking;
  const worked = DiagramMark.worked;
  const whole = WorkLine('1 whole = 10 tenths', mark: worked);
  final steps = [
    WalkthroughStep(
      prompt: 'How many tenths make 1 whole?',
      answer: '10',
      distractors: stepDistractors([100, 1, n], answer: 10),
      diagram: WorkBoardSpec(
        lines: [
          WorkLine('$n tenths'),
          const WorkLine('1 whole = ? tenths', mark: asking),
        ],
      ),
    ),
    WalkthroughStep(
      prompt: 'How many whole ones are in $n tenths?',
      answer: '0',
      distractors: stepDistractors([1, n, 10], answer: 0),
      diagram: WorkBoardSpec(
        lines: [
          WorkLine('$n tenths'),
          whole,
          const WorkLine('ones = ?', mark: asking),
        ],
      ),
    ),
    WalkthroughStep(
      prompt: 'Tenths go right after the point. Write $n tenths.',
      answer: correct,
      distractors: _stepDecimalSlips(answer, ['0.0$n', '$n', '${n}0']),
      answerFormat: AnswerFormat.decimal,
      diagram: WorkBoardSpec(
        lines: [
          WorkLine('$n tenths'),
          whole,
          const WorkLine('ones = 0', mark: worked),
          const WorkLine('decimal = ?', mark: asking),
        ],
      ),
    ),
  ];

  return GeneratedQuestion(
    conceptId: 'decimal_notation_tenths',
    prompt: 'Write $n tenths as a decimal.',
    correctAnswer: correct,
    distractors: distractors,
    steps: steps,
    explanation: [
      '"N tenths" means N divided by 10.',
      '$n ÷ 10 = $correct.',
      'One digit after the point — the tenths place.',
    ],
    answerFormat: AnswerFormat.decimal,
  );
}

/// "Write N hundredths as a decimal." → e.g. 7 → "0.07", 35 → "0.35".
/// N ranges 1..99; the single-digit case is the key misconception
/// trap (7 hundredths is 0.07, not 0.7).
GeneratedQuestion decimalNotationHundredths(Random rand) {
  final n = rand.nextInt(99) + 1; // 1..99
  final answer = Decimal(n, 2); // 0.0n .. 0.99
  final correct = answer.toCanonical();

  final distractors = <String>[
    // Misconception: dropped the leading zero / shifted left
    // (read as tenths). For n=7 this is "0.7"; for n=35 this is "3.5".
    _shiftPoint(answer, -1).toCanonical(),
    // Misconception: wrote N as a whole number.
    '$n',
    // Off by one place in the other direction.
    _shiftPoint(answer, 1).toCanonical(),
  ];

  const asking = DiagramMark.asking;
  const worked = DiagramMark.worked;
  final tenths = n ~/ 10;
  final left = n % 10;
  final whole = WorkLine('$n hundredths');
  final tenthsFound = WorkLine('tenths = $tenths', mark: worked);
  final steps = [
    WalkthroughStep(
      prompt: '10 hundredths = 1 tenth. Tenths in $n hundredths?',
      answer: '$tenths',
      distractors: stepDistractors([left, n, tenths + 1], answer: tenths),
      diagram: WorkBoardSpec(
        lines: [
          whole,
          const WorkLine('tenths = ?', mark: asking),
        ],
      ),
    ),
    WalkthroughStep(
      prompt: tenths == 0
          ? 'No full tenth. How many hundredths?'
          : 'How many hundredths are left over?',
      answer: '$left',
      distractors: stepDistractors([tenths, n, 10 - left], answer: left),
      diagram: WorkBoardSpec(
        lines: [
          whole,
          tenthsFound,
          const WorkLine('hundredths = ?', mark: asking),
        ],
      ),
    ),
    WalkthroughStep(
      // 40 hundredths is 0.4: nothing to write after the tenths, and the
      // wrong choices drop their end zeros too.
      prompt: left == 0
          ? 'Now write it: 0, point, tenths. No hundredths left.'
          : 'Now write it: 0, point, tenths, hundredths.',
      answer: correct,
      distractors: _stepDecimalSlips(answer, [
        '0.$left$tenths',
        if (left == 0) '$tenths' else '$tenths.$left',
        '$n',
        '0.00$n',
      ]),
      answerFormat: AnswerFormat.decimal,
      diagram: WorkBoardSpec(
        lines: [
          whole,
          tenthsFound,
          WorkLine('hundredths = $left', mark: worked),
          const WorkLine('decimal = ?', mark: asking),
        ],
      ),
    ),
  ];

  return GeneratedQuestion(
    conceptId: 'decimal_notation_hundredths',
    prompt: 'Write $n hundredths as a decimal.',
    correctAnswer: correct,
    distractors: _decimalDistractors(answer, distractors, rand),
    steps: steps,
    explanation: [
      '"N hundredths" means N divided by 100.',
      '$n ÷ 100 = $correct.',
      'Two digits after the point — the hundredths place.',
    ],
    answerFormat: AnswerFormat.decimal,
  );
}

// ─────────────────────────────────────────────────────────────────────────
// Comparison (Grade 4)
// ─────────────────────────────────────────────────────────────────────────

/// Walk-through of "which is bigger": give both decimals the same number
/// of places, compare them one place at a time from the tenths until they
/// differ, then name the bigger one as the question wrote it.
List<WalkthroughStep> _compareDecimalSteps({
  required String aStr,
  required String bStr,
  required String correct,
  required List<String> choices,
}) {
  const asking = DiagramMark.asking;
  const worked = DiagramMark.worked;
  final aPlaces = aStr.length - 2;
  final bPlaces = bStr.length - 2;
  final places = max(aPlaces, bPlaces);
  final a = aStr.padRight(places + 2, '0');
  final b = bStr.padRight(places + 2, '0');
  final given = [WorkLine(aStr), WorkLine(bStr)];
  final lined = [
    WorkLine(a, mark: a == aStr ? DiagramMark.none : worked),
    WorkLine(b, mark: b == bStr ? DiagramMark.none : worked),
  ];
  final found = <WorkLine>[];
  final steps = <WalkthroughStep>[];

  if (aPlaces != bPlaces) {
    final short = aPlaces < bPlaces ? aStr : bStr;
    final digits = short.substring(2);
    final zeros = '0' * (places - digits.length);
    steps.add(
      WalkthroughStep(
        prompt:
            'Which is the same as $short, with $places digits after the '
            'point?',
        answer: '$short$zeros',
        distractors: ['0.$zeros$digits', '${int.parse(digits)}.$zeros'],
        entry: StepEntry.choices,
        answerFormat: AnswerFormat.string,
        diagram: WorkBoardSpec(
          lines: [
            ...given,
            WorkLine('$short = ?', mark: asking),
          ],
        ),
      ),
    );
  }

  const names = ['tenths', 'hundredths', 'thousandths'];
  const ordinals = ['1st', '2nd', '3rd'];
  for (var i = 0; a != b && i < places; i++) {
    final da = a[i + 2];
    final db = b[i + 2];
    final same = da == db;
    steps.add(
      WalkthroughStep(
        prompt:
            '${names[i][0].toUpperCase()}${names[i].substring(1)}: '
            '${ordinals[i]} digit after the point. Which has more?',
        answer: same ? 'same' : (int.parse(da) > int.parse(db) ? a : b),
        distractors: same
            ? [a, b]
            : [if (int.parse(da) > int.parse(db)) b else a, 'same'],
        entry: StepEntry.choices,
        answerFormat: AnswerFormat.string,
        diagram: WorkBoardSpec(
          lines: [
            ...lined,
            ...found,
            WorkLine('${names[i]}: ?', mark: asking),
          ],
        ),
      ),
    );
    found.add(
      WorkLine(
        same ? '${names[i]}: $da and $db, same' : '${names[i]}: $da and $db',
        mark: worked,
      ),
    );
    if (!same) break;
  }

  steps.add(
    WalkthroughStep(
      prompt: a == b
          ? 'Look at both numbers now. Which is bigger?'
          : 'So which is bigger?',
      answer: correct,
      distractors: choices,
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: WorkBoardSpec(lines: [...lined, ...found]),
    ),
  );
  return steps;
}

/// "Which is bigger: 0.45 or 0.5?" — answer is the larger of the two
/// strings, or "They are equal" when the operands are the same value
/// written at different scales (0.4 vs 0.40, ~20% of items) so the
/// equality choice is a live answer rather than a dead one.
///
/// Another ~30% put one operand at tenths and one at hundredths with
/// different values, to trip the classic "longer = bigger" misconception
/// (e.g. 0.45 vs 0.5). Choices come only from the pair (plus "They are
/// equal") so nothing can be eliminated without comparing.
GeneratedQuestion compareDecimalsHundredths(Random rand) {
  Decimal a;
  Decimal b;
  String? tieA;
  String? tieB;
  final roll = rand.nextDouble();
  if (roll < 0.2) {
    // Tie bait: same value, different surface form (0.4 vs 0.40). The
    // Decimal constructor canonicalises trailing zeros away, so the
    // padded string is built by hand.
    final tenths = rand.nextInt(9) + 1; // 1..9
    a = Decimal(tenths, 1);
    b = a;
    final short = a.toCanonical();
    final padded = '${short}0';
    if (rand.nextBool()) {
      tieA = short;
      tieB = padded;
    } else {
      tieA = padded;
      tieB = short;
    }
  } else if (roll < 0.5) {
    // Misconception bait: one tenths, one hundredths, unequal values.
    final tenths = rand.nextInt(9) + 1; // 1..9
    final hundredthsTail = rand.nextInt(9) + 1; // 1..9
    // E.g. shorter = 0.4 (4 tenths), longer = 0.4N where N != 0 with
    // the hundredths digit picked so the magnitudes are NOT equal.
    final shorter = Decimal(tenths, 1);
    final longer = Decimal(tenths * 10 - hundredthsTail, 2);
    if (rand.nextBool()) {
      a = shorter;
      b = longer;
    } else {
      a = longer;
      b = shorter;
    }
  } else {
    // General: two random hundredths in [0.01, 0.99]. Re-roll on ties.
    do {
      a = Decimal(rand.nextInt(99) + 1, 2);
      b = Decimal(rand.nextInt(99) + 1, 2);
    } while (a.compareTo(b) == 0);
  }

  final aStr = tieA ?? a.toCanonical();
  final bStr = tieB ?? b.toCanonical();
  final isTie = a.compareTo(b) == 0;
  final correct = isTie ? 'They are equal' : (a.compareTo(b) > 0 ? aStr : bStr);
  final wrong = a.compareTo(b) > 0 ? bStr : aStr;

  final choices = isTie
      ? <String>[aStr, bStr]
      : <String>[wrong, 'They are equal'];

  return GeneratedQuestion(
    conceptId: 'compare_decimals_hundredths',
    prompt: 'Which is bigger: $aStr or $bStr?',
    correctAnswer: correct,
    distractors: choices,
    steps: _compareDecimalSteps(
      aStr: aStr,
      bStr: bStr,
      correct: correct,
      choices: choices,
    ),
    explanation: [
      'Pad both with zeros to the same length, then compare digit by digit.',
      if (isTie)
        '$aStr and $bStr are the same amount.'
      else
        '$correct is bigger.',
      'Tip: a "longer" decimal is not always bigger — 0.5 beats 0.45.',
    ],
    // The answer is one of the two decimals already on screen (or "They
    // are equal") — only works as multiple choice.
    answerFormat: AnswerFormat.string,
    multipleChoiceOnly: true,
  );
}

// ─────────────────────────────────────────────────────────────────────────
// Addition / subtraction (Grade 5)
// ─────────────────────────────────────────────────────────────────────────

/// [scaled] / 10^[scale] written with exactly [scale] decimal places
/// (`2.80`), for walk-through boards where the places must line up.
String _withPlaces(int scaled, int scale) {
  if (scale == 0) return '$scaled';
  final digits = '$scaled'.padLeft(scale + 1, '0');
  final cut = digits.length - scale;
  return '${digits.substring(0, cut)}.${digits.substring(cut)}';
}

/// The last step of decimal arithmetic done in whole numbers: put the
/// point back, [places] from the right of [whole].
WalkthroughStep _putPointStep({
  required int whole,
  required int places,
  required Decimal result,
  required List<WorkLine> lines,
}) {
  // The answer is written the way the question wants it (8.6, not 8.60),
  // so the wrong choices are too: an end zero must not give them away.
  final digits = '$whole'.length;
  final dropped = places - result.scale;
  final drop = dropped == 1 ? 'drop the end 0' : 'drop the end 0s';
  final hint = digits < places
      ? ' Write 0s in front${dropped > 0 ? ' and $drop' : ''}.'
      : digits == places
      ? ' Write 0 in front${dropped > 0 ? ' and $drop' : ''}.'
      : dropped > 0
      ? ' D${drop.substring(1)}.'
      : '';
  return WalkthroughStep(
    prompt:
        'Put the point in $whole, $places ${places == 1 ? "place" : "places"} '
        'from the right.$hint',
    answer: result.toCanonical(),
    distractors: _stepDecimalSlips(result, [
      Decimal(whole, places - 1).toCanonical(),
      Decimal(whole, places + 1).toCanonical(),
      '$whole',
      Decimal(whole, places + 2).toCanonical(),
    ]),
    answerFormat: AnswerFormat.decimal,
    diagram: WorkBoardSpec(
      lines: [
        ...lines,
        const WorkLine('answer = ?', mark: DiagramMark.asking),
      ],
    ),
  );
}

/// Walk-through of decimal + and −: give both numbers the same places, work
/// them as whole numbers, put the point back. Null when both are whole.
List<WalkthroughStep>? _addSubDecimalSteps(
  Decimal a,
  Decimal b, {
  required bool isAdd,
}) {
  const asking = DiagramMark.asking;
  const worked = DiagramMark.worked;
  final places = max(a.scale, b.scale);
  if (places == 0) return null;
  final op = isAdd ? '+' : '−';
  final result = isAdd ? a + b : a - b;
  int inPlaces(Decimal d) {
    var v = d.scaled;
    for (var i = d.scale; i < places; i++) {
      v *= 10;
    }
    return v;
  }

  final x = inPlaces(a);
  final y = inPlaces(b);
  final w = isAdd ? x + y : x - y;
  final problem = WorkLine('${a.toCanonical()} $op ${b.toCanonical()}');
  final lined = WorkLine(
    '${_withPlaces(x, places)} $op ${_withPlaces(y, places)}',
    mark: worked,
  );
  final short = a.scale < places ? a : (b.scale < places ? b : null);

  return [
    if (short != null)
      WalkthroughStep(
        prompt:
            'Write ${short.toCanonical()} with $places '
            '${places == 1 ? "digit" : "digits"} after the point.',
        answer: _withPlaces(inPlaces(short), places),
        distractors: _stepDecimalSlips(short, [
          _withPlaces(short.scaled, places),
          _withPlaces(inPlaces(short) * 10, places),
          _withPlaces(short.scaled * 10, places + 1),
          _withPlaces(short.scaled, places + 1),
        ]),
        entry: StepEntry.choices,
        answerFormat: AnswerFormat.string,
        diagram: WorkBoardSpec(
          lines: [
            problem,
            WorkLine('${short.toCanonical()} = ?', mark: asking),
          ],
        ),
      ),
    WalkthroughStep(
      prompt: 'Leave out the points and ${isAdd ? "add" : "subtract"}.',
      answer: '$w',
      distractors: stepDistractors([
        // Slips: the digits as first written, not lined up (0.1 + 8.32 as
        // 1 + 832); the other operation; a ten too many or too few.
        if (isAdd) a.scaled + b.scaled else (a.scaled - b.scaled).abs(),
        if (isAdd) (x - y).abs() else x + y,
        w + 10,
        if (w >= 10) w - 10,
      ], answer: w),
      diagram: WorkBoardSpec(
        lines: [
          problem,
          if (short != null) lined,
          WorkLine('$x $op $y = ?', mark: asking),
        ],
      ),
    ),
    _putPointStep(
      whole: w,
      places: places,
      result: result,
      lines: [
        problem,
        if (short != null) lined,
        WorkLine('$x $op $y = $w', mark: worked),
      ],
    ),
  ];
}

GeneratedQuestion _addSubDecimals({
  required String conceptId,
  required Decimal a,
  required Decimal b,
  required bool isAdd,
  required Random rand,
}) {
  final result = isAdd ? a + b : a - b;
  final op = isAdd ? '+' : '−';
  final correct = result.toCanonical();

  // Misconception distractors: treat as integers and concatenate the
  // scales (e.g. 1.25 + 0.4 → kid pads wrong and gets 1.29 instead of
  // 1.65). Also the opposite-op slip.
  final flipped = isAdd ? a - b : a + b;
  final candidates = <String>[
    flipped.toCanonical(),
    // "Treat as integers" trap: combine scaled values at min scale, not
    // max — i.e. ignore that one operand has fewer fractional digits.
    if (a.scale != b.scale)
      _badConcatDistractor(a, b, isAdd: isAdd).toCanonical(),
    // Off-by-1 in the smallest place of the answer.
    Decimal(result.scaled + 1, result.scale).toCanonical(),
    Decimal(result.scaled - 1, result.scale).toCanonical(),
  ];

  return GeneratedQuestion(
    conceptId: conceptId,
    prompt: '${a.toCanonical()} $op ${b.toCanonical()} = ?',
    correctAnswer: correct,
    distractors: _decimalDistractors(result, candidates, rand),
    steps: _addSubDecimalSteps(a, b, isAdd: isAdd),
    explanation: [
      '${a.toCanonical()} $op ${b.toCanonical()}',
      'Line up the decimal points (pad with zeros if needed).',
      'Then ${isAdd ? "add" : "subtract"} like whole numbers.',
      'Result: $correct.',
    ],
    answerFormat: AnswerFormat.decimal,
  );
}

/// Builds the "treated as integers, didn't align" misconception result.
/// Concatenates the raw scaled values at the larger scale's slot count,
/// producing e.g. `1.25 + 0.4 → 1.29` (since "1.25 + 0.04" reads scaled
/// 125 + 4 = 129, kept at scale 2). For sub the same pattern.
Decimal _badConcatDistractor(Decimal a, Decimal b, {required bool isAdd}) {
  final maxScale = a.scale > b.scale ? a.scale : b.scale;
  // Bug: scaled values are added directly without padding the shorter
  // one. The integer math is at the operand's own scale.
  final s = isAdd ? a.scaled + b.scaled : a.scaled - b.scaled;
  return Decimal(s, maxScale);
}

/// `add_decimals`: a + b where each operand is in [0.01, 9.99] at
/// tenths or hundredths precision. Mixing scales (e.g. tenths + hundredths)
/// shows up ~half the time to exercise the alignment skill.
GeneratedQuestion addDecimals(Random rand) {
  final a = _pickAddSubOperand(rand);
  final b = _pickAddSubOperand(rand);
  return _addSubDecimals(
    conceptId: 'add_decimals',
    a: a,
    b: b,
    isAdd: true,
    rand: rand,
  );
}

/// `sub_decimals`: generate as `(a+b) − b` so the minuend is always at
/// least the subtrahend (no negative results).
GeneratedQuestion subDecimals(Random rand) {
  final smaller = _pickAddSubOperand(rand);
  final delta = _pickAddSubOperand(rand);
  final larger = smaller + delta;
  // Randomly subtract either operand from the sum.
  final Decimal a;
  final Decimal b;
  if (rand.nextBool()) {
    a = larger;
    b = smaller;
  } else {
    a = larger;
    b = delta;
  }
  return _addSubDecimals(
    conceptId: 'sub_decimals',
    a: a,
    b: b,
    isAdd: false,
    rand: rand,
  );
}

/// Picks a decimal in [0.01, 9.99] at either tenths (50%) or hundredths
/// (50%) precision.
Decimal _pickAddSubOperand(Random rand) {
  final tenths = rand.nextBool();
  if (tenths) {
    // 0.1 .. 9.9 in tenths.
    return Decimal(rand.nextInt(99) + 1, 1);
  }
  // 0.01 .. 9.99 in hundredths.
  return Decimal(rand.nextInt(999) + 1, 2);
}

// ─────────────────────────────────────────────────────────────────────────
// Multiplication (Grade 5)
// ─────────────────────────────────────────────────────────────────────────

/// Walk-through of decimal multiplication: leave the points out, multiply,
/// count the places, put the point back. One factor is kept whole and the
/// other taken apart by its places, so each step multiplies by one digit
/// (18 × 12 is 18 × 10 and 18 × 2). [x] × [y] are the factors without their
/// points, in the question's order.
List<WalkthroughStep> _multDecimalSteps({
  required String problem,
  required int x,
  required int y,
  required int places,
  required String placesPrompt,
  required Decimal result,
}) {
  const asking = DiagramMark.asking;
  const worked = DiagramMark.worked;
  final product = x * y;
  // 432 → [400, 30, 2]; a zero digit gives no part.
  List<int> partsOf(int v) {
    final out = <int>[];
    var unit = 1;
    for (var r = v; r > 0; r ~/= 10, unit *= 10) {
      if (r % 10 != 0) out.insert(0, r % 10 * unit);
    }
    return out;
  }

  // A one-digit factor is the one kept (8 × 432 is 8 × 400, 8 × 30 and
  // 8 × 2, all facts); otherwise the factor with fewer parts is split.
  final lo = min(x, y);
  final hi = max(x, y);
  final loParts = partsOf(lo);
  final hiParts = partsOf(hi);
  final splitHi = lo < 10 || hiParts.length < loParts.length;
  final kept = splitHi ? lo : hi;
  final taken = splitHi ? hi : lo;
  final parts = splitHi ? hiParts : loParts;
  // Times 1 needs no taking apart.
  final isSplit = parts.length > 1 && lo > 1;
  final problemLine = WorkLine(problem);
  final withoutPoints = WorkLine('without points: $x × $y', mark: worked);
  final partLines = [
    for (final f in parts) WorkLine('$kept × $f = ${kept * f}', mark: worked),
  ];
  final named = parts.length == 2
      ? '${parts[0]} and ${parts[1]}'
      : '${parts.sublist(0, parts.length - 1).join(", ")} and ${parts.last}';

  WalkthroughStep times(int i) {
    final f = parts[i];
    // The board shows four lines well; the problem makes way for the parts.
    final above = [
      if (i < 2) problemLine,
      withoutPoints,
      ...partLines.take(i),
    ];
    return WalkthroughStep(
      prompt: i == 0 ? '$taken is $named. Start with the $f.' : 'Now the $f.',
      answer: '${kept * f}',
      distractors: stepDistractors([
        kept + f,
        kept * f + kept,
        if (f >= 10) kept * f ~/ 10 else kept * f - kept,
      ], answer: kept * f),
      practices: kept < 10 && f < 10
          ? 'mult_facts_within_100'
          : (kept < 10 && f < 100 ? 'mult_1digit_by_multiple_of_10' : null),
      diagram: WorkBoardSpec(
        lines: [
          ...above,
          WorkLine('$kept × $f = ?', mark: asking),
        ],
      ),
    );
  }

  final productLine = WorkLine('$x × $y = $product', mark: worked);
  // The parts make way for their total.
  final done = [problemLine, productLine];

  return [
    if (isSplit) ...[
      for (var i = 0; i < parts.length; i++) times(i),
      WalkthroughStep(
        prompt: 'Add the ${parts.length == 2 ? "two" : "three"} parts.',
        answer: '$product',
        distractors: stepDistractors([
          product + 10,
          product - 10,
          kept * parts.first,
        ], answer: product),
        diagram: WorkBoardSpec(
          lines: [
            if (parts.length == 2) problemLine,
            ...partLines,
            WorkLine('$x × $y = ?', mark: asking),
          ],
        ),
      ),
    ] else
      WalkthroughStep(
        prompt: 'Leave out the point${places > 1 ? "s" : ""} and multiply.',
        answer: '$product',
        distractors: stepDistractors([
          x + y,
          product + lo,
          product - lo,
        ], answer: product),
        practices: x < 10 && y < 10 ? 'mult_facts_within_100' : null,
        diagram: WorkBoardSpec(
          lines: [
            problemLine,
            WorkLine('$x × $y = ?', mark: asking),
          ],
        ),
      ),
    WalkthroughStep(
      prompt: placesPrompt,
      answer: '$places',
      distractors: stepDistractors([
        places + 1,
        places - 1,
        places + 2,
      ], answer: places),
      entry: StepEntry.keypad,
      diagram: WorkBoardSpec(
        lines: [
          ...done,
          const WorkLine('places = ?', mark: asking),
        ],
      ),
    ),
    _putPointStep(
      whole: product,
      places: places,
      result: result,
      lines: [
        ...done,
        // The prompt names the places; its hint on the 0s takes the room
        // above the keypad.
        if ('$product'.length > places && product % 10 != 0)
          WorkLine('places = $places', mark: worked),
      ],
    ),
  ];
}

/// `mult_decimal_by_whole`: e.g. `0.3 × 4 = 1.2`. Decimal operand in
/// [0.01, 9.9] with a non-zero fractional part; whole in [2, 9].
GeneratedQuestion multDecimalByWhole(Random rand) {
  // Pick a decimal that actually has a fractional part (re-roll if
  // canonicalisation collapses it to a whole number — the lesson is
  // specifically about decimal × whole).
  Decimal dec;
  do {
    final scale = rand.nextBool() ? 1 : 2;
    dec = scale == 1
        ? Decimal(rand.nextInt(99) + 1, 1) // 0.1..9.9
        : Decimal(rand.nextInt(990) + 1, 2); // 0.01..9.90
  } while (dec.scale == 0);
  final whole = rand.nextInt(8) + 2; // 2..9
  final result = dec * Decimal(whole, 0);
  final correct = result.toCanonical();

  // Misconception distractors:
  //   - off-by-one decimal shift (forgot to count fractional digits).
  //   - whole × whole answer, ignoring the point entirely.
  final candidates = <String>[
    _shiftPoint(result, -1).toCanonical(),
    _shiftPoint(result, 1).toCanonical(),
    '${dec.scaled * whole}',
    // ±1 in smallest place.
    Decimal(result.scaled + 1, result.scale).toCanonical(),
  ];

  // Display: present decimal × whole randomly as decimal × whole or
  // whole × decimal, since commutativity is in scope for this concept.
  final decFirst = rand.nextBool();
  final prompt = decFirst
      ? '${dec.toCanonical()} × $whole = ?'
      : '$whole × ${dec.toCanonical()} = ?';

  return GeneratedQuestion(
    conceptId: 'mult_decimal_by_whole',
    prompt: prompt,
    correctAnswer: correct,
    distractors: _decimalDistractors(result, candidates, rand),
    steps: _multDecimalSteps(
      problem: decFirst
          ? '${dec.toCanonical()} × $whole'
          : '$whole × ${dec.toCanonical()}',
      x: decFirst ? dec.scaled : whole,
      y: decFirst ? whole : dec.scaled,
      places: dec.scale,
      placesPrompt:
          'How many digits are after the point in ${dec.toCanonical()}?',
      result: result,
    ),
    explanation: [
      // Keep the prompt's factor order and say "places", not a bare
      // number with a missing noun.
      if (decFirst)
        'Ignore the point: ${dec.scaled} × $whole = ${dec.scaled * whole}.'
      else
        'Ignore the point: $whole × ${dec.scaled} = ${dec.scaled * whole}.',
      _pointPlacesLine(dec.scale),
      'Result: $correct.',
    ],
    answerFormat: AnswerFormat.decimal,
  );
}

/// `mult_decimals`: e.g. `0.5 × 0.4 = 0.2`. Both operands at tenths or
/// hundredths with non-zero fractional parts; result scale ≤ 4.
/// Magnitudes kept small so the answer stays kid-friendly.
GeneratedQuestion multDecimals(Random rand) {
  // Re-roll if either operand canonicalises to a whole number — the
  // lesson is decimal × decimal, not whole × whole disguised.
  Decimal pickOperand() {
    Decimal d;
    do {
      final scale = rand.nextBool() ? 1 : 2;
      d = scale == 1
          ? Decimal(rand.nextInt(49) + 1, 1) // 0.1..4.9
          : Decimal(rand.nextInt(499) + 1, 2); // 0.01..4.99
    } while (d.scale == 0);
    return d;
  }

  final a = pickOperand();
  final b = pickOperand();
  final result = a * b;
  final correct = result.toCanonical();

  final candidates = <String>[
    // Misconception: shifted the point one place wrong.
    _shiftPoint(result, -1).toCanonical(),
    _shiftPoint(result, 1).toCanonical(),
    // Misconception: added the operands instead of multiplying.
    (a + b).toCanonical(),
    Decimal(result.scaled + 1, result.scale).toCanonical(),
  ];

  return GeneratedQuestion(
    conceptId: 'mult_decimals',
    prompt: '${a.toCanonical()} × ${b.toCanonical()} = ?',
    correctAnswer: correct,
    distractors: _decimalDistractors(result, candidates, rand),
    steps: _multDecimalSteps(
      problem: '${a.toCanonical()} × ${b.toCanonical()}',
      x: a.scaled,
      y: b.scaled,
      places: a.scale + b.scale,
      placesPrompt: 'Digits after the points, in both numbers together?',
      result: result,
    ),
    explanation: [
      'Ignore the points: ${a.scaled} × ${b.scaled} = ${a.scaled * b.scaled}.',
      'Digits after points: ${a.scale} + ${b.scale} = ${a.scale + b.scale}.',
      if (result.scale < a.scale + b.scale)
        'Point ${a.scale + b.scale} places from the right, then drop the '
            'ending zero${a.scale + b.scale - result.scale > 1 ? "s" : ""}: '
            '$correct.'
      else
        'Put the point ${a.scale + b.scale} places from the right: $correct.',
    ],
    answerFormat: AnswerFormat.decimal,
  );
}

// ─────────────────────────────────────────────────────────────────────────
// Thousandths notation / comparison (Grade 5)
// ─────────────────────────────────────────────────────────────────────────

/// "Write N thousandths as a decimal." → e.g. 7 → "0.007", 123 → "0.123".
GeneratedQuestion decimalToThousandthsRead(Random rand) {
  final n = rand.nextInt(999) + 1; // 1..999
  final answer = Decimal(n, 3);
  final correct = answer.toCanonical();

  final distractors = <String>[
    // Misconception: dropped one or two leading zeros (read as hundredths
    // or tenths instead).
    _shiftPoint(answer, -1).toCanonical(),
    _shiftPoint(answer, -2).toCanonical(),
    // Misconception: wrote N as a whole number.
    '$n',
  ];

  const asking = DiagramMark.asking;
  const worked = DiagramMark.worked;
  final tenths = n ~/ 100;
  final hundredths = n ~/ 10 % 10;
  final left = n % 10;
  final underHundred = n % 100;
  final unit = n == 1 ? 'thousandth' : 'thousandths';
  final whole = WorkLine('$n $unit');
  // Says what is left, so the next step's number is on the board.
  final tenthsFound = WorkLine(
    tenths == 0 ? 'tenths = 0' : 'tenths = $tenths, $underHundred left',
    mark: worked,
  );
  final hundredthsFound = WorkLine('hundredths = $hundredths', mark: worked);
  final steps = [
    WalkthroughStep(
      prompt: '100 thousandths = 1 tenth. Tenths in $n $unit?',
      answer: '$tenths',
      distractors: stepDistractors([
        hundredths,
        left,
        tenths + 1,
      ], answer: tenths),
      diagram: WorkBoardSpec(
        lines: [
          whole,
          const WorkLine('tenths = ?', mark: asking),
        ],
      ),
    ),
    WalkthroughStep(
      prompt: tenths == 0
          ? '10 thousandths = 1 hundredth. Hundredths in $n $unit?'
          : '10 thousandths = 1 hundredth. Hundredths in $underHundred '
                '${underHundred == 1 ? 'thousandth' : 'thousandths'}?',
      answer: '$hundredths',
      distractors: stepDistractors([
        tenths,
        left,
        hundredths + 1,
      ], answer: hundredths),
      diagram: WorkBoardSpec(
        lines: [
          whole,
          tenthsFound,
          const WorkLine('hundredths = ?', mark: asking),
        ],
      ),
    ),
    WalkthroughStep(
      prompt: 'How many thousandths are left over?',
      answer: '$left',
      distractors: stepDistractors([
        underHundred,
        hundredths,
        10 - left,
      ], answer: left),
      diagram: WorkBoardSpec(
        lines: [
          whole,
          tenthsFound,
          hundredthsFound,
          const WorkLine('thousandths = ?', mark: asking),
        ],
      ),
    ),
    WalkthroughStep(
      // 320 thousandths is 0.32: only the digits that are not end zeros.
      prompt: underHundred == 0
          ? 'Now write it: 0, point, tenths. Nothing else left.'
          : left == 0
          ? 'Now write it: 0, point, tenths, hundredths.'
          : 'Now write it: 0, point, then the three digits.',
      answer: correct,
      distractors: _stepDecimalSlips(answer, [
        _shiftPoint(answer, -1).toCanonical(),
        Decimal(left * 100 + hundredths * 10 + tenths, 3).toCanonical(),
        '$n',
        _shiftPoint(answer, -2).toCanonical(),
      ]),
      answerFormat: AnswerFormat.decimal,
      diagram: WorkBoardSpec(
        lines: [
          whole,
          WorkLine(
            'tenths $tenths, hundredths $hundredths',
            mark: worked,
          ),
          WorkLine('thousandths = $left', mark: worked),
          const WorkLine('decimal = ?', mark: asking),
        ],
      ),
    ),
  ];

  return GeneratedQuestion(
    conceptId: 'decimal_to_thousandths_read',
    prompt: 'Write $n thousandths as a decimal.',
    correctAnswer: correct,
    distractors: _decimalDistractors(answer, distractors, rand),
    steps: steps,
    explanation: [
      '"N thousandths" means N divided by 1000.',
      '$n ÷ 1000 = $correct.',
      'Three digits after the point — the thousandths place.',
    ],
    answerFormat: AnswerFormat.decimal,
  );
}

/// "Which is bigger: 0.345 or 0.4?" Variant of
/// [compareDecimalsHundredths] extended to thousandths precision. Same
/// "longer = bigger" misconception bait when scales differ.
GeneratedQuestion compareDecimalsThousandths(Random rand) {
  Decimal a;
  Decimal b;
  String? tieA;
  String? tieB;
  final roll = rand.nextDouble();
  if (roll < 0.2) {
    // Tie bait: same value in two surface forms (0.45 vs 0.450) so
    // "They are equal" is a live answer, not a dead choice. The Decimal
    // constructor canonicalises trailing zeros away, so the padded
    // string is built by hand.
    final hundredths = rand.nextInt(99) + 1; // 1..99
    a = Decimal(hundredths, 2);
    b = a;
    final short = a.toCanonical();
    final padded = '${short}0';
    if (rand.nextBool()) {
      tieA = short;
      tieB = padded;
    } else {
      tieA = padded;
      tieB = short;
    }
  } else if (roll < 0.5) {
    // Misconception bait: mismatched scales. Pick the shorter at
    // tenths or hundredths and the longer at thousandths.
    final shorterScale = rand.nextBool() ? 1 : 2;
    final shorter = shorterScale == 1
        ? Decimal(rand.nextInt(9) + 1, 1) // 0.1..0.9
        : Decimal(rand.nextInt(99) + 1, 2); // 0.01..0.99
    Decimal longer;
    do {
      longer = Decimal(rand.nextInt(999) + 1, 3); // 0.001..0.999
    } while (longer.scale != 3 || longer.compareTo(shorter) == 0);
    if (rand.nextBool()) {
      a = shorter;
      b = longer;
    } else {
      a = longer;
      b = shorter;
    }
  } else {
    // General: two random thousandths.
    do {
      a = Decimal(rand.nextInt(999) + 1, 3);
      b = Decimal(rand.nextInt(999) + 1, 3);
    } while (a.compareTo(b) == 0);
  }

  final aStr = tieA ?? a.toCanonical();
  final bStr = tieB ?? b.toCanonical();
  final isTie = a.compareTo(b) == 0;
  final correct = isTie ? 'They are equal' : (a.compareTo(b) > 0 ? aStr : bStr);
  final wrong = a.compareTo(b) > 0 ? bStr : aStr;

  final choices = isTie
      ? <String>[aStr, bStr]
      : <String>[wrong, 'They are equal'];

  return GeneratedQuestion(
    conceptId: 'compare_decimals_thousandths',
    prompt: 'Which is bigger: $aStr or $bStr?',
    correctAnswer: correct,
    distractors: choices,
    steps: _compareDecimalSteps(
      aStr: aStr,
      bStr: bStr,
      correct: correct,
      choices: choices,
    ),
    explanation: [
      'Pad both with zeros to the same length, then compare digit by digit.',
      if (isTie)
        '$aStr and $bStr are the same amount.'
      else
        '$correct is bigger.',
      'Tip: extra digits do not mean bigger — 0.4 beats 0.345.',
    ],
    // The answer is one of the two decimals already on screen (or "They
    // are equal") — only works as multiple choice.
    answerFormat: AnswerFormat.string,
    multipleChoiceOnly: true,
  );
}

// ─────────────────────────────────────────────────────────────────────────
// Rounding decimals (Grade 5)
// ─────────────────────────────────────────────────────────────────────────

/// "Round 0.567 to the nearest tenth." → "0.6". Place ∈ {whole, tenths,
/// hundredths}. Uses round-half-away-from-zero (standard kid convention).
GeneratedQuestion roundDecimals(Random rand) {
  // Generate a decimal at thousandths precision in [0.001, 9.999].
  Decimal value;
  do {
    value = Decimal(rand.nextInt(9999) + 1, 3);
  } while (value.scale < 3); // ensure a thousandths digit actually exists

  // Pick the place to round to (smaller than the value's own scale so the
  // rounding is non-trivial).
  final placeOptions = <_RoundPlace>[
    const _RoundPlace(0, 'whole number'),
    const _RoundPlace(1, 'tenth'),
    const _RoundPlace(2, 'hundredth'),
  ];
  final place = placeOptions[rand.nextInt(placeOptions.length)];

  final rounded = _roundHalfAwayFromZero(value, place.scale);
  final correct = rounded.toCanonical();

  // Misconception: rounded in the wrong direction (truncate vs round up).
  final truncated = _truncate(value, place.scale);
  final flipped = truncated.compareTo(rounded) == 0
      // truncate == round → bump by one in the smallest place
      ? Decimal(rounded.scaled + 1, rounded.scale)
      : truncated;

  final distractors = _decimalDistractors(
    rounded,
    <String>[
      flipped.toCanonical(),
      // Misconception: rounded to the wrong place (off by one).
      _roundHalfAwayFromZero(
        value,
        (place.scale - 1).clamp(0, 3),
      ).toCanonical(),
      // Truncated form.
      truncated.toCanonical(),
    ],
    rand,
  );

  return GeneratedQuestion(
    conceptId: 'round_decimals',
    prompt: 'Round ${value.toCanonical()} to the nearest ${place.name}.',
    correctAnswer: correct,
    distractors: distractors,
    explanation: [
      'Look at the digit one place to the right of the ${place.name}.',
      'If that digit is 5 or more, round up; otherwise round down.',
      '${value.toCanonical()} → $correct.',
    ],
    answerFormat: AnswerFormat.decimal,
    steps: roundDecimalSteps(
      value,
      scale: place.scale,
      placeName: place.name,
      correct: correct,
      distractors: distractors,
    ),
  );
}

class _RoundPlace {
  const _RoundPlace(this.scale, this.name);
  final int scale;
  final String name;
}

/// Find the digit being rounded, look one to the right, decide, write it.
/// [value] must have more than [scale] digits after the point (at most 3
/// are kept).
List<WalkthroughStep> roundDecimalSteps(
  Decimal value, {
  required int scale,
  required String placeName,
  required String correct,
  required List<String> distractors,
}) {
  final text = value.toCanonical();
  final digit = (value.scaled ~/ _intPow10(value.scale - scale)) % 10;
  final next = (value.scaled ~/ _intPow10(value.scale - scale - 1)) % 10;
  final column = const ['ones', 'tenths', 'hundredths', 'thousandths'][scale];
  final up = next >= 5;
  final stays = 'No, the $digit stays';
  final goesUp = digit == 9
      ? 'Yes, the 9 goes up to 10'
      : 'Yes, the $digit goes up by 1';
  const asking = DiagramMark.asking;
  const worked = DiagramMark.worked;
  final digitLine = WorkLine('$column digit: $digit', mark: worked);
  final nextLine = WorkLine('next digit: $next', mark: worked);
  return [
    WalkthroughStep(
      prompt: 'Which digit is in the $column place?',
      answer: '$digit',
      entry: StepEntry.keypad,
      diagram: WorkBoardSpec(
        lines: [
          WorkLine(text),
          WorkLine('$column digit = ?', mark: asking),
        ],
      ),
    ),
    WalkthroughStep(
      prompt: 'Which digit is one place to the right of the $column?',
      answer: '$next',
      entry: StepEntry.keypad,
      diagram: WorkBoardSpec(
        lines: [
          WorkLine(text),
          digitLine,
          const WorkLine('next digit = ?', mark: asking),
        ],
      ),
    ),
    WalkthroughStep(
      prompt: 'Is the next digit 5 or more, so we round up?',
      answer: up ? goesUp : stays,
      distractors: [if (up) stays else goesUp],
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: WorkBoardSpec(
        lines: [
          WorkLine(text),
          digitLine,
          nextLine,
          const WorkLine('round up?', mark: asking),
        ],
      ),
    ),
    WalkthroughStep(
      prompt: 'So what is $text to the nearest $placeName?',
      answer: correct,
      distractors: distractors,
      answerFormat: AnswerFormat.decimal,
      diagram: WorkBoardSpec(
        // The number moves into the asking line: five lines shrink to
        // tiny print above a keypad.
        lines: [
          digitLine,
          nextLine,
          WorkLine(up ? 'round up' : 'round down', mark: worked),
          WorkLine('$text ≈ ?', mark: asking),
        ],
      ),
    ),
  ];
}

/// Rounds [v] to [targetScale] digits after the point using half-away-
/// from-zero.
Decimal _roundHalfAwayFromZero(Decimal v, int targetScale) {
  if (v.scale <= targetScale) return v;
  final factor = _intPow10(v.scale - targetScale);
  final scaled = v.scaled;
  // Half-away: divide and add 0.5 with the sign.
  final half = scaled >= 0 ? factor ~/ 2 : -(factor ~/ 2);
  final out = (scaled + half) ~/ factor;
  return Decimal(out, targetScale);
}

/// Truncates [v] toward zero to [targetScale] digits after the point.
Decimal _truncate(Decimal v, int targetScale) {
  if (v.scale <= targetScale) return v;
  final factor = _intPow10(v.scale - targetScale);
  return Decimal(v.scaled ~/ factor, targetScale);
}

int _intPow10(int n) {
  var x = 1;
  for (var i = 0; i < n; i++) {
    x *= 10;
  }
  return x;
}

// ─────────────────────────────────────────────────────────────────────────
// Division (Grades 5–6)
// ─────────────────────────────────────────────────────────────────────────

/// `div_decimal_by_whole`: "0.6 ÷ 3 = ?" → "0.2". Generated as
/// `quotient × divisor = dividend` so the result is always an exact
/// terminating decimal at the same scale as the quotient.
GeneratedQuestion divDecimalByWhole(Random rand) {
  Decimal quotient;
  do {
    final scale = rand.nextBool() ? 1 : 2;
    quotient = scale == 1
        ? Decimal(rand.nextInt(99) + 1, 1) // 0.1..9.9
        : Decimal(rand.nextInt(990) + 1, 2); // 0.01..9.90
  } while (quotient.scale == 0); // require a real fractional part
  final divisor = rand.nextInt(8) + 2; // 2..9
  final dividend = quotient * Decimal(divisor, 0);
  final correct = quotient.toCanonical();
  // The dividend counted in the answer's place (tenths or hundredths). Not
  // `dividend.scaled`: 0.25 × 4 is stored as plain 1.
  final units = quotient.scaled * divisor;
  final unit = _placeWord(quotient.scale);

  return GeneratedQuestion(
    conceptId: 'div_decimal_by_whole',
    prompt: '${dividend.toCanonical()} ÷ $divisor = ?',
    correctAnswer: correct,
    distractors: _decimalDistractors(
      quotient,
      <String>[
        // Misconception: wrong decimal-point shift.
        _shiftPoint(quotient, 1).toCanonical(),
        _shiftPoint(quotient, -1).toCanonical(),
        // Misconception: divided ignoring the point.
        '${dividend.scaled ~/ divisor}',
      ],
      rand,
    ),
    explanation: [
      '${dividend.toCanonical()} ÷ $divisor',
      if (dividend.scale == quotient.scale) ...[
        'Divide as if no point: $units ÷ $divisor.',
        '= ${quotient.scaled}. Put point in same spot → $correct.',
      ] else ...[
        'Think of ${dividend.toCanonical()} as $units $unit.',
        '$units ÷ $divisor = ${quotient.scaled} $unit → $correct.',
      ],
    ],
    answerFormat: AnswerFormat.decimal,
    steps: _divDecimalByWholeSteps(dividend, divisor, quotient),
  );
}

/// `tenths` or `hundredths`, for a decimal of [scale] 1 or 2.
String _placeWord(int scale) => scale == 1 ? 'tenths' : 'hundredths';

/// `tenths` → `tenth`, for a count of exactly one.
String _singular(String unit) => unit.substring(0, unit.length - 1);

/// Count the dividend in tenths or hundredths, share them, write it back.
List<WalkthroughStep> _divDecimalByWholeSteps(
  Decimal dividend,
  int divisor,
  Decimal quotient,
) {
  final total = dividend.toCanonical();
  final each = quotient.scaled;
  final units = each * divisor;
  final unit = _placeWord(quotient.scale);
  final eachUnit = each == 1 ? _singular(unit) : unit;
  const asking = DiagramMark.asking;
  const worked = DiagramMark.worked;
  final problem = WorkLine('$total ÷ $divisor');
  final counted = WorkLine('$total = $units $unit', mark: worked);
  return [
    WalkthroughStep(
      prompt: 'How many $unit is $total?',
      answer: '$units',
      distractors: stepDistractors([
        units * 10,
        units ~/ 10,
        units + 10,
      ], answer: units),
      diagram: WorkBoardSpec(
        lines: [
          problem,
          WorkLine('$total = ? $unit', mark: asking),
        ],
      ),
    ),
    WalkthroughStep(
      prompt: 'Share them into $divisor equal groups. How many $unit in each?',
      answer: '$each',
      distractors: stepDistractors([
        each + 1,
        each - 1,
        each + 10,
      ], answer: each),
      diagram: WorkBoardSpec(
        lines: [
          problem,
          counted,
          WorkLine('$units ÷ $divisor = ?', mark: asking),
        ],
      ),
      practices: units >= 1000 ? 'div_4digit_by_1digit' : null,
    ),
    WalkthroughStep(
      prompt: 'Each group gets $each $eachUnit. Write that as a decimal.',
      answer: quotient.toCanonical(),
      distractors: [
        _shiftPoint(quotient, 1).toCanonical(),
        _shiftPoint(quotient, -1).toCanonical(),
        _shiftPoint(quotient, -2).toCanonical(),
      ].where((d) => d != quotient.toCanonical()).toList(),
      answerFormat: AnswerFormat.decimal,
      diagram: WorkBoardSpec(
        lines: [
          problem,
          counted,
          WorkLine('$units ÷ $divisor = $each', mark: worked),
          WorkLine('$each $eachUnit = ?', mark: asking),
        ],
      ),
    ),
  ];
}

/// `div_by_decimal`: "6 ÷ 0.3 = ?" → "20". Quotient is always a whole
/// number to keep results kid-friendly; divisor is a decimal at tenths
/// or hundredths precision with a non-zero fractional part.
GeneratedQuestion divByDecimal(Random rand) {
  Decimal divisor;
  do {
    final scale = rand.nextBool() ? 1 : 2;
    divisor = scale == 1
        ? Decimal(rand.nextInt(9) + 1, 1) // 0.1..0.9
        : Decimal(rand.nextInt(99) + 1, 2); // 0.01..0.99
  } while (divisor.scale == 0);
  final quotient = rand.nextInt(19) + 2; // 2..20
  final dividend = divisor * Decimal(quotient, 0);
  final correct = '$quotient';
  // Both numbers after the shift. Not `dividend.scaled`: 0.5 × 4 is stored
  // as plain 2, which shifts to 20.
  final shifted = divisor.scaled * quotient;

  return GeneratedQuestion(
    conceptId: 'div_by_decimal',
    prompt: '${dividend.toCanonical()} ÷ ${divisor.toCanonical()} = ?',
    correctAnswer: correct,
    distractors: _wholeDistractors(
      quotient,
      <String>[
        // Misconception: forgot to shift; divided the raw integer parts.
        '${dividend.scaled ~/ divisor.scaled}',
        // Wrong shift direction (×10 / ÷10 of the answer).
        '${quotient * 10}',
        '${quotient > 10 ? quotient ~/ 10 : quotient + 10}',
      ],
      rand,
    ),
    explanation: [
      '${dividend.toCanonical()} ÷ ${divisor.toCanonical()}',
      'Shift the point in both by ${divisor.scale} so the divisor is whole.',
      'Then divide: $shifted ÷ ${divisor.scaled} = $correct.',
    ],
    // answerFormat: integer (default) — answer is always a whole number.
    steps: _divByDecimalSteps(dividend, divisor, quotient),
  );
}

/// Make the divisor whole, do the same to the dividend, then divide.
List<WalkthroughStep> _divByDecimalSteps(
  Decimal dividend,
  Decimal divisor,
  int quotient,
) {
  final a = dividend.toCanonical();
  final b = divisor.toCanonical();
  final factor = _intPow10(divisor.scale);
  final whole = divisor.scaled;
  final shifted = whole * quotient;
  const asking = DiagramMark.asking;
  const worked = DiagramMark.worked;
  final problem = WorkLine('$a ÷ $b');
  final wholeLine = WorkLine('$b × $factor = $whole', mark: worked);
  return [
    WalkthroughStep(
      prompt:
          'Times 10, 100 or 1000: which is the smallest that makes $b whole?',
      answer: '$factor',
      distractors: ['1', if (factor == 10) '100' else '10', '1000'],
      diagram: WorkBoardSpec(
        lines: [
          problem,
          WorkLine('$b × ? = a whole number', mark: asking),
        ],
      ),
    ),
    WalkthroughStep(
      prompt: 'Do the same to $a. What do you get?',
      answer: '$shifted',
      distractors: stepDistractors([
        shifted * 10,
        shifted ~/ 10,
        dividend.scaled,
      ], answer: shifted),
      diagram: WorkBoardSpec(
        lines: [
          problem,
          wholeLine,
          WorkLine('$a × $factor = ?', mark: asking),
        ],
      ),
    ),
    WalkthroughStep(
      prompt: 'The new division has the same answer. What is it?',
      answer: '$quotient',
      distractors: stepDistractors([
        quotient * 10,
        quotient + 1,
        quotient - 1,
      ], answer: quotient),
      diagram: WorkBoardSpec(
        lines: [
          problem,
          wholeLine,
          WorkLine('$a × $factor = $shifted', mark: worked),
          WorkLine('$shifted ÷ $whole = ?', mark: asking),
        ],
      ),
    ),
  ];
}

// ─────────────────────────────────────────────────────────────────────────
// Conversions (Grades 5–6)
// ─────────────────────────────────────────────────────────────────────────

/// `decimal_to_fraction`: "Write 0.25 as a fraction in lowest terms."
/// → "1/4". Picks decimals at hundredths so the un-reduced fraction is
/// N/100; answer is the reduced form. `AnswerShape.exactString` because
/// the lesson IS "in lowest terms".
GeneratedQuestion decimalToFraction(Random rand) {
  // Pick a hundredth in [0.01, 0.99] that actually reduces (so the
  // lesson exercises simplification rather than producing trivial N/100
  // half the time).
  Decimal value;
  Fraction reduced;
  do {
    value = Decimal(rand.nextInt(99) + 1, 2);
    final n = value.scaled;
    final d = _intPow10(value.scale);
    reduced = Fraction(n, d).reduce();
  } while (reduced.denominator == 100); // require non-trivial reduction
  final correct = reduced.toCanonical();

  // Misconception distractors:
  //  - the un-reduced N/100 form.
  //  - flipped numerator/denominator.
  //  - half-reduced (divide by 2 only).
  final unReduced = '${value.scaled}/${_intPow10(value.scale)}';
  final flipped = '${reduced.denominator}/${reduced.numerator}';
  final candidates = <String>[unReduced, flipped];

  final out = <String>[];
  final seen = <String>{correct};
  for (final c in candidates) {
    if (out.length >= 3) break;
    if (seen.contains(c)) continue;
    final f = Fraction.tryParse(c);
    if (f != null && f.equalsByValue(reduced)) continue;
    seen.add(c);
    out.add(c);
  }
  // Fallback: small perturbations on numerator.
  for (var i = 1; out.length < 3 && i < 10; i++) {
    final cand = '${reduced.numerator + i}/${reduced.denominator}';
    if (seen.add(cand)) out.add(cand);
  }

  return GeneratedQuestion(
    conceptId: 'decimal_to_fraction',
    prompt: 'Write ${value.toCanonical()} as a fraction in lowest terms.',
    correctAnswer: correct,
    distractors: out.take(3).toList(),
    explanation: [
      '${value.toCanonical()} = ${value.scaled}/${_intPow10(value.scale)}.',
      'Reduce by the GCF → $correct.',
    ],
    answerFormat: AnswerFormat.fraction,
    answerShape: AnswerShape.exactString,
    steps: _decimalToFractionSteps(value, reduced),
  );
}

/// Name the place, find the shared number, then write top and bottom in the
/// two boxes. A decimal already in lowest terms (0.3) skips the sharing.
List<WalkthroughStep> _decimalToFractionSteps(
  Decimal value,
  Fraction reduced,
) {
  final text = value.toCanonical();
  final top = value.scaled;
  final bottom = _intPow10(value.scale);
  final shared = bottom ~/ reduced.denominator;
  final one = top == 1;
  final unit = one
      ? _singular(_placeWord(value.scale))
      : _placeWord(value.scale);
  const asking = DiagramMark.asking;
  const worked = DiagramMark.worked;
  final problem = WorkLine(text);
  final raw = WorkLine('$text = $top/$bottom', mark: worked);
  final box = WorkBoardSpec(
    lines: [
      problem,
      raw,
      if (shared > 1) WorkLine('top and bottom ÷ $shared', mark: worked),
      WorkLine(
        shared > 1 ? '$top/$bottom = ?' : 'lowest terms = ?',
        mark: asking,
      ),
    ],
  );
  return [
    WalkthroughStep(
      prompt: 'Read $text out loud. It is $top what?',
      answer: unit,
      distractors: [
        for (final other in [
          if (value.scale == 1) 'hundredths' else 'tenths',
          'thousandths',
        ])
          one ? _singular(other) : other,
      ],
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: WorkBoardSpec(
        lines: [
          problem,
          WorkLine('$text = $top ?', mark: asking),
        ],
      ),
    ),
    if (shared > 1)
      WalkthroughStep(
        prompt:
            'What is the biggest number that divides both $top and $bottom?',
        answer: '$shared',
        distractors: stepDistractors([
          if (shared > 2) 2,
          if (shared != 5) 5 else 10,
          top,
        ], answer: shared),
        diagram: WorkBoardSpec(
          lines: [
            problem,
            raw,
            const WorkLine('top and bottom ÷ ?', mark: asking),
          ],
        ),
      ),
    WalkthroughStep(
      prompt: shared > 1
          ? 'Divide the top, $top, by $shared. What goes on top?'
          : '$top and $bottom share nothing but 1. What goes on top?',
      answer: '${reduced.numerator}',
      entry: StepEntry.inPlace,
      slot: FractionSlot.numerator,
      diagram: box,
    ),
    WalkthroughStep(
      prompt: shared > 1
          ? 'Now divide the bottom, $bottom, by $shared. What goes there?'
          : 'And what goes on the bottom?',
      answer: '${reduced.denominator}',
      entry: StepEntry.inPlace,
      slot: FractionSlot.denominator,
      diagram: box,
    ),
  ];
}

// ─────────────────────────────────────────────────────────────────────────
// repeating_decimal_recognize (Grade 8)
// ─────────────────────────────────────────────────────────────────────────

const _terminatingRule =
    'A fraction terminates exactly when its reduced bottom has only 2s '
    'and 5s as factors.';

String _pointPlacesLine(int scale) =>
    'Then put the point $scale ${scale == 1 ? "place" : "places"} '
    'from the right.';

/// Prime-factorisation line for the terminating/repeating rule, e.g.
/// "8 = 2 × 2 × 2 — only 2s and 5s" or "6 = 2 × 3 — the 3 makes it
/// repeat".
String _factorLine(int denominator) {
  final factors = <int>[];
  var n = denominator;
  for (final p in const [2, 3, 5, 7, 11, 13]) {
    while (n % p == 0) {
      factors.add(p);
      n ~/= p;
    }
  }
  if (n > 1) factors.add(n);
  final bad = factors.where((f) => f != 2 && f != 5).toList();
  final product = factors.join(' × ');
  if (bad.isEmpty) {
    return '$denominator = $product — only 2s and 5s.';
  }
  return '$denominator = $product — the ${bad.first} makes it repeat.';
}

/// "Does N/M produce a terminating or repeating decimal?" → MC.
/// Fraction with only-2-and-5 denominator → terminating; otherwise
/// repeating. Picks numerators and denominators from a curated mix.
GeneratedQuestion repeatingDecimalRecognize(Random rand) {
  // 50/50 between terminating and repeating.
  final isTerminating = rand.nextBool();
  const terminating = [2, 4, 5, 8, 10, 20, 25, 50];
  const repeating = [3, 6, 7, 9, 11, 12, 13];
  final denominators = isTerminating ? terminating : repeating;
  final denominator = denominators[rand.nextInt(denominators.length)];
  // Pick a proper numerator that doesn't reduce to a different category.
  int numerator;
  do {
    numerator = rand.nextInt(denominator - 1) + 1;
  } while (Fraction(numerator, denominator).reduce().denominator !=
      denominator);
  final correct = isTerminating ? 'terminating' : 'repeating';
  // Binary question, binary choices. 'neither' and 'both' are
  // impossible for any fraction and read as filler.
  final distractors = <String>[
    if (isTerminating) 'repeating' else 'terminating',
  ];

  return GeneratedQuestion(
    conceptId: 'repeating_decimal_recognize',
    prompt:
        'Does $numerator/$denominator produce a terminating or repeating '
        'decimal?',
    correctAnswer: correct,
    distractors: distractors,
    explanation: [
      _terminatingRule,
      _factorLine(denominator),
      'So $numerator/$denominator is $correct.',
    ],
    answerFormat: AnswerFormat.string,
    steps: _terminatingSteps(
      '$numerator/$denominator',
      denominator,
      correct,
      distractors,
    ),
  );
}

/// The bottom split into primes, then the verdict from which primes they
/// are. The fraction is already in lowest terms.
List<WalkthroughStep> _terminatingSteps(
  String fraction,
  int denominator,
  String correct,
  List<String> distractors,
) {
  final primes = <int>[];
  var rest = denominator;
  for (var p = 2; rest > 1; p++) {
    while (rest % p == 0) {
      primes.add(p);
      rest ~/= p;
    }
  }
  final last = primes.last;
  final known = primes.take(primes.length - 1).join(' × ');
  final isPrime = primes.length == 1;
  final given = WorkLine(fraction);
  return [
    if (isPrime)
      WalkthroughStep(
        prompt: 'Can the bottom be split into smaller factors?',
        answer: 'no, it is prime',
        distractors: [
          for (final p in [2, 5, 3])
            if (p != denominator) 'yes, into ${p}s',
        ].take(2).toList(),
        entry: StepEntry.choices,
        answerFormat: AnswerFormat.string,
        diagram: WorkBoardSpec(
          lines: [
            given,
            WorkLine('$denominator = ? × ?', mark: DiagramMark.asking),
          ],
        ),
      )
    else
      WalkthroughStep(
        prompt: 'Split the bottom into primes. Which one is missing?',
        answer: '$last',
        distractors: stepDistractors([
          denominator ~/ primes.first,
          denominator - last,
          last + 1,
        ], answer: last),
        diagram: WorkBoardSpec(
          lines: [
            given,
            WorkLine('$denominator = $known × ?', mark: DiagramMark.asking),
          ],
        ),
      ),
    WalkthroughStep(
      prompt:
          'Only 2s and 5s: terminating. Any other prime: repeating. '
          'Which is it?',
      answer: correct,
      distractors: distractors,
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: WorkBoardSpec(
        lines: [
          WorkLine(fraction, mark: DiagramMark.asking),
          WorkLine(
            isPrime
                ? '$denominator is prime'
                : '$denominator = ${primes.join(' × ')}',
            mark: DiagramMark.worked,
          ),
        ],
      ),
    ),
  ];
}

// ─────────────────────────────────────────────────────────────────────────
// repeating_decimal_to_fraction (Grade 8)
// ─────────────────────────────────────────────────────────────────────────

/// "Write 0.3̄ as a fraction" → "1/3". Curated short-period cases only:
/// 0.3̄ = 1/3, 0.6̄ = 2/3, 0.1̄ = 1/9, 0.2̄ = 2/9, 0.4̄ = 4/9, 0.5̄ = 5/9,
/// 0.7̄ = 7/9, 0.8̄ = 8/9. Notation uses "..." for the repeat indicator
/// (e.g. "0.333...") to keep the prompt keyboard-friendly.
GeneratedQuestion repeatingDecimalToFraction(Random rand) {
  const cases = <(String, int, int)>[
    ('0.333...', 1, 3),
    ('0.666...', 2, 3),
    ('0.111...', 1, 9),
    ('0.222...', 2, 9),
    ('0.444...', 4, 9),
    ('0.555...', 5, 9),
    ('0.777...', 7, 9),
    ('0.888...', 8, 9),
  ];
  final pick = cases[rand.nextInt(cases.length)];
  final correct = '${pick.$2}/${pick.$3}';
  final distractors = <String>{
    // Misconception: gave the leading-digit-over-10 form.
    '${pick.$2}/10',
    // Misconception: gave a similar wrong fraction.
    '${pick.$2}/100',
    '${pick.$2 + 1}/${pick.$3}',
    '${pick.$2}/${pick.$3 + 1}',
  }.where((s) => s != correct).take(3).toList();

  return GeneratedQuestion(
    conceptId: 'repeating_decimal_to_fraction',
    prompt: 'Write ${pick.$1} as a fraction in lowest terms.',
    correctAnswer: correct,
    distractors: distractors,
    explanation: [
      'Put the repeating digit over 9, then reduce.',
      // Skip the "= x/9" hop when x/9 already IS the reduced answer —
      // "5/9 = 5/9" read as a degenerate no-op.
      if ('${pick.$1[2]}/9' == correct)
        '${pick.$1} = $correct.'
      else
        '${pick.$1} = ${pick.$1[2]}/9 = $correct.',
    ],
    answerFormat: AnswerFormat.fraction,
    answerShape: AnswerShape.exactString,
    steps: _repeatingToFractionSteps(pick.$1, pick.$2, pick.$3),
  );
}

/// The 10x − x method: the repeating tails cancel and leave 9x. Thirds come
/// out as 3/9 or 6/9 first, so they get two more steps to simplify.
List<WalkthroughStep> _repeatingToFractionSteps(
  String text,
  int numerator,
  int denominator,
) {
  final digit = numerator * (9 ~/ denominator);
  final tenTimes = '$digit.$digit$digit$digit...';
  final reducible = denominator != 9;
  final shared = 9 ~/ denominator;
  const asking = DiagramMark.asking;
  const worked = DiagramMark.worked;
  final x = WorkLine('x = $text');
  final ten = WorkLine('10x = $tenTimes', mark: worked);
  final nine = WorkLine('9x = $digit', mark: worked);
  final simplify = WorkBoardSpec(
    lines: [
      x,
      nine,
      WorkLine('x = $digit/9', mark: worked),
      WorkLine('$digit/9 = ?', mark: asking),
    ],
  );
  return [
    WalkthroughStep(
      prompt: 'Call the number x. What is 10 times x?',
      answer: tenTimes,
      distractors: [
        '0.0$digit$digit$digit...',
        '$digit$digit.$digit$digit$digit...',
        '10.$digit$digit$digit...',
      ],
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: WorkBoardSpec(
        lines: [
          x,
          const WorkLine('10x = ?', mark: asking),
        ],
      ),
    ),
    WalkthroughStep(
      prompt: '10x take away x is 9x. What is $tenTimes take away $text?',
      answer: '$digit',
      distractors: stepDistractors([
        digit * 10,
        9,
        digit + 1,
      ], answer: digit),
      diagram: WorkBoardSpec(
        lines: [
          x,
          ten,
          const WorkLine('9x = ?', mark: asking),
        ],
      ),
    ),
    WalkthroughStep(
      prompt: '9 of x make $digit. So what fraction is x?',
      answer: '$digit/9',
      distractors: ['9/$digit', '$digit/10', '$digit/100'],
      answerFormat: AnswerFormat.fraction,
      diagram: WorkBoardSpec(
        lines: [
          x,
          ten,
          nine,
          const WorkLine('x = ?', mark: asking),
        ],
      ),
    ),
    if (reducible) ...[
      WalkthroughStep(
        prompt: '$digit and 9 both divide by $shared. What goes on top?',
        answer: '$numerator',
        entry: StepEntry.inPlace,
        slot: FractionSlot.numerator,
        diagram: simplify,
      ),
      WalkthroughStep(
        prompt: 'Now the bottom: 9 ÷ $shared. What goes there?',
        answer: '$denominator',
        entry: StepEntry.inPlace,
        slot: FractionSlot.denominator,
        diagram: simplify,
      ),
    ],
  ];
}

// ─────────────────────────────────────────────────────────────────────────
// rational_to_decimal_terminating (Grade 7)
// ─────────────────────────────────────────────────────────────────────────

/// Same shape as [fractionToDecimal] (write a/b as a terminating
/// decimal), retagged with the Grade-7 concept ID so proficiency tracks
/// independently.
GeneratedQuestion rationalToDecimalTerminating(Random rand) {
  final inner = fractionToDecimal(rand);
  return GeneratedQuestion(
    conceptId: 'rational_to_decimal_terminating',
    prompt: inner.prompt,
    correctAnswer: inner.correctAnswer,
    distractors: inner.distractors,
    explanation: inner.explanation,
    answerFormat: inner.answerFormat,
    answerShape: inner.answerShape,
    steps: inner.steps,
  );
}

// ─────────────────────────────────────────────────────────────────────────
// rational_to_decimal_repeating (Grade 8)
// ─────────────────────────────────────────────────────────────────────────

/// "Write 1/3 as a decimal" → "0.333...". Curated short-period
/// fractions only, paired up with the same "..." notation used in
/// [repeatingDecimalToFraction] so the kid sees consistent symbols.
GeneratedQuestion rationalToDecimalRepeating(Random rand) {
  // Mirror image of repeating_decimal_to_fraction's curated cases.
  const cases = <(String, String)>[
    ('1/3', '0.333...'),
    ('2/3', '0.666...'),
    ('1/9', '0.111...'),
    ('2/9', '0.222...'),
    ('4/9', '0.444...'),
    ('5/9', '0.555...'),
    ('7/9', '0.777...'),
    ('8/9', '0.888...'),
  ];
  final pick = cases[rand.nextInt(cases.length)];
  final correct = pick.$2;
  final distractors = <String>{
    // Misconception: pretended it terminates at one place.
    '0.${correct.substring(2, 3)}',
    // Misconception: gave the fraction unchanged.
    pick.$1,
    // Misconception: gave a different short-period decimal.
    cases[(rand.nextInt(cases.length - 1) + 1) % cases.length].$2,
  }.where((s) => s != correct).take(3).toList();
  while (distractors.length < 3) {
    distractors.add('${distractors.length}.0');
  }

  return GeneratedQuestion(
    conceptId: 'rational_to_decimal_repeating',
    prompt: 'Write ${pick.$1} as a decimal.',
    correctAnswer: correct,
    distractors: distractors,
    explanation: [
      '${pick.$1} = $correct (the digit repeats forever).',
    ],
    answerFormat: AnswerFormat.string,
    steps: _fractionToRepeatingSteps(pick.$1, correct),
  );
}

/// Long division until the remainder comes back: the same digit forever.
List<WalkthroughStep> _fractionToRepeatingSteps(
  String fraction,
  String correct,
) {
  final parts = fraction.split('/');
  final top = int.parse(parts[0]);
  final bottom = int.parse(parts[1]);
  final tenths = top * 10;
  final digit = tenths ~/ bottom;
  final left = tenths % bottom;
  const asking = DiagramMark.asking;
  const worked = DiagramMark.worked;
  final problem = WorkLine('$fraction = $top ÷ $bottom');
  final counted = WorkLine('$top = $tenths tenths');
  final first = WorkLine('first digit: 0.$digit', mark: worked);
  final again = '$digit again, forever';
  return [
    WalkthroughStep(
      prompt:
          'Share $tenths tenths into $bottom equal groups. How many whole '
          'tenths in each?',
      answer: '$digit',
      distractors: stepDistractors([
        digit + 1,
        digit - 1,
        top,
      ], answer: digit),
      entry: StepEntry.choices,
      diagram: WorkBoardSpec(
        lines: [
          problem,
          counted,
          WorkLine('$tenths ÷ $bottom = ?', mark: asking),
        ],
      ),
    ),
    WalkthroughStep(
      prompt: 'How many tenths are left over?',
      answer: '$left',
      distractors: stepDistractors([0, bottom - left, digit], answer: left),
      entry: StepEntry.choices,
      diagram: WorkBoardSpec(
        lines: [
          problem,
          counted,
          first,
          WorkLine('$tenths − $digit × $bottom = ?', mark: asking),
        ],
      ),
    ),
    WalkthroughStep(
      prompt: '$left is left, just what we started with. What comes next?',
      answer: again,
      distractors: const ['0, so it stops', 'a bigger digit each time'],
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: WorkBoardSpec(
        lines: [
          problem,
          first,
          WorkLine('left over: $left', mark: worked),
          const WorkLine('next digits = ?', mark: asking),
        ],
      ),
    ),
    WalkthroughStep(
      prompt: 'So what is $fraction as a decimal?',
      answer: correct,
      distractors: ['0.$digit', '$top.$bottom', '0.0$digit$digit$digit...'],
      answerFormat: AnswerFormat.string,
      diagram: WorkBoardSpec(
        lines: [
          problem,
          first,
          WorkLine('then $again', mark: worked),
          WorkLine('$fraction = ?', mark: asking),
        ],
      ),
    ),
  ];
}

// ─────────────────────────────────────────────────────────────────────────
// Composite (Grade 6)
// ─────────────────────────────────────────────────────────────────────────

/// `decimals_fluent_4ops`: mixed +/−/×/÷ practice for kids who already
/// have each operation separately. Picks one of the four underlying
/// generators uniformly and returns its question, retagged with the
/// composite concept ID so proficiency tracks the mixed-practice skill.
GeneratedQuestion decimalsFluent4ops(Random rand) {
  final pick = rand.nextInt(4);
  final inner = switch (pick) {
    0 => addDecimals(rand),
    1 => subDecimals(rand),
    2 => multDecimals(rand),
    _ => divByDecimal(rand),
  };
  return GeneratedQuestion(
    conceptId: 'decimals_fluent_4ops',
    prompt: inner.prompt,
    correctAnswer: inner.correctAnswer,
    distractors: inner.distractors,
    explanation: inner.explanation,
    answerFormat: inner.answerFormat,
    answerShape: inner.answerShape,
    diagram: inner.diagram,
    steps: inner.steps,
  );
}

/// `fraction_to_decimal`: "Write 3/4 as a decimal." → "0.75". Only
/// fractions with terminating decimal expansions (denominators whose
/// prime factors are 2 and 5 only) are generated.
GeneratedQuestion fractionToDecimal(Random rand) {
  // Curated list of denominators whose decimal expansion terminates and
  // stays within ≤ 4 decimal places: 2, 4, 5, 8, 10, 20, 25, 50.
  const terminatingDenominators = [2, 4, 5, 8, 10, 20, 25, 50];
  final denominator =
      terminatingDenominators[rand.nextInt(terminatingDenominators.length)];
  // Pick a proper numerator (so the decimal stays < 1) and re-roll if
  // the fraction reduces to a whole number (e.g. 4/4) or to a simpler
  // form already covered by an easier denominator.
  int numerator;
  do {
    numerator = rand.nextInt(denominator - 1) + 1; // 1..denom-1
  } while (Fraction(numerator, denominator).reduce().denominator == 1);

  // Compute decimal expansion exactly via scaled integers. Multiply
  // numerator by 10^4 (max needed for these denominators), divide by
  // denominator, build a Decimal at that scale — Decimal's canonical
  // form will strip the trailing zeros.
  const workingScale = 4;
  final scaled = (numerator * _intPow10(workingScale)) ~/ denominator;
  final answer = Decimal(scaled, workingScale);
  final correct = answer.toCanonical();

  // Misconception distractors:
  //  - concatenated form: "0.N/D" combined → "0.numdenom" (the classic
  //    "3/4 = 0.34" mistake). Use the digits concatenated.
  //  - off-by-one place.
  final concat = '0.$numerator$denominator';
  final candidates = <String>[
    concat,
    _shiftPoint(answer, 1).toCanonical(),
    _shiftPoint(answer, -1).toCanonical(),
    // "Backwards": denominator/numerator interpretation.
    Decimal(
      (denominator * _intPow10(workingScale)) ~/ numerator,
      workingScale,
    ).toCanonical(),
  ];

  return GeneratedQuestion(
    conceptId: 'fraction_to_decimal',
    prompt: 'Write $numerator/$denominator as a decimal.',
    correctAnswer: correct,
    distractors: _decimalDistractors(answer, candidates, rand),
    explanation: [
      '$numerator/$denominator means $numerator ÷ $denominator.',
      '$numerator ÷ $denominator = $correct.',
    ],
    answerFormat: AnswerFormat.decimal,
    steps: _fractionToDecimalSteps(numerator, denominator, answer),
  );
}

/// The first step for a fraction such as 4/8: its lowest terms. Choices
/// only, since typed in, the fraction itself would count as right.
WalkthroughStep _simplifyFirstStep(int top, int bottom) {
  final factor = top.gcd(bottom);
  final n = top ~/ factor;
  final d = bottom ~/ factor;
  final right = Fraction(n, d);
  final slips = <String>[];
  for (final (a, b) in [(n, bottom), (top, d), (n, d + 1), (n + 1, d + 2)]) {
    if (slips.length == 3 || a >= b) continue;
    if (!Fraction(a, b).equalsByValue(right)) slips.add('$a/$b');
  }
  return WalkthroughStep(
    prompt: 'Make it simpler first. What is $top/$bottom in lowest terms?',
    answer: '$n/$d',
    distractors: slips.toSet().toList(),
    entry: StepEntry.choices,
    answerFormat: AnswerFormat.fraction,
    diagram: WorkBoardSpec(
      lines: [
        WorkLine('$top/$bottom = ?', mark: DiagramMark.asking),
      ],
    ),
    practices: 'simplify_fraction',
  );
}

/// Turn the bottom into 10, 100 or 1000, then read the fraction as a
/// decimal. When lowest terms need a smaller bottom than the fraction as it
/// stands (4/8 is 500/1000, but 1/2 is 5/10), simplify first.
List<WalkthroughStep> _fractionToDecimalSteps(
  int numerator,
  int denominator,
  Decimal value, {
  String? simplifiedFrom,
}) {
  var power = 10;
  while (power % denominator != 0) {
    power *= 10;
  }
  final lowest = Fraction(numerator, denominator).reduce();
  if (simplifiedFrom == null &&
      power ~/ 10 % lowest.denominator == 0 &&
      power > 10) {
    return [
      _simplifyFirstStep(numerator, denominator),
      ..._fractionToDecimalSteps(
        lowest.numerator,
        lowest.denominator,
        value,
        simplifiedFrom: '$numerator/$denominator',
      ),
    ];
  }
  final factor = power ~/ denominator;
  final top = numerator * factor;
  final units = switch (power) {
    10 => 'tenths',
    100 => 'hundredths',
    _ => 'thousandths',
  };
  final unit = top == 1 ? _singular(units) : units;
  final fraction = '$numerator/$denominator';
  final correct = value.toCanonical();
  const asking = DiagramMark.asking;
  const worked = DiagramMark.worked;
  final problem = simplifiedFrom == null
      ? WorkLine(fraction)
      : WorkLine('$simplifiedFrom = $fraction', mark: worked);
  final rewritten = WorkLine('$fraction = $top/$power', mark: worked);
  final write = WalkthroughStep(
    prompt: 'Write $top $unit as a decimal.',
    answer: correct,
    distractors: {
      // Canonical, so 8/10 offers 0.81 and not 0.810.
      Decimal.tryParse('0.$numerator$denominator')!.toCanonical(),
      _shiftPoint(value, 1).toCanonical(),
      _shiftPoint(value, -1).toCanonical(),
    }.where((d) => d != correct).toList(),
    answerFormat: AnswerFormat.decimal,
    diagram: WorkBoardSpec(
      lines: [
        problem,
        if (factor > 1) rewritten,
        const WorkLine('= ?', mark: asking),
      ],
    ),
  );
  // Already over 10: only its name is left to say.
  if (factor == 1) {
    return [
      WalkthroughStep(
        prompt: 'Read $fraction out loud. It is $numerator what?',
        answer: unit,
        distractors: top == 1
            ? const ['hundredth', 'one']
            : const ['hundredths', 'ones'],
        entry: StepEntry.choices,
        answerFormat: AnswerFormat.string,
        diagram: WorkBoardSpec(
          lines: [
            problem,
            WorkLine('$fraction = $numerator ?', mark: asking),
          ],
        ),
      ),
      write,
    ];
  }
  return [
    WalkthroughStep(
      prompt:
          'What is the smallest of 10, 100 or 1000 that $denominator goes '
          'into evenly?',
      answer: '$power',
      distractors: [
        for (final p in const [10, 100, 1000])
          if (p != power) '$p',
      ],
      diagram: WorkBoardSpec(
        lines: [
          problem,
          const WorkLine('new bottom = ?', mark: asking),
        ],
      ),
    ),
    WalkthroughStep(
      prompt: 'What do you multiply $denominator by to get $power?',
      answer: '$factor',
      distractors: stepDistractors([
        factor * 10,
        power - denominator,
        factor + 1,
      ], answer: factor),
      diagram: WorkBoardSpec(
        lines: [
          problem,
          WorkLine('$denominator × ? = $power', mark: asking),
        ],
      ),
    ),
    WalkthroughStep(
      prompt: 'Multiply the top by $factor too. What goes on top?',
      answer: '$top',
      distractors: stepDistractors([
        numerator,
        numerator + factor,
        top + factor,
      ], answer: top),
      diagram: WorkBoardSpec(
        lines: [
          problem,
          WorkLine('$denominator × $factor = $power', mark: worked),
          WorkLine('$fraction = ?/$power', mark: asking),
        ],
      ),
    ),
    write,
  ];
}
