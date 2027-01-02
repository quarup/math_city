import 'dart:math';

import 'package:math_city/domain/questions/distractors.dart';
import 'package:math_city/domain/questions/generated_question.dart';
import 'package:math_city/domain/questions/word_problems/word_problem_framework.dart';

/// Text-only algorithmic fill-in: missing_addend_within_20, missing_factor,
/// numerical_pattern_rule, signed_quantities_context,
/// write_expression_from_words, identify_parts_expression,
/// convert_units_within_system, volume_prism_fractional_edges.

const _minus = '−'; // U+2212 — the typeset minus sign

// ─────────────────────────────────────────────────────────────────────────
// missing_addend_within_20 (G1)
// ─────────────────────────────────────────────────────────────────────────

/// "7 + ___ = 12" or "___ + 7 = 12" → answer fills the blank.
/// Distinct from `add_sub_unknown_position` (which mixes 4 patterns
/// including subtraction) — this one is strictly addend-finding.
GeneratedQuestion missingAddendWithin20(Random rand) {
  late int a;
  late int sum;
  do {
    a = rand.nextInt(18) + 1; // 1..18
    sum = rand.nextInt(19 - a) + a + 1; // > a, ≤ 19
  } while (sum > 19);
  final correct = sum - a;
  final blankFirst = rand.nextBool();
  final prompt = blankFirst ? '___ + $a = $sum' : '$a + ___ = $sum';
  return GeneratedQuestion(
    conceptId: 'missing_addend_within_20',
    prompt: prompt,
    correctAnswer: '$correct',
    distractors: integerDistractorsWith(
      correct,
      rand,
      // Misconception: added instead of subtracted.
      misconception: a + sum,
    ),
    explanation: [
      'To find the missing part, subtract: $sum − $a = $correct.',
      'Check: $a + $correct = $sum.',
    ],
    steps: _missingAddendSteps(
      a: a,
      sum: sum,
      blankFirst: blankFirst,
    ),
  );
}

List<WalkthroughStep> _missingAddendSteps({
  required int a,
  required int sum,
  required bool blankFirst,
}) {
  final equation = blankFirst ? '? + $a = $sum' : '$a + ? = $sum';
  return [
    WalkthroughStep(
      prompt: '$sum is the whole. $a is one part. How do you find the other?',
      answer: '$sum − $a',
      distractors: ['$sum + $a', '$a − $sum'],
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: WorkBoardSpec(lines: [WorkLine(equation)]),
    ),
    WalkthroughStep(
      prompt: 'Start at $a. How many more to get to $sum?',
      answer: '${sum - a}',
      distractors: stepDistractors([sum - a + 1, sum + a], answer: sum - a),
      diagram: WorkBoardSpec(
        lines: [
          WorkLine(equation),
          WorkLine('$sum − $a = ?', mark: DiagramMark.asking),
        ],
      ),
      practices: 'sub_within_20',
    ),
  ];
}

// ─────────────────────────────────────────────────────────────────────────
// missing_factor (G3)
// ─────────────────────────────────────────────────────────────────────────

/// "What number, when multiplied by 6, gives 42?" → 7. Word-form variant
/// of `div_as_unknown_factor` (which uses `___ × 6 = 42` symbol form).
GeneratedQuestion missingFactor(Random rand) {
  final known = rand.nextInt(8) + 2; // 2..9
  final answer = rand.nextInt(9) + 1; // 1..9
  final product = known * answer;
  return GeneratedQuestion(
    conceptId: 'missing_factor',
    prompt: 'What number, when multiplied by $known, gives $product?',
    correctAnswer: '$answer',
    distractors: integerDistractorsWith(
      answer,
      rand,
      misconception: product - known, // subtracted instead of divided
    ),
    explanation: [
      'To find the missing factor, divide: $product ÷ $known = $answer.',
      'Check: $known × $answer = $product.',
    ],
    steps: _missingFactorSteps(
      known: known,
      answer: answer,
    ),
  );
}

List<WalkthroughStep> _missingFactorSteps({
  required int known,
  required int answer,
}) {
  final product = known * answer;
  final story = 'What number, when multiplied by $known, gives $product?';
  final equation = '? × $known = $product';
  return [
    WalkthroughStep(
      prompt: 'Some number times $known is $product. How do you find it?',
      answer: '$product ÷ $known',
      distractors: ['$product × $known', '$product − $known'],
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: WorkBoardSpec(
        story: story,
        storyHighlights: ['multiplied by $known', 'gives $product'],
        lines: [WorkLine(equation)],
      ),
    ),
    WalkthroughStep(
      prompt: 'How many ${known}s make $product?',
      answer: '$answer',
      distractors: stepDistractors(
        [answer + 1, product - known, answer - 1],
        answer: answer,
      ),
      diagram: WorkBoardSpec(
        story: story,
        lines: [
          WorkLine(equation),
          WorkLine('$product ÷ $known = ?', mark: DiagramMark.asking),
        ],
      ),
      practices: 'div_facts_within_100',
    ),
  ];
}

// ─────────────────────────────────────────────────────────────────────────
// numerical_pattern_rule (G4)
// ─────────────────────────────────────────────────────────────────────────

/// "Look at the pattern: 5, 10, 15, 20. What is the rule?" → "Add 5".
/// MC over 4 rule-strings: correct add-step + add-step±1 + multiply-by-2
/// (looks-similar-but-different). CCSS 4.OA.C.5 — Generate a number
/// pattern that follows a given rule.
GeneratedQuestion numericalPatternRule(Random rand) {
  final step = rand.nextInt(8) + 2; // 2..9
  final start = rand.nextInt(9) + 1; // 1..9
  final t0 = start;
  final t1 = t0 + step;
  final t2 = t1 + step;
  final t3 = t2 + step;
  final correct = 'Add $step each time';
  final distractors = <String>{
    'Add ${step + 1} each time',
    'Add ${step - 1} each time',
    'Multiply by 2 each time',
    'Multiply by $step each time',
    if (step + 2 < 12) 'Add ${step + 2} each time',
  }..remove(correct);
  final list = distractors.toList()..shuffle(rand);
  return GeneratedQuestion(
    conceptId: 'numerical_pattern_rule',
    prompt: 'Look at the pattern: $t0, $t1, $t2, $t3. What is the rule?',
    correctAnswer: correct,
    answerFormat: AnswerFormat.string,
    distractors: list.take(3).toList(),
    explanation: [
      '$t1 − $t0 = $step, $t2 − $t1 = $step, $t3 − $t2 = $step.',
      'Each term is $step more than the one before.',
    ],
    steps: _patternRuleSteps(
      terms: [t0, t1, t2, t3],
      correct: correct,
      distractors: list.take(3).toList(),
    ),
  );
}

List<WalkthroughStep> _patternRuleSteps({
  required List<int> terms,
  required String correct,
  required List<String> distractors,
}) {
  final step = terms[1] - terms[0];
  final pattern = WorkLine(terms.join(',  '));
  WorkLine gap(int i, {required bool done}) => WorkLine(
    '${terms[i]} + ${done ? step : '?'} = ${terms[i + 1]}',
    mark: done ? DiagramMark.worked : DiagramMark.asking,
  );
  WalkthroughStep jump(int i) => WalkthroughStep(
    prompt: 'From ${terms[i]} to ${terms[i + 1]}, how much more?',
    answer: '$step',
    distractors: stepDistractors(
      [step + 1, step - 1, terms[i + 1]],
      answer: step,
    ),
    // Choices in every mode: the question is answered in words, so its
    // number pad would carry a space key.
    entry: StepEntry.choices,
    diagram: WorkBoardSpec(
      lines: [
        pattern,
        for (var k = 0; k < i; k++) gap(k, done: true),
        gap(i, done: false),
      ],
    ),
    practices: terms[i + 1] <= 20 ? 'sub_within_20' : 'sub_within_100',
  );
  return [
    jump(0),
    jump(1),
    WalkthroughStep(
      prompt: 'Which rule takes you to the next number every time?',
      answer: correct,
      distractors: distractors,
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: WorkBoardSpec(
        lines: [pattern, gap(0, done: true), gap(1, done: true)],
      ),
    ),
  ];
}

// ─────────────────────────────────────────────────────────────────────────
// signed_quantities_context (G6)
// ─────────────────────────────────────────────────────────────────────────

// `{n}` is replaced with the magnitude, so the amount lands mid-phrase
// ("is 18 metres above sea level"), not appended after it.
const _signedScenarios = [
  ('owes {n} coins', 'has {n} coins'),
  ('is {n} metres below sea level', 'is {n} metres above sea level'),
  ('lost {n} points', 'gained {n} points'),
  ('is {n} degrees below zero', 'is {n} degrees above zero'),
];

/// "Maria owes 10 coins. What integer represents this?" → −10.
/// 50/50 negative/positive context.
GeneratedQuestion signedQuantitiesContext(Random rand) {
  final scenario = _signedScenarios[rand.nextInt(_signedScenarios.length)];
  final isNegative = rand.nextBool();
  final magnitude = rand.nextInt(50) + 5; // 5..54
  final correct = isNegative ? -magnitude : magnitude;
  final template = isNegative ? scenario.$1 : scenario.$2;
  final action = template.replaceAll('{n}', '$magnitude');
  final name = pickRandom(wordProblemNames, rand);
  return GeneratedQuestion(
    conceptId: 'signed_quantities_context',
    prompt: '$name $action. Which integer represents this situation?',
    correctAnswer: _signed(correct),
    distractors: [
      _signed(-correct), // wrong sign
      '0',
      _signed(correct + (isNegative ? -1 : 1)),
    ],
    explanation: [
      '"$action" means the value is ${isNegative ? "below" : "above"} zero.',
      'So the integer is ${_signed(correct)}.',
    ],
    steps: _signedQuantitySteps(
      story: '$name $action. Which integer represents this situation?',
      action: action,
      correct: correct,
    ),
  );
}

List<WalkthroughStep> _signedQuantitySteps({
  required String story,
  required String action,
  required int correct,
}) {
  final isNegative = correct < 0;
  final magnitude = correct.abs();
  final side = isNegative ? 'below zero' : 'above zero';
  // The words that say which side of zero: "owes", "has", "lost",
  // "gained", or "below sea level" and the like.
  final clue = RegExp('(below|above) .*').stringMatch(action);
  return [
    WalkthroughStep(
      prompt: 'Read the orange words. Is that above zero or below zero?',
      answer: side,
      distractors: [if (isNegative) 'above zero' else 'below zero'],
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: WorkBoardSpec(
        story: story,
        storyHighlights: [clue ?? action.split(' ').first],
      ),
    ),
    WalkthroughStep(
      prompt: '$magnitude $side. Which integer is that?',
      answer: _signed(correct),
      distractors: [
        _signed(-correct),
        '0',
        _signed(correct + (isNegative ? -1 : 1)),
      ],
      diagram: WorkBoardSpec(
        story: story,
        storyHighlights: ['$magnitude'],
        lines: [WorkLine(side, mark: DiagramMark.worked)],
      ),
    ),
  ];
}

String _signed(int n) {
  if (n == 0) return '0';
  return n < 0 ? '$_minus${-n}' : '+$n';
}

// ─────────────────────────────────────────────────────────────────────────
// write_expression_from_words (G6)
// ─────────────────────────────────────────────────────────────────────────

const _exprTemplates = [
  // (template, expression-builder)
  ('the sum of n and {b}', '+'),
  ('{b} more than n', 'plus_after'),
  ('the difference of n and {b}', '-'),
  ('{b} less than n', 'minus_after'),
  ('the product of n and {b}', '*'),
  ('{b} times n', 'mult'),
  ('n divided by {b}', '/'),
];

/// "Write an expression for: 5 more than a number n." → MC over four
/// expression strings. Tests the kid's ability to translate English to
/// algebra.
GeneratedQuestion writeExpressionFromWords(Random rand) {
  final tmpl = _exprTemplates[rand.nextInt(_exprTemplates.length)];
  final b = rand.nextInt(8) + 2; // 2..9
  final phrase = tmpl.$1.replaceAll('{b}', '$b');
  final correct = switch (tmpl.$2) {
    '+' => 'n + $b',
    'plus_after' => 'n + $b',
    '-' => 'n − $b',
    'minus_after' => 'n − $b',
    '*' => '$b·n',
    'mult' => '$b·n',
    _ => 'n ÷ $b',
  };
  // Distractor pool — kid-realistic misreads:
  final pool = <String>{
    '$b + n',
    '$b − n',
    'n − $b',
    'n + $b',
    '$b·n',
    'n·$b',
    'n ÷ $b',
    '$b ÷ n',
  }..remove(correct);
  // n + 5 and 5 + n are both right, as are 5·n and n·5: never offer the twin.
  if (correct == 'n + $b') pool.remove('$b + n');
  if (correct == '$b·n') pool.remove('n·$b');
  final list = pool.toList()..shuffle(rand);
  // The reasoning line targets the exact misread the distractors bait —
  // especially word order in "less than", where the named number comes
  // SECOND in the expression.
  final reasoning = switch (tmpl.$2) {
    '+' => 'A sum adds the two parts: n + $b.',
    'plus_after' =>
      '"$b more than n" starts at n and adds $b, so it is n + $b.',
    '-' => 'A difference subtracts in the order named: n first, then − $b.',
    'minus_after' =>
      '"$b less than n" starts at n and takes $b away: n − $b. '
          'The order flips — it is not $b − n.',
    '*' || 'mult' => 'A product multiplies the two parts: $b·n.',
    _ => '"n divided by $b" keeps that order: n ÷ $b, not $b ÷ n.',
  };
  final distractors = list.take(3).toList();
  return GeneratedQuestion(
    conceptId: 'write_expression_from_words',
    prompt: 'Which expression matches "$phrase"?',
    correctAnswer: correct,
    answerFormat: AnswerFormat.string,
    distractors: distractors,
    explanation: [reasoning],
    steps: _expressionFromWordsSteps(
      phrase: phrase,
      template: tmpl.$2,
      b: b,
      correct: correct,
      distractors: distractors,
    ),
  );
}

/// What the key word tells you to do, which number comes first (only where
/// the order matters), then the expression.
List<WalkthroughStep> _expressionFromWordsSteps({
  required String phrase,
  required String template,
  required int b,
  required String correct,
  required List<String> distractors,
}) {
  final (keyWord, operation) = switch (template) {
    '+' => ('sum', 'add'),
    'plus_after' => ('more than', 'add'),
    '-' => ('difference', 'subtract'),
    'minus_after' => ('less than', 'subtract'),
    '*' => ('product', 'multiply'),
    'mult' => ('times', 'multiply'),
    _ => ('divided by', 'divide'),
  };
  final sign = switch (operation) {
    'add' => '+',
    'subtract' => _minus,
    'multiply' => '·',
    _ => '÷',
  };
  final ordered = operation == 'subtract' || operation == 'divide';
  const operations = ['add', 'subtract', 'multiply', 'divide'];
  return [
    WalkthroughStep(
      prompt: 'What does "$keyWord" tell you to do?',
      answer: '$operation them',
      distractors: [
        for (final o in operations)
          if (o != operation) '$o them',
      ],
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: WorkBoardSpec(story: phrase, storyHighlights: [keyWord]),
    ),
    if (ordered)
      WalkthroughStep(
        prompt: operation == 'divide'
            ? 'Which one gets divided? It goes first.'
            : template == 'minus_after'
            ? 'Which one do you take away from? It goes first.'
            : 'A difference keeps the order of the words. What goes first?',
        answer: 'n',
        distractors: ['$b'],
        entry: StepEntry.choices,
        answerFormat: AnswerFormat.string,
        diagram: WorkBoardSpec(
          story: phrase,
          lines: [WorkLine('? $sign ?', mark: DiagramMark.asking)],
        ),
      ),
    WalkthroughStep(
      prompt: 'Which expression matches the words?',
      answer: correct,
      distractors: distractors,
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: WorkBoardSpec(
        story: phrase,
        storyHighlights: [phrase],
        lines: [
          WorkLine('${ordered ? 'n' : '?'} $sign ?', mark: DiagramMark.worked),
        ],
      ),
    ),
  ];
}

// ─────────────────────────────────────────────────────────────────────────
// identify_parts_expression (G6)
// ─────────────────────────────────────────────────────────────────────────

/// "In the expression 4x + 7, what is the coefficient of x?" → 4.
/// Three question shapes drawn uniformly: coefficient / constant / # of
/// terms. CCSS 6.EE.A.2 — Identify parts of an expression.
GeneratedQuestion identifyPartsExpression(Random rand) {
  // Two-term expression `ax + b` with `a ∈ [2, 9]`, `b ∈ [1, 19]`.
  final a = rand.nextInt(8) + 2;
  final b = rand.nextInt(19) + 1;
  final flavor = rand.nextInt(3);
  late String prompt;
  late String correct;
  late List<String> distractors;
  switch (flavor) {
    case 0: // coefficient
      prompt = 'In the expression ${a}x + $b, what is the coefficient of x?';
      correct = '$a';
      distractors = integerDistractorsWith(
        a,
        rand,
        misconception: b, // gave the constant
      );
    case 1: // constant
      prompt = 'In the expression ${a}x + $b, what is the constant term?';
      correct = '$b';
      distractors = integerDistractorsWith(
        b,
        rand,
        misconception: a, // gave the coefficient
      );
    default: // # of terms
      prompt = 'How many terms are in the expression ${a}x + $b?';
      correct = '2';
      distractors = ['1', '3', '${a + b}'];
  }
  return GeneratedQuestion(
    conceptId: 'identify_parts_expression',
    prompt: prompt,
    correctAnswer: correct,
    distractors: distractors,
    // Answer the asked part and define the word — a dump of all three
    // facts taught none of them.
    explanation: [
      switch (flavor) {
        0 => 'The coefficient is the number multiplying x — here it is $a.',
        1 => 'The constant is the term with no x — here it is $b.',
        _ => '${a}x and $b are the two terms (joined by +).',
      },
    ],
    steps: _partsOfExpressionSteps(a, b, flavor, distractors),
  );
}

/// What the named part does in `ax + b`, then the part itself.
List<WalkthroughStep> _partsOfExpressionSteps(
  int a,
  int b,
  int flavor,
  List<String> distractors,
) {
  final expression = WorkLine('${a}x + $b');
  const asking = DiagramMark.asking;
  const worked = DiagramMark.worked;
  return switch (flavor) {
    0 => [
      WalkthroughStep(
        prompt: 'What does ${a}x mean?',
        answer: '$a times x',
        distractors: ['$a more than x', '$a less than x'],
        entry: StepEntry.choices,
        answerFormat: AnswerFormat.string,
        diagram: WorkBoardSpec(
          lines: [
            expression,
            WorkLine('${a}x = ?', mark: asking),
          ],
        ),
      ),
      WalkthroughStep(
        prompt: 'The coefficient is the number that multiplies x. What is it?',
        answer: '$a',
        distractors: distractors,
        diagram: WorkBoardSpec(
          lines: [
            expression,
            WorkLine('${a}x = $a times x', mark: worked),
            const WorkLine('coefficient: ?', mark: asking),
          ],
        ),
      ),
    ],
    1 => [
      WalkthroughStep(
        prompt: 'Say x gets bigger. Which part changes?',
        answer: '${a}x',
        distractors: ['$b', 'both parts'],
        entry: StepEntry.choices,
        answerFormat: AnswerFormat.string,
        diagram: WorkBoardSpec(
          lines: [
            expression,
            const WorkLine('? changes with x', mark: asking),
          ],
        ),
      ),
      WalkthroughStep(
        prompt: 'The constant is the part that never changes. What is it?',
        answer: '$b',
        distractors: distractors,
        diagram: WorkBoardSpec(
          lines: [
            expression,
            WorkLine('${a}x changes with x', mark: worked),
            const WorkLine('? never changes', mark: asking),
          ],
        ),
      ),
    ],
    _ => [
      WalkthroughStep(
        prompt: 'Terms are the parts that + joins. What is the first term?',
        answer: '${a}x',
        distractors: ['$a', 'x', '${a}x + $b'],
        entry: StepEntry.choices,
        answerFormat: AnswerFormat.string,
        diagram: WorkBoardSpec(
          lines: [
            expression,
            const WorkLine('first term: ?', mark: asking),
          ],
        ),
      ),
      WalkthroughStep(
        prompt: 'Count every part that + joins. How many terms?',
        answer: '2',
        distractors: distractors,
        diagram: WorkBoardSpec(
          lines: [
            WorkLine('${a}x + $b', mark: asking),
            WorkLine('first term: ${a}x', mark: worked),
          ],
        ),
      ),
    ],
  };
}

// ─────────────────────────────────────────────────────────────────────────
// convert_units_within_system (G4)
// ─────────────────────────────────────────────────────────────────────────

const _unitConversions = [
  ('centimetres', 'millimetres', 10),
  ('kilograms', 'grams', 1000),
  ('hours', 'minutes', 60),
  ('minutes', 'seconds', 60),
  ('litres', 'millilitres', 1000),
  ('metres', 'centimetres', 100),
  ('kilometres', 'metres', 1000),
];

/// "How many centimetres are in 4 metres?" → 400. Big-unit → small-unit
/// conversion with integer multiplier. Tests CCSS 4.MD.A.1.
GeneratedQuestion convertUnitsWithinSystem(Random rand) {
  final c = _unitConversions[rand.nextInt(_unitConversions.length)];
  final n = rand.nextInt(8) + 2; // 2..9
  final correct = n * c.$3;
  return GeneratedQuestion(
    conceptId: 'convert_units_within_system',
    prompt: 'How many ${c.$2} are in $n ${c.$1}?',
    correctAnswer: '$correct',
    distractors: integerDistractorsWith(
      correct,
      rand,
      misconception: n + c.$3, // added instead of multiplied
    ),
    explanation: [
      '1 ${_singular(c.$1)} = ${c.$3} ${c.$2}.',
      '$n × ${c.$3} = $correct.',
    ],
    steps: _convertUnitsSteps(
      big: c.$1,
      small: c.$2,
      factor: c.$3,
      n: n,
    ),
  );
}

List<WalkthroughStep> _convertUnitsSteps({
  required String big,
  required String small,
  required int factor,
  required int n,
}) {
  final story = 'How many $small are in $n $big?';
  final unit = _singular(big);
  final fact = WorkLine('1 $unit = $factor $small', mark: DiagramMark.worked);
  return [
    WalkthroughStep(
      prompt: 'How many $small are in 1 $unit?',
      answer: '$factor',
      distractors: stepDistractors(
        const [10, 100, 1000, 60],
        answer: factor,
      ),
      diagram: WorkBoardSpec(
        story: story,
        storyHighlights: [small, big],
        lines: [WorkLine('1 $unit = ? $small', mark: DiagramMark.asking)],
      ),
    ),
    WalkthroughStep(
      prompt: 'How do you find the $small in $n $big?',
      answer: '$n × $factor',
      distractors: ['$n + $factor', '$factor ÷ $n'],
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: WorkBoardSpec(
        story: story,
        storyHighlights: ['$n $big'],
        lines: [fact],
      ),
    ),
    WalkthroughStep(
      prompt: '$n groups of $factor. How many $small is that?',
      answer: '${n * factor}',
      distractors: stepDistractors(
        [n + factor, (n - 1) * factor, (n + 1) * factor],
        answer: n * factor,
      ),
      diagram: WorkBoardSpec(
        story: story,
        lines: [
          fact,
          WorkLine('$n × $factor = ?', mark: DiagramMark.asking),
        ],
      ),
      practices: switch (factor) {
        10 => 'mult_facts_10',
        60 => 'mult_1digit_by_multiple_of_10',
        _ => null,
      },
    ),
  ];
}

// Every big unit above is a regular plural ending in a bare "s" (a
// strip-es rule would turn "minutes" into "minut").
String _singular(String plural) =>
    plural.endsWith('s') ? plural.substring(0, plural.length - 1) : plural;

// ─────────────────────────────────────────────────────────────────────────
// volume_prism_fractional_edges (G6)
// ─────────────────────────────────────────────────────────────────────────

/// "A rectangular prism has length 1/2 m, width 3 m, height 2 m. Volume?"
/// → 3 m³. l × w × h where at most one edge is a unit fraction so the
/// answer remains a clean whole number.
GeneratedQuestion volumePrismFractionalEdges(Random rand) {
  // l = 1/d with d ∈ {2, 3, 4}; w, h ∈ [2, 12] with w * h divisible by d.
  final d = [2, 3, 4][rand.nextInt(3)];
  late int w;
  late int h;
  do {
    w = rand.nextInt(11) + 2;
    h = rand.nextInt(11) + 2;
  } while ((w * h) % d != 0);
  final correct = (w * h) ~/ d;
  return GeneratedQuestion(
    conceptId: 'volume_prism_fractional_edges',
    prompt:
        'A rectangular prism has length 1/$d m, width $w m, '
        'and height $h m. What is its volume, in cubic meters?',
    correctAnswer: '$correct',
    distractors: integerDistractorsWith(
      correct,
      rand,
      misconception: w * h, // forgot to multiply by 1/d
    ),
    explanation: [
      'V = l × w × h = (1/$d) × $w × $h.',
      '= ${w * h}/$d = $correct.',
    ],
    steps: _fractionalPrismSteps(d: d, w: w, h: h),
  );
}

List<WalkthroughStep> _fractionalPrismSteps({
  required int d,
  required int w,
  required int h,
}) {
  final story =
      'A rectangular prism has length 1/$d m, width $w m, '
      'and height $h m. What is its volume, in cubic meters?';
  final area = w * h;
  final volume = area ~/ d;
  final whole = WorkLine('1/$d × $w × $h');
  return [
    WalkthroughStep(
      prompt: 'Which one gives the volume of this prism?',
      answer: '1/$d × $w × $h',
      distractors: ['1/$d + $w + $h', '$w × $h', '$d × $w × $h'],
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: WorkBoardSpec(
        story: story,
        storyHighlights: ['length 1/$d m', 'width $w m', 'height $h m'],
      ),
    ),
    WalkthroughStep(
      prompt: 'Multiply the two whole numbers first. What do you get?',
      answer: '$area',
      distractors: stepDistractors(
        [w + h, area + w, area - h],
        answer: area,
      ),
      diagram: WorkBoardSpec(
        story: story,
        storyHighlights: ['width $w m', 'height $h m'],
        lines: [
          whole,
          WorkLine('$w × $h = ?', mark: DiagramMark.asking),
        ],
      ),
      practices: w <= 10 && h <= 10 ? 'mult_facts_within_100' : null,
    ),
    WalkthroughStep(
      prompt: 'Split $area into $d equal parts. How big is one part?',
      answer: '$volume',
      distractors: stepDistractors(
        [area, area - d, area * d],
        answer: volume,
      ),
      diagram: WorkBoardSpec(
        story: story,
        storyHighlights: ['length 1/$d m'],
        lines: [
          whole,
          WorkLine('$w × $h = $area', mark: DiagramMark.worked),
          WorkLine('1/$d × $area = ?', mark: DiagramMark.asking),
        ],
      ),
      practices: 'mult_fraction_by_whole',
    ),
  ];
}
