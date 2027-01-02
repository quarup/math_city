import 'dart:math';

import 'package:math_city/domain/questions/diagram_spec.dart';
import 'package:math_city/domain/questions/distractors.dart';
import 'package:math_city/domain/questions/generated_question.dart';

/// Signed-integer arithmetic generators.
///
/// Display conventions (consistent with kid-textbook style):
///   * Leading operand: bare sign for negatives ("−5 + 3").
///   * Trailing operand: parens around negatives ("5 + (−3)") so the
///     operator and the sign are visually distinct.
///   * Answer: bare sign for negatives ("−2").

const _minus = '−'; // U+2212 minus sign (matches add_sub_generators)

String _signedNoParens(int n) => n >= 0 ? '$n' : '$_minus${-n}';
String _signed(int n) => n >= 0 ? '$n' : '($_minus${-n})';

/// Returns three string distractors for a signed integer answer.
/// Strategy: sign-flipped misconception + nearby integers, distinct,
/// never equal to the correct answer.
List<String> _signedDistractors(int correct, Random rand) {
  final candidates = <int>{
    -correct,
    correct + 1,
    correct - 1,
    correct + 2,
    correct - 2,
    correct + 5,
    correct - 5,
  }..remove(correct);
  for (var i = 3; candidates.length < 3; i++) {
    candidates.add(correct + i * 3);
  }
  final list = candidates.toList()..shuffle(rand);
  return list.take(3).map(_signedNoParens).toList();
}

// ─────────────────────────────────────────────────────────────────────────
// Generators
// ─────────────────────────────────────────────────────────────────────────

GeneratedQuestion _binaryOpQuestion({
  required String conceptId,
  required String op, // visible operator: "+", "−", "×", "÷"
  required int a,
  required int b,
  required int correct,
  required Random rand,
  required List<WalkthroughStep> steps,
}) {
  final line =
      '${_signedNoParens(a)} $op ${_signed(b)} = '
      '${_signedNoParens(correct)}';
  // Lead with the sign rule the wrong answer missed, then the worked line.
  final rule = switch (op) {
    '+' =>
      'Same signs: add and keep the sign. '
          "Different signs: subtract and take the bigger number's sign.",
    '−' => 'Subtracting a number means adding its opposite.',
    _ =>
      'Same signs give a positive answer; '
          'different signs give a negative one.',
  };
  return GeneratedQuestion(
    conceptId: conceptId,
    prompt: '${_signedNoParens(a)} $op ${_signed(b)} = ?',
    correctAnswer: _signedNoParens(correct),
    distractors: _signedDistractors(correct, rand),
    explanation: [rule, line],
    steps: steps,
  );
}

/// [stepDistractors] for a signed answer, written with the "−" sign.
List<String> _signedStepDistractors(int correct, List<int> slips) => [
  for (final d in stepDistractors(slips, answer: correct))
    d.replaceFirst('-', _minus),
];

/// A step that asks for a signed number, with [lines] on the board.
WalkthroughStep _signedStep(
  String prompt,
  int answer,
  List<int> slips,
  List<WorkLine> lines, {
  String? practices,
}) => WalkthroughStep(
  prompt: prompt,
  answer: _signedNoParens(answer),
  distractors: _signedStepDistractors(answer, slips),
  diagram: WorkBoardSpec(lines: lines),
  practices: practices,
);

/// A step answered by picking one of a few words or expressions.
WalkthroughStep _pickStep(
  String prompt,
  String answer,
  List<String> others,
  List<WorkLine> lines,
) => WalkthroughStep(
  prompt: prompt,
  answer: answer,
  distractors: others,
  entry: StepEntry.choices,
  answerFormat: AnswerFormat.string,
  diagram: WorkBoardSpec(lines: lines),
);

/// The steps that work out [a] + [b], neither of them 0, under the lines
/// already on the board. Same signs: add the sizes, give back the sign.
/// Different signs: which is farther from 0, take the sizes apart, give it
/// that number's sign.
List<WalkthroughStep> _signedSumSteps(int a, int b, List<WorkLine> given) {
  final sum = a + b;
  final sizeA = a.abs();
  final sizeB = b.abs();
  final sumText = '${_signedNoParens(a)} + ${_signed(b)}';
  const asking = DiagramMark.asking;
  const worked = DiagramMark.worked;

  if ((a > 0) == (b > 0)) {
    final total = sizeA + sizeB;
    final sizes = WorkLine('$sizeA + $sizeB = $total', mark: worked);
    final practices = total <= 20 ? 'add_within_20' : null;
    if (a > 0) {
      return [
        _signedStep(
          'Both are positive, so just add. What is $sumText?',
          sum,
          [
            sizeA - sizeB,
            -sum,
          ],
          [...given, const WorkLine('= ?', mark: asking)],
          practices: practices,
        ),
      ];
    }
    return [
      _signedStep(
        'Leave the signs off for now. Add the two numbers.',
        total,
        [
          (sizeA - sizeB).abs(),
          total + 1,
          total - 1,
        ],
        [...given, WorkLine('$sizeA + $sizeB = ?', mark: asking)],
        practices: practices,
      ),
      _signedStep(
        'Both are negative, so the answer is too. What is it?',
        sum,
        [
          total,
          a - b,
          sum + 1,
        ],
        [...given, sizes, const WorkLine('answer = ?', mark: asking)],
      ),
    ];
  }

  final aText = _signedNoParens(a);
  final bText = _signedNoParens(b);
  const same = 'they are the same';
  final farther = sizeA == sizeB
      ? same
      : sizeA > sizeB
      ? aText
      : bText;
  final pick = _pickStep(
    'Which number is farther from 0: $aText or $bText?',
    farther,
    [aText, bText, same].where((c) => c != farther).toList(),
    [...given, const WorkLine('farther from 0: ?', mark: asking)],
  );
  if (sizeA == sizeB) {
    return [
      pick,
      _signedStep(
        'Opposites cancel each other out. What is $sumText?',
        0,
        [
          sizeA + sizeB,
          -(sizeA + sizeB),
          sizeA,
        ],
        [
          ...given,
          WorkLine('both are $sizeA from 0', mark: worked),
          const WorkLine('answer = ?', mark: asking),
        ],
      ),
    ];
  }
  final big = max(sizeA, sizeB);
  final small = min(sizeA, sizeB);
  final left = big - small;
  final fartherLine = WorkLine('farther from 0: $farther', mark: worked);
  return [
    pick,
    _signedStep(
      'The $small cancels part of the $big. How much is left?',
      left,
      [big + small, left + 1, left - 1],
      [
        ...given,
        fartherLine,
        WorkLine('$big − $small = ?', mark: asking),
      ],
      practices: 'sub_within_20',
    ),
    _signedStep(
      'The answer takes the sign of $farther. What is it?',
      sum,
      [-sum, a - b, b - a],
      [
        ...given,
        fartherLine,
        WorkLine('$big − $small = $left', mark: worked),
        const WorkLine('answer = ?', mark: asking),
      ],
    ),
  ];
}

/// Walk-through for [a] + [b].
List<WalkthroughStep> _integersAddSteps(int a, int b) {
  final text = '${_signedNoParens(a)} + ${_signed(b)}';
  final problem = [WorkLine(text)];
  if (a != 0 && b != 0) return _signedSumSteps(a, b, problem);
  final other = a == 0 ? b : a;
  return [
    _signedStep(
      'Adding 0: by how much does ${_signedNoParens(other)} change?',
      0,
      [other.abs(), 1],
      [...problem, const WorkLine('change = ?', mark: DiagramMark.asking)],
    ),
    _signedStep(
      'So what is $text?',
      a + b,
      [-(a + b), 0],
      [
        ...problem,
        const WorkLine('change = 0', mark: DiagramMark.worked),
        const WorkLine('answer = ?', mark: DiagramMark.asking),
      ],
    ),
  ];
}

/// Walk-through for [a] − [b]: turn it into adding the opposite, then add.
List<WalkthroughStep> _integersSubtractSteps(int a, int b) {
  final aText = _signedNoParens(a);
  final text = '$aText $_minus ${_signed(b)}';
  final problem = WorkLine(text);
  const asking = DiagramMark.asking;
  const worked = DiagramMark.worked;
  if (b == 0) {
    return [
      _signedStep(
        'Taking away 0: by how much does $aText change?',
        0,
        [
          a.abs(),
          1,
        ],
        [problem, const WorkLine('change = ?', mark: asking)],
      ),
      _signedStep(
        'So what is $text?',
        a,
        [-a, 0],
        [
          problem,
          const WorkLine('change = 0', mark: worked),
          const WorkLine('answer = ?', mark: asking),
        ],
      ),
    ];
  }
  final opposite = -b;
  final rewritten = '$aText + ${_signed(opposite)}';
  final oppositeLine = WorkLine(
    'opposite of ${_signedNoParens(b)} is ${_signedNoParens(opposite)}',
    mark: worked,
  );
  // One line from here on: a phone with the number pad up has room for
  // four lines at most, and the sum needs three of its own.
  final rewrittenLine = WorkLine('$text = $rewritten', mark: worked);
  return [
    _signedStep(
      'What is the opposite of ${_signedNoParens(b)}?',
      opposite,
      [b, 0],
      [
        problem,
        const WorkLine('opposite: ?', mark: asking),
      ],
    ),
    _pickStep(
      'Add the opposite instead. Which sum means the same?',
      rewritten,
      <String>{
        '$aText + ${_signed(b)}',
        '${_signedNoParens(-a)} + ${_signed(opposite)}',
        '${_signedNoParens(b)} + ${_signed(a)}',
      }.where((c) => c != rewritten).take(3).toList(),
      [oppositeLine, WorkLine('$text = ?', mark: asking)],
    ),
    if (a == 0)
      _signedStep(
        'Adding to 0. What is $rewritten?',
        opposite,
        [b, 0],
        [rewrittenLine, const WorkLine('answer = ?', mark: asking)],
      )
    else
      ..._signedSumSteps(a, opposite, [rewrittenLine]),
  ];
}

/// Walk-through for a signed × or ÷: the sign first, then the fact.
List<WalkthroughStep> _integersTimesSteps(String op, int a, int b, int result) {
  final aText = _signedNoParens(a);
  final bText = _signedNoParens(b);
  final text = '$aText $op ${_signed(b)}';
  final problem = WorkLine(text);
  const asking = DiagramMark.asking;
  const worked = DiagramMark.worked;
  final signs = (a < 0) == (b < 0) ? 'the same' : 'different';
  final sign = result < 0 ? 'negative' : 'positive';
  final sizes = '${a.abs()} $op ${b.abs()}';
  final size = result.abs();
  return [
    _pickStep(
      'Look at $aText and $bText. Are their signs the same or different?',
      // Longer than the grid's nine letters: a word beside its speaker
      // button breaks mid-word there.
      '$signs signs',
      [if (signs == 'different') 'the same signs' else 'different signs'],
      [problem, const WorkLine('signs: ?', mark: asking)],
    ),
    _pickStep(
      'Same signs: positive answer. Different signs: negative. '
          'Which is this?',
      '$sign answer',
      [if (sign == 'negative') 'positive answer' else 'negative answer'],
      [
        problem,
        WorkLine('signs: $signs', mark: worked),
        const WorkLine('answer is: ?', mark: asking),
      ],
    ),
    _signedStep(
      'Now leave the signs off and work out the number.',
      size,
      [
        if (op == '×') a.abs() + b.abs() else a.abs() - b.abs(),
        size + 1,
        size - 1,
      ],
      [
        problem,
        WorkLine('answer is $sign', mark: worked),
        WorkLine('$sizes = ?', mark: asking),
      ],
      practices: op == '×' ? 'mult_facts_within_100' : 'div_facts_within_100',
    ),
    _signedStep(
      result < 0
          ? 'Put the sign on. What is the answer?'
          : 'A positive answer needs no sign. What is it?',
      result,
      [-result],
      [
        problem,
        WorkLine('answer is $sign', mark: worked),
        WorkLine('$sizes = $size', mark: worked),
        const WorkLine('answer = ?', mark: asking),
      ],
    ),
  ];
}

/// `−20 ≤ a, b ≤ 20`; addition. At least one operand is negative (we
/// already cover purely-positive addition elsewhere).
GeneratedQuestion integersAdd(Random rand) {
  int a;
  int b;
  do {
    a = rand.nextInt(41) - 20; // −20..20
    b = rand.nextInt(41) - 20;
  } while (a >= 0 && b >= 0);
  return _binaryOpQuestion(
    conceptId: 'integers_add',
    op: '+',
    a: a,
    b: b,
    correct: a + b,
    rand: rand,
    steps: _integersAddSteps(a, b),
  );
}

/// `−20 ≤ a, b ≤ 20`; subtraction. At least one operand is negative so
/// each problem genuinely exercises sign rules.
GeneratedQuestion integersSubtract(Random rand) {
  int a;
  int b;
  do {
    a = rand.nextInt(41) - 20;
    b = rand.nextInt(41) - 20;
  } while (a >= 0 && b >= 0);
  return _binaryOpQuestion(
    conceptId: 'integers_subtract',
    op: _minus,
    a: a,
    b: b,
    correct: a - b,
    rand: rand,
    steps: _integersSubtractSteps(a, b),
  );
}

/// Random pick between × and ÷ on signed integers. Multiplication
/// operands ∈ [−9, 9]\{0, ±1}; division generated as quotient × divisor
/// for exact results.
GeneratedQuestion integersMultiplyDivide(Random rand) {
  final isMult = rand.nextBool();

  int pickFactor() {
    int v;
    do {
      v = rand.nextInt(19) - 9; // −9..9
    } while (v == 0 || v == 1 || v == -1);
    return v;
  }

  if (isMult) {
    final a = pickFactor();
    final b = pickFactor();
    // Require at least one negative — purely positive cases are already
    // covered by mult_facts_within_100.
    final aSigned = (a >= 0 && b >= 0) ? -a : a;
    return _binaryOpQuestion(
      conceptId: 'integers_multiply_divide',
      op: '×',
      a: aSigned,
      b: b,
      correct: aSigned * b,
      rand: rand,
      steps: _integersTimesSteps('×', aSigned, b, aSigned * b),
    );
  }
  // Division — generate as divisor × quotient so result is exact.
  final divisor = pickFactor();
  final quotient = pickFactor();
  // Ensure at least one negative.
  final dSigned = (divisor >= 0 && quotient >= 0) ? -divisor : divisor;
  final dividend = dSigned * quotient;
  return _binaryOpQuestion(
    conceptId: 'integers_multiply_divide',
    op: '÷',
    a: dividend,
    b: dSigned,
    correct: quotient,
    rand: rand,
    steps: _integersTimesSteps('÷', dividend, dSigned, quotient),
  );
}

// ─────────────────────────────────────────────────────────────────────────
// absolute_value (Grade 6)
// ─────────────────────────────────────────────────────────────────────────

/// "What is |−7|?" → 7. Picks a non-zero integer; positive half the
/// time, negative the other half so the kid sees both cases.
GeneratedQuestion absoluteValue(Random rand) {
  final magnitude = rand.nextInt(19) + 1; // 1..19
  final isNeg = rand.nextBool();
  final value = isNeg ? -magnitude : magnitude;
  final shown = _signedNoParens(value);
  final correct = '$magnitude';

  final distractors = <String>{
    // Misconception: kept the sign.
    if (isNeg) _signedNoParens(value),
    // Misconception: flipped a positive to negative.
    if (!isNeg) _signedNoParens(-value),
    // Off-by-one.
    '${magnitude + 1}',
    '${magnitude > 1 ? magnitude - 1 : magnitude + 2}',
    '${magnitude + 2}',
  }.where((s) => s != correct).take(3).toList();

  return GeneratedQuestion(
    conceptId: 'absolute_value',
    prompt: 'What is |$shown|?',
    correctAnswer: correct,
    distractors: distractors,
    steps: _absoluteValueSteps(value),
    explanation: [
      'Absolute value = distance from 0 — always ≥ 0.',
      '|$shown| = $magnitude.',
    ],
  );
}

/// A number line around 0 with [value] named under its tick, for the
/// steps of `absolute_value` and `opposites_and_zero`. Ten each way where
/// that holds the number, so the steps can be counted; twenty otherwise.
NumberLineSpec _aroundZeroLine(
  int value, {
  List<NumberLineSpan> spans = const [],
  List<NumberLineTick> ticks = const [],
}) {
  final reach = value.abs() <= 10 ? 10 : 20;
  return NumberLineSpec(
    min: -reach,
    max: reach,
    divisions: 2 * reach,
    // Tens to count from. None right beside the number or its opposite:
    // a "?" under 9 next to a "10" reads as "? 10".
    labelledValues: [
      for (var v = -reach; v <= reach; v += 10)
        if ((v.abs() - value.abs()).abs() != 1) v,
    ],
    markedPoints: [value],
    spans: spans,
    ticks: [
      NumberLineTick(value: value, label: _signedNoParens(value)),
      ...ticks,
    ],
  );
}

/// Which side of 0, then how far: the distance is the absolute value.
List<WalkthroughStep> _absoluteValueSteps(int value) {
  final shown = _signedNoParens(value);
  final size = value.abs();
  final side = value < 0 ? 'left' : 'right';
  return [
    WalkthroughStep(
      prompt: 'Find $shown on the line. Which side of 0 is it on?',
      answer: side,
      distractors: [if (value < 0) 'right' else 'left'],
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: _aroundZeroLine(value),
    ),
    WalkthroughStep(
      prompt: '|$shown| is how far $shown is from 0. How many steps is that?',
      answer: '$size',
      distractors: _signedStepDistractors(size, [-size, size + 1, size - 1]),
      diagram: _aroundZeroLine(
        value,
        spans: [
          NumberLineSpan(
            from: 0,
            to: value,
            mark: DiagramMark.asking,
            label: '? steps',
          ),
        ],
      ),
    ),
  ];
}

// ─────────────────────────────────────────────────────────────────────────
// opposites_and_zero (Grade 6)
// ─────────────────────────────────────────────────────────────────────────

/// "What is the opposite of −7?" → 7. Special case: opposite of 0 is 0.
GeneratedQuestion oppositesAndZero(Random rand) {
  // Avoid 0 most of the time — too trivial. Include it ~10% to teach
  // that the opposite of 0 is 0.
  late int value;
  if (rand.nextDouble() < 0.1) {
    value = 0;
  } else {
    final magnitude = rand.nextInt(19) + 1;
    value = rand.nextBool() ? -magnitude : magnitude;
  }
  final shown = _signedNoParens(value);
  final correct = _signedNoParens(-value);

  final distractors = <String>{
    // Misconception: gave the same value back.
    shown,
    // Misconception: absolute value.
    '${value.abs()}',
    // Off-by-one.
    _signedNoParens(-value + 1),
    _signedNoParens(-value - 1),
  }.where((s) => s != correct).take(3).toList();

  return GeneratedQuestion(
    conceptId: 'opposites_and_zero',
    prompt: 'What is the opposite of $shown?',
    correctAnswer: correct,
    distractors: distractors,
    steps: _oppositeSteps(value),
    explanation: [
      'Opposite means same magnitude, flipped sign.',
      'Opposite of $shown is $correct.',
    ],
  );
}

/// How far from 0, then the number that far on the other side.
/// 0 has no sides: it is its own opposite.
List<WalkthroughStep> _oppositeSteps(int value) {
  final shown = _signedNoParens(value);
  final size = value.abs();
  final problem = WorkLine('opposite of $shown');
  const asking = DiagramMark.asking;
  const worked = DiagramMark.worked;
  if (value == 0) {
    return [
      _signedStep(
        'How many steps is it from 0 to 0?',
        0,
        [1, 10],
        [
          problem,
          const WorkLine('distance = ?', mark: asking),
        ],
      ),
      _signedStep(
        'The opposite is just as far from 0. What is it?',
        0,
        [
          1,
          -1,
        ],
        [
          problem,
          const WorkLine('distance = 0', mark: worked),
          const WorkLine('opposite = ?', mark: asking),
        ],
      ),
    ];
  }
  final walked = NumberLineSpan(
    from: 0,
    to: value,
    mark: DiagramMark.worked,
    label: '$size steps',
  );
  return [
    WalkthroughStep(
      prompt: 'How many steps is $shown from 0?',
      answer: '$size',
      distractors: _signedStepDistractors(size, [-size, size + 1, size - 1]),
      diagram: _aroundZeroLine(
        value,
        spans: [
          NumberLineSpan(from: 0, to: value, mark: asking, label: '? steps'),
        ],
      ),
      practices: 'absolute_value',
    ),
    WalkthroughStep(
      prompt:
          'The opposite is just as far on the other side of 0. '
          'Which number is it?',
      answer: _signedNoParens(-value),
      distractors: _signedStepDistractors(-value, [
        value,
        -value + 1,
        -value - 1,
      ]),
      diagram: _aroundZeroLine(
        value,
        spans: [
          walked,
          NumberLineSpan(
            from: 0,
            to: -value,
            mark: asking,
            label: '$size steps',
          ),
        ],
        ticks: [NumberLineTick(value: -value, mark: asking, label: '?')],
      ),
    ),
  ];
}
