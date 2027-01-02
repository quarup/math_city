import 'dart:math';

import 'package:math_city/domain/questions/distractors.dart';
import 'package:math_city/domain/questions/fraction.dart';
import 'package:math_city/domain/questions/generated_question.dart';

/// Signed-rational arithmetic generators (Grade 7).
///
/// Display conventions (consistent with integer_generators.dart):
///   * Leading operand: bare sign for negatives — e.g. `-3/4 + 1/2`.
///   * Trailing operand: parens around negatives — e.g. `3/4 + (-1/2)`.
///   * Answer: bare sign on the numerator (Fraction.toCanonical already
///     produces `-3/4` for negative values).
///
/// Uses the typeset minus U+2212 throughout, matching the integer
/// generators — the ASCII hyphen was easy to miss and inconsistent with
/// the neighbouring concepts. The keypad's − key and both fraction
/// parsers accept either glyph.

/// Picks a non-zero signed fraction with denominator 2..6 and numerator
/// ranging up to 2× the denominator (so improper fractions land roughly
/// half the time). Sign chosen uniformly.
Fraction _pickSignedFraction(Random rand) {
  final denominator = rand.nextInt(5) + 2; // 2..6
  // Numerator magnitude up to 2 * denominator so we span proper + improper
  // — gives a healthy mix of values between -2 and 2.
  final mag = rand.nextInt(2 * denominator) + 1; // 1..2d
  final sign = rand.nextBool() ? 1 : -1;
  return Fraction(sign * mag, denominator);
}

/// Canonical string with the typeset minus.
String _typeset(Fraction f) => f.toCanonical().replaceAll('-', '−');

String _trailing(Fraction f) {
  final s = _typeset(f);
  return s.startsWith('−') ? '($s)' : s;
}

/// Returns three string distractors for a signed-rational answer.
/// Strategy: a few targeted misconceptions, then ±1 numerator
/// perturbations as fallback. Filters out anything that parses to the
/// same value as [correct].
List<String> _rationalDistractors(
  Fraction correct,
  List<String> seedCandidates,
  Random rand,
) {
  final out = <String>[];
  final seen = <String>{correct.toCanonical()};
  bool tryAdd(String s) {
    if (seen.contains(s)) return false;
    final f = Fraction.tryParse(s);
    if (f != null && f.equalsByValue(correct)) return false;
    seen.add(s);
    out.add(s);
    return true;
  }

  for (final c in seedCandidates) {
    if (out.length >= 3) break;
    tryAdd(c);
  }
  for (var i = 0; i < 40 && out.length < 3; i++) {
    final dn = rand.nextInt(7) - 3; // -3..3
    final n2 = correct.numerator + dn;
    if (n2 == 0) continue;
    tryAdd(Fraction(n2, correct.denominator).toCanonical());
  }
  while (out.length < 3) {
    out.add('${out.length + 7}/9');
  }
  return [for (final s in out.take(3)) s.replaceAll('-', '−')];
}

/// Add or subtract two signed fractions. Result in canonical (reduced)
/// form; can be integer, proper, improper, positive, or negative.
GeneratedQuestion rationalsAddSub(Random rand) {
  final isAdd = rand.nextBool();
  var a = _pickSignedFraction(rand);
  var b = _pickSignedFraction(rand);
  // Force at least one negative — purely positive cases are already
  // covered by add_fractions_unlike_denom.
  if (a.numerator > 0 && b.numerator > 0) {
    if (rand.nextBool()) {
      a = Fraction(-a.numerator, a.denominator);
    } else {
      b = Fraction(-b.numerator, b.denominator);
    }
  }
  final result = isAdd ? a + b : a - b;
  final correct = _typeset(result);

  final opSym = isAdd ? '+' : '−';
  final leadingStr = _typeset(a);
  final trailingStr = _trailing(b);
  final prompt = '$leadingStr $opSym $trailingStr = ?';

  // Misconception distractors: flipped op, wrong sign, etc.
  final flippedOp = isAdd ? a - b : a + b;
  final negResult = Fraction(-result.numerator, result.denominator);
  final distractors = _rationalDistractors(
    result,
    [
      flippedOp.toCanonical(), // swapped + and -
      negResult.toCanonical(), // sign-flipped answer
    ],
    rand,
  );

  final steps = _rationalAddSubSteps(a.reduce(), b.reduce(), isAdd: isAdd);

  return GeneratedQuestion(
    conceptId: 'rationals_add_sub',
    prompt: prompt,
    correctAnswer: correct,
    distractors: distractors,
    steps: steps,
    explanation: [
      '$leadingStr $opSym $trailingStr',
      if (isAdd)
        'Add with signs: positive + negative = subtract magnitudes.'
      else
        'Subtract = add the opposite (flip the trailing sign).',
      'Common bottom, combine tops, reduce.',
      'Result: $correct.',
    ],
    answerFormat: AnswerFormat.fraction,
  );
}

/// Walk-through: a common bottom, each number rewritten over it, the tops
/// combined, then lowest terms. Two whole numbers go by their distances
/// from zero instead.
List<WalkthroughStep> _rationalAddSubSteps(
  Fraction a,
  Fraction b, {
  required bool isAdd,
}) {
  const asking = DiagramMark.asking;
  const worked = DiagramMark.worked;
  final common = lcm(a.denominator, b.denominator);
  if (common == 1) {
    return _wholeAddSubSteps(a.numerator, b.numerator, isAdd: isAdd);
  }
  final opSym = isAdd ? '+' : '−';
  final aStr = _typeset(a);
  final bStr = _trailing(b);
  final problem = WorkLine('$aStr $opSym $bStr');
  final x = a.numerator * (common ~/ a.denominator);
  final y = b.numerator * (common ~/ b.denominator);
  final top = isAdd ? x + y : x - y;
  final result = isAdd ? a + b : a - b;
  final correct = _typeset(result);
  String over(int n) => '${_signed(n)}/$common';
  final rewritten = WorkLine(
    '${over(x)} $opSym ${y < 0 ? '(${over(y)})' : over(y)}',
    mark: worked,
  );
  final aNew = WorkLine('$aStr = ${over(x)}', mark: worked);
  final needsA = a.denominator != common;
  final needsB = b.denominator != common;

  WalkthroughStep rewrite(Fraction f, int scaled, List<WorkLine> lines) =>
      WalkthroughStep(
        prompt:
            'Change ${_typeset(f)} so its bottom is $common. '
            'What goes on top?',
        answer: _signed(scaled),
        distractors: _signedDistractors([
          f.numerator,
          -scaled,
          common ~/ f.denominator,
        ], answer: scaled),
        diagram: WorkBoardSpec(
          lines: [
            problem,
            ...lines,
            WorkLine('${_typeset(f)} = ?/$common', mark: asking),
          ],
        ),
      );

  final unreduced = over(top);
  // Nothing to simplify: combining the tops can give the answer itself,
  // as long as a rewriting step came before it.
  final oneGo = correct == unreduced && (needsA || needsB);
  final slips = _signedFractionSlips(result, [
    Fraction(-result.numerator, result.denominator),
    Fraction(isAdd ? x - y : x + y, common),
    Fraction(top + 1, common),
    Fraction(top - 1, common),
    Fraction(result.numerator, result.denominator + 1),
  ]);
  final given = '${_signed(x)} $opSym ${y < 0 ? '(${_signed(y)})' : '$y'}';
  // Taking away a negative gets a step of its own; the tops are then added.
  final flips = !isAdd && y < 0;
  final sum = flips ? '${_signed(x)} + ${-y}' : given;
  final adds = isAdd || flips;
  final tops = flips ? WorkLine('tops: $given = $sum', mark: worked) : null;
  final practices = flips && x > 0
      ? null
      : (adds ? 'integers_add' : 'integers_subtract');
  return [
    if (a.denominator > 1 &&
        b.denominator > 1 &&
        a.denominator != b.denominator)
      WalkthroughStep(
        prompt:
            'The bottoms must match. What is the smallest number both '
            '${a.denominator} and ${b.denominator} go into?',
        answer: '$common',
        distractors: stepDistractors([
          a.denominator + b.denominator,
          a.denominator * b.denominator,
          max(a.denominator, b.denominator),
        ], answer: common),
        diagram: WorkBoardSpec(
          lines: [
            problem,
            const WorkLine('bottom = ?', mark: asking),
          ],
        ),
      ),
    if (needsA) rewrite(a, x, const []),
    if (needsB) rewrite(b, y, [if (needsA) aNew]),
    if (flips)
      WalkthroughStep(
        prompt:
            'Look at the tops. Taking away is adding the opposite. '
            'Which is the same?',
        answer: sum,
        distractors: [
          '${_signed(x)} + (${_signed(y)})',
          '${_signed(-x)} + ${-y}',
        ],
        entry: StepEntry.choices,
        answerFormat: AnswerFormat.string,
        diagram: WorkBoardSpec(
          lines: [
            problem,
            if (needsA || needsB) rewritten,
            WorkLine('tops: $given = ?', mark: asking),
          ],
        ),
        practices: 'integers_subtract',
      ),
    if (oneGo)
      WalkthroughStep(
        prompt:
            '${adds ? 'Add' : 'Subtract'} the tops, keep the bottom. '
            'What do you get?',
        answer: correct,
        distractors: slips,
        answerFormat: AnswerFormat.fraction,
        diagram: WorkBoardSpec(
          lines: [
            problem,
            rewritten,
            ?tops,
            WorkLine('($sum)/$common = ?', mark: asking),
          ],
        ),
        practices: practices,
      )
    else ...[
      WalkthroughStep(
        prompt: flips
            ? 'Now add the tops. What do you get?'
            : '${adds ? 'Add' : 'Subtract'} the tops, and watch the signs: '
                  '$sum = ?',
        answer: _signed(top),
        distractors: _signedDistractors([
          -top,
          if (isAdd) x - y else x + y,
          top + 1,
        ], answer: top),
        diagram: WorkBoardSpec(
          lines: [
            problem,
            if (needsA || needsB) rewritten,
            ?tops,
            WorkLine('= ?/$common', mark: asking),
          ],
        ),
        practices: practices,
      ),
      WalkthroughStep(
        prompt: correct == unreduced
            ? 'Keep the bottom, $common. What is the answer?'
            : result.reduce().denominator == 1
            ? 'What whole number is $unreduced?'
            : 'Write $unreduced in lowest terms.',
        answer: correct,
        distractors: slips,
        answerFormat: AnswerFormat.fraction,
        answerShape: correct == unreduced
            ? AnswerShape.any
            : lowestTermsShape(correct),
        diagram: WorkBoardSpec(
          lines: [
            problem,
            if (needsA || needsB) rewritten,
            if (correct == unreduced)
              WorkLine('tops: $sum = ${_signed(top)}', mark: worked)
            else
              WorkLine('= $unreduced', mark: worked),
            const WorkLine('answer = ?', mark: asking),
          ],
        ),
      ),
    ],
  ];
}

/// [_rationalAddSubSteps] for two whole numbers, such as `−2 + 1`.
List<WalkthroughStep> _wholeAddSubSteps(
  int x,
  int b, {
  required bool isAdd,
}) {
  const asking = DiagramMark.asking;
  const worked = DiagramMark.worked;
  String paren(int n) => n < 0 ? '(${_signed(n)})' : '$n';
  final y = isAdd ? b : -b;
  final problem = WorkLine('${_signed(x)} ${isAdd ? '+' : '−'} ${paren(b)}');
  final adding = '${_signed(x)} + ${paren(y)}';
  final given = [
    problem,
    if (!isAdd) WorkLine('= $adding', mark: worked),
  ];
  final total = x + y;

  WalkthroughStep last(String lead, List<WorkLine> done) => WalkthroughStep(
    prompt: '$lead What is $adding?',
    answer: _signed(total),
    distractors: _signedDistractors([
      -total,
      x - y,
      y - x,
    ], answer: total),
    diagram: WorkBoardSpec(
      lines: [
        ...given,
        ...done,
        const WorkLine('answer = ?', mark: asking),
      ],
    ),
    practices: 'integers_add',
  );

  final flip = WalkthroughStep(
    prompt: 'Taking away is adding the opposite. Which is the same?',
    answer: adding,
    distractors: [
      '${_signed(x)} + ${paren(b)}',
      '${_signed(-x)} + ${paren(y)}',
    ],
    entry: StepEntry.choices,
    answerFormat: AnswerFormat.string,
    diagram: WorkBoardSpec(lines: [problem]),
  );

  if ((x < 0) == (y < 0)) {
    // Both positive only happens after a flip, and is then a plain sum.
    return [
      if (!isAdd) flip,
      if (x < 0) ...[
        WalkthroughStep(
          prompt: 'Both are below zero. Add their sizes.',
          answer: '${-total}',
          distractors: stepDistractors([(x - y).abs()], answer: -total),
          diagram: WorkBoardSpec(
            lines: [
              ...given,
              WorkLine('${-x} + ${-y} = ?', mark: asking),
            ],
          ),
        ),
        last('The answer stays below zero.', [
          WorkLine('${-x} + ${-y} = ${-total}', mark: worked),
        ]),
      ] else
        last('Now both are above zero.', const []),
    ];
  }

  final same = x.abs() == y.abs();
  final far = x.abs() >= y.abs() ? x : y;
  final big = max(x.abs(), y.abs());
  final small = min(x.abs(), y.abs());
  return [
    if (!isAdd) flip,
    WalkthroughStep(
      prompt: 'Which number is farther from zero?',
      answer: same ? 'Neither' : _signed(far),
      distractors: same
          ? [_signed(x), _signed(y)]
          : [_signed(far == x ? y : x), 'Neither'],
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: WorkBoardSpec(lines: given),
    ),
    if (same)
      last('They are opposites.', const [])
    else ...[
      WalkthroughStep(
        prompt: 'The signs differ, so find the gap between their sizes.',
        answer: '${big - small}',
        distractors: stepDistractors([big + small], answer: big - small),
        diagram: WorkBoardSpec(
          lines: [
            ...given,
            WorkLine('$big − $small = ?', mark: asking),
          ],
        ),
      ),
      last('Use the sign of ${_signed(far)}.', [
        WorkLine('$big − $small = ${big - small}', mark: worked),
      ]),
    ],
  ];
}

String _signed(int n) => '$n'.replaceAll('-', '−');

List<String> _signedDistractors(
  Iterable<int> candidates, {
  required int answer,
}) => [
  for (final d in stepDistractors(candidates, answer: answer))
    d.replaceAll('-', '−'),
];

/// Up to three of [candidates] that differ in value from [correct] and from
/// each other, typeset.
List<String> _signedFractionSlips(
  Fraction correct,
  List<Fraction> candidates,
) {
  final out = <Fraction>[];
  for (final c in candidates) {
    if (out.length == 3) break;
    if (c.equalsByValue(correct) || out.any(c.equalsByValue)) continue;
    out.add(c);
  }
  return [for (final f in out) _typeset(f)];
}

/// Multiply or divide two signed fractions. Result reduced; never divide
/// by 0.
GeneratedQuestion rationalsMultiplyDivide(Random rand) {
  final isMult = rand.nextBool();
  var a = _pickSignedFraction(rand);
  var b = _pickSignedFraction(rand);
  // Force at least one negative.
  if (a.numerator > 0 && b.numerator > 0) {
    if (rand.nextBool()) {
      a = Fraction(-a.numerator, a.denominator);
    } else {
      b = Fraction(-b.numerator, b.denominator);
    }
  }
  final result = isMult ? a * b : a / b;
  final correct = _typeset(result);

  final opSym = isMult ? '×' : '÷';
  final leadingStr = _typeset(a);
  final trailingStr = _trailing(b);
  final prompt = '$leadingStr $opSym $trailingStr = ?';

  final negResult = Fraction(-result.numerator, result.denominator);
  final flippedOp = isMult ? a / b : a * b;
  final distractors = _rationalDistractors(
    result,
    [
      negResult.toCanonical(), // sign-flipped answer
      flippedOp.toCanonical(), // swapped × and ÷
    ],
    rand,
  );

  final steps = _rationalMulDivSteps(a.reduce(), b.reduce(), isMult: isMult);

  return GeneratedQuestion(
    conceptId: 'rationals_multiply_divide',
    prompt: prompt,
    correctAnswer: correct,
    distractors: distractors,
    steps: steps,
    explanation: [
      '$leadingStr $opSym $trailingStr',
      if (isMult)
        'Multiply tops × tops; bottoms × bottoms; then reduce.'
      else
        'Keep, change, flip: divide → multiply by reciprocal.',
      'Sign: neg × pos = neg; neg × neg = pos.',
      'Result: $correct.',
    ],
    answerFormat: AnswerFormat.fraction,
  );
}

/// Walk-through: flip a divisor, settle the sign, multiply tops and
/// bottoms without signs, then put the sign back.
List<WalkthroughStep> _rationalMulDivSteps(
  Fraction a,
  Fraction b, {
  required bool isMult,
}) {
  const asking = DiagramMark.asking;
  const worked = DiagramMark.worked;
  // What the first number gets multiplied by.
  final r = isMult ? b : Fraction(b.denominator, b.numerator);
  final result = (a * r).reduce();
  final correct = _typeset(result);
  final aStr = _typeset(a);
  final opSym = isMult ? '×' : '÷';
  final problem = WorkLine('$aStr $opSym ${_trailing(b)}');
  final times = '$aStr × ${_trailing(r)}';
  // Once a division is flipped, the product takes the problem's place, so
  // the board never grows past four lines.
  final given = [
    if (isMult) problem else WorkLine(times, mark: worked),
  ];
  final sign = result.numerator < 0 ? '−' : '+';
  final signs = (a.numerator < 0) == (r.numerator < 0)
      ? 'the same'
      : 'different';
  final verdict = sign == '+' ? 'positive' : 'negative';
  final signDone = WorkLine('answer is $verdict', mark: worked);
  final aTop = a.numerator.abs();
  final rTop = r.numerator.abs();
  final top = aTop * rTop;
  final bottom = a.denominator * r.denominator;
  final topDone = WorkLine('tops: $aTop × $rTop = $top', mark: worked);
  final size = bottom == 1 ? '$top' : '$top/$bottom';
  final reduces = result.denominator != bottom;
  // A positive whole-number product is the answer as it stands.
  final plainLast = bottom == 1 && sign == '+';
  final negA = Fraction(-a.numerator, a.denominator);
  final negR = Fraction(-r.numerator, r.denominator);

  return [
    if (!isMult)
      WalkthroughStep(
        prompt: 'Dividing is multiplying by the flip. Which is the same?',
        answer: times,
        distractors: [
          // Dividing by 1 or −1 flips to itself.
          if (!b.equalsByValue(r)) '$aStr × ${_trailing(b)}',
          '$aStr × ${_trailing(negR)}',
          '${_typeset(negA)} ÷ ${_trailing(r)}',
        ],
        entry: StepEntry.choices,
        answerFormat: AnswerFormat.string,
        diagram: WorkBoardSpec(lines: [problem]),
      ),
    WalkthroughStep(
      prompt:
          'Look at $aStr and ${_typeset(r)}. Are their signs the same or '
          'different?',
      answer: '$signs signs',
      distractors: [
        if (signs == 'different') 'the same signs' else 'different signs',
      ],
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: WorkBoardSpec(
        lines: [
          ...given,
          const WorkLine('signs: ?', mark: asking),
        ],
      ),
    ),
    WalkthroughStep(
      prompt:
          'Same signs: positive answer. Different signs: negative. '
          'Which is this?',
      answer: '$verdict answer',
      distractors: [
        if (sign == '+') 'negative answer' else 'positive answer',
      ],
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: WorkBoardSpec(
        lines: [
          ...given,
          WorkLine('signs: $signs', mark: worked),
          const WorkLine('answer is: ?', mark: asking),
        ],
      ),
    ),
    WalkthroughStep(
      prompt: bottom == 1
          ? (plainLast
                ? 'The answer is positive. Multiply the numbers.'
                : 'Leave the signs for now. Multiply the numbers.')
          : 'Leave the signs for now. Multiply the tops.',
      answer: '$top',
      distractors: stepDistractors([aTop + rTop, top + 1], answer: top),
      diagram: WorkBoardSpec(
        lines: [
          ...given,
          signDone,
          WorkLine(
            bottom == 1 ? '$aTop × $rTop = ?' : 'tops: $aTop × $rTop = ?',
            mark: asking,
          ),
        ],
      ),
      practices: aTop <= 10 && rTop <= 10 ? 'mult_facts_within_100' : null,
    ),
    if (bottom > 1)
      WalkthroughStep(
        prompt: a.denominator == 1 || r.denominator == 1
            ? 'A whole number has 1 on the bottom. Multiply the bottoms.'
            : 'Now multiply the bottoms.',
        answer: '$bottom',
        distractors: stepDistractors([
          a.denominator + r.denominator,
          bottom + 1,
        ], answer: bottom),
        diagram: WorkBoardSpec(
          lines: [
            ...given,
            signDone,
            topDone,
            WorkLine(
              'bottoms: ${a.denominator} × ${r.denominator} = ?',
              mark: asking,
            ),
          ],
        ),
      ),
    if (!plainLast)
      WalkthroughStep(
        prompt: !reduces
            ? (sign == '+'
                  ? 'The answer is positive. What is it?'
                  : 'Put the − sign on. What is the answer?')
            : result.denominator == 1
            ? 'What whole number is $size? Remember the sign.'
            : 'Write $size in lowest terms. Remember the sign.',
        answer: correct,
        distractors: _signedFractionSlips(result, [
          Fraction(-result.numerator, result.denominator),
          Fraction(result.denominator, result.numerator),
          if (isMult) a / b else a * b,
          Fraction(result.numerator + 1, result.denominator),
        ]),
        answerFormat: AnswerFormat.fraction,
        answerShape: reduces ? lowestTermsShape(correct) : AnswerShape.any,
        diagram: WorkBoardSpec(
          lines: [
            ...given,
            signDone,
            if (reduces || bottom == 1)
              WorkLine('without the sign: $size', mark: worked)
            else
              WorkLine('top: $top, bottom: $bottom', mark: worked),
            const WorkLine('answer = ?', mark: asking),
          ],
        ),
      ),
  ];
}
