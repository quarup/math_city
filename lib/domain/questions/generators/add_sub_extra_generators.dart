import 'dart:math';

import 'package:math_city/domain/questions/count_of.dart';
import 'package:math_city/domain/questions/diagram_spec.dart';
import 'package:math_city/domain/questions/distractors.dart';
import 'package:math_city/domain/questions/generated_question.dart';
import 'package:math_city/domain/questions/generators/add_sub_generators.dart';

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
    steps: _countOnSteps(n),
  );
}

/// Walk-through of `count_within_1000`: the ones digit goes up by one
/// and the rest stays; after a 9 the last two digits are bumped together
/// and the hundreds put back.
List<WalkthroughStep> _countOnSteps(int n) {
  final next = n + 1;
  final sequence = '${n - 1}, $n, ?';
  final ones = n % 10;
  if (ones != 9) {
    return [
      WalkthroughStep(
        prompt: '$n ends in $ones. Count up 1. What comes after $ones?',
        answer: '${ones + 1}',
        distractors: _distinctIntStrings(ones + 1, [
          if (ones > 0) '${ones - 1}', // counted down
          '$ones', // stayed
          '${ones + 2}',
        ]),
        diagram: WorkBoardSpec(
          lines: [
            WorkLine(sequence),
            WorkLine('ones digit: $ones, ?', mark: DiagramMark.asking),
          ],
        ),
      ),
      WalkthroughStep(
        prompt: 'The other digits stay the same. What number comes next?',
        answer: '$next',
        distractors: _distinctIntStrings(next, [
          '${n - 1}',
          '${n + 2}',
          '${n + 10}',
        ]),
        diagram: WorkBoardSpec(
          lines: [
            WorkLine(sequence, mark: DiagramMark.asking),
            WorkLine(
              'ones digit: $ones, ${ones + 1}',
              mark: DiagramMark.worked,
            ),
          ],
        ),
      ),
    ];
  }
  final hundreds = n ~/ 100;
  final rest = n % 100;
  final hundredsWord = hundreds == 1 ? 'hundred' : 'hundreds';
  return [
    WalkthroughStep(
      prompt:
          '$n is $hundreds $hundredsWord and $rest. '
          'What is one more than $rest?',
      answer: '${rest + 1}',
      distractors: _distinctIntStrings(rest + 1, [
        '${rest - 9}', // ones back to 0, tens not bumped
        '${rest + 11}',
        '${rest - 1}',
      ]),
      diagram: WorkBoardSpec(
        lines: [
          WorkLine(sequence),
          WorkLine('$rest + 1 = ?', mark: DiagramMark.asking),
        ],
      ),
    ),
    WalkthroughStep(
      prompt: 'Put the $hundreds $hundredsWord back. What number comes next?',
      answer: '$next',
      distractors: _distinctIntStrings(next, [
        '${n - 9}',
        '${n - 1}',
        '${n + 11}',
      ]),
      diagram: WorkBoardSpec(
        lines: [
          WorkLine(sequence),
          WorkLine('$rest + 1 = ${rest + 1}', mark: DiagramMark.worked),
          WorkLine(
            '${hundreds * 100} + ${rest + 1} = ?',
            mark: DiagramMark.asking,
          ),
        ],
      ),
    ),
  ];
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
    steps: _evenOddSteps(n),
  );
}

/// Walk-through of `even_odd`: find the last digit (for a two-digit
/// number), set that many counters out in pairs and see whether one has
/// no partner, then name it.
List<WalkthroughStep> _evenOddSteps(int n) {
  final isEven = n.isEven;
  final last = n % 10;
  final twoDigit = n >= 10;
  final rule =
      'All in pairs is even, one left over is odd. '
      'So\u00A0what is\u00A0$n?';
  WalkthroughStep verdict(String prompt, {DiagramSpec? diagram}) =>
      WalkthroughStep(
        prompt: prompt,
        answer: isEven ? 'Even' : 'Odd',
        distractors: [
          if (isEven) 'Odd' else 'Even',
          'Both even and odd',
          'Neither',
        ],
        entry: StepEntry.choices,
        answerFormat: AnswerFormat.string,
        diagram: diagram,
      );
  final lastDigit = WalkthroughStep(
    prompt: 'Only the last digit decides. What is the last digit?',
    answer: '$last',
    distractors: _distinctIntStrings(last, ['${n ~/ 10}', '$n']),
    entry: StepEntry.keypad,
    diagram: WorkBoardSpec(
      lines: [WorkLine('$n', mark: DiagramMark.asking)],
    ),
  );
  if (last == 0) {
    return [
      lastDigit,
      verdict(
        'Full tens are all in pairs. $rule',
        diagram: WorkBoardSpec(
          lines: [
            WorkLine('$n'),
            const WorkLine('last digit: 0', mark: DiagramMark.worked),
          ],
        ),
      ),
    ];
  }
  final paired = last - last % 2;
  return [
    if (twoDigit) lastDigit,
    WalkthroughStep(
      prompt: last == 1
          ? 'Here is 1 counter. Is it left without a partner?'
          : 'Here are $last counters in pairs. '
                'Is one left without a partner?',
      answer: isEven ? 'No' : 'Yes',
      distractors: [if (isEven) 'Yes' else 'No'],
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: AreaGridSpec.count(
        cols: 2,
        count: last,
        askingObjects: last,
        separateRows: true,
      ),
    ),
    verdict(
      rule,
      diagram: AreaGridSpec.count(
        cols: 2,
        count: last,
        countedObjects: paired,
        askingObjects: last - paired,
        separateRows: true,
      ),
    ),
  ];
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
    return 'Compare tens: ${countOf(lo ~/ 10, 'tens')} '
        'is less than ${countOf(hi ~/ 10, 'tens')}, '
        'so $lo < $hi.';
  }
  return 'Both have ${countOf(lo ~/ 10, 'tens')}, so compare ones: '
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
    // One look at a frame of ten: the counted ones and the empty places.
    steps: [
      WalkthroughStep(
        prompt:
            '$n of the 10 ${n == 1 ? 'is' : 'are'} green. '
            'How many more make 10?',
        answer: '$correct',
        distractors: _distinctIntStrings(correct, [
          '$n',
          '${correct + 1}',
          '${correct - 1}',
        ]),
        diagram: AreaGridSpec.count(
          cols: 5,
          count: 10,
          countedObjects: n,
          askingObjects: correct,
        ),
      ),
    ],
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
    // Work out the left side, then compare it with the right side.
    steps: [
      WalkthroughStep(
        prompt: 'Work out the left side. What do $a and $b make?',
        answer: '$realSum',
        distractors: _distinctIntStrings(realSum, [
          '${realSum + 1}',
          '${realSum - 1}',
          '${(a - b).abs()}',
        ]),
        // The question is True or False, so its block is never typed.
        entry: StepEntry.choices,
        diagram: WorkBoardSpec(
          lines: [
            WorkLine('$a + $b = $shownSum'),
            const WorkLine('left side = ?', mark: DiagramMark.asking),
          ],
        ),
        practices: 'add_within_20',
      ),
      WalkthroughStep(
        prompt: 'Both sides must be the same amount. Is the equation true?',
        answer: isTrue ? 'True' : 'False',
        distractors: [if (isTrue) 'False' else 'True'],
        entry: StepEntry.choices,
        answerFormat: AnswerFormat.string,
        diagram: WorkBoardSpec(
          lines: [
            WorkLine('$a + $b = $shownSum', mark: DiagramMark.asking),
            WorkLine('left side = $realSum', mark: DiagramMark.worked),
            WorkLine('right side = $shownSum'),
          ],
        ),
      ),
    ],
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
    // What changed and what stayed, then the sum read off the first line.
    // Two equal addends leave nothing to compare.
    steps: [
      if (a != b)
        WalkthroughStep(
          prompt: 'Look at both sums. What is different in the second one?',
          answer: 'Only the order',
          distractors: const ['The numbers', 'The + sign'],
          entry: StepEntry.choices,
          answerFormat: AnswerFormat.string,
          diagram: WorkBoardSpec(
            lines: [
              WorkLine('$a + $b = $sum'),
              WorkLine('$b + $a = ?', mark: DiagramMark.asking),
            ],
          ),
        ),
      WalkthroughStep(
        prompt: a == b
            ? 'Both sums add the same numbers. What is the sum?'
            : 'Same numbers, other order: same sum. What is it?',
        answer: '$sum',
        distractors: _distinctIntStrings(sum, [
          '${a + b - 1}',
          '$a',
          '$b',
        ]),
        diagram: WorkBoardSpec(
          lines: [
            WorkLine('$a + $b = $sum'),
            WorkLine('$b + $a = ?', mark: DiagramMark.asking),
          ],
        ),
      ),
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
    steps: additionFactSteps(a, b),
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
  final tensLine =
      '${countOf(a ~/ 10, 'tens')} − ${countOf(b ~/ 10, 'tens')} '
      '= ${countOf((a - b) ~/ 10, 'tens')} = $correct.';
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
      tensLine,
    ],
    steps: subtractionFactSteps(a, b),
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
    steps: _mentalTenHundredSteps(base, delta, isAdd: isAdd),
  );
}

/// Walk-through of `mental_add_10_or_100`: one digit changes (the tens
/// for 10, the hundreds for 100) and the others stay. Where the tens
/// digit would pass 9 or 0 (397 + 10, 405 − 10) the number is read as
/// "39 tens and 7 ones" instead.
List<WalkthroughStep> _mentalTenHundredSteps(
  int base,
  int delta, {
  required bool isAdd,
}) {
  final op = isAdd ? '+' : '−';
  final correct = isAdd ? base + delta : base - delta;
  final problem = '$base $op $delta = ?';
  final isTens = delta == 10;
  String units(int n) =>
      isTens ? (n == 1 ? 'ten' : 'tens') : (n == 1 ? 'hundred' : 'hundreds');
  final digit = isTens ? base ~/ 10 % 10 : base ~/ 100;
  final crosses = isTens && (isAdd ? digit == 9 : digit == 0);
  // The number of tens (or hundreds) before and after.
  final before = crosses ? base ~/ 10 : digit;
  final after = isAdd ? before + 1 : before - 1;
  final ones = base % 10;
  final onesWord = ones == 1 ? 'one' : 'ones';
  final working = '$before ${units(before)} $op 1 ${units(1)}';
  return [
    WalkthroughStep(
      prompt: crosses
          ? (ones == 0
                ? '$base is $before tens. How many tens now?'
                : '$base is $before tens and $ones $onesWord. '
                      'How many tens now?')
          : 'Only the ${units(2)} digit changes. It is $before. '
                'What does it become?',
      answer: '$after',
      distractors: _distinctIntStrings(after, [
        if (!isAdd || before > 0) '${isAdd ? before - 1 : before + 1}',
        '$before', // unchanged
        if (isAdd || before > 1) '${isAdd ? before + 2 : before - 2}',
      ]),
      diagram: WorkBoardSpec(
        lines: [
          WorkLine(problem),
          WorkLine('$working = ? ${units(2)}', mark: DiagramMark.asking),
        ],
      ),
    ),
    WalkthroughStep(
      prompt: crosses
          ? (ones == 0
                ? '$after tens is what number?'
                : '$after tens and $ones $onesWord. '
                      'What number is that?')
          : (after == 0
                ? 'No ${units(2)} are left, only the rest. What is the answer?'
                : 'The other digits stay the same. What is the answer?'),
      answer: '$correct',
      distractors: _distinctIntStrings(correct, [
        '${isAdd ? base - delta : base + delta}', // wrong direction
        '${isAdd ? base + 1 : base - 1}', // confused 10/100 with 1
        '${isAdd ? base + 110 - delta : base - 110 + delta}', // other place
      ]),
      diagram: WorkBoardSpec(
        lines: [
          WorkLine(problem, mark: DiagramMark.asking),
          WorkLine(
            '$working = $after ${units(after)}',
            mark: DiagramMark.worked,
          ),
        ],
      ),
    ),
  ];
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
