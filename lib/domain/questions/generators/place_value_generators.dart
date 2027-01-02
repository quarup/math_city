import 'dart:math';

import 'package:math_city/domain/questions/count_of.dart';
import 'package:math_city/domain/questions/distractors.dart';
import 'package:math_city/domain/questions/generated_question.dart';

/// Place-value & rounding generators.
///
/// All generators ask about a *digit at a place* — the answer is always a
/// single digit (0–9). Distractors come from the digit pool, with the
/// other digits of the same number biased in as misconception candidates.

// ─────────────────────────────────────────────────────────────────────────
// Helpers
// ─────────────────────────────────────────────────────────────────────────

/// Place names indexed by position (0 = ones, 1 = tens, …, 6 = millions).
const placeNames = [
  'ones',
  'tens',
  'hundreds',
  'thousands',
  'ten thousands',
  'hundred thousands',
  'millions',
];

/// Returns the digit at place [place] (0-indexed from the right) of [n].
int _digitAt(int n, int place) => (n ~/ _pow10(place)) % 10;

int _pow10(int p) {
  var v = 1;
  for (var i = 0; i < p; i++) {
    v *= 10;
  }
  return v;
}

/// Renders [n] with thousands separators (e.g. 12547 → "12,547").
String formatWithCommas(int n) {
  final s = n.toString();
  final buffer = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) buffer.write(',');
    buffer.write(s[i]);
  }
  return buffer.toString();
}

/// Picks 3 distinct single-digit distractors from 0–9 that exclude
/// [correct]. The first slot prefers an "other digit of the source
/// number" misconception when distinct from the correct digit.
List<String> _digitDistractors(
  int correct, {
  required int sourceNumber,
  required int correctPlace,
  required Random rand,
}) {
  // Collect all other digits of sourceNumber as misconception candidates.
  var n = sourceNumber;
  final pool = <int>{};
  while (n > 0) {
    pool.add(n % 10);
    n ~/= 10;
  }
  pool.remove(correct);

  // Bias the strongest misconception (the digit at the *previous* place)
  // into slot 0 if it isn't equal to correct.
  final biasPlace = correctPlace == 0 ? correctPlace + 1 : correctPlace - 1;
  final biased = _digitAt(sourceNumber, biasPlace);

  final all = <int>{...pool};
  // Top up from the universal digit pool.
  for (var d = 0; d <= 9; d++) {
    if (d != correct) all.add(d);
  }

  // Order: biased first (if valid), then the rest of the from-source pool,
  // then universal digits.
  final ordered = <int>[];
  if (biased != correct) ordered.add(biased);
  for (final d in pool) {
    if (!ordered.contains(d)) ordered.add(d);
  }
  for (final d in all) {
    if (!ordered.contains(d)) ordered.add(d);
  }

  // Shuffle the *remainder* (after the biased one) so picks stay varied
  // across iterations.
  if (ordered.length > 1) {
    final tail = ordered.sublist(1)..shuffle(rand);
    ordered
      ..removeRange(1, ordered.length)
      ..addAll(tail);
  }

  return ordered.take(3).map((d) => d.toString()).toList();
}

// ─────────────────────────────────────────────────────────────────────────
// Place-value generators
// ─────────────────────────────────────────────────────────────────────────

/// Wrong digits for a walk-through step whose answer is the digit at [place]
/// of [n]: its neighbors first, then the number's other digits.
List<String> _stepDigitDistractors(int n, int place) {
  final answer = _digitAt(n, place);
  return stepDistractors([
    _digitAt(n, place + 1),
    if (place > 0) _digitAt(n, place - 1),
    for (var p = 0; _pow10(p) <= n; p++) _digitAt(n, p),
    (answer + 1) % 10,
    (answer + 9) % 10,
    (answer + 2) % 10,
  ], answer: answer);
}

/// Walk-through for "which digit is in the … place?": walk the places from
/// the right (or from the commas, in a big number) up to the one asked for.
/// [sayUnits]: the question calls the ones digit the units digit.
List<WalkthroughStep> placeValueSteps(
  int n,
  String formatted,
  int place, {
  bool sayUnits = false,
}) {
  final number = WorkLine(formatted);
  if (place == 0) {
    return [
      WalkthroughStep(
        prompt: sayUnits
            ? 'Units means ones. Which end of a number is the ones place?'
            : 'Which end of a number is the ones place?',
        answer: 'the right end',
        distractors: const ['the left end', 'the middle'],
        entry: StepEntry.choices,
        answerFormat: AnswerFormat.string,
        diagram: WorkBoardSpec(
          lines: [
            number,
            const WorkLine('ones place = ?', mark: DiagramMark.asking),
          ],
        ),
      ),
      WalkthroughStep(
        prompt: 'So which digit is in the ones place?',
        answer: '${_digitAt(n, 0)}',
        distractors: _stepDigitDistractors(n, 0),
        diagram: WorkBoardSpec(
          lines: [
            number,
            const WorkLine(
              'ones place = right end',
              mark: DiagramMark.worked,
            ),
            const WorkLine('ones digit = ?', mark: DiagramMark.asking),
          ],
        ),
      ),
    ];
  }

  // The places to visit, each with what to ask there.
  final visits = <(int, String)>[
    if (place < 3) ...[
      (0, 'Start at the right end. Which digit is in the ones place?'),
      (1, 'One step left of ones is tens. Which digit is there?'),
      if (place == 2)
        (2, 'One step left of tens is hundreds. Which digit is there?'),
    ] else if (place == 3) ...[
      (
        2,
        'After the last comma come hundreds, tens, ones. '
            'Which digit is the hundreds?',
      ),
      (3, 'One step left of hundreds is thousands. Which digit is there?'),
    ] else ...[
      (3, 'Thousands sit just left of the last comma. Which digit is there?'),
      if (place < 6)
        (4, 'One step left is ten thousands. Which digit is there?'),
      if (place == 5)
        (5, 'One more step left is hundred thousands. Which digit is there?'),
      if (place == 6)
        (
          6,
          'One comma further left marks millions. '
              'Which digit is just left of it?',
        ),
    ],
  ];

  return [
    for (final (i, (at, prompt)) in visits.indexed)
      WalkthroughStep(
        prompt: prompt,
        answer: '${_digitAt(n, at)}',
        distractors: _stepDigitDistractors(n, at),
        diagram: WorkBoardSpec(
          lines: [
            number,
            for (final (done, _) in visits.take(i))
              WorkLine(
                '${placeNames[done]}: ${_digitAt(n, done)}',
                mark: DiagramMark.worked,
              ),
            WorkLine('${placeNames[at]}: ?', mark: DiagramMark.asking),
          ],
        ),
      ),
  ];
}

GeneratedQuestion _placeValueGen({
  required Random rand,
  required String conceptId,
  required int n,
  required int maxPlace, // inclusive — e.g. 1 for 2-digit (ones, tens)
  int? askedPlace, // drawn from 0..maxPlace when not given
}) {
  final place = askedPlace ?? rand.nextInt(maxPlace + 1);
  final correct = _digitAt(n, place);
  final placeName = placeNames[place];
  final formatted = maxPlace >= 3 ? formatWithCommas(n) : n.toString();

  return GeneratedQuestion(
    conceptId: conceptId,
    prompt: 'What digit is in the $placeName place of $formatted?',
    correctAnswer: correct.toString(),
    distractors: _digitDistractors(
      correct,
      sourceNumber: n,
      correctPlace: place,
      rand: rand,
    ),
    explanation: [
      'In $formatted, the $placeName place has $correct.',
    ],
    steps: placeValueSteps(n, formatted, place),
  );
}

/// 2-digit place value: "What digit is in the (ones|tens) place of 47?"
GeneratedQuestion placeValue2digit(Random rand) {
  final (n, place) = _numberAndPlace(rand, digits: 2);
  return _placeValueGen(
    rand: rand,
    conceptId: 'place_value_2digit',
    n: n,
    maxPlace: 1,
    askedPlace: place,
  );
}

/// 3-digit place value: ones / tens / hundreds.
GeneratedQuestion placeValue3digit(Random rand) {
  final (n, place) = _numberAndPlace(rand, digits: 3);
  return _placeValueGen(
    rand: rand,
    conceptId: 'place_value_3digit',
    n: n,
    maxPlace: 2,
    askedPlace: place,
  );
}

/// Multi-digit place value: 4–7 digit numbers, places up to millions.
GeneratedQuestion placeValueMultidigit(Random rand) {
  // 4..7 digits — randomly chosen so each place name surfaces.
  final digits = 4 + rand.nextInt(4);
  final (n, place) = _numberAndPlace(rand, digits: digits);
  return _placeValueGen(
    rand: rand,
    conceptId: 'place_value_multidigit',
    n: n,
    maxPlace: digits - 1,
    askedPlace: place,
  );
}

/// A number of [digits] digits and the place to ask about. The asked digit
/// is in the number only once: in 114, a kid who mixes up the tens and the
/// hundreds would still be right.
(int, int) _numberAndPlace(Random rand, {required int digits}) {
  final lo = _pow10(digits - 1);
  while (true) {
    final n = lo + rand.nextInt(lo * 9);
    final place = rand.nextInt(digits);
    if ('${_digitAt(n, place)}'.allMatches('$n').length == 1) return (n, place);
  }
}

// ─────────────────────────────────────────────────────────────────────────
// Rounding generators
// ─────────────────────────────────────────────────────────────────────────

/// Rounds [n] to the nearest multiple of 10^[place]. Standard half-up rule
/// (5 rounds up).
int _roundToPlace(int n, int place) {
  final factor = _pow10(place);
  final remainder = n % factor;
  final base = n - remainder;
  return remainder * 2 >= factor ? base + factor : base;
}

/// Walk-through for rounding: read the deciding digit, say which way it
/// sends the number, then name the multiple on that side.
///
/// A question that writes its numbers without commas passes
/// [plainAnswer], and in [numberText] how the board shows [n].
List<WalkthroughStep> roundingSteps({
  required int n,
  required int place,
  required String placeLabel,
  required int correct,
  String? numberText,
  bool plainAnswer = false,
}) {
  String show(int v) => v >= 1000 && !plainAnswer ? formatWithCommas(v) : '$v';
  final shownNumber = numberText ?? show(n);
  final factor = _pow10(place);
  final below = n - n % factor; // what rounding down would give
  final up = correct > n;
  final digit = _digitAt(n, place - 1);
  final digitName = placeNames[place - 1];
  // 5 has no tens digit to read, only no tens.
  final readDigit = n < _pow10(place - 1)
      ? 'How many $digitName are in $n?'
      : 'What is it?';
  final number = WorkLine(shownNumber);
  final found = WorkLine('$digitName digit: $digit', mark: DiagramMark.worked);
  // A comma can't be typed on the pad and it takes 8 digits at most, so
  // those are picked from choices.
  final big = plainAnswer ? '$correct'.length > 8 : correct >= 1000;
  final wrong = [
    // The neighbor on the other side first, then one step too far.
    if (up) below else correct + factor,
    if (up) correct + factor else correct - factor,
    correct + factor * 2,
    correct + factor * 3,
  ].where((v) => v >= 0).take(3);
  return [
    WalkthroughStep(
      prompt:
          'To round to the nearest $placeLabel, check the $digitName digit. '
          '$readDigit',
      answer: '$digit',
      distractors: _stepDigitDistractors(n, place - 1),
      diagram: WorkBoardSpec(
        lines: [
          number,
          WorkLine('$digitName digit: ?', mark: DiagramMark.asking),
        ],
      ),
      practices: n >= 1000
          ? 'place_value_multidigit'
          : n >= 100
          ? 'place_value_3digit'
          : 'place_value_2digit',
    ),
    WalkthroughStep(
      prompt:
          '5 or more rounds up. Less than 5 rounds down. '
          'Which way for $digit?',
      answer: up ? 'up' : 'down',
      distractors: [if (up) 'down' else 'up'],
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: WorkBoardSpec(
        lines: [
          number,
          found,
          const WorkLine('round up or down?', mark: DiagramMark.asking),
        ],
      ),
    ),
    WalkthroughStep(
      prompt:
          'Count by ${placeLabel}s. Which number comes just '
          '${up ? 'after' : 'before'} $shownNumber?',
      answer: show(correct),
      distractors: [for (final v in wrong) show(v)],
      entry: big ? StepEntry.choices : StepEntry.auto,
      diagram: WorkBoardSpec(
        lines: [
          number,
          found,
          WorkLine(up ? 'round up' : 'round down', mark: DiagramMark.worked),
          WorkLine('${show(n)} rounds to ?', mark: DiagramMark.asking),
        ],
      ),
    ),
  ];
}

/// Why [n] rounds to [correct] and not to [other], the multiple on its other
/// side: the digit rule, then the closeness fact it implements. [number],
/// [correct] and [other] are written the way the question writes numbers.
List<String> roundingReason({
  required int n,
  required int place,
  required String placeLabel,
  required String number,
  required String correct,
  required String other,
}) {
  final digit = _digitAt(n, place - 1);
  final halfway = n % _pow10(place) * 2 == _pow10(place);
  final digitRule =
      'Look at the digit one place right of the $placeLabel place: '
      'it is $digit, so round ${digit >= 5 ? "up" : "down"}.';
  return [
    digitRule,
    if (halfway)
      '$number is halfway between $other and $correct, and halfway rounds up.'
    else
      '$number is closer to $correct than to $other.',
  ];
}

GeneratedQuestion _roundingGen({
  required Random rand,
  required String conceptId,
  required int n,
  required int place,
  required String placeLabel, // "10", "100", "thousands place", etc.
}) {
  final correct = _roundToPlace(n, place);
  final factor = _pow10(place);
  // Distractors: the next multiple in either direction, plus a "rounded
  // wrong direction" misconception.
  final misconception = correct == n - (n % factor)
      ? correct + factor
      : correct - factor;
  final formatted = n.toString().length > 3 ? formatWithCommas(n) : '$n';
  final correctStr = correct.toString().length > 3
      ? formatWithCommas(correct)
      : '$correct';
  final misconceptionStr = misconception.toString().length > 3
      ? formatWithCommas(misconception)
      : '$misconception';

  return GeneratedQuestion(
    conceptId: conceptId,
    prompt: 'Round $formatted to the nearest $placeLabel.',
    correctAnswer: correctStr,
    distractors: _roundingDistractors(
      correct: correct,
      misconception: misconception,
      factor: factor,
      rand: rand,
    ),
    explanation: roundingReason(
      n: n,
      place: place,
      placeLabel: placeLabel,
      number: formatted,
      correct: correctStr,
      other: misconceptionStr,
    ),
    steps: roundingSteps(
      n: n,
      place: place,
      placeLabel: placeLabel,
      correct: correct,
    ),
  );
}

/// Distractors for rounding: the wrong-direction round + two near-by
/// multiples of the same factor.
List<String> _roundingDistractors({
  required int correct,
  required int misconception,
  required int factor,
  required Random rand,
}) {
  final candidates =
      <int>{
          misconception,
          correct + factor,
          if (correct - factor >= 0) correct - factor,
          correct + factor * 2,
        }
        ..remove(correct)
        ..removeWhere((v) => v < 0);
  while (candidates.length < 3) {
    candidates.add(correct + factor * (candidates.length + 2));
  }
  final list = candidates.toList()..shuffle(rand);
  return list.take(3).map((v) {
    return v.toString().length > 3 ? formatWithCommas(v) : v.toString();
  }).toList();
}

/// Round a 2-digit number to the nearest 10.
GeneratedQuestion roundTo10(Random rand) {
  // Avoid n that's already a multiple of 10 (trivial, no rounding needed).
  int n;
  do {
    n = 11 + rand.nextInt(89); // 11..99
  } while (n % 10 == 0);
  return _roundingGen(
    rand: rand,
    conceptId: 'round_to_10',
    n: n,
    place: 1,
    placeLabel: '10',
  );
}

/// Round a 3-digit number to the nearest 100.
GeneratedQuestion roundTo100(Random rand) {
  int n;
  do {
    n = 101 + rand.nextInt(899); // 101..999
  } while (n % 100 == 0);
  return _roundingGen(
    rand: rand,
    conceptId: 'round_to_100',
    n: n,
    place: 2,
    placeLabel: '100',
  );
}

/// Round a 4–6 digit number to a randomly chosen place (10, 100, 1000,
/// 10000, or 100000).
GeneratedQuestion roundMultidigitAnyPlace(Random rand) {
  final digits = 4 + rand.nextInt(3); // 4..6
  final lo = _pow10(digits - 1);
  final hi = _pow10(digits) - 1;
  // Place must be strictly less than the number's digit count.
  final place = 1 + rand.nextInt(digits - 1); // 1..(digits-1)
  int n;
  do {
    n = lo + rand.nextInt(hi - lo + 1);
  } while (n % _pow10(place) == 0);
  final placeLabel = switch (place) {
    1 => '10',
    2 => '100',
    3 => '1,000',
    4 => '10,000',
    5 => '100,000',
    _ => throw StateError('unsupported place: $place'),
  };
  return _roundingGen(
    rand: rand,
    conceptId: 'round_multidigit_any_place',
    n: n,
    place: place,
    placeLabel: placeLabel,
  );
}

// ─────────────────────────────────────────────────────────────────────────
// expanded_form_3digit (Grade 2)
// ─────────────────────────────────────────────────────────────────────────

/// "Write 472 in expanded form." → "400 + 70 + 2". Re-rolls until all
/// three digits are non-zero so the expansion has exactly three terms.
GeneratedQuestion expandedForm3digit(Random rand) {
  int n;
  do {
    n = rand.nextInt(900) + 100; // 100..999
  } while (n % 10 == 0 || (n ~/ 10) % 10 == 0);
  final hundreds = n ~/ 100;
  final tens = (n ~/ 10) % 10;
  final ones = n % 10;
  final correct = '${hundreds * 100} + ${tens * 10} + $ones';
  final distractors = <String>[
    // Misconception: wrote raw digits without place value.
    '$hundreds + $tens + $ones',
    // Misconception: shifted by one place.
    '${hundreds * 10} + $tens + $ones',
    // Misconception: dropped tens place.
    '${hundreds * 100} + $ones',
  ];

  // Walk-through: what each digit is worth, then the parts added up.
  final parts = [
    (hundreds, 'hundreds', hundreds * 100),
    (tens, 'tens', tens * 10),
    (ones, 'ones', ones),
  ];
  String counted(int digit, String place) =>
      '$digit ${digit == 1 ? place.substring(0, place.length - 1) : place}';
  List<WorkLine> worth(int count) => [
    WorkLine('$n'),
    for (final (digit, place, value) in parts.take(count))
      WorkLine('${counted(digit, place)} = $value', mark: DiagramMark.worked),
  ];
  final steps = [
    for (final (i, (digit, place, value)) in parts.indexed)
      WalkthroughStep(
        prompt: 'The $digit is in the $place place. How much is it worth?',
        answer: '$value',
        distractors: stepDistractors([
          digit,
          digit * 10,
          digit * 100,
          digit * 1000,
        ], answer: value),
        // The question is text, so its block never shows the pad.
        entry: StepEntry.choices,
        diagram: WorkBoardSpec(
          lines: [
            ...worth(i),
            WorkLine('${counted(digit, place)} = ?', mark: DiagramMark.asking),
          ],
        ),
      ),
    WalkthroughStep(
      prompt: 'Which one adds up the three parts?',
      answer: correct,
      distractors: distractors,
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: WorkBoardSpec(
        lines: [
          ...worth(3),
          WorkLine('$n = ?', mark: DiagramMark.asking),
        ],
      ),
    ),
  ];

  final splitLine =
      '$n has ${countOf(hundreds, 'hundreds')}, ${countOf(tens, 'tens')}, '
      'and ${countOf(ones, 'ones')}';
  return GeneratedQuestion(
    conceptId: 'expanded_form_3digit',
    prompt: 'Write $n in expanded form.',
    correctAnswer: correct,
    distractors: distractors,
    explanation: [
      '$splitLine.',
      '= ${hundreds * 100} + ${tens * 10} + $ones.',
    ],
    steps: steps,
    answerFormat: AnswerFormat.string,
  );
}
