import 'dart:math';

import 'package:math_city/domain/questions/distractors.dart';
import 'package:math_city/domain/questions/generated_question.dart';

/// Additional K-G2 addition/subtraction generators that round out the
/// foundational arithmetic catalog. All text-only single-integer or
/// string answers; no diagrams.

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

// ─────────────────────────────────────────────────────────────────────────
// count_within_1000 (G2)
// ─────────────────────────────────────────────────────────────────────────

/// "`n−1`, `n`, ___" — the next number counting by 1, for
/// `n ∈ [121, 999]`. Same shape as `count_to_120` but extended into
/// the 3-digit range. Two leading terms establish the counting-up
/// direction — a bare "n, ___" made typing n−1 a defensible answer.
GeneratedQuestion countWithin1000(Random rand) {
  final n = rand.nextInt(879) + 121; // 121..999
  final correct = n + 1;
  final candidates = <String>[
    '${n - 1}', // counted down instead of up
    '$n',
    '${n + 2}',
    '${n + 10}', // crossed a decade
  ];
  return GeneratedQuestion(
    conceptId: 'count_within_1000',
    prompt: '${n - 1}, $n, ___',
    correctAnswer: '$correct',
    distractors: _distinctIntStrings(correct, candidates),
    explanation: ['Counting up by 1: ${n - 1}, $n, then $correct.'],
  );
}

// ─────────────────────────────────────────────────────────────────────────
// even_odd (G2)
// ─────────────────────────────────────────────────────────────────────────

/// "Is `n` even or odd?" — 4-choice MC over "Even" / "Odd" + two
/// confidence-builder distractors.
GeneratedQuestion evenOdd(Random rand) {
  final n = rand.nextInt(50) + 1; // 1..50
  final isEven = n.isEven;
  return GeneratedQuestion(
    conceptId: 'even_odd',
    prompt: 'Is $n even or odd?',
    correctAnswer: isEven ? 'Even' : 'Odd',
    distractors: [
      if (isEven) 'Odd' else 'Even',
      'Both even and odd',
      'Neither',
    ],
    explanation: [
      if (isEven)
        '$n ends in ${n % 10} → even (ends in 0, 2, 4, 6, 8).'
      else
        '$n ends in ${n % 10} → odd (ends in 1, 3, 5, 7, 9).',
    ],
    answerFormat: AnswerFormat.string,
  );
}

// ─────────────────────────────────────────────────────────────────────────
// compare_2digit (G1)
// ─────────────────────────────────────────────────────────────────────────

/// "Which is greater / smaller: `a` or `b`?" — two distinct 2-digit
/// integers.
GeneratedQuestion compare2digit(Random rand) {
  late int a;
  late int b;
  do {
    a = rand.nextInt(90) + 10; // 10..99
    b = rand.nextInt(90) + 10;
  } while (a == b);
  final isGreater = rand.nextBool();
  final correct = isGreater ? max(a, b) : min(a, b);
  final wrong = isGreater ? min(a, b) : max(a, b);
  return GeneratedQuestion(
    conceptId: 'compare_2digit',
    prompt: 'Which number is ${isGreater ? "greater" : "smaller"}: $a or $b?',
    correctAnswer: '$correct',
    // Only the other number of the pair — a distractor that appears
    // nowhere in the prompt can be eliminated without comparing.
    distractors: ['$wrong'],
    explanation: [
      // Place-value method, not just the verdict: compare tens first,
      // then ones on a tie.
      _tensComparisonHint(min(a, b), max(a, b)),
      'The ${isGreater ? "greater" : "smaller"} one is $correct.',
    ],
    multipleChoiceOnly: true,
    steps: _compare2digitSteps(a, b, isGreater: isGreater),
  );
}

/// Walk-through for [compare2digit]: tens first, then ones on a tie.
List<WalkthroughStep> _compare2digitSteps(
  int a,
  int b, {
  required bool isGreater,
}) {
  const asking = DiagramMark.asking;
  const worked = DiagramMark.worked;
  final word = isGreater ? 'greater' : 'smaller';
  final correct = isGreater ? max(a, b) : min(a, b);
  final wrong = isGreater ? min(a, b) : max(a, b);
  final ta = a ~/ 10;
  final tb = b ~/ 10;
  String tens(int n) => n == 1 ? '1 ten' : '$n tens';
  WalkthroughStep digit(String prompt, int answer, List<WorkLine> lines) =>
      WalkthroughStep(
        prompt: prompt,
        answer: '$answer',
        entry: StepEntry.keypad,
        diagram: WorkBoardSpec(lines: lines),
        practices: 'place_value_2digit',
      );
  WalkthroughStep verdict(String prompt, List<WorkLine> lines) =>
      WalkthroughStep(
        prompt: prompt,
        answer: '$correct',
        distractors: ['$wrong'],
        entry: StepEntry.choices,
        diagram: WorkBoardSpec(lines: lines),
      );

  if (ta != tb) {
    final doneA = WorkLine('$a: ${tens(ta)}', mark: worked);
    return [
      digit('How many tens are in $a?', ta, [
        WorkLine('$a: ? tens', mark: asking),
        WorkLine('$b'),
      ]),
      digit('How many tens are in $b?', tb, [
        doneA,
        WorkLine('$b: ? tens', mark: asking),
      ]),
      verdict('Look at the tens. Which number is $word?', [
        doneA,
        WorkLine('$b: ${tens(tb)}', mark: worked),
      ]),
    ];
  }

  String ones(int n) => n % 10 == 1 ? '1 one' : '${n % 10} ones';
  final doneA = WorkLine('$a: ${tens(ta)}, ${ones(a)}', mark: worked);
  return [
    WalkthroughStep(
      prompt: 'Compare the tens first. What do you see?',
      answer: 'same tens',
      distractors: ['$a has more tens', '$b has more tens'],
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: WorkBoardSpec(lines: [WorkLine('$a'), WorkLine('$b')]),
    ),
    digit('The tens match. How many ones are in $a?', a % 10, [
      WorkLine('$a: ${tens(ta)}, ? ones', mark: asking),
      WorkLine('$b: ${tens(tb)}'),
    ]),
    digit('How many ones are in $b?', b % 10, [
      doneA,
      WorkLine('$b: ${tens(tb)}, ? ones', mark: asking),
    ]),
    verdict('The ones decide. Which number is $word?', [
      doneA,
      WorkLine('$b: ${tens(tb)}, ${ones(b)}', mark: worked),
    ]),
  ];
}

/// Place-value comparison hint for two distinct 2-digit numbers.
String _tensComparisonHint(int lo, int hi) {
  if (lo ~/ 10 != hi ~/ 10) {
    return 'Compare tens: ${lo ~/ 10} tens is less than ${hi ~/ 10} tens, '
        'so $lo < $hi.';
  }
  return 'Both have ${lo ~/ 10} tens, so compare ones: '
      '${lo % 10} < ${hi % 10}, so $lo < $hi.';
}

// ─────────────────────────────────────────────────────────────────────────
// make_10_pair (K)
// ─────────────────────────────────────────────────────────────────────────

/// "What plus `n` equals 10?" — finds the complement to 10. `n ∈ [1, 9]`.
GeneratedQuestion make10Pair(Random rand) {
  final n = rand.nextInt(9) + 1; // 1..9
  final correct = 10 - n;
  return GeneratedQuestion(
    conceptId: 'make_10_pair',
    prompt: 'What plus $n equals 10?',
    correctAnswer: '$correct',
    distractors: _distinctIntStrings(correct, [
      '$n', // gave the partner back
      '${10 + n}', // added instead of subtracted
      '${correct + 1}',
      '${correct - 1}',
    ]),
    explanation: ['10 − $n = $correct, so $correct + $n = 10.'],
  );
}

// ─────────────────────────────────────────────────────────────────────────
// add_3_addends_within_20 (G1)
// ─────────────────────────────────────────────────────────────────────────

/// "5 + 6 + 4 = ?" — three single-digit addends summing to ≤ 20.
GeneratedQuestion add3AddendsWithin20(Random rand) {
  late int a;
  late int b;
  late int c;
  do {
    a = rand.nextInt(9) + 1;
    b = rand.nextInt(9) + 1;
    c = rand.nextInt(9) + 1;
  } while (a + b + c > 20 || a + b + c < 6);
  final correct = a + b + c;
  return GeneratedQuestion(
    conceptId: 'add_3_addends_within_20',
    prompt: '$a + $b + $c = ?',
    correctAnswer: '$correct',
    distractors: _distinctIntStrings(correct, [
      '${a + b}', // dropped the third
      '${b + c}',
      '${a + c}',
      '${correct + 1}',
      '${correct - 1}',
    ]),
    explanation: [
      'Add two first: $a + $b = ${a + b}.',
      'Then add the third: ${a + b} + $c = $correct.',
    ],
    steps: _add3AddendsSteps(a, b, c),
  );
}

/// Walk-through for [add3AddendsWithin20]: the first two, then the third.
List<WalkthroughStep> _add3AddendsSteps(int a, int b, int c) {
  final ab = a + b;
  final total = ab + c;
  final problem = WorkLine('$a + $b + $c');
  return [
    WalkthroughStep(
      prompt: 'Start with the first two numbers. What do they make?',
      answer: '$ab',
      distractors: stepDistractors([ab + 1, ab - 1, b + c], answer: ab),
      diagram: WorkBoardSpec(
        lines: [
          problem,
          WorkLine('$a + $b = ?', mark: DiagramMark.asking),
        ],
      ),
      practices: ab <= 10 ? 'add_within_10' : 'add_within_20',
    ),
    WalkthroughStep(
      prompt: 'Now add the last number. How many in all?',
      answer: '$total',
      distractors: stepDistractors([ab, total + 1, total - 1], answer: total),
      diagram: WorkBoardSpec(
        lines: [
          problem,
          WorkLine('$a + $b = $ab', mark: DiagramMark.worked),
          WorkLine('$ab + $c = ?', mark: DiagramMark.asking),
        ],
      ),
      practices: total <= 10 ? 'add_within_10' : 'add_within_20',
    ),
  ];
}

// ─────────────────────────────────────────────────────────────────────────
// equal_sign_meaning (G1)
// ─────────────────────────────────────────────────────────────────────────

/// "Is this equation true? / 8 + 3 = 11" — 50/50 true/false. Half-time
/// the equation balances; half-time the right-hand side is off by 1 or 2.
///
/// The equation sits on its own line: threaded into the sentence
/// ("Is the equation 8 + 3 = 11 true?") the digits and the words compete
/// and a G1 reader has to untangle them before doing any arithmetic.
///
/// Two choices only. The equation is either right or it isn't, so
/// "Cannot tell" and "It's missing a number" were never live options —
/// they only diluted the guess rate.
GeneratedQuestion equalSignMeaning(Random rand) {
  final a = rand.nextInt(8) + 1; // 1..8
  final b = rand.nextInt(8) + 1; // 1..8
  final realSum = a + b;
  final isTrue = rand.nextBool();
  final shownSum = isTrue ? realSum : realSum + (rand.nextBool() ? 1 : -1);
  return GeneratedQuestion(
    conceptId: 'equal_sign_meaning',
    prompt: 'Is this equation true?\n$a + $b = $shownSum',
    correctAnswer: isTrue ? 'True' : 'False',
    distractors: [if (isTrue) 'False' else 'True'],
    explanation: [
      '$a + $b = $realSum.',
      if (isTrue)
        'The equation shows $shownSum, which matches. True.'
      else
        'The equation shows $shownSum, but $realSum is correct. False.',
    ],
    answerFormat: AnswerFormat.string,
  );
}

// ─────────────────────────────────────────────────────────────────────────
// commutative_add (G1)
// ─────────────────────────────────────────────────────────────────────────

/// The known fact above, the swapped one below — "8 + 6 = 14" then
/// "6 + 8 = ?" — so the two sit one over the other and the swap is
/// visible. As a single "If …, then …" sentence the four numbers run
/// together and the point is buried. Answer is just `result`; the swap
/// distractor (`a + b - 1` etc.) is included.
GeneratedQuestion commutativeAdd(Random rand) {
  final a = rand.nextInt(9) + 2; // 2..10
  final b = rand.nextInt(9) + 2; // 2..10
  final sum = a + b;
  return GeneratedQuestion(
    conceptId: 'commutative_add',
    prompt: '$a + $b = $sum\n$b + $a = ___',
    correctAnswer: '$sum',
    distractors: _distinctIntStrings(sum, [
      '${a + b - 1}', // off-by-one
      '$a', '$b', // gave one of the addends
      '${(a - b).abs()}', // gave the difference
      '${a * b}',
    ]),
    explanation: [
      'Adding in any order gives the same sum: $b + $a = $a + $b = $sum.',
    ],
  );
}

// ─────────────────────────────────────────────────────────────────────────
// add_2digit_1digit (G1)
// ─────────────────────────────────────────────────────────────────────────

/// "23 + 5 = ?" — 2-digit + 1-digit addition without explicit carry
/// constraint. Picks values so the sum stays in [10, 99].
GeneratedQuestion add2digit1digit(Random rand) {
  late int a;
  late int b;
  do {
    a = rand.nextInt(90) + 10; // 10..99
    b = rand.nextInt(9) + 1; // 1..9
  } while (a + b > 99);
  final correct = a + b;
  return GeneratedQuestion(
    conceptId: 'add_2digit_1digit',
    prompt: '$a + $b = ?',
    correctAnswer: '$correct',
    distractors: _distinctIntStrings(correct, [
      '${a - b}', // subtracted instead
      '${correct + 1}',
      '${correct - 1}',
      '${a + b * 10}', // misaligned place value
    ]),
    explanation: ['$a + $b = $correct.'],
  );
}

// ─────────────────────────────────────────────────────────────────────────
// sub_multiples_of_10 (G1)
// ─────────────────────────────────────────────────────────────────────────

/// "60 − 20 = ?" — subtract two multiples of 10 with non-negative result.
GeneratedQuestion subMultiplesOf10(Random rand) {
  // a > b, both multiples of 10 in [10, 90].
  late int a;
  late int b;
  do {
    a = (rand.nextInt(9) + 1) * 10;
    b = (rand.nextInt(9) + 1) * 10;
  } while (a <= b);
  final correct = a - b;
  return GeneratedQuestion(
    conceptId: 'sub_multiples_of_10',
    prompt: '$a − $b = ?',
    correctAnswer: '$correct',
    distractors: _distinctIntStrings(correct, [
      '${a + b}', // added instead
      '${correct + 10}',
      '${correct - 10}',
      '${a ~/ 10 - b ~/ 10}', // dropped the zero
    ]),
    explanation: [
      '${a ~/ 10} tens − ${b ~/ 10} tens = ${(a - b) ~/ 10} tens = $correct.',
    ],
  );
}

// ─────────────────────────────────────────────────────────────────────────
// mental_add_10_or_100 (G2)
// ─────────────────────────────────────────────────────────────────────────

/// "47 + 100 = ?" or "47 − 10 = ?" — add or subtract 10 / 100 mentally.
GeneratedQuestion mentalAdd10Or100(Random rand) {
  final base = rand.nextInt(800) + 100; // 100..899
  final delta = rand.nextBool() ? 10 : 100;
  final isAdd = rand.nextBool();
  final correct = isAdd ? base + delta : base - delta;
  if (correct < 0) return mentalAdd10Or100(rand);
  return GeneratedQuestion(
    conceptId: 'mental_add_10_or_100',
    prompt: '$base ${isAdd ? "+" : "−"} $delta = ?',
    correctAnswer: '$correct',
    distractors: _distinctIntStrings(correct, [
      '${isAdd ? base - delta : base + delta}', // wrong direction
      '${isAdd ? base + 1 : base - 1}', // confused 10/100 with 1
      '${isAdd ? base + 10 : base - 10}'.padLeft(0), // wrong magnitude
      '${correct + 1}',
      '${correct - 1}',
    ]),
    explanation: [
      '$base ${isAdd ? "+ $delta = $correct" : "− $delta = $correct"}.',
    ],
  );
}

// ─────────────────────────────────────────────────────────────────────────
// add_sub_unknown_position (G1)
// ─────────────────────────────────────────────────────────────────────────

/// "? + 7 = 12" or "5 + ? = 12" or "12 − ? = 5" — solve for the missing
/// number. Picks position uniformly among 4 patterns; result and addends
/// in [1, 20].
GeneratedQuestion addSubUnknownPosition(Random rand) {
  // Pick result r ∈ [3, 20] and an addend in [1, r-2] so both addends ≥ 1.
  final r = rand.nextInt(18) + 3; // 3..20
  final a = rand.nextInt(r - 1) + 1; // 1..r-1
  final b = r - a;

  final pattern = rand.nextInt(4);
  late String prompt;
  late int correct;
  switch (pattern) {
    case 0:
      prompt = '? + $b = $r';
      correct = a;
    case 1:
      prompt = '$a + ? = $r';
      correct = b;
    case 2:
      prompt = '$r − ? = $a';
      correct = b;
    case 3:
      prompt = '? − $b = $a';
      correct = r;
    default:
      throw StateError('unreachable: pattern=$pattern');
  }
  return GeneratedQuestion(
    conceptId: 'add_sub_unknown_position',
    prompt: prompt,
    correctAnswer: '$correct',
    distractors: _distinctIntStrings(correct, [
      '${correct + 1}',
      '${correct - 1}',
      '$r', // gave the result instead
      '${a + b + 1}',
    ]),
    explanation: ['$a + $b = $r — the missing number is $correct.'],
    steps: _unknownPositionSteps(
      problem: prompt,
      pattern: pattern,
      a: a,
      b: b,
    ),
  );
}

/// Walk-through for [addSubUnknownPosition]: find the whole, choose how to
/// get the missing number, then do it.
List<WalkthroughStep> _unknownPositionSteps({
  required String problem,
  required int pattern,
  required int a,
  required int b,
}) {
  final r = a + b;
  // Pattern 3 ("? − b = a") is the one where the whole is missing.
  final wholeMissing = pattern == 3;
  // The number that is known besides the whole.
  final part = pattern == 0 || pattern == 3 ? b : a;
  final missing = wholeMissing ? r : r - part;
  final sum = wholeMissing ? '$a + $b' : '$r − $part';
  final whole = wholeMissing ? '?' : '$r';
  final line = WorkLine(problem);
  final found = WorkLine('$whole is the whole', mark: DiagramMark.worked);
  return [
    WalkthroughStep(
      prompt: 'Which one is the whole, the amount all together?',
      answer: whole,
      distractors: <String>{
        if (wholeMissing) ...['$b', '$a'] else ...['?', '$part'],
      }.toList(),
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: WorkBoardSpec(lines: [line]),
    ),
    WalkthroughStep(
      prompt: wholeMissing
          ? 'How do you find the whole from its two parts?'
          : 'How do you find the missing part?',
      answer: sum,
      distractors: [
        if (wholeMissing) '${max(a, b)} − ${min(a, b)}' else '$r + $part',
      ],
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: WorkBoardSpec(lines: [line, found]),
    ),
    WalkthroughStep(
      prompt: 'What is the missing number?',
      answer: '$missing',
      distractors: stepDistractors([
        missing + 1,
        missing - 1,
        if (wholeMissing) max(a, b) - min(a, b) else r + part,
      ], answer: missing),
      diagram: WorkBoardSpec(
        lines: [
          line,
          found,
          WorkLine('$sum = ?', mark: DiagramMark.asking),
        ],
      ),
      practices: wholeMissing
          ? (r <= 10 ? 'add_within_10' : 'add_within_20')
          : (r <= 10 ? 'sub_within_10' : 'sub_within_20'),
    ),
  ];
}
