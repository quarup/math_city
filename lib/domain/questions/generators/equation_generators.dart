import 'dart:math';

import 'package:math_city/domain/questions/distractors.dart';
import 'package:math_city/domain/questions/generated_question.dart';

/// Order-of-operations + expression-evaluation + one-/two-step-equation
/// generators (Grades 5–7).
///
/// All math is integer-only. Division is generated as
/// `dividend = quotient × divisor` for exact integer answers. The minus
/// sign for negative results uses U+2212 to match the other generator
/// families' convention.

const _minus = '−'; // U+2212

// ─────────────────────────────────────────────────────────────────────────
// Shared helpers
// ─────────────────────────────────────────────────────────────────────────

/// `5x`, `−3x`, and plain `x` or `−x` where the number would be 1.
String _term(int k, String letter) => switch (k) {
  1 => letter,
  -1 => '$_minus$letter',
  _ => '${_signed(k)}$letter',
};

String _signed(int n) => n >= 0 ? '$n' : '$_minus${-n}';

/// Three distinct signed-integer-string distractors that differ from
/// [correct].
List<String> _intDistractors(
  int correct,
  List<String> candidates,
  Random rand,
) {
  final out = <String>[];
  final seen = <String>{_signed(correct)};
  for (final c in candidates) {
    if (out.length >= 3) break;
    if (seen.add(c)) out.add(c);
  }
  for (var i = 1; out.length < 3 && i < 30; i++) {
    for (final delta in <int>[i, -i]) {
      final s = _signed(correct + delta);
      if (seen.add(s)) out.add(s);
      if (out.length >= 3) break;
    }
  }
  return out.take(3).toList();
}

// ─────────────────────────────────────────────────────────────────────────
// order_of_operations_no_exp (Grade 5)
// ─────────────────────────────────────────────────────────────────────────

/// Wrong choices for a walk-through step with a whole-number answer, from
/// the [slips] a kid would make, with the typeset minus sign.
List<String> _eqStepWrong(int answer, List<int> slips) => [
  for (final d in stepDistractors(
    slips.where((s) => answer < 0 || s >= 0),
    answer: answer,
  ))
    d.replaceFirst('-', _minus),
];

/// The fact concept a walk-through step `x op y` practices, if it is one.
String? _eqStepPractices(int x, String op, int y) {
  if (x < 0 || y < 0) return null;
  return switch (op) {
    '+' when x + y <= 20 => 'add_within_20',
    '−' when x <= 20 && x >= y => 'sub_within_20',
    '×' when x <= 10 && y <= 10 => 'mult_facts_within_100',
    '÷' when y >= 1 && y <= 10 && x % y == 0 && x ~/ y <= 10 =>
      'div_facts_within_100',
    _ => null,
  };
}

/// "3 + 4 × 2 = ?" → 11. Three-operand expressions where the FIRST
/// operator is + or − and the SECOND is × or ÷ — the only ordering
/// where naive left-to-right evaluation gives a different (wrong)
/// answer, so every item actually tests precedence. Forms like
/// "12 × 8 + 4" evaluate the same either way and taught nothing.
/// Division only when the kid would actually get an exact integer;
/// subtraction only when the result stays ≥ 0.
GeneratedQuestion orderOfOperationsNoExp(Random rand) {
  const addSub = <String>['+', '−'];
  const multDiv = <String>['×', '÷'];
  // Re-roll until we get a tractable expression.
  late int a;
  late int b;
  late int c;
  late String op1;
  late String op2;
  late int answer;
  late int wrongAnswer;
  var attempts = 0;
  while (true) {
    attempts++;
    a = rand.nextInt(19) + 2; // 2..20
    b = rand.nextInt(9) + 2; // 2..10
    c = rand.nextInt(9) + 2; // 2..10
    op1 = addSub[rand.nextInt(addSub.length)];
    op2 = multDiv[rand.nextInt(multDiv.length)];
    // op2 always binds tighter (op1 ∈ {+,−}, op2 ∈ {×,÷}): compute
    // (b op2 c) first, then a op1 ?.
    final bc = _apply(b, op2, c);
    if (bc == null) continue;
    final res = _apply(a, op1, bc);
    if (res == null || res < 0) continue;
    // Left-to-right wrong: (a op1 b) op2 c.
    final ab = _apply(a, op1, b);
    if (ab == null) continue;
    final left = _apply(ab, op2, c);
    if (left == null) continue;
    answer = res;
    wrongAnswer = left;
    // Want the wrong answer to be different from the right answer so
    // the misconception distractor is meaningful.
    if (answer != wrongAnswer && answer <= 200) break;
    if (attempts > 80) break;
  }

  // Walk-through: pick the part that goes first, do it, then finish.
  const asking = DiagramMark.asking;
  const worked = DiagramMark.worked;
  final problem = WorkLine('$a $op1 $b $op2 $c');
  final first = _apply(b, op2, c)!;
  final firstDone = WorkLine('$b $op2 $c = $first', mark: worked);
  final steps = [
    WalkthroughStep(
      prompt: 'Which part do you work out first?',
      answer: '$b $op2 $c',
      distractors: ['$a $op1 $b'],
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: WorkBoardSpec(lines: [problem]),
    ),
    WalkthroughStep(
      prompt: '× and ÷ come before + and −. What is this part?',
      answer: '$first',
      distractors: _eqStepWrong(first, [
        b + c,
        if (op2 == '×') b * (c - 1) else first + 1,
        if (op2 == '×') b * (c + 1) else b - c,
      ]),
      diagram: WorkBoardSpec(
        lines: [
          problem,
          WorkLine('$b $op2 $c = ?', mark: asking),
        ],
      ),
      practices: _eqStepPractices(b, op2, c),
    ),
    WalkthroughStep(
      prompt: 'Now do what is left. What is the answer?',
      answer: _signed(answer),
      distractors: _eqStepWrong(answer, [
        wrongAnswer,
        if (op1 == '+') a - first else a + first,
      ]),
      diagram: WorkBoardSpec(
        lines: [
          problem,
          firstDone,
          WorkLine('$a $op1 $first = ?', mark: asking),
        ],
      ),
      practices: _eqStepPractices(a, op1, first),
    ),
  ];

  return GeneratedQuestion(
    conceptId: 'order_of_operations_no_exp',
    prompt: '$a $op1 $b $op2 $c = ?',
    correctAnswer: _signed(answer),
    distractors: _intDistractors(answer, <String>[
      _signed(wrongAnswer), // ignored precedence
    ], rand),
    steps: steps,
    explanation: [
      '× and ÷ before + and −.',
      '$a $op1 $b $op2 $c = ${_signed(answer)}.',
    ],
  );
}

int _prec(String op) => (op == '×' || op == '÷') ? 2 : 1;

int? _apply(int x, String op, int y) {
  switch (op) {
    case '+':
      return x + y;
    case '−':
      return x - y;
    case '×':
      return x * y;
    case '÷':
      if (y == 0 || x % y != 0) return null;
      return x ~/ y;
  }
  return null;
}

// ─────────────────────────────────────────────────────────────────────────
// nested_grouping (Grade 5)
// ─────────────────────────────────────────────────────────────────────────

/// "(3 + 4) × 2 = ?" → 14. Parenthesised pair followed (or preceded)
/// by an operator and a third operand. The parens always change the
/// outcome — otherwise the question doesn't exercise grouping.
GeneratedQuestion nestedGrouping(Random rand) {
  const ops = <String>['+', '−', '×', '÷'];
  late int a;
  late int b;
  late int c;
  late String inner;
  late String outer;
  late bool parenOnLeft;
  late int answer;
  late int withoutParens;
  var attempts = 0;
  while (true) {
    attempts++;
    a = rand.nextInt(19) + 2; // 2..20
    b = rand.nextInt(9) + 2;
    c = rand.nextInt(9) + 2;
    inner = ops[rand.nextInt(ops.length)];
    outer = ops[rand.nextInt(ops.length)];
    parenOnLeft = rand.nextBool();
    int? grouped;
    int? plain;
    if (parenOnLeft) {
      // (a inner b) outer c
      final ab = _apply(a, inner, b);
      if (ab == null) continue;
      grouped = _apply(ab, outer, c);
      // Without parens: a inner b outer c (use normal precedence).
      plain = _evalPrecedence(a, inner, b, outer, c);
    } else {
      // a outer (b inner c)
      final bc = _apply(b, inner, c);
      if (bc == null) continue;
      grouped = _apply(a, outer, bc);
      plain = _evalPrecedence(a, outer, b, inner, c);
    }
    if (grouped == null || grouped < 0 || grouped > 200) continue;
    if (plain == null) continue;
    if (grouped == plain) continue; // parens must matter
    answer = grouped;
    withoutParens = plain;
    break;
  }

  if (attempts > 80) {
    // Fallback to a deterministic safe case if generation kept rejecting.
    a = 3;
    b = 4;
    c = 2;
    inner = '+';
    outer = '×';
    parenOnLeft = true;
    answer = (a + b) * c;
    withoutParens = a + b * c;
  }

  final prompt = parenOnLeft
      ? '($a $inner $b) $outer $c = ?'
      : '$a $outer ($b $inner $c) = ?';

  // Walk-through: the parentheses, then the rest. A negative value from
  // the parentheses gets one step of its own to turn two signs into one.
  const asking = DiagramMark.asking;
  const worked = DiagramMark.worked;
  final left = parenOnLeft ? a : b;
  final right = parenOnLeft ? b : c;
  final insideText = '$left $inner $right';
  final otherText = parenOnLeft ? '$b $outer $c' : '$a $outer $b';
  final value = _apply(left, inner, right)!;
  final problem = WorkLine(prompt.replaceFirst(' = ?', ''));
  final insideDone = WorkLine(
    '$insideText = ${_signed(value)}',
    mark: worked,
  );
  // What is left once the parentheses are one number.
  final shown = value < 0 ? '($_minus${-value})' : '$value';
  var rest = parenOnLeft ? '${_signed(value)} $outer $c' : '$a $outer $shown';
  final restFirst = parenOnLeft ? value : a;
  var restOp = outer;
  var restSecond = parenOnLeft ? c : value;
  WalkthroughStep? signStep;
  // A negative inside only survives as `a − (−v)`: every other place
  // either makes the result negative or makes the parentheses not matter.
  if (value < 0) {
    restOp = '+';
    restSecond = -value;
    final same = '$a + ${-value}';
    signStep = WalkthroughStep(
      prompt: 'Which one means the same?',
      answer: same,
      distractors: ['$a $_minus ${-value}'],
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: WorkBoardSpec(
        lines: [
          problem,
          insideDone,
          WorkLine(rest, mark: asking),
        ],
      ),
    );
    rest = same;
  }
  final steps = [
    // Skipped when both pairs read the same, as in 5 − (5 − 5).
    if (insideText != otherText)
      WalkthroughStep(
        prompt: 'Which part do you work out first?',
        answer: insideText,
        distractors: [otherText],
        entry: StepEntry.choices,
        answerFormat: AnswerFormat.string,
        diagram: WorkBoardSpec(lines: [problem]),
      ),
    WalkthroughStep(
      prompt: 'Parentheses come first. What is this part?',
      answer: _signed(value),
      distractors: _eqStepWrong(value, [
        if (value < 0) -value,
        if (inner == '+') left - right else left + right,
      ]),
      diagram: WorkBoardSpec(
        lines: [
          problem,
          WorkLine('$insideText = ?', mark: asking),
        ],
      ),
      practices: _eqStepPractices(left, inner, right),
    ),
    ?signStep,
    WalkthroughStep(
      prompt: 'Now do what is left. What is the answer?',
      answer: _signed(answer),
      distractors: _eqStepWrong(answer, [withoutParens]),
      diagram: WorkBoardSpec(
        lines: [
          problem,
          insideDone,
          WorkLine('$rest = ?', mark: asking),
        ],
      ),
      practices: _eqStepPractices(restFirst, restOp, restSecond),
    ),
  ];

  return GeneratedQuestion(
    conceptId: 'nested_grouping',
    prompt: prompt,
    correctAnswer: _signed(answer),
    distractors: _intDistractors(answer, <String>[
      _signed(withoutParens), // ignored the parens entirely
    ], rand),
    steps: steps,
    explanation: [
      'Do what is inside the parentheses first:',
      if (parenOnLeft) ...[
        '$a $inner $b = ${_apply(a, inner, b)}.',
        'Then ${_apply(a, inner, b)} $outer $c = ${_signed(answer)}.',
      ] else ...[
        '$b $inner $c = ${_apply(b, inner, c)}.',
        'Then $a $outer ${_apply(b, inner, c)} = ${_signed(answer)}.',
      ],
    ],
  );
}

int? _evalPrecedence(int a, String op1, int b, String op2, int c) {
  if (_prec(op2) > _prec(op1)) {
    final bc = _apply(b, op2, c);
    if (bc == null) return null;
    return _apply(a, op1, bc);
  } else {
    final ab = _apply(a, op1, b);
    if (ab == null) return null;
    return _apply(ab, op2, c);
  }
}

// ─────────────────────────────────────────────────────────────────────────
// evaluate_expression (Grade 6)
// ─────────────────────────────────────────────────────────────────────────

/// "Evaluate 3x + 5 when x = 4" → 17. Linear form ax + b with a in
/// [2, 9], b in [1, 20], x in [2, 12].
GeneratedQuestion evaluateExpression(Random rand) {
  final a = rand.nextInt(8) + 2; // 2..9
  final b = rand.nextInt(20) + 1; // 1..20
  final x = rand.nextInt(11) + 2; // 2..12
  final answer = a * x + b;
  final correct = '$answer';

  // Misconception distractors:
  //   - added a, b, x without multiplying.
  //   - forgot the +b term.
  //   - multiplied b too.
  final candidates = <String>[
    '${a + b + x}',
    '${a * x}',
    '${a * (x + b)}',
    '${(a + b) * x}',
  ];

  // Walk-through: what ax means, multiply, add.
  const asking = DiagramMark.asking;
  const worked = DiagramMark.worked;
  final problem = WorkLine('${a}x + $b,  x = $x');
  final product = a * x;
  final substituted = WorkLine('$a × $x + $b', mark: worked);
  final steps = [
    WalkthroughStep(
      prompt: 'x is $x. What does ${a}x mean?',
      answer: '$a × $x',
      distractors: ['$a + $x', '$a$x'],
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: WorkBoardSpec(lines: [problem]),
    ),
    WalkthroughStep(
      prompt: 'Multiply first. What do you get?',
      answer: '$product',
      distractors: _eqStepWrong(product, [a + x, a * (x - 1), a * (x + 1)]),
      diagram: WorkBoardSpec(
        lines: [
          problem,
          substituted,
          WorkLine('$a × $x = ?', mark: asking),
        ],
      ),
      practices: _eqStepPractices(a, '×', x),
    ),
    WalkthroughStep(
      prompt: 'Now add the $b. What is the value?',
      answer: correct,
      distractors: _eqStepWrong(answer, [product, a * (x + b), answer - 10]),
      diagram: WorkBoardSpec(
        lines: [
          problem,
          substituted,
          WorkLine('$a × $x = $product', mark: worked),
          WorkLine('$product + $b = ?', mark: asking),
        ],
      ),
      practices: _eqStepPractices(product, '+', b),
    ),
  ];

  return GeneratedQuestion(
    conceptId: 'evaluate_expression',
    prompt: 'Evaluate ${a}x + $b when x = $x.',
    correctAnswer: correct,
    distractors: _intDistractors(answer, candidates, rand),
    steps: steps,
    explanation: [
      'Substitute x = $x: $a × $x + $b.',
      '$a × $x = ${a * x}.',
      '${a * x} + $b = $answer.',
    ],
  );
}

// ─────────────────────────────────────────────────────────────────────────
// solve_one_step_eq_addition (Grade 6)
// ─────────────────────────────────────────────────────────────────────────

/// "Solve x + 5 = 12" → 7. Two variants: addition and subtraction of a
/// known constant. Answer is always a positive integer.
GeneratedQuestion solveOneStepEqAddition(Random rand) {
  final x = rand.nextInt(19) + 2; // 2..20
  final p = rand.nextInt(19) + 2; // 2..20
  final isAddition = rand.nextBool();
  // x + p = q  → q = x + p
  // x − p = q  → q = x − p; need q ≥ 0 (allow 0).
  late int q;
  if (isAddition) {
    q = x + p;
  } else {
    q = x - p;
    if (q < 0) {
      // re-roll p smaller
      final p2 = rand.nextInt(x - 1) + 1;
      q = x - p2;
      return _buildOneStepAddition(x, p2, q, isAddition: false, rand: rand);
    }
  }
  return _buildOneStepAddition(x, p, q, isAddition: isAddition, rand: rand);
}

GeneratedQuestion _buildOneStepAddition(
  int x,
  int p,
  int q, {
  required bool isAddition,
  required Random rand,
}) {
  final op = isAddition ? '+' : _minus;
  final prompt = 'Solve for x: x $op $p = $q';
  final correct = '$x';
  final candidates = <String>[
    // Misconception: did the same op instead of inverse.
    '${isAddition ? q + p : q - p}',
    // Misconception: swapped sides without inversion.
    '${q + p}',
    '${(q - p).abs()}',
  ];
  // Walk-through: choose the move that gets x alone, then make it.
  final undo = isAddition ? 'subtract $p' : 'add $p';
  final inverse = isAddition ? _minus : '+';
  final problem = WorkLine('x $op $p = $q');
  final steps = [
    WalkthroughStep(
      prompt: 'To get x alone, what do you do to both sides?',
      answer: undo,
      distractors: [
        if (isAddition) 'add $p' else 'subtract $p',
        if (p != q) '${isAddition ? 'subtract' : 'add'} $q',
      ],
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: WorkBoardSpec(lines: [problem]),
    ),
    WalkthroughStep(
      prompt: 'Work out the right side. What is x?',
      answer: correct,
      distractors: _eqStepWrong(x, [if (isAddition) q + p else q - p]),
      diagram: WorkBoardSpec(
        lines: [
          problem,
          WorkLine('x = $q $inverse $p', mark: DiagramMark.worked),
          const WorkLine('x = ?', mark: DiagramMark.asking),
        ],
      ),
      practices: _eqStepPractices(q, inverse, p),
    ),
  ];
  return GeneratedQuestion(
    conceptId: 'solve_one_step_eq_addition',
    prompt: prompt,
    correctAnswer: correct,
    distractors: _intDistractors(x, candidates, rand),
    steps: steps,
    explanation: [
      if (isAddition)
        'Subtract $p from both sides: x = $q − $p.'
      else
        'Add $p to both sides: x = $q + $p.',
      'x = $x.',
    ],
  );
}

// ─────────────────────────────────────────────────────────────────────────
// solve_one_step_eq_mult (Grade 6)
// ─────────────────────────────────────────────────────────────────────────

/// "Solve 3x = 12" → 4. Two variants: multiplication (px = q) and
/// division (x/p = q). Always integer answers.
GeneratedQuestion solveOneStepEqMult(Random rand) {
  final p = rand.nextInt(8) + 2; // 2..9 (avoid 0, 1)
  final x = rand.nextInt(11) + 2; // 2..12
  final isMult = rand.nextBool();
  if (isMult) {
    final q = p * x;
    return _buildOneStepMult(x, p, q, isMult: true, rand: rand);
  }
  // Division form: x ÷ p = q, with x = p × q so the answer is x.
  final qActual = x;
  final xActual = p * qActual;
  return _buildOneStepMult(xActual, p, qActual, isMult: false, rand: rand);
}

GeneratedQuestion _buildOneStepMult(
  int x,
  int p,
  int q, {
  required bool isMult,
  required Random rand,
}) {
  final correct = '$x';
  final candidates = <String>[
    // Misconception: same op instead of inverse.
    '${isMult ? p * q : q ~/ (p == 0 ? 1 : p)}',
    // Misconception: subtract instead of divide.
    '${(q - p).abs()}',
    '${q + p}',
  ];
  // Walk-through: choose the move that gets x alone, then make it.
  final inverse = isMult ? '÷' : '×';
  final problem = WorkLine(isMult ? '${p}x = $q' : 'x ÷ $p = $q');
  final steps = [
    WalkthroughStep(
      prompt: isMult
          ? 'x is multiplied by $p. What undoes that on both sides?'
          : 'x is divided by $p. What undoes that on both sides?',
      answer: isMult ? 'divide by $p' : 'multiply by $p',
      distractors: [
        if (isMult) 'multiply by $p' else 'divide by $p',
        if (isMult) 'subtract $p' else 'add $p',
      ],
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: WorkBoardSpec(lines: [problem]),
    ),
    WalkthroughStep(
      prompt: 'Work out the right side. What is x?',
      answer: correct,
      distractors: _eqStepWrong(x, [
        if (isMult) q - p else q + p,
        if (!isMult) q ~/ p,
      ]),
      diagram: WorkBoardSpec(
        lines: [
          problem,
          WorkLine('x = $q $inverse $p', mark: DiagramMark.worked),
          const WorkLine('x = ?', mark: DiagramMark.asking),
        ],
      ),
      practices: _eqStepPractices(q, inverse, p),
    ),
  ];
  return GeneratedQuestion(
    conceptId: 'solve_one_step_eq_mult',
    prompt: isMult ? 'Solve for x: ${p}x = $q' : 'Solve for x: x ÷ $p = $q',
    correctAnswer: correct,
    distractors: _intDistractors(x, candidates, rand),
    steps: steps,
    explanation: [
      if (isMult)
        'Divide both sides by $p: x = $q ÷ $p.'
      else
        'Multiply both sides by $p: x = $q × $p.',
      'x = $x.',
    ],
  );
}

// ─────────────────────────────────────────────────────────────────────────
// solve_two_step_eq (Grade 7)
// ─────────────────────────────────────────────────────────────────────────

/// "Solve 3x + 5 = 14" → 3. Two-step form `px + q = r` or `px − q = r`.
/// Answer is always a positive integer x ∈ [2, 12].
GeneratedQuestion solveTwoStepEq(Random rand) {
  final x = rand.nextInt(11) + 2; // 2..12
  final p = rand.nextInt(8) + 2; // 2..9
  final q = rand.nextInt(19) + 1; // 1..19
  final isPlus = rand.nextBool();
  final r = isPlus ? p * x + q : p * x - q;
  // Re-roll if r came out negative under the subtract branch.
  if (r < 1) return solveTwoStepEq(rand);

  final op = isPlus ? '+' : _minus;
  final prompt = 'Solve for x: ${p}x $op $q = $r';
  final correct = '$x';
  final candidates = <String>[
    // Misconception: forgot to undo the +/−.
    '${r ~/ p}',
    // Misconception: applied operations in wrong order.
    '${(r - q) ~/ (p == 0 ? 1 : p) + (isPlus ? q : -q)}',
    // Misconception: subtracted/added instead of dividing.
    '${r - p}',
  ];

  // Walk-through: which to undo first, what px equals, then x.
  const asking = DiagramMark.asking;
  const worked = DiagramMark.worked;
  final problem = WorkLine('${p}x $op $q = $r');
  final inverse = isPlus ? _minus : '+';
  final px = p * x;
  final undone = WorkLine('${p}x = $r $inverse $q', mark: worked);
  final steps = [
    WalkthroughStep(
      prompt: 'To get x alone, what do you do to both sides first?',
      answer: isPlus ? 'subtract $q' : 'add $q',
      distractors: [
        if (isPlus) 'add $q' else 'subtract $q',
        'divide by $p',
      ],
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: WorkBoardSpec(lines: [problem]),
    ),
    WalkthroughStep(
      prompt: 'Work out the right side. What does ${p}x equal?',
      answer: '$px',
      distractors: _eqStepWrong(px, [
        if (isPlus) r + q else r - q,
        r,
      ]),
      diagram: WorkBoardSpec(
        lines: [
          problem,
          undone,
          WorkLine('${p}x = ?', mark: asking),
        ],
      ),
      practices: _eqStepPractices(r, inverse, q),
    ),
    WalkthroughStep(
      prompt: '$p times what number makes $px?',
      answer: correct,
      distractors: _eqStepWrong(x, [px - p, x + 1, x - 1]),
      diagram: WorkBoardSpec(
        lines: [
          problem,
          undone,
          WorkLine('${p}x = $px', mark: worked),
          const WorkLine('x = ?', mark: asking),
        ],
      ),
      practices: _eqStepPractices(px, '÷', p),
    ),
  ];

  return GeneratedQuestion(
    conceptId: 'solve_two_step_eq',
    prompt: prompt,
    correctAnswer: correct,
    distractors: _intDistractors(x, candidates, rand),
    steps: steps,
    explanation: [
      if (isPlus)
        'Subtract $q from both sides: ${p}x = $r − $q = ${p * x}.'
      else
        'Add $q to both sides: ${p}x = $r + $q = ${p * x}.',
      'Divide both sides by $p: x = ${p * x} ÷ $p = $x.',
    ],
  );
}

// ─────────────────────────────────────────────────────────────────────────
// expand_linear_expression (Grade 7)
// ─────────────────────────────────────────────────────────────────────────

/// The walk-through for `a(x op b)`: what the a multiplies, the two
/// products, then the two put together.
List<WalkthroughStep> _eqDistributeSteps(
  int a,
  int b,
  String op,
  String lastPrompt,
) {
  const asking = DiagramMark.asking;
  const worked = DiagramMark.worked;
  final problem = WorkLine('$a(x $op $b)');
  final product = a * b;
  final xDone = WorkLine('$a × x = ${a}x', mark: worked);
  final flipped = op == '+' ? _minus : '+';
  return [
    WalkthroughStep(
      prompt: 'What does the $a outside multiply?',
      answer: 'x and $b',
      distractors: ['only x', 'only $b'],
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: WorkBoardSpec(lines: [problem]),
    ),
    WalkthroughStep(
      prompt: 'Start with the x. What do you get?',
      answer: '${a}x',
      distractors: ['x + $a', 'x'],
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: WorkBoardSpec(
        lines: [
          problem,
          WorkLine('$a × x = ?', mark: asking),
        ],
      ),
    ),
    WalkthroughStep(
      prompt: 'Now the number inside. What do you get?',
      answer: '$product',
      // Choices: the question is answered with an expression, so it is
      // never in keypad mode and `auto` could not mean a pad here.
      entry: StepEntry.choices,
      distractors: _eqStepWrong(product, [a + b, a * (b - 1), a * (b + 1)]),
      diagram: WorkBoardSpec(
        lines: [
          problem,
          xDone,
          WorkLine('$a × $b = ?', mark: asking),
        ],
      ),
      practices: _eqStepPractices(a, '×', b),
    ),
    WalkthroughStep(
      prompt: lastPrompt,
      answer: '${a}x $op $product',
      distractors: [
        '${a}x $flipped $product',
        '${a}x $op $b',
        'x $op $product',
      ],
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: WorkBoardSpec(
        lines: [
          problem,
          xDone,
          WorkLine('$a × $b = $product', mark: worked),
          const WorkLine('= ?', mark: asking),
        ],
      ),
    ),
  ];
}

/// "Expand 3(x + 4)" → "3x + 12". MC over four expansion variants
/// (the right answer, the "didn't distribute" answer, the "added
/// instead of multiplied" answer, etc.).
GeneratedQuestion expandLinearExpression(Random rand) {
  final a = rand.nextInt(8) + 2; // 2..9
  final b = rand.nextInt(11) + 2; // 2..12
  final isPlus = rand.nextBool();
  final op = isPlus ? '+' : _minus;
  final prompt = 'Expand: $a(x $op $b)';
  final product = a * b;
  final correct = '${a}x $op $product';
  final distractors = <String>[
    // Misconception: didn't distribute to the constant term.
    '${a}x $op $b',
    // Misconception: distributed to x only, kept the constant.
    'x $op $product',
    // Misconception: added instead of multiplied (a + x style).
    '${a + 1}x $op $product',
  ];

  return GeneratedQuestion(
    conceptId: 'expand_linear_expression',
    prompt: prompt,
    correctAnswer: correct,
    distractors: distractors,
    steps: _eqDistributeSteps(
      a,
      b,
      op,
      'Put the two parts together, with the same sign as inside.',
    ),
    explanation: [
      'Distribute $a to both terms inside the parentheses.',
      '$a × x = ${a}x; $a × $b = $product.',
      'Result: $correct.',
    ],
    answerFormat: AnswerFormat.string,
  );
}

// ─────────────────────────────────────────────────────────────────────────
// add_subtract_linear_expressions (Grade 7)
// ─────────────────────────────────────────────────────────────────────────

/// "Simplify 3x + 5 + 2x − 1" → "5x + 4". Combines two linear terms
/// each of shape `ax + b` (b can be any integer). Answer is the
/// canonical `cx + d` form, MC-only.
GeneratedQuestion addSubtractLinearExpressions(Random rand) {
  // First term: a1·x + b1 with a1 in [1, 7], b1 in [1, 9].
  final a1 = rand.nextInt(7) + 1;
  final b1 = rand.nextInt(9) + 1;
  // Second term added or subtracted; both terms kept positive in their
  // shown form so the prompt reads like "3x + 5 + 2x + 1" or
  // "3x + 5 + 2x − 1" — no nested-negative gymnastics.
  final isPlus = rand.nextBool();
  final a2 = rand.nextInt(7) + 1;
  final b2 = rand.nextInt(9) + 1;

  final op = isPlus ? '+' : _minus;
  // Use a parenthesised second pair so the sign rule is unambiguous:
  //   "3x + 5 + (2x + 1)" → "3x + 5 + 2x + 1"
  //   "3x + 5 − (2x + 1)" → "3x + 5 − 2x − 1"
  final actualA = a1 + (isPlus ? a2 : -a2);
  final actualB = b1 + (isPlus ? b2 : -b2);
  // Re-roll degenerate cases (zero x or zero constant — too easy / odd).
  if (actualA == 0 || actualB == 0) return addSubtractLinearExpressions(rand);
  // Re-roll if the result has a negative coefficient — keeps the answer
  // in the canonical "cx + d" form rather than "−cx ± d".
  if (actualA < 0) return addSubtractLinearExpressions(rand);

  final correct = actualB > 0
      ? '${_term(actualA, 'x')} + $actualB'
      : '${_term(actualA, 'x')} $_minus ${-actualB}';
  // Both groups parenthesised so the two expressions read as parallel
  // units — parens on only the second looked like a typo.
  final prompt2 =
      'Simplify: (${_term(a1, 'x')} + $b1) $op (${_term(a2, 'x')} + $b2)';
  // Misconception distractors. The "didn't apply sign to constant"
  // distractor is the same as correct when isPlus, so use it only in
  // the subtraction branch.
  // A negative constant is written "2x − 3", never "2x + -3": that
  // reads as the right answer in another spelling.
  String linear(int a, int b) =>
      b >= 0 ? '${_term(a, 'x')} + $b' : '${_term(a, 'x')} $_minus ${-b}';
  final candidatePool = <String>[
    if (!isPlus) linear(actualA, b1 + b2),
    // Combined x coefficients only (forgot to apply sign to a2).
    if (!isPlus) linear(a1 + a2, actualB),
    // Gave the constant the wrong sign.
    linear(actualA, -actualB),
    // Added everything as a single constant.
    _signed(a1 + b1 + (isPlus ? a2 + b2 : -(a2 + b2))),
    // Swapped x coefficient with constant.
    linear(actualB, actualA),
  ];
  final distractors = <String>[];
  final seen = <String>{correct};
  for (final c in candidatePool) {
    if (distractors.length >= 3) break;
    if (seen.add(c)) distractors.add(c);
  }
  // Fallback: bump the x coefficient ±1.
  for (var i = 1; distractors.length < 3 && i < 10; i++) {
    for (final delta in <int>[i, -i]) {
      final na = actualA + delta;
      if (na < 1) continue;
      final s =
          '${_term(na, 'x')} ${actualB > 0 ? "+" : _minus} ${actualB.abs()}';
      if (seen.add(s)) distractors.add(s);
      if (distractors.length >= 3) break;
    }
  }

  // Walk-through: spread the minus (subtraction only), count the x's, work
  // out the plain numbers, write the result.
  const asking = DiagramMark.asking;
  const worked = DiagramMark.worked;
  final problem = WorkLine(prompt2.replaceFirst('Simplify: ', ''));
  final spread =
      '${_term(a1, 'x')} + $b1 $_minus ${_term(a2, 'x')} $_minus $b2';
  // Once the minus is spread, that line stands in for the problem: the
  // board stays at four lines.
  final opened = [if (isPlus) problem else WorkLine(spread, mark: worked)];
  final xSum =
      '${_term(a1, 'x')} $op ${_term(a2, 'x')} = ${_term(actualA, 'x')}';
  final xDone = WorkLine(xSum, mark: worked);
  final numbersDone = WorkLine(
    '$b1 $op $b2 = ${_signed(actualB)}',
    mark: worked,
  );
  final size = actualB.abs();
  final sign = actualB > 0 ? '+' : _minus;
  final lastWrong = <String>{
    '${_term(actualA, 'x')} ${actualB > 0 ? _minus : '+'} $size',
    if (!isPlus)
      '${_term(actualA, 'x')} + ${b1 + b2}'
    else
      _term(actualA + size, 'x'),
    '${_term(size, 'x')} $sign $actualA',
    '${_term(actualA + 1, 'x')} $sign $size',
  }..remove(correct);
  final steps = [
    if (!isPlus)
      WalkthroughStep(
        prompt:
            'You take away all of (${_term(a2, 'x')} + $b2). '
            'What do you write?',
        answer: '$_minus ${_term(a2, 'x')} $_minus $b2',
        distractors: [
          '$_minus ${_term(a2, 'x')} + $b2',
          '+ ${_term(a2, 'x')} + $b2',
        ],
        entry: StepEntry.choices,
        answerFormat: AnswerFormat.string,
        diagram: WorkBoardSpec(
          lines: [
            problem,
            WorkLine('${_term(a1, 'x')} + $b1  ?', mark: asking),
          ],
        ),
      ),
    WalkthroughStep(
      prompt: 'Put the x terms together. How many x do you have?',
      answer: '$actualA',
      // Choices: the question is answered with an expression, so it is
      // never in keypad mode and `auto` could not mean a pad here.
      entry: StepEntry.choices,
      distractors: _eqStepWrong(actualA, [
        if (isPlus) (a1 - a2).abs() else a1 + a2,
        actualA + 1,
      ]),
      diagram: WorkBoardSpec(
        lines: [
          ...opened,
          WorkLine(
            '${_term(a1, 'x')} $op ${_term(a2, 'x')} = ?x',
            mark: asking,
          ),
        ],
      ),
    ),
    WalkthroughStep(
      prompt: 'Now the plain numbers. What do they make?',
      answer: _signed(actualB),
      // Choices: the question is answered with an expression, so it is
      // never in keypad mode and `auto` could not mean a pad here.
      entry: StepEntry.choices,
      distractors: _eqStepWrong(actualB, [
        if (actualB < 0) -actualB,
        if (isPlus) b1 - b2 else b1 + b2,
      ]),
      diagram: WorkBoardSpec(
        lines: [
          ...opened,
          xDone,
          WorkLine('$b1 $op $b2 = ?', mark: asking),
        ],
      ),
      practices: _eqStepPractices(b1, op, b2),
    ),
    WalkthroughStep(
      prompt: 'Put both parts together. Which is it?',
      answer: correct,
      distractors: lastWrong.take(3).toList(),
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: WorkBoardSpec(
        lines: [
          ...opened,
          xDone,
          numbersDone,
          const WorkLine('= ?', mark: asking),
        ],
      ),
    ),
  ];

  return GeneratedQuestion(
    conceptId: 'add_subtract_linear_expressions',
    prompt: prompt2,
    correctAnswer: correct,
    distractors: distractors.take(3).toList(),
    steps: steps,
    explanation: [
      'Combine x terms: $xSum.',
      'Combine constants: $b1 ${isPlus ? "+" : _minus} $b2 = $actualB.',
      'Result: $correct.',
    ],
    answerFormat: AnswerFormat.string,
  );
}

// ─────────────────────────────────────────────────────────────────────────
// equivalent_expressions_props (Grade 6)
// ─────────────────────────────────────────────────────────────────────────

/// "Which is equivalent to 3(x + 2)?" → "3x + 6". MC over a small
/// menu of expansion / distribution variants.
GeneratedQuestion equivalentExpressionsProps(Random rand) {
  final a = rand.nextInt(7) + 2; // 2..8
  final b = rand.nextInt(8) + 2; // 2..9
  final correct = '${a}x + ${a * b}';
  final distractors = <String>[
    // Misconception: didn't distribute.
    '${a}x + $b',
    // Misconception: distributed to one side only.
    'x + ${a * b}',
    // Misconception: added a + b first.
    '${a + b}x + ${a * b}',
  ];

  return GeneratedQuestion(
    conceptId: 'equivalent_expressions_props',
    prompt: 'Which is equivalent to $a(x + $b)?',
    correctAnswer: correct,
    distractors: distractors,
    steps: _eqDistributeSteps(
      a,
      b,
      '+',
      'Put the two parts together. Which is equivalent?',
    ),
    explanation: [
      'Distributive property: $a(x + $b) = $a × x + $a × $b.',
      '= ${a}x + ${a * b}.',
    ],
    answerFormat: AnswerFormat.string,
  );
}

// ─────────────────────────────────────────────────────────────────────────
// factor_linear_expression (Grade 7)
// ─────────────────────────────────────────────────────────────────────────

/// "Factor 6x + 12" → "6(x + 2)". Picks a GCF k ≥ 2 and inner
/// expression (x + b), then expands to get the prompt; the answer is
/// the original factored form. MC over four plausible factored forms.
GeneratedQuestion factorLinearExpression(Random rand) {
  int k;
  int b;
  do {
    k = rand.nextInt(7) + 2; // 2..8
    b = rand.nextInt(8) + 2; // 2..9
  } while (k == b); // avoid distractor `b(x + k)` colliding with correct
  final coeff = k;
  final constant = k * b;
  final prompt = 'Factor: ${coeff}x + $constant';
  final correct = '$k(x + $b)';
  final distractors = <String>[
    // Misconception: factored out coefficient but kept constant unchanged.
    '$k(x + $constant)',
    // Misconception: used the wrong GCF (b instead of k).
    '$b(x + $k)',
    // Misconception: factored x out.
    'x($k + $constant)',
  ];

  // Walk-through: the shared factor, what is left of the constant, then the
  // factored form.
  const asking = DiagramMark.asking;
  const worked = DiagramMark.worked;
  final expression = WorkLine('${coeff}x + $constant');
  final steps = [
    WalkthroughStep(
      prompt:
          'What is the biggest number that goes into both $k and $constant?',
      answer: '$k',
      distractors: stepDistractors([b, constant, 1], answer: k),
      practices: 'gcf_two_numbers',
      entry: StepEntry.choices,
      diagram: WorkBoardSpec(
        lines: [
          expression,
          const WorkLine('common factor = ?', mark: asking),
        ],
      ),
    ),
    WalkthroughStep(
      prompt: '${coeff}x is $k × x. And $constant is $k times what?',
      answer: '$b',
      distractors: stepDistractors([constant - k, constant, k], answer: b),
      practices: 'div_facts_within_100',
      entry: StepEntry.choices,
      diagram: WorkBoardSpec(
        lines: [
          expression,
          WorkLine('$k × x + $k × ?', mark: asking),
        ],
      ),
    ),
    WalkthroughStep(
      prompt: 'Both parts have $k. Take it outside. Which is right?',
      answer: correct,
      distractors: distractors,
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: WorkBoardSpec(
        lines: [
          expression,
          WorkLine('$k × x + $k × $b', mark: worked),
          const WorkLine('= ?', mark: asking),
        ],
      ),
    ),
  ];

  return GeneratedQuestion(
    conceptId: 'factor_linear_expression',
    prompt: prompt,
    correctAnswer: correct,
    distractors: distractors,
    steps: steps,
    explanation: [
      'GCF of $coeff and $constant is $k.',
      'Split each term: ${coeff}x = $k × x and $constant = $k × $b.',
      'Pull out $k: $correct.',
    ],
    answerFormat: AnswerFormat.string,
  );
}

// ─────────────────────────────────────────────────────────────────────────
// solve_two_step_eq_distributive (Grade 7)
// ─────────────────────────────────────────────────────────────────────────

/// "Solve 3(x + 2) = 12" → 2. Three-step solve: distribute, then
/// subtract, then divide. Integer x ∈ [2, 9].
GeneratedQuestion solveTwoStepEqDistributive(Random rand) {
  final p = rand.nextInt(7) + 2; // 2..8
  final q = rand.nextInt(9) + 1; // 1..9
  final x = rand.nextInt(8) + 2; // 2..9
  final isPlus = rand.nextBool();
  final inner = isPlus ? x + q : x - q;
  if (inner < 1) return solveTwoStepEqDistributive(rand);
  final r = p * inner;
  final op = isPlus ? '+' : _minus;
  final prompt = 'Solve for x: $p(x $op $q) = $r';
  final correct = '$x';
  final candidates = <String>[
    // Misconception: didn't distribute (treated as p × x = r).
    '${r ~/ p}',
    // Misconception: distributed but did the wrong inverse op.
    '${isPlus ? inner + q : inner - q}',
    // Off-by-one.
    '${x + 1}',
  ];

  // Walk-through: multiply out, undo the adding, undo the multiplying.
  const asking = DiagramMark.asking;
  const worked = DiagramMark.worked;
  final equation = WorkLine('$p(x $op $q) = $r');
  final product = p * q;
  final px = p * x;
  final expanded = WorkLine('${p}x $op $product = $r', mark: worked);
  final steps = [
    WalkthroughStep(
      prompt: 'Multiply both parts inside by $p. What is $p × $q?',
      answer: '$product',
      distractors: stepDistractors([p + q, q, product + p], answer: product),
      practices: q >= 2 ? 'mult_facts_within_100' : null,
      diagram: WorkBoardSpec(
        lines: [
          equation,
          WorkLine('${p}x $op ? = $r', mark: asking),
        ],
      ),
    ),
    WalkthroughStep(
      prompt: isPlus
          ? 'Take $product from both sides. What is on the right now?'
          : 'Add $product to both sides. What is on the right now?',
      answer: '$px',
      distractors: stepDistractors([
        if (isPlus) r + product else (r - product).abs(),
        r,
        px + p,
      ], answer: px),
      diagram: WorkBoardSpec(
        lines: [
          equation,
          expanded,
          WorkLine('${p}x = ?', mark: asking),
        ],
      ),
    ),
    WalkthroughStep(
      prompt: '$p times x is $px. What is x?',
      answer: correct,
      distractors: stepDistractors([px - p, x + 1, x - 1], answer: x),
      practices: 'div_facts_within_100',
      diagram: WorkBoardSpec(
        lines: [
          equation,
          expanded,
          WorkLine('${p}x = $px', mark: worked),
          const WorkLine('x = ?', mark: asking),
        ],
      ),
    ),
  ];

  return GeneratedQuestion(
    conceptId: 'solve_two_step_eq_distributive',
    prompt: prompt,
    correctAnswer: correct,
    distractors: _intDistractors(x, candidates, rand),
    steps: steps,
    explanation: [
      'Distribute: ${p}x ${isPlus ? "+" : _minus} ${p * q} = $r.',
      'Then ${isPlus ? "subtract ${p * q}" : "add ${p * q}"} and divide by $p.',
      'x = $x.',
    ],
  );
}

// ─────────────────────────────────────────────────────────────────────────
// solve_linear_eq_one_solution (Grade 8)
// ─────────────────────────────────────────────────────────────────────────

/// "Solve 3x + 5 = 2x + 11" → 6. Variable on both sides; always pick
/// coefficients so the resulting one-step `(a−c)x = d−b` has an integer
/// solution.
GeneratedQuestion solveLinearEqOneSolution(Random rand) {
  // Pick the answer x, then pick a, b, c, d such that
  //   a·x + b = c·x + d  AND  a != c.
  final x = rand.nextInt(8) + 2; // 2..9
  int a;
  int c;
  do {
    a = rand.nextInt(7) + 2; // 2..8
    c = rand.nextInt(5) + 1; // 1..5
  } while (a == c);
  // Pick a small positive intercept on the right; then b = c·x + d − a·x.
  final d = rand.nextInt(9) + 1; // 1..9
  final b = (c - a) * x + d;
  // Require b ≥ 1 so the prompt reads naturally (no negative constants).
  if (b < 1) return solveLinearEqOneSolution(rand);
  final prompt = 'Solve for x: ${_term(a, 'x')} + $b = ${_term(c, 'x')} + $d';
  final correct = '$x';
  // Coefficient after moving cx across: shown bare when it is 1.
  final candidates = <String>[
    // Misconception: divided d by a.
    '${d ~/ (a == 0 ? 1 : a)}',
    // Misconception: ignored variable on right.
    '${(d - b) ~/ (a == 0 ? 1 : a)}',
    // Off-by-one.
    '${x + 1}',
  ];

  // Walk-through: take the smaller x term off both sides (so nothing goes
  // negative), then the number on that side, then divide.
  const asking = DiagramMark.asking;
  const worked = DiagramMark.worked;
  final equation = WorkLine('${_term(a, 'x')} + $b = ${_term(c, 'x')} + $d');
  final xOnLeft = a > c;
  final small = xOnLeft ? c : a;
  final big = xOnLeft ? a : c;
  final left = big - small;
  final smallTerm = _term(small, 'x');
  final term = _term(left, 'x');
  final product = left * x;
  final collected = WorkLine(
    xOnLeft ? '$term + $b = $d' : '$b = $term + $d',
    mark: worked,
  );
  // The number still beside the x term.
  final beside = xOnLeft ? b : d;
  final isolated = WorkLine(
    xOnLeft ? '$term = $product' : '$product = $term',
    mark: worked,
  );
  final steps = [
    WalkthroughStep(
      prompt:
          'Take $smallTerm from both sides. How many x are left on the '
          '${xOnLeft ? "left" : "right"}?',
      answer: '$left',
      distractors: stepDistractors([big + small, big, small], answer: left),
      diagram: WorkBoardSpec(
        lines: [
          equation,
          WorkLine(
            xOnLeft ? '?x + $b = $d' : '$b = ?x + $d',
            mark: asking,
          ),
        ],
      ),
    ),
    WalkthroughStep(
      prompt:
          'Now take $beside from both sides. What number is on the '
          '${xOnLeft ? "right" : "left"}?',
      answer: '$product',
      distractors: stepDistractors([
        b + d,
        if (xOnLeft) d else b,
        product + 1,
      ], answer: product),
      diagram: WorkBoardSpec(
        lines: [
          equation,
          collected,
          WorkLine(xOnLeft ? '$term = ?' : '? = $term', mark: asking),
        ],
      ),
    ),
    if (left > 1)
      WalkthroughStep(
        prompt: '$left times x is $product. What is x?',
        answer: correct,
        distractors: stepDistractors([
          product - left,
          x + 1,
          x - 1,
        ], answer: x),
        practices: 'div_facts_within_100',
        diagram: WorkBoardSpec(
          lines: [
            equation,
            collected,
            isolated,
            const WorkLine('x = ?', mark: asking),
          ],
        ),
      ),
  ];

  final xLeft = _term(a - c, 'x');
  return GeneratedQuestion(
    conceptId: 'solve_linear_eq_one_solution',
    prompt: prompt,
    correctAnswer: correct,
    distractors: _intDistractors(x, candidates, rand),
    steps: steps,
    explanation: [
      // Full walkthrough even when a−c == 1 — the collapsed one-liner
      // ("x = 6.") restated the answer without teaching the two moves.
      'Subtract ${_term(c, 'x')} from both sides: $xLeft + $b = $d.',
      'Subtract $b from both sides: $xLeft = ${d - b}.',
      if (a - c != 1) 'Divide by ${a - c}: x = ${d - b} ÷ ${a - c} = $x.',
    ],
  );
}

// ─────────────────────────────────────────────────────────────────────────
// inequality_one_var_intro (Grade 6)
// ─────────────────────────────────────────────────────────────────────────

/// "Which inequality is true for x = 5?" → MC over {x > 3, x < 3,
/// x ≥ 6, x = 5}. Tests basic inequality-symbol comprehension.
GeneratedQuestion inequalityOneVarIntro(Random rand) {
  // Pick the value of x, then a constant c < x so "x > c" is true.
  final x = rand.nextInt(8) + 3; // 3..10
  final cLess = rand.nextInt(x - 1) + 1; // 1..x-1 (strict less)
  final cGreater = x + rand.nextInt(5) + 1; // x+1..x+5
  // Correct: x > cLess.
  final correct = 'x > $cLess';
  // Every choice is an inequality — an "x = 4" equation choice could be
  // eliminated without reading the numbers at all.
  final candidates = <String>[
    'x < $cLess', // wrong direction
    'x > $cGreater', // not satisfied
    'x > $x', // strictness trap: x > x is false when x = x
    'x < ${x - 1}',
  ];
  final distractors = <String>[];
  final seen = <String>{correct};
  for (final c in candidates) {
    if (distractors.length >= 3) break;
    if (seen.add(c)) distractors.add(c);
  }

  // Walk-through: what the sign says, the "equal is not bigger" trap, then
  // put the number in.
  const asking = DiagramMark.asking;
  const worked = DiagramMark.worked;
  final value = WorkLine('x = $x');
  const meaning = WorkLine('> means "is bigger than"', mark: worked);
  final steps = [
    WalkthroughStep(
      prompt: 'What does the sign > mean?',
      answer: 'is bigger than',
      distractors: const ['is smaller than', 'is equal to'],
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: WorkBoardSpec(
        lines: [
          value,
          const WorkLine('>  means ?', mark: asking),
        ],
      ),
    ),
    WalkthroughStep(
      prompt: 'Try x > $x. Put $x in for x. Is it true?',
      answer: 'No, $x is not bigger than $x',
      distractors: ['Yes, $x is bigger than $x'],
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: WorkBoardSpec(
        lines: [
          value,
          meaning,
          WorkLine('$x > $x ?', mark: asking),
        ],
      ),
    ),
    WalkthroughStep(
      prompt: 'Put $x in for x in each one. Which is true?',
      answer: correct,
      distractors: distractors,
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: WorkBoardSpec(
        lines: [
          value,
          meaning,
          WorkLine('$x > $x is not true', mark: worked),
          const WorkLine('< means "is smaller than"'),
        ],
      ),
    ),
  ];

  return GeneratedQuestion(
    conceptId: 'inequality_one_var_intro',
    prompt: 'Which inequality is true when x = $x?',
    correctAnswer: correct,
    distractors: distractors,
    steps: steps,
    explanation: [
      'Check each: is x = $x bigger than $cLess? Yes.',
      'So x > $cLess is true.',
    ],
    answerFormat: AnswerFormat.string,
  );
}

// ─────────────────────────────────────────────────────────────────────────
// solve_two_step_inequality (Grade 7)
// ─────────────────────────────────────────────────────────────────────────

/// "Solve 3x + 2 > 11" → "x > 3". String MC over four solution-set
/// forms. Always picks parameters so the integer boundary is positive.
GeneratedQuestion solveTwoStepInequality(Random rand) {
  final p = rand.nextInt(8) + 2; // 2..9
  final boundary = rand.nextInt(8) + 2; // 2..9 (the answer's c)
  final q = rand.nextInt(9) + 1; // 1..9
  // r is chosen so that px + q = r when x = boundary.
  final r = p * boundary + q;
  // Two operator variants: "> " or "< ".
  final isGreater = rand.nextBool();
  final op = isGreater ? '>' : '<';
  final ansOp = isGreater ? '>' : '<';
  final prompt = 'Solve for x: ${p}x + $q $op $r';
  final correct = 'x $ansOp $boundary';
  // De-duplicated: "forgot the constant" (r ~/ p) can land on the same
  // boundary as the off-by-one (or the correct answer itself) for small q,
  // which used to show the same choice twice.
  final candidates = <String>[
    // Misconception: flipped direction.
    'x ${isGreater ? '<' : '>'} $boundary',
    // Misconception: forgot to undo the constant first.
    'x $ansOp ${r ~/ p}',
    // Off-by-one fallbacks.
    'x $ansOp ${boundary + 1}',
    'x $ansOp ${boundary - 1}',
    'x ${isGreater ? '<' : '>'} ${boundary + 1}',
  ];
  final distractors = <String>[];
  final seen = <String>{correct};
  for (final c in candidates) {
    if (distractors.length >= 3) break;
    if (seen.add(c)) distractors.add(c);
  }

  // Walk-through: undo the adding, undo the multiplying, keep the sign.
  const asking = DiagramMark.asking;
  const worked = DiagramMark.worked;
  final inequality = WorkLine('${p}x + $q $op $r');
  final product = r - q;
  final reduced = WorkLine('${p}x $op $product', mark: worked);
  final steps = [
    WalkthroughStep(
      prompt: 'Take $q from both sides. What is on the right now?',
      answer: '$product',
      distractors: stepDistractors([r + q, r, product + 1], answer: product),
      practices: 'sub_within_100',
      entry: StepEntry.choices,
      diagram: WorkBoardSpec(
        lines: [
          inequality,
          WorkLine('${p}x $op ?', mark: asking),
        ],
      ),
    ),
    WalkthroughStep(
      prompt: 'Divide both sides by $p. What is on the right now?',
      answer: '$boundary',
      distractors: stepDistractors([
        product - p,
        boundary + 1,
        boundary - 1,
      ], answer: boundary),
      practices: 'div_facts_within_100',
      entry: StepEntry.choices,
      diagram: WorkBoardSpec(
        lines: [
          inequality,
          reduced,
          WorkLine('$product ÷ $p = ?', mark: asking),
        ],
      ),
    ),
    WalkthroughStep(
      prompt:
          'Dividing by a positive number keeps the sign. Which is the answer?',
      answer: correct,
      distractors: [
        'x ${isGreater ? '<' : '>'} $boundary',
        'x = $boundary',
      ],
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: WorkBoardSpec(
        lines: [
          inequality,
          reduced,
          WorkLine('x ? $boundary', mark: asking),
        ],
      ),
    ),
  ];

  return GeneratedQuestion(
    conceptId: 'solve_two_step_inequality',
    prompt: prompt,
    correctAnswer: correct,
    distractors: distractors,
    steps: steps,
    explanation: [
      'Subtract $q from both sides: ${p}x $op ${r - q}.',
      'Divide both sides by $p: x $ansOp $boundary.',
    ],
    answerFormat: AnswerFormat.string,
  );
}

// ─────────────────────────────────────────────────────────────────────────
// substitute_to_check (Grade 6)
// ─────────────────────────────────────────────────────────────────────────

/// "Is x = 5 a solution to x + 3 = 8?" → "Yes". Half the questions
/// use a correct value of x, the other half use a wrong value.
GeneratedQuestion substituteToCheck(Random rand) {
  final p = rand.nextInt(8) + 2; // 2..9
  final x = rand.nextInt(11) + 2; // 2..12
  final q = rand.nextInt(19) + 1; // 1..19
  final isPlus = rand.nextBool();
  final op = isPlus ? '+' : _minus;
  final r = isPlus ? p * x + q : p * x - q;
  if (r < 1) return substituteToCheck(rand);
  // Show prompt "Is x = $candidate a solution to ${p}x ± $q = $r?"
  // candidate is the real x half the time, otherwise off by ±1..±3.
  final isCorrect = rand.nextBool();
  late int candidate;
  if (isCorrect) {
    candidate = x;
  } else {
    final delta = (rand.nextInt(3) + 1) * (rand.nextBool() ? 1 : -1);
    candidate = x + delta;
    if (candidate < 1) candidate = x + 1;
  }
  // Two reasoned choices — "Maybe" / "Can't tell" are never correct for
  // a substitution check and reduced the item to a coin flip.
  const yesChoice = 'Yes — both sides are equal';
  const noChoice = 'No — the sides are not equal';
  final answer = isCorrect ? yesChoice : noChoice;
  final distractors = <String>[if (isCorrect) noChoice else yesChoice];

  // Walk-through: put the number in, finish the left side, compare.
  const asking = DiagramMark.asking;
  const worked = DiagramMark.worked;
  final equation = WorkLine('${p}x $op $q = $r');
  final times = p * candidate;
  final left = isPlus ? times + q : times - q;
  final steps = [
    WalkthroughStep(
      prompt: 'Put $candidate where x is. What is $p × $candidate?',
      answer: '$times',
      distractors: stepDistractors([
        p + candidate,
        times + p,
        times - p,
      ], answer: times),
      practices: candidate >= 2 && candidate <= 9
          ? 'mult_facts_within_100'
          : null,
      entry: StepEntry.choices,
      diagram: WorkBoardSpec(
        lines: [
          equation,
          WorkLine('$p × $candidate = ?', mark: asking),
        ],
      ),
    ),
    WalkthroughStep(
      prompt: 'Now finish the left side. What do you get?',
      answer: _signed(left),
      distractors: [
        for (final d in stepDistractors([
          if (isPlus) (times - q).abs() else times + q,
          times,
          left + 1,
        ], answer: left))
          _signed(int.parse(d)),
      ],
      entry: StepEntry.choices,
      diagram: WorkBoardSpec(
        lines: [
          equation,
          WorkLine('$p × $candidate = $times', mark: worked),
          WorkLine('$times $op $q = ?', mark: asking),
        ],
      ),
    ),
    WalkthroughStep(
      prompt: 'Are the two sides equal? Is x = $candidate a solution?',
      answer: answer,
      distractors: distractors,
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: WorkBoardSpec(
        lines: [
          equation,
          WorkLine('left side = ${_signed(left)}', mark: worked),
          WorkLine('right side = $r'),
        ],
      ),
    ),
  ];

  return GeneratedQuestion(
    conceptId: 'substitute_to_check',
    prompt: 'Is x = $candidate a solution to ${p}x $op $q = $r?',
    correctAnswer: answer,
    distractors: distractors,
    steps: steps,
    explanation: [
      'Substitute x = $candidate into the left side.',
      'Result: ${isPlus ? p * candidate + q : p * candidate - q}.',
      'Right side is $r — ${isCorrect ? "equal." : "not equal."}',
    ],
    answerFormat: AnswerFormat.string,
  );
}

// ─────────────────────────────────────────────────────────────────────────
// solve_linear_eq_with_distrib_collect (Grade 8)
// ─────────────────────────────────────────────────────────────────────────

/// "Solve: 2(x + 3) + 4x = 30" → 4. Combines distribution and collecting
/// like terms before solving. Form: `a(x + b) + cx = d` with a, b, c, d
/// chosen so x ∈ [2, 9] is an integer. The constant inside the parens
/// is always positive; the outer `cx` term is always positive too.
GeneratedQuestion solveLinearEqWithDistribCollect(Random rand) {
  final x = rand.nextInt(8) + 2; // 2..9
  final a = rand.nextInt(4) + 2; // 2..5
  final b = rand.nextInt(8) + 1; // 1..8
  final c = rand.nextInt(7) + 1; // 1..7
  // d = a·x + a·b + c·x = (a + c)·x + a·b
  final d = (a + c) * x + a * b;
  final prompt = 'Solve for x: $a(x + $b) + ${_term(c, 'x')} = $d';
  final correct = '$x';

  final candidates = <String>[
    // Misconception: divided d straight by (a + c), ignored the constant.
    '${d ~/ (a + c)}',
    // Misconception: distributed but ignored the cx term.
    '${(d - a * b) ~/ a}',
    // Off-by-one.
    '${x + 1}',
  ];

  // Walk-through: multiply out, collect the x terms, take the number off,
  // divide.
  const asking = DiagramMark.asking;
  const worked = DiagramMark.worked;
  final equation = WorkLine('$a(x + $b) + ${_term(c, 'x')} = $d');
  final product = a * b;
  final coeff = a + c;
  final rest = d - product;
  final cTerm = _term(c, 'x');
  final expanded = WorkLine(
    '${_term(a, 'x')} + $product + $cTerm = $d',
    mark: worked,
  );
  final collected = WorkLine(
    '${_term(coeff, 'x')} + $product = $d',
    mark: worked,
  );
  final steps = [
    WalkthroughStep(
      prompt: 'Multiply both parts inside by $a. What is $a × $b?',
      answer: '$product',
      distractors: stepDistractors([a + b, b, product + a], answer: product),
      practices: b >= 2 ? 'mult_facts_within_100' : null,
      diagram: WorkBoardSpec(
        lines: [
          equation,
          WorkLine('${_term(a, 'x')} + ? + $cTerm = $d', mark: asking),
        ],
      ),
    ),
    WalkthroughStep(
      prompt: 'Put ${_term(a, 'x')} and $cTerm together. How many x is that?',
      answer: '$coeff',
      distractors: stepDistractors([a * c, a, coeff + product], answer: coeff),
      diagram: WorkBoardSpec(
        lines: [
          equation,
          expanded,
          WorkLine('?x + $product = $d', mark: asking),
        ],
      ),
    ),
    WalkthroughStep(
      prompt: 'Take $product from both sides. What is on the right now?',
      answer: '$rest',
      distractors: stepDistractors([
        d + product,
        d - b,
        rest + 1,
      ], answer: rest),
      diagram: WorkBoardSpec(
        lines: [
          equation,
          expanded,
          collected,
          WorkLine('${_term(coeff, 'x')} = ?', mark: asking),
        ],
      ),
    ),
    WalkthroughStep(
      prompt: '$coeff times x is $rest. What is x?',
      answer: correct,
      distractors: stepDistractors([rest - coeff, x + 1, x - 1], answer: x),
      practices: coeff <= 9 ? 'div_facts_within_100' : null,
      diagram: WorkBoardSpec(
        lines: [
          equation,
          expanded,
          collected,
          WorkLine('${_term(coeff, 'x')} = $rest', mark: worked),
          const WorkLine('x = ?', mark: asking),
        ],
      ),
    ),
  ];

  return GeneratedQuestion(
    conceptId: 'solve_linear_eq_with_distrib_collect',
    prompt: prompt,
    correctAnswer: correct,
    distractors: _intDistractors(x, candidates, rand),
    steps: steps,
    explanation: [
      'Distribute: ${_term(a, 'x')} + ${a * b} + ${_term(c, 'x')} = $d.',
      'Combine x terms: ${_term(a + c, 'x')} + ${a * b} = $d.',
      'Subtract ${a * b}: ${_term(a + c, 'x')} = ${d - a * b}.',
      'Divide by ${a + c}: x = $x.',
    ],
  );
}

// ─────────────────────────────────────────────────────────────────────────
// solve_linear_eq_no_or_inf (Grade 8)
// ─────────────────────────────────────────────────────────────────────────

/// "How many solutions does this equation have? 3x + 5 = 3x + 7" →
/// "No solution". Three answer classes drawn uniformly:
///   - a ≠ c                → "One solution"
///   - a = c and b ≠ d      → "No solution"
///   - a = c and b = d      → "Infinitely many solutions"
/// MC over those three plus a "Two solutions" misconception distractor.
GeneratedQuestion solveLinearEqNoOrInf(Random rand) {
  // 0 = one solution; 1 = no solution; 2 = infinite.
  final outcome = rand.nextInt(3);
  late int a;
  late int b;
  late int c;
  late int d;
  late String correct;

  switch (outcome) {
    case 0:
      do {
        a = rand.nextInt(7) + 2; // 2..8
        c = rand.nextInt(4) + 2; // 2..5 (never "1x")
      } while (a == c);
      b = rand.nextInt(9) + 1; // 1..9
      d = rand.nextInt(9) + 1; // 1..9
      correct = 'One solution';
    case 1:
      a = rand.nextInt(7) + 2;
      c = a;
      do {
        b = rand.nextInt(9) + 1;
        d = rand.nextInt(9) + 1;
      } while (b == d);
      correct = 'No solution';
    default:
      a = rand.nextInt(7) + 2;
      c = a;
      b = rand.nextInt(9) + 1;
      d = b;
      correct = 'Infinitely many solutions';
  }

  final prompt =
      'How many solutions does this equation have? '
      '${a}x + $b = ${c}x + $d';

  // 3 classes + "Two solutions" misconception; drop whichever class is
  // the correct answer so we end up with exactly 3 distinct distractors.
  final pool = <String>[
    'One solution',
    'No solution',
    'Infinitely many solutions',
    'Two solutions',
  ]..remove(correct);

  // Walk-through: take the smaller x term off both sides, then look at
  // what is left: an x (one solution), a false sum (none) or a true one
  // (every x).
  final equation = '${a}x + $b = ${c}x + $d';
  final take = min(a, c);
  String xTerm(int k) => k == 1 ? 'x' : '${k}x';
  final String left;
  final List<String> leftWrong;
  final String lastPrompt;
  if (a == c) {
    left = '$b = $d';
    leftWrong = ['${xTerm(a + c)} + $b = $d', 'x + $b = $d', '$b = x + $d'];
    lastPrompt = b == d
        ? 'No x is left. $b = $d is true whatever x is. How many solutions?'
        : 'No x is left. $b = $d is false whatever x is. How many solutions?';
  } else {
    left = a > c ? '${xTerm(a - c)} + $b = $d' : '$b = ${xTerm(c - a)} + $d';
    leftWrong = [
      '$b = $d',
      '${xTerm(a + c)} + $b = $d',
      if (a > c) '$b = ${xTerm(a - c)} + $d' else '${xTerm(c - a)} + $b = $d',
    ];
    lastPrompt = 'An x is still there. How many values of x make this true?';
  }
  final steps = <WalkthroughStep>[
    WalkthroughStep(
      prompt: 'Take ${xTerm(take)} away from both sides. What is left?',
      answer: left,
      distractors: leftWrong,
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: WorkBoardSpec(
        lines: [
          WorkLine(equation),
          const WorkLine('?', mark: DiagramMark.asking),
        ],
      ),
    ),
    WalkthroughStep(
      prompt: lastPrompt,
      answer: correct,
      distractors: pool,
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: WorkBoardSpec(
        lines: [
          WorkLine(equation),
          WorkLine(left, mark: DiagramMark.worked),
        ],
      ),
    ),
  ];

  return GeneratedQuestion(
    conceptId: 'solve_linear_eq_no_or_inf',
    prompt: prompt,
    correctAnswer: correct,
    distractors: pool,
    explanation: [
      'Move all x terms to one side and constants to the other.',
      if (correct == 'One solution')
        '(${a - c})x = ${d - b}, so there is exactly one value of x.'
      else if (correct == 'No solution')
        'x terms cancel: $b = $d is false, so no value of x works.'
      else
        'Both sides are identical — every value of x works.',
    ],
    answerFormat: AnswerFormat.string,
    steps: steps,
  );
}

// ─────────────────────────────────────────────────────────────────────────
// solve_system_substitution (Grade 8)
// ─────────────────────────────────────────────────────────────────────────

/// One side of a line `y = mx + b` as written: `−x + 4`, `3x`, `2x − 5`.
String _systemSide(int m, int b) {
  final term = m == 1
      ? 'x'
      : m == -1
      ? '${_minus}x'
      : '${_signed(m)}x';
  if (b == 0) return term;
  return b > 0 ? '$term + $b' : '$term $_minus ${-b}';
}

/// "Solve: y = 2x + 1 and y = −x + 7" → "(2, 5)". Both equations in
/// slope-intercept form; pick (x, y) integer first and back-build two
/// distinct lines through that point. Answer is the ordered-pair string.
GeneratedQuestion solveSystemSubstitution(Random rand) {
  final x = rand.nextInt(7) + 1; // 1..7
  final y = rand.nextInt(11) + 2; // 2..12
  int m1;
  int m2;
  // Pick two distinct non-zero slopes in [-3, 3] \ {0}.
  do {
    m1 = rand.nextInt(7) - 3; // -3..3
  } while (m1 == 0);
  do {
    m2 = rand.nextInt(7) - 3;
  } while (m2 == 0 || m2 == m1);
  final b1 = y - m1 * x;
  final b2 = y - m2 * x;
  final correct = '(${_signed(x)}, ${_signed(y)})';

  String eqn(int m, int b) {
    final mPart = m == 1
        ? 'x'
        : m == -1
        ? '${_minus}x'
        : '${_signed(m)}x';
    if (b == 0) return 'y = $mPart';
    if (b > 0) return 'y = $mPart + $b';
    return 'y = $mPart $_minus ${-b}';
  }

  final prompt = 'Solve the system:\n${eqn(m1, b1)}\n${eqn(m2, b2)}';

  final candidates = <String>[
    // Misconception: swapped coords.
    '(${_signed(y)}, ${_signed(x)})',
    // Misconception: sign error on x.
    '(${_signed(-x)}, ${_signed(y)})',
    // Misconception: sign error on y.
    '(${_signed(x)}, ${_signed(-y)})',
    // Misconception: used one equation only — solved m1·x + b1 = 0.
    if (m1 != 0 && b1 % m1 == 0 && -b1 ~/ m1 != x)
      '(${_signed(-b1 ~/ m1)}, ${_signed(0)})',
  ];
  // Walk-through: set the right sides equal, gather the x terms on the side
  // with the bigger slope (so nothing goes negative), solve, then put x back.
  const asking = DiagramMark.asking;
  const worked = DiagramMark.worked;
  final side1 = _systemSide(m1, b1);
  final side2 = _systemSide(m2, b2);
  final equations = [WorkLine('y = $side1'), WorkLine('y = $side2')];
  final equal = '$side1 = $side2';
  final xOnLeft = m1 > m2;
  final coeff = (m1 - m2).abs();
  final smallSlope = min(m1, m2);
  final smallTerm = _systemSide(smallSlope.abs(), 0);
  // The number beside the x terms, and the one across from them.
  final beside = xOnLeft ? b1 : b2;
  final across = xOnLeft ? b2 : b1;
  final product = across - beside;
  final term = _systemSide(coeff, 0);
  String flip(String xSide, String other) =>
      xOnLeft ? '$xSide = $other' : '$other = $xSide';
  String withBeside(String xTerm) => beside == 0
      ? xTerm
      : beside > 0
      ? '$xTerm + $beside'
      : '$xTerm $_minus ${-beside}';
  final gathered = WorkLine(
    flip(withBeside(term), _signed(across)),
    mark: worked,
  );
  final solved = WorkLine('x = $x', mark: worked);
  // y comes from the equation with the easier slope (1 if there is one).
  int slopeRank(int m) => m.abs() * 2 + (m < 0 ? 1 : 0);
  final useTop = slopeRank(m1) <= slopeRank(m2);
  final my = useTop ? m1 : m2;
  final by = useTop ? b1 : b2;
  final mx = my == 1
      ? '$x'
      : my == -1
      ? '$_minus$x'
      : '${_signed(my)} × $x';
  final sum = by == 0
      ? mx
      : by > 0
      ? '$mx + $by'
      : '$mx $_minus ${-by}';
  final steps = [
    WalkthroughStep(
      prompt: 'Both right sides equal y. What can you write next?',
      answer: equal,
      distractors: ['$side1 = 0', '$side2 = 0', '$side1 = ${_minus}y'],
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: WorkBoardSpec(lines: equations),
    ),
    WalkthroughStep(
      prompt:
          '${smallSlope < 0 ? "Add $smallTerm to" : "Take $smallTerm from"} '
          'both sides. How many x are on the ${xOnLeft ? "left" : "right"}?',
      answer: '$coeff',
      distractors: stepDistractors([
        (m1 + m2).abs(),
        m1.abs(),
        m2.abs(),
      ], answer: coeff),
      entry: StepEntry.choices,
      diagram: WorkBoardSpec(
        lines: [
          ...equations,
          WorkLine(equal, mark: worked),
          WorkLine(flip(withBeside('?x'), _signed(across)), mark: asking),
        ],
      ),
    ),
    if (beside != 0)
      WalkthroughStep(
        prompt:
            '${beside > 0 ? "Take $beside from" : "Add ${-beside} to"} both '
            'sides. What number is on the ${xOnLeft ? "right" : "left"}?',
        answer: '$product',
        distractors: stepDistractors([
          (across + beside).abs(),
          across.abs(),
          product + 1,
        ], answer: product),
        entry: StepEntry.choices,
        diagram: WorkBoardSpec(
          lines: [
            ...equations,
            gathered,
            WorkLine(flip(term, '?'), mark: asking),
          ],
        ),
      ),
    if (coeff > 1)
      WalkthroughStep(
        prompt: '$coeff times x is $product. What is x?',
        answer: '$x',
        distractors: stepDistractors([
          product - coeff,
          x + 1,
          x - 1,
        ], answer: x),
        practices: 'div_facts_within_100',
        entry: StepEntry.choices,
        diagram: WorkBoardSpec(
          lines: [
            ...equations,
            WorkLine(flip(term, '$product'), mark: worked),
            const WorkLine('x = ?', mark: asking),
          ],
        ),
      ),
    WalkthroughStep(
      prompt:
          'Put $x where x is in the ${useTop ? "top" : "bottom"} equation. '
          'What is y?',
      answer: '$y',
      distractors: stepDistractors([
        if (by > 0) by,
        (my * x - by).abs(),
        y + 1,
      ], answer: y),
      entry: StepEntry.choices,
      diagram: WorkBoardSpec(
        lines: [
          ...equations,
          solved,
          // With y = x the line would be the answer itself.
          WorkLine(sum == '$y' ? 'y = ?' : 'y = $sum', mark: asking),
        ],
      ),
    ),
    WalkthroughStep(
      prompt: 'Which point (x, y) solves both equations?',
      answer: correct,
      distractors: _stringDistractors(
        correct,
        [
          '(${_signed(y)}, ${_signed(x)})',
          '(${_signed(-x)}, ${_signed(y)})',
          '(${_signed(x)}, ${_signed(-y)})',
        ],
        x,
        y,
      ),
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: WorkBoardSpec(
        lines: [
          ...equations,
          solved,
          WorkLine('y = $y', mark: worked),
          const WorkLine('(x, y) = ?', mark: asking),
        ],
      ),
    ),
  ];

  return GeneratedQuestion(
    conceptId: 'solve_system_substitution',
    prompt: prompt,
    correctAnswer: correct,
    distractors: _stringDistractors(correct, candidates, x, y),
    steps: steps,
    explanation: [
      'Both equations equal y. Set the right sides equal and solve.',
      '${eqn(m1, b1).substring(4)} = ${eqn(m2, b2).substring(4)} → x = $x.',
      'Substitute back: y = $y. Answer: $correct.',
    ],
    answerFormat: AnswerFormat.string,
  );
}

// ─────────────────────────────────────────────────────────────────────────
// solve_system_elimination (Grade 8)
// ─────────────────────────────────────────────────────────────────────────

/// "Solve: 3x + 2y = 16 and 5x − 2y = 8" → "(3, 7/2)" — but we restrict
/// coefficients so x and y are positive integers. The two equations have
/// matching y coefficients with opposite signs so adding the equations
/// eliminates y in one step.
GeneratedQuestion solveSystemElimination(Random rand) {
  final x = rand.nextInt(7) + 1; // 1..7
  final y = rand.nextInt(7) + 1; // 1..7
  final a = rand.nextInt(4) + 1; // 1..4
  final d = rand.nextInt(4) + 1; // 1..4
  final b = rand.nextInt(3) + 1; // 1..3 (coefficient on y; same magnitude)
  final c1 = a * x + b * y;
  final c2 = d * x - b * y;
  final correct = '(${_signed(x)}, ${_signed(y)})';

  String term(int coeff, String varName) =>
      coeff == 1 ? varName : '$coeff$varName';

  final prompt =
      'Solve the system:\n${term(a, "x")} + ${term(b, "y")} = ${_signed(c1)}\n'
      '${term(d, "x")} $_minus ${term(b, "y")} = ${_signed(c2)}';

  final candidates = <String>[
    // Swapped coords.
    '(${_signed(y)}, ${_signed(x)})',
    // Sign error on x.
    '(${_signed(-x)}, ${_signed(y)})',
    // Sign error on y.
    '(${_signed(x)}, ${_signed(-y)})',
    // Forgot to back-substitute — gave x as the sole answer.
    _signed(x),
  ];
  // Walk-through: add the equations (x terms, then right sides), solve for x,
  // put it back into the first equation.
  const asking = DiagramMark.asking;
  const worked = DiagramMark.worked;
  final first = '${term(a, "x")} + ${term(b, "y")} = ${_signed(c1)}';
  final second = '${term(d, "x")} $_minus ${term(b, "y")} = ${_signed(c2)}';
  final equations = [WorkLine(first), WorkLine(second)];
  final coeff = a + d;
  final total = c1 + c2;
  final ax = a * x;
  final by = b * y;
  final solved = WorkLine('x = $x', mark: worked);
  final steps = [
    WalkthroughStep(
      prompt: 'Add the equations, so the y terms cancel. How many x is that?',
      answer: '$coeff',
      distractors: stepDistractors([(a - d).abs(), a * d, a], answer: coeff),
      entry: StepEntry.choices,
      diagram: WorkBoardSpec(
        lines: [
          ...equations,
          const WorkLine('?x = …', mark: asking),
        ],
      ),
    ),
    WalkthroughStep(
      prompt: 'Now add the right sides of the two equations.',
      answer: '$total',
      distractors: stepDistractors([
        (c1 - c2).abs(),
        c1,
        total + 1,
      ], answer: total),
      entry: StepEntry.choices,
      diagram: WorkBoardSpec(
        lines: [
          ...equations,
          WorkLine('${_term(coeff, 'x')} = ?', mark: asking),
        ],
      ),
    ),
    WalkthroughStep(
      prompt: '$coeff times x is $total. What is x?',
      answer: '$x',
      distractors: stepDistractors([total - coeff, x + 1, x - 1], answer: x),
      practices: 'div_facts_within_100',
      entry: StepEntry.choices,
      diagram: WorkBoardSpec(
        lines: [
          ...equations,
          WorkLine('${_term(coeff, 'x')} = $total', mark: worked),
          const WorkLine('x = ?', mark: asking),
        ],
      ),
    ),
    WalkthroughStep(
      prompt: 'Use x = $x in the top equation. What must ${term(b, "y")} be?',
      answer: '$by',
      distractors: stepDistractors([c1 + ax, c1 - a, by + 1], answer: by),
      entry: StepEntry.choices,
      diagram: WorkBoardSpec(
        lines: [
          ...equations,
          solved,
          WorkLine('$ax + ${term(b, "y")} = $c1', mark: asking),
        ],
      ),
    ),
    if (b > 1)
      WalkthroughStep(
        prompt: '$b times y is $by. What is y?',
        answer: '$y',
        distractors: stepDistractors([by - b, y + 1, y - 1], answer: y),
        entry: StepEntry.choices,
        practices: 'div_facts_within_100',
        diagram: WorkBoardSpec(
          lines: [
            ...equations,
            solved,
            WorkLine('${term(b, "y")} = $by', mark: worked),
            const WorkLine('y = ?', mark: asking),
          ],
        ),
      ),
    WalkthroughStep(
      prompt: 'Which point (x, y) solves both equations?',
      answer: correct,
      distractors: _stringDistractors(
        correct,
        [
          '(${_signed(y)}, ${_signed(x)})',
          '(${_signed(x)}, ${_signed(b == 1 ? y + 1 : by)})',
          '(${_signed(x)}, ${_signed(-y)})',
        ],
        x,
        y,
      ),
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: WorkBoardSpec(
        lines: [
          ...equations,
          solved,
          WorkLine('y = $y', mark: worked),
          const WorkLine('(x, y) = ?', mark: asking),
        ],
      ),
    ),
  ];
  return GeneratedQuestion(
    conceptId: 'solve_system_elimination',
    prompt: prompt,
    correctAnswer: correct,
    distractors: _stringDistractors(correct, candidates, x, y),
    steps: steps,
    explanation: [
      'Add the equations: ${_term(a + d, 'x')} = ${c1 + c2}, so x = $x.',
      if (b == 1)
        'Substitute x = $x back: y = $y.'
      else
        'Substitute x = $x back: ${_term(b, 'y')} = ${c1 - a * x}, so y = $y.',
      'Answer: $correct.',
    ],
    answerFormat: AnswerFormat.string,
  );
}

/// String-MC distractor helper that guarantees 3 unique values different
/// from [correct]. Falls back to off-by-one tweaks of (x, y) if the
/// candidate pool dedupes to fewer than 3.
List<String> _stringDistractors(
  String correct,
  List<String> candidates,
  int x,
  int y,
) {
  final out = <String>[];
  final seen = <String>{correct};
  for (final c in candidates) {
    if (out.length >= 3) break;
    if (seen.add(c)) out.add(c);
  }
  // Fallback: nudge (x, y) by ±i in either coord.
  for (var i = 1; out.length < 3 && i < 20; i++) {
    for (final pair in <List<int>>[
      [x + i, y],
      [x - i, y],
      [x, y + i],
      [x, y - i],
    ]) {
      final s = '(${_signed(pair[0])}, ${_signed(pair[1])})';
      if (seen.add(s)) out.add(s);
      if (out.length >= 3) break;
    }
  }
  return out.take(3).toList();
}
