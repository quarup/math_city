import 'dart:math';

import 'package:math_city/domain/questions/diagram_spec.dart';
import 'package:math_city/domain/questions/distractors.dart';
import 'package:math_city/domain/questions/fraction.dart';
import 'package:math_city/domain/questions/generated_question.dart';
import 'package:math_city/domain/questions/word_problems/word_problem_framework.dart';

// ---------------------------------------------------------------------------
// Generators
// ---------------------------------------------------------------------------

/// "What fraction is shaded?" — shows a fraction bar and asks for a/b.
///
/// The answer is the *visible* form on the bar, both numbers (the kid
/// counts what they see): simplification is a separate concept
/// (`simplify_fraction`), so only that exact fraction is accepted. The
/// usual miss is top and bottom swapped, which is what the walk-through
/// takes apart: count the parts (bottom box), count the shaded ones (top
/// box).
GeneratedQuestion fractionAOverB(Random rand) {
  final denominator = rand.nextInt(7) + 2; // 2..8
  final numerator = rand.nextInt(denominator - 1) + 1; // 1..denom-1 (proper)
  const bar = FractionBarSpec.new;
  return GeneratedQuestion(
    conceptId: 'fraction_a_over_b',
    prompt: 'What fraction of the bar is shaded?',
    diagram: bar(
      numerator: numerator,
      denominator: denominator,
      readShading: true,
    ),
    correctAnswer: '$numerator/$denominator',
    distractors: fractionDistractors(
      Fraction(numerator, denominator),
      [
        // Top and bottom swapped.
        '$denominator/$numerator',
        // Counted the un-shaded parts.
        '${denominator - numerator}/$denominator',
        // Shaded over un-shaded.
        '$numerator/${denominator - numerator}',
      ],
      rand,
    ),
    explanation: [
      '$denominator equal parts in the bar: that goes on the bottom.',
      '$numerator of them are shaded: that goes on top.',
      'So $numerator/$denominator of the bar is shaded.',
    ],
    answerFormat: AnswerFormat.fraction,
    answerShape: AnswerShape.exactString,
    steps: [
      WalkthroughStep(
        prompt: 'How many equal parts does the bar have?',
        answer: '$denominator',
        entry: StepEntry.inPlace,
        slot: FractionSlot.denominator,
        diagram: bar(
          numerator: numerator,
          denominator: denominator,
          readShading: true,
          count: FractionBarCount.all,
        ),
      ),
      WalkthroughStep(
        prompt: 'How many parts are shaded?',
        answer: '$numerator',
        entry: StepEntry.inPlace,
        slot: FractionSlot.numerator,
        diagram: bar(
          numerator: numerator,
          denominator: denominator,
          readShading: true,
          count: FractionBarCount.shaded,
        ),
      ),
    ],
  );
}

/// Compare two fractions with the same denominator. Answer is the larger
/// fraction (ties excluded).
GeneratedQuestion compareFractionsSameDenom(Random rand) {
  final denominator = rand.nextInt(7) + 3; // 3..9
  final n1 = rand.nextInt(denominator - 1) + 1;
  int n2;
  do {
    n2 = rand.nextInt(denominator) + 1; // 1..denom
  } while (n2 == n1);
  final left = '$n1/$denominator';
  final right = '$n2/$denominator';
  final correct = n1 > n2 ? left : right;
  final wrong = n1 > n2 ? right : left;
  final more = max(n1, n2);
  final fewer = min(n1, n2);
  final problem = WorkLine('$left or $right');
  const samePieces = WorkLine(
    'pieces: same size',
    mark: DiagramMark.worked,
  );
  final steps = [
    WalkthroughStep(
      prompt: 'Look at the bottom numbers. How big are the pieces?',
      answer: 'The same size',
      distractors: ['Bigger in $left', 'Bigger in $right'],
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: WorkBoardSpec(
        lines: [
          problem,
          const WorkLine('pieces: ?', mark: DiagramMark.asking),
        ],
      ),
    ),
    WalkthroughStep(
      prompt: 'The top counts the pieces. Which is more: $n1 or $n2 pieces?',
      answer: '$more',
      distractors: ['$fewer', if (denominator != more) '$denominator'],
      entry: StepEntry.choices,
      diagram: WorkBoardSpec(
        lines: [
          problem,
          samePieces,
          const WorkLine('more pieces: ?', mark: DiagramMark.asking),
        ],
      ),
    ),
    WalkthroughStep(
      prompt: 'So which fraction is bigger?',
      answer: correct,
      distractors: [wrong, 'They are equal'],
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: WorkBoardSpec(
        lines: [
          problem,
          samePieces,
          WorkLine('more pieces: $more', mark: DiagramMark.worked),
          const WorkLine('bigger: ?', mark: DiagramMark.asking),
        ],
      ),
    ),
  ];
  return GeneratedQuestion(
    conceptId: 'compare_fractions_same_denom',
    prompt: 'Which is bigger: $left or $right?',
    correctAnswer: correct,
    distractors: <String>[
      wrong,
      'They are equal',
      // Not the tops added up: that is no choice of the two asked about,
      // and often bigger than both.
      'Cannot tell',
    ],
    steps: steps,
    explanation: [
      'Both fractions have $denominator on the bottom.',
      'So just compare the tops: ${n1 > n2 ? '$n1 > $n2' : '$n2 > $n1'}.',
      '$correct is bigger.',
    ],
    // The kid picks one of the two displayed fractions (or "They are
    // equal") — the question only makes sense against the choice list.
    multipleChoiceOnly: true,
  );
}

/// "Find an equivalent fraction" — show a starting fraction, name a
/// multiplier in the prompt, ask for the result. Requires canonical form
/// because the multiplier is fixed (the lesson is "apply the multiplier",
/// not "find any equivalent").
GeneratedQuestion equivalentFractionsVisual(Random rand) {
  final denominator = rand.nextInt(4) + 2; // 2..5
  final numerator = rand.nextInt(denominator - 1) + 1; // proper
  final multiplier = rand.nextInt(3) + 2; // 2..4
  final equivN = numerator * multiplier;
  final equivD = denominator * multiplier;
  final correct = '$equivN/$equivD';
  final distractors = fractionDistractors(
    Fraction(equivN, equivD),
    [
      '${numerator * multiplier}/$denominator', // only-num scaled
      '$numerator/${denominator * multiplier}', // only-denom scaled
      '${equivN + 1}/$equivD', // off-by-one num
      '$equivN/${equivD + 1}', // off-by-one denom
    ],
    rand,
  );
  return GeneratedQuestion(
    conceptId: 'equivalent_fractions_visual',
    // An instruction rather than "Which is equal to…?" — that phrasing
    // literally admits the original fraction itself as an answer.
    prompt:
        'Multiply top and bottom by $multiplier: '
        '$numerator/$denominator = ?',
    // subdivideAll draws the ×multiplier partition inside every
    // segment, so the bar shows the equivalence itself: heavy lines
    // read n/d, light lines read (n·m)/(d·m).
    diagram: FractionBarSpec(
      numerator: numerator,
      denominator: denominator,
      subdivideAll: multiplier,
    ),
    correctAnswer: correct,
    distractors: distractors,
    explanation: [
      '$numerator × $multiplier = $equivN',
      '$denominator × $multiplier = $equivD',
      'So $numerator/$denominator = $equivN/$equivD.',
    ],
    answerFormat: AnswerFormat.fraction,
    answerShape: AnswerShape.exactString,
    // Under the bar stands the times sum, which ties the pieces to
    // "multiply top and bottom". Counts under the parts would give the
    // answer away when one part is shaded.
    steps: [
      WalkthroughStep(
        prompt:
            'Top: $numerator shaded ${numerator == 1 ? 'part' : 'parts'}, '
            '${numerator == 1 ? '' : 'each '}cut into $multiplier. '
            'How many shaded pieces?',
        answer: '$equivN',
        entry: StepEntry.inPlace,
        slot: FractionSlot.numerator,
        diagram: FractionBarSpec(
          numerator: numerator,
          denominator: denominator,
          subdivideAll: multiplier,
          count: FractionBarCount.shaded,
          working: '$numerator × $multiplier = ?',
        ),
      ),
      WalkthroughStep(
        prompt:
            'Bottom: $denominator parts, each cut into $multiplier. '
            'How many pieces in the whole bar?',
        answer: '$equivD',
        entry: StepEntry.inPlace,
        slot: FractionSlot.denominator,
        diagram: FractionBarSpec(
          numerator: numerator,
          denominator: denominator,
          subdivideAll: multiplier,
          count: FractionBarCount.all,
          working: '$denominator × $multiplier = ?',
        ),
      ),
    ],
  );
}

/// "Find an equivalent fraction with denominator D." The kid has to figure
/// out the multiplier themselves (vs `equivalent_fractions_visual` where
/// the multiplier is stated). The blank is the numerator alone — the
/// denominator is already printed in the prompt — so the answer is the
/// plain integer that fills it, and typing it on the keypad grades right.
GeneratedQuestion equivalentFractionsCompute(Random rand) {
  final baseDen = rand.nextInt(7) + 2; // 2..8
  final baseNum = rand.nextInt(baseDen - 1) + 1; // proper
  final multiplier = rand.nextInt(8) + 2; // 2..9
  final targetDen = baseDen * multiplier;
  final targetNum = baseNum * multiplier;
  final problem = WorkLine('$baseNum/$baseDen = ?/$targetDen');
  final steps = [
    WalkthroughStep(
      prompt: 'Look at the bottoms. $baseDen times what makes $targetDen?',
      answer: '$multiplier',
      distractors: stepDistractors([
        targetDen - baseDen,
        multiplier + 1,
        multiplier - 1,
      ], answer: multiplier),
      diagram: WorkBoardSpec(
        lines: [
          problem,
          WorkLine('$baseDen × ? = $targetDen', mark: DiagramMark.asking),
        ],
      ),
      practices: 'div_facts_within_100',
    ),
    WalkthroughStep(
      prompt: 'Do the same to the top. What is the new top?',
      answer: '$targetNum',
      distractors: stepDistractors([
        baseNum,
        baseNum + multiplier,
        targetNum + baseNum,
      ], answer: targetNum),
      diagram: WorkBoardSpec(
        lines: [
          problem,
          WorkLine(
            '$baseDen × $multiplier = $targetDen',
            mark: DiagramMark.worked,
          ),
          WorkLine('$baseNum × $multiplier = ?', mark: DiagramMark.asking),
        ],
      ),
      practices: 'mult_facts_within_100',
    ),
  ];
  return GeneratedQuestion(
    conceptId: 'equivalent_fractions_compute',
    prompt: '$baseNum/$baseDen = ___/$targetDen',
    correctAnswer: '$targetNum',
    distractors: integerDistractorsWith(
      targetNum,
      rand,
      // Forgot to scale the numerator along with the denominator.
      misconception: baseNum,
    ),
    steps: steps,
    explanation: [
      'Bottoms: $baseDen × $multiplier = $targetDen.',
      'Apply the same multiplier on top: $baseNum × $multiplier = $targetNum.',
      'So $baseNum/$baseDen = $targetNum/$targetDen.',
    ],
  );
}

/// Compare two fractions with the same numerator (e.g. 3/4 vs 3/7).
/// Bigger denominator → smaller fraction. Answer is the larger of the two
/// shown fractions.
GeneratedQuestion compareFractionsSameNum(Random rand) {
  final numerator = rand.nextInt(5) + 1; // 1..5
  final d1 = rand.nextInt(7) + numerator + 1; // > num so the fraction is proper
  int d2;
  do {
    d2 = rand.nextInt(7) + numerator + 1;
  } while (d2 == d1);
  final left = '$numerator/$d1';
  final right = '$numerator/$d2';
  final correct = d1 < d2 ? left : right; // smaller denom → bigger fraction
  final wrong = d1 < d2 ? right : left;
  final fewParts = min(d1, d2);
  final manyParts = max(d1, d2);
  // Both bars, [shaded] parts of each; once found, the bar with the bigger
  // parts says so.
  FractionBarSpec bars(int shaded, {required bool found}) {
    FractionBarSpec bar(int parts, {FractionBarSpec? against}) =>
        FractionBarSpec(
          numerator: shaded,
          denominator: parts,
          count: FractionBarCount.shaded,
          label: '$shaded/$parts',
          found: found && parts == fewParts ? 'bigger parts' : null,
          against: against,
        );
    return bar(d1, against: bar(d2));
  }

  final steps = [
    WalkthroughStep(
      prompt: 'Cut the same bar into $d1 or $d2. Which parts are bigger?',
      answer: 'Cut into $fewParts',
      distractors: ['Cut into $manyParts', 'The same size'],
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: bars(1, found: false),
    ),
    WalkthroughStep(
      prompt: numerator == 1
          ? 'Each fraction is 1 part. So which fraction is bigger?'
          : 'Each fraction is $numerator parts. So which fraction is bigger?',
      answer: correct,
      distractors: [wrong, 'They are equal'],
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: bars(numerator, found: true),
    ),
  ];
  return GeneratedQuestion(
    conceptId: 'compare_fractions_same_num',
    prompt: 'Which is bigger: $left or $right?',
    correctAnswer: correct,
    distractors: <String>[
      wrong,
      'They are equal',
      'Cannot tell',
    ],
    steps: steps,
    explanation: [
      'Both fractions have $numerator on top.',
      'A smaller bottom means bigger pieces, so the fraction is bigger.',
      '${d1 < d2 ? '$d1 < $d2' : '$d2 < $d1'}, so $correct is bigger.',
    ],
    // Picking between the two displayed fractions (or "They are equal")
    // needs the choice list; typing one back on the keypad tests nothing.
    multipleChoiceOnly: true,
  );
}

/// Compare two fractions with different numerators AND different
/// denominators. Solved via cross-multiplication. Answer is the larger of
/// the two shown fractions.
GeneratedQuestion compareFractionsUnlike(Random rand) {
  var n1 = 0;
  var d1 = 0;
  var n2 = 0;
  var d2 = 0;
  // Loop until we get two non-equivalent, non-trivially-comparable fractions.
  while (d1 == d2 || n1 == n2 || n1 * d2 == n2 * d1) {
    d1 = rand.nextInt(7) + 3; // 3..9
    n1 = rand.nextInt(d1 - 1) + 1; // 1..d1-1
    d2 = rand.nextInt(7) + 3;
    n2 = rand.nextInt(d2 - 1) + 1;
  }
  final left = '$n1/$d1';
  final right = '$n2/$d2';
  final cross1 = n1 * d2;
  final cross2 = n2 * d1;
  final correct = cross1 > cross2 ? left : right;
  final wrong = cross1 > cross2 ? right : left;
  final compareSummary = cross1 > cross2
      ? '$cross1 > $cross2'
      : '$cross2 > $cross1';
  // Same bottoms for both (the product of the two), which is where the
  // cross products come from.
  final product = d1 * d2;
  final problem = WorkLine('$left or $right');
  final leftSame = WorkLine(
    '$left = $cross1/$product',
    mark: DiagramMark.worked,
  );
  final steps = [
    WalkthroughStep(
      prompt: 'Give both the same bottom. What is $d1 × $d2?',
      answer: '$product',
      entry: StepEntry.choices,
      distractors: stepDistractors([
        d1 + d2,
        product + d1,
        product - d2,
      ], answer: product),
      diagram: WorkBoardSpec(
        lines: [
          problem,
          const WorkLine('bottom = ?', mark: DiagramMark.asking),
        ],
      ),
      practices: 'mult_facts_within_100',
    ),
    WalkthroughStep(
      prompt:
          '$d1 × $d2 = $product. Do the same to the top: what is $n1 × $d2?',
      answer: '$cross1',
      entry: StepEntry.choices,
      distractors: stepDistractors([
        n1,
        n1 * d1,
        n1 + d2,
      ], answer: cross1),
      diagram: WorkBoardSpec(
        lines: [
          problem,
          WorkLine('$left = ?/$product', mark: DiagramMark.asking),
        ],
      ),
    ),
    WalkthroughStep(
      prompt:
          '$d2 × $d1 = $product. Do the same to the top: what is $n2 × $d1?',
      answer: '$cross2',
      entry: StepEntry.choices,
      distractors: stepDistractors([
        n2,
        n2 * d2,
        n2 + d1,
      ], answer: cross2),
      diagram: WorkBoardSpec(
        lines: [
          problem,
          leftSame,
          WorkLine('$right = ?/$product', mark: DiagramMark.asking),
        ],
      ),
    ),
    WalkthroughStep(
      prompt: 'Same bottoms now, so look at the tops. Which is bigger?',
      answer: correct,
      distractors: [wrong, 'They are equal'],
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: WorkBoardSpec(
        lines: [
          problem,
          leftSame,
          WorkLine('$right = $cross2/$product', mark: DiagramMark.worked),
          const WorkLine('bigger: ?', mark: DiagramMark.asking),
        ],
      ),
    ),
  ];
  return GeneratedQuestion(
    conceptId: 'compare_fractions_unlike',
    prompt: 'Which is bigger: $left or $right?',
    correctAnswer: correct,
    distractors: <String>[
      wrong,
      'They are equal',
      'Cannot tell',
    ],
    steps: steps,
    explanation: [
      'Multiply each top by the other bottom and compare the products:',
      '$n1 × $d2 = $cross1 and $n2 × $d1 = $cross2.',
      '$compareSummary, so $correct is bigger.',
    ],
    // Same as compare_fractions_same_num: the answer is one of the two
    // fractions already on screen, so this only works as multiple choice.
    multipleChoiceOnly: true,
  );
}

/// "Simplify this fraction to lowest terms." Picks a reducible fraction
/// (GCF > 1) and asks for the reduced form. Canonical-required — the
/// lesson IS producing the simplest form.
GeneratedQuestion simplifyFraction(Random rand) {
  var baseN = 0;
  var baseD = 0;
  var gcf = 0;
  // Loop until we pick a reducible fraction (gcf > 1) with reasonable size.
  while (gcf <= 1 || baseD > 60 || _gcdInt(baseN, baseD) <= 1) {
    final reducedN = rand.nextInt(6) + 1; // 1..6
    final reducedD = rand.nextInt(8) + 2; // 2..9
    if (reducedN >= reducedD) continue;
    gcf = rand.nextInt(4) + 2; // 2..5
    baseN = reducedN * gcf;
    baseD = reducedD * gcf;
  }
  final correctF = Fraction(baseN, baseD);
  final correct = correctF.toCanonical();
  final distractors = fractionDistractors(
    correctF,
    [
      // "divided only numerator" / "divided only denominator" misconceptions.
      '${baseN ~/ gcf}/$baseD',
      '$baseN/${baseD ~/ gcf}',
      // Off-by-one variants on the reduced form.
      '${(baseN ~/ gcf) + 1}/${baseD ~/ gcf}',
      // Swapped reduced.
      '${baseD ~/ gcf}/${baseN ~/ gcf}',
    ],
    rand,
  );
  // Walk-through: the biggest shared divisor (which may be more than [gcf]),
  // then divide top and bottom into the answer's two boxes.
  final divisor = _gcdInt(baseN, baseD);
  final newTop = baseN ~/ divisor;
  final newBottom = baseD ~/ divisor;
  final problem = WorkLine('$baseN/$baseD');
  final found = WorkLine(
    'divide both by $divisor',
    mark: DiagramMark.worked,
  );
  final practice = divisor <= 10 ? 'div_facts_within_100' : null;
  final steps = [
    WalkthroughStep(
      prompt: 'What is the biggest number that divides both $baseN and $baseD?',
      answer: '$divisor',
      distractors: stepDistractors([
        for (var k = divisor - 1; k > 1; k--)
          if (divisor % k == 0) k,
        if (baseN != divisor) baseN,
        divisor * 2,
        divisor + 1,
      ], answer: divisor),
      diagram: WorkBoardSpec(
        lines: [
          problem,
          const WorkLine('divide both by ?', mark: DiagramMark.asking),
        ],
      ),
    ),
    WalkthroughStep(
      prompt: 'Divide the top by $divisor. What is the new top?',
      answer: '$newTop',
      entry: StepEntry.inPlace,
      slot: FractionSlot.numerator,
      diagram: WorkBoardSpec(
        lines: [
          problem,
          found,
          WorkLine('$baseN ÷ $divisor = ?', mark: DiagramMark.asking),
        ],
      ),
      practices: practice,
    ),
    WalkthroughStep(
      prompt: 'Divide the bottom by $divisor too. What is the new bottom?',
      answer: '$newBottom',
      entry: StepEntry.inPlace,
      slot: FractionSlot.denominator,
      diagram: WorkBoardSpec(
        lines: [
          problem,
          found,
          WorkLine('$baseN ÷ $divisor = $newTop', mark: DiagramMark.worked),
          WorkLine('$baseD ÷ $divisor = ?', mark: DiagramMark.asking),
        ],
      ),
      practices: practice,
    ),
  ];
  return GeneratedQuestion(
    conceptId: 'simplify_fraction',
    prompt: 'Simplify $baseN/$baseD to lowest terms.',
    correctAnswer: correct,
    distractors: distractors,
    steps: steps,
    explanation: [
      'Find a number that divides both $baseN and $baseD.',
      '$baseN ÷ $gcf = ${baseN ~/ gcf}; $baseD ÷ $gcf = ${baseD ~/ gcf}',
      'So $baseN/$baseD = $correct.',
    ],
    answerFormat: AnswerFormat.fraction,
    answerShape: AnswerShape.exactString,
  );
}

int _gcdInt(int a, int b) {
  var x = a.abs();
  var y = b.abs();
  while (y != 0) {
    final t = y;
    y = x % y;
    x = t;
  }
  return x;
}

/// Walk-through for adding or subtracting over one bottom: the bottom
/// stays, work the tops, and simplify only when there is something to
/// simplify. Both are typed into the answer's two boxes, unless the answer
/// is a whole number (`4/4` is `1`), which the boxes cannot take.
List<WalkthroughStep> _likeDenomSteps({
  required int a,
  required int b,
  required int denominator,
  required String op,
  required int result,
  required String correct,
}) {
  final adding = op == '+';
  final problem = WorkLine('$a/$denominator $op $b/$denominator');
  final unreduced = '$result/$denominator';
  final boxes = correct.contains('/');
  final entry = boxes ? StepEntry.inPlace : StepEntry.auto;
  return [
    WalkthroughStep(
      prompt: 'Same-size pieces. What is the bottom of the answer?',
      answer: '$denominator',
      distractors: stepDistractors([
        denominator * 2,
        a + b,
      ], answer: denominator),
      entry: entry,
      slot: boxes ? FractionSlot.denominator : null,
      diagram: WorkBoardSpec(
        lines: [
          problem,
          const WorkLine('bottom = ?', mark: DiagramMark.asking),
        ],
      ),
    ),
    WalkthroughStep(
      prompt: adding
          ? 'Add the tops. How many pieces in all?'
          : 'Take away the tops. How many pieces are left?',
      answer: '$result',
      distractors: stepDistractors([
        if (adding) a * b else a + b,
        result + 1,
        result - 1,
      ], answer: result),
      entry: entry,
      slot: boxes ? FractionSlot.numerator : null,
      diagram: WorkBoardSpec(
        lines: [
          problem,
          WorkLine('bottom = $denominator', mark: DiagramMark.worked),
          WorkLine('$a $op $b = ?', mark: DiagramMark.asking),
        ],
      ),
      practices: adding ? 'add_within_10' : 'sub_within_10',
    ),
    if (!boxes)
      WalkthroughStep(
        prompt:
            'That is all $denominator pieces. How many wholes is $unreduced?',
        answer: correct,
        distractors: ['0', '$denominator', '${denominator * 2}'],
        diagram: WorkBoardSpec(
          lines: [
            problem,
            WorkLine('= $unreduced', mark: DiagramMark.worked),
            const WorkLine('= ?', mark: DiagramMark.asking),
          ],
        ),
      )
    else if (correct != unreduced)
      WalkthroughStep(
        prompt: 'Now write $unreduced in its simplest form.',
        answer: correct,
        distractors: [
          '${adding ? result - 1 : a + b}/$denominator',
          '$result/${denominator * 2}',
          '${result + 1}/$denominator',
        ],
        answerFormat: AnswerFormat.fraction,
        diagram: WorkBoardSpec(
          lines: [
            problem,
            WorkLine('= $unreduced', mark: DiagramMark.worked),
            const WorkLine('= ?', mark: DiagramMark.asking),
          ],
        ),
      ),
  ];
}

/// Add fractions with like denominators: a/d + b/d = (a+b)/d, displayed in
/// reduced form. The "added denominators too" misconception is preserved
/// as a distractor.
GeneratedQuestion addFractionsLikeDenom(Random rand) {
  final denominator = rand.nextInt(6) + 3; // 3..8
  final a = rand.nextInt(denominator - 1) + 1; // 1..denom-1
  final b = rand.nextInt(denominator - a) + 1; // 1..denom-a, sum ≤ denom
  final sumNum = a + b;
  final sumF = Fraction(sumNum, denominator);
  final correct = sumF.toCanonical();
  final distractors = fractionDistractors(
    sumF,
    [
      '$sumNum/${denominator * 2}', // misconception: added denoms
      '${sumNum + 1}/$denominator', // off-by-one
      '${a > 0 ? a - 1 : a + 1}/$denominator', // close
      '$sumNum/${denominator + 1}', // wrong denom
    ],
    rand,
  );
  final steps = _likeDenomSteps(
    a: a,
    b: b,
    denominator: denominator,
    op: '+',
    result: sumNum,
    correct: correct,
  );
  return GeneratedQuestion(
    conceptId: 'add_fractions_like_denom',
    prompt: '$a/$denominator + $b/$denominator = ?',
    correctAnswer: correct,
    distractors: distractors,
    steps: steps,
    explanation: [
      'Same bottoms — just add the tops.',
      '$a + $b = $sumNum',
      'So $a/$denominator + $b/$denominator = $sumNum/$denominator.',
      if (correct != '$sumNum/$denominator') 'Simplified, that is $correct.',
    ],
    answerFormat: AnswerFormat.fraction,
  );
}

/// Subtract fractions with like denominators: a/d − b/d = (a−b)/d.
/// Result ≥ 0; canonical = reduced form.
GeneratedQuestion subFractionsLikeDenom(Random rand) {
  final denominator = rand.nextInt(6) + 3; // 3..8
  final a = rand.nextInt(denominator - 2) + 2; // 2..denom-1
  final b = rand.nextInt(a - 1) + 1; // 1..a-1 — strict, so there is
  // always something to subtract (a == b made the item trivial)
  final diffNum = a - b;
  final diffF = Fraction(diffNum, denominator);
  final correct = diffF.toCanonical();
  final distractors = fractionDistractors(
    diffF,
    [
      '${a + b}/$denominator', // added instead of subtracted
      '$diffNum/${denominator * 2}', // subtracted denoms too
      '${diffNum + 1}/$denominator', // off-by-one
      '$diffNum/${denominator - 1}', // wrong denom
    ],
    rand,
  );
  final steps = _likeDenomSteps(
    a: a,
    b: b,
    denominator: denominator,
    op: '−',
    result: diffNum,
    correct: correct,
  );
  return GeneratedQuestion(
    conceptId: 'sub_fractions_like_denom',
    prompt: '$a/$denominator − $b/$denominator = ?',
    correctAnswer: correct,
    distractors: distractors,
    steps: steps,
    explanation: [
      'Same bottoms — just subtract the tops.',
      '$a − $b = $diffNum',
      'So $a/$denominator − $b/$denominator = $diffNum/$denominator.',
      if (correct != '$diffNum/$denominator') 'Simplified, that is $correct.',
    ],
    answerFormat: AnswerFormat.fraction,
  );
}

/// Convert an improper fraction (e.g. 7/4) to a mixed number (e.g. 1 3/4).
/// Shape: mixedForm — the lesson IS producing the mixed form (re-typing
/// the improper would defeat it), but within that, any simplified
/// equivalent is accepted with a nudge (e.g. `3 1/2` for canonical
/// `3 2/4`).
GeneratedQuestion improperToMixed(Random rand) {
  // Choose mixed parts first, then derive the improper form. Ensures the
  // answer is always genuinely mixed (whole ≥ 1, proper part > 0).
  final whole = rand.nextInt(5) + 1; // 1..5
  final denominator = rand.nextInt(7) + 2; // 2..8
  final properNum = rand.nextInt(denominator - 1) + 1; // 1..denom-1
  final improperNum = whole * denominator + properNum;
  final correct = '$whole $properNum/$denominator';
  // Distractor pool — kid-typical errors.
  final wrongWholes = <int>[whole + 1, if (whole > 1) whole - 1];
  final wrongRems = <int>[
    if (properNum > 1) properNum - 1,
    if (properNum < denominator - 1) properNum + 1,
  ];
  final candidates = <String>[
    for (final w in wrongWholes) '$w $properNum/$denominator',
    for (final r in wrongRems) '$whole $r/$denominator',
    '$properNum $whole/$denominator', // swapped whole and rem
    if (denominator > 2) '$whole $properNum/${denominator - 1}',
  ];
  // Pick first 3 unique non-canonical, non-equivalent strings.
  final correctF = Fraction(improperNum, denominator);
  final distractors = <String>[];
  final seen = <String>{correct};
  for (final c in candidates) {
    if (distractors.length >= 3) break;
    if (seen.contains(c)) continue;
    final f = Fraction.tryParse(c);
    if (f == null || f.equalsByValue(correctF)) continue;
    distractors.add(c);
    seen.add(c);
  }
  // Pad if needed (rare).
  var pad = 1;
  while (distractors.length < 3) {
    final s = '${whole + pad} $properNum/$denominator';
    if (!seen.contains(s)) {
      distractors.add(s);
      seen.add(s);
    }
    pad++;
  }
  final used = whole * denominator;
  final problem = WorkLine('$improperNum/$denominator');
  final wholes = WorkLine('wholes: $whole', mark: DiagramMark.worked);
  final steps = [
    WalkthroughStep(
      prompt:
          '$denominator parts make 1 whole. How many wholes in '
          '$improperNum parts?',
      answer: '$whole',
      distractors: stepDistractors([
        whole + 1,
        whole - 1,
        improperNum - denominator,
      ], answer: whole),
      diagram: WorkBoardSpec(
        lines: [
          problem,
          const WorkLine('wholes: ?', mark: DiagramMark.asking),
        ],
      ),
    ),
    WalkthroughStep(
      prompt: whole == 1
          ? 'How many parts does 1 whole use up?'
          : 'How many parts do $whole wholes use up?',
      answer: '$used',
      distractors: stepDistractors([
        whole + denominator,
        used + denominator,
        used - denominator,
      ], answer: used),
      diagram: WorkBoardSpec(
        lines: [
          problem,
          wholes,
          WorkLine('$whole × $denominator = ?', mark: DiagramMark.asking),
        ],
      ),
      practices: 'mult_facts_within_100',
    ),
    WalkthroughStep(
      prompt: 'How many of the $improperNum parts are left over?',
      answer: '$properNum',
      distractors: stepDistractors([
        properNum + 1,
        properNum - 1,
        denominator - properNum,
      ], answer: properNum),
      diagram: WorkBoardSpec(
        lines: [
          problem,
          wholes,
          WorkLine('$whole × $denominator = $used', mark: DiagramMark.worked),
          WorkLine('$improperNum − $used = ?', mark: DiagramMark.asking),
        ],
      ),
    ),
    WalkthroughStep(
      prompt:
          'The bottom stays $denominator. Write the wholes and the '
          'leftover parts.',
      answer: correct,
      distractors: [
        '${whole + 1} $properNum/$denominator',
        '$whole $properNum/$improperNum',
        if (denominator - properNum != properNum)
          '$whole ${denominator - properNum}/$denominator'
        else
          '${whole + 2} $properNum/$denominator',
      ],
      answerFormat: AnswerFormat.mixedNumber,
      diagram: WorkBoardSpec(
        lines: [
          wholes,
          WorkLine('left over: $properNum', mark: DiagramMark.worked),
          WorkLine('$improperNum/$denominator = ?', mark: DiagramMark.asking),
        ],
      ),
    ),
  ];
  return GeneratedQuestion(
    conceptId: 'improper_to_mixed',
    prompt: 'Write $improperNum/$denominator as a mixed number.',
    correctAnswer: correct,
    distractors: distractors,
    steps: steps,
    explanation: [
      'Divide: $improperNum ÷ $denominator = $whole remainder $properNum.',
      'The whole part is $whole; the leftover is $properNum/$denominator.',
      'So $improperNum/$denominator = $whole and $properNum/$denominator.',
    ],
    answerFormat: AnswerFormat.mixedNumber,
    answerShape: AnswerShape.mixedForm,
  );
}

/// Convert a mixed number (e.g. 1 3/4) to an improper fraction (e.g. 7/4).
/// Shape: improperFraction — the lesson IS producing the single-fraction
/// form, but any simplified equivalent in that shape is accepted with a
/// nudge.
GeneratedQuestion mixedToImproper(Random rand) {
  final whole = rand.nextInt(5) + 1; // 1..5
  final denominator = rand.nextInt(7) + 2; // 2..8
  final properNum = rand.nextInt(denominator - 1) + 1; // 1..denom-1
  final improperNum = whole * denominator + properNum;
  final correct = '$improperNum/$denominator';
  final correctF = Fraction(improperNum, denominator);
  final candidates = <String>[
    '${whole + properNum}/$denominator', // added instead of multiplied
    '${whole * properNum}/$denominator', // multiplied whole × num
    '$improperNum/${whole + denominator}', // wrong denom
    '${improperNum + denominator}/$denominator', // off-by-whole
    '${improperNum - 1}/$denominator', // off-by-one
  ];
  final distractors = fractionDistractors(correctF, candidates, rand);
  final inWholes = whole * denominator;
  final problem = WorkLine('$whole and $properNum/$denominator');
  final wholeParts = WorkLine(
    '$whole × $denominator = $inWholes',
    mark: DiagramMark.worked,
  );
  final steps = [
    WalkthroughStep(
      prompt:
          '1 whole is $denominator/$denominator. How many parts are in '
          '$whole ${whole == 1 ? 'whole' : 'wholes'}?',
      answer: '$inWholes',
      distractors: stepDistractors([
        whole + denominator,
        inWholes + denominator,
        whole * properNum,
      ], answer: inWholes),
      diagram: WorkBoardSpec(
        lines: [
          problem,
          WorkLine('$whole × $denominator = ?', mark: DiagramMark.asking),
        ],
      ),
      practices: 'mult_facts_within_100',
    ),
    WalkthroughStep(
      prompt: 'Add the $properNum extra. How many parts go on top?',
      answer: '$improperNum',
      entry: StepEntry.inPlace,
      slot: FractionSlot.numerator,
      diagram: WorkBoardSpec(
        lines: [
          problem,
          wholeParts,
          WorkLine('$inWholes + $properNum = ?', mark: DiagramMark.asking),
        ],
      ),
    ),
    WalkthroughStep(
      prompt: 'The parts stay the same size. What goes on the bottom?',
      answer: '$denominator',
      entry: StepEntry.inPlace,
      slot: FractionSlot.denominator,
      diagram: WorkBoardSpec(
        lines: [
          problem,
          wholeParts,
          WorkLine(
            '$inWholes + $properNum = $improperNum',
            mark: DiagramMark.worked,
          ),
          const WorkLine('bottom = ?', mark: DiagramMark.asking),
        ],
      ),
    ),
  ];
  return GeneratedQuestion(
    conceptId: 'mixed_to_improper',
    prompt: 'Write $whole and $properNum/$denominator as an improper fraction.',
    correctAnswer: correct,
    distractors: distractors,
    steps: steps,
    explanation: [
      '$whole × $denominator = ${whole * denominator} (whole × bottom).',
      '${whole * denominator} + $properNum = $improperNum (then add the top).',
      'So $whole and $properNum/$denominator = $improperNum/$denominator.',
    ],
    answerFormat: AnswerFormat.fraction,
    answerShape: AnswerShape.improperFraction,
  );
}

/// Add two fractions with different denominators. Uses LCM for the common
/// denominator. Canonical = reduced.
GeneratedQuestion addFractionsUnlikeDenom(Random rand) {
  // Pick small denoms in 2..6, distinct, so the LCM stays modest.
  var d1 = 0;
  var d2 = 0;
  while (d1 == d2) {
    d1 = rand.nextInt(5) + 2; // 2..6
    d2 = rand.nextInt(5) + 2;
  }
  final n1 = rand.nextInt(d1 - 1) + 1; // proper
  final n2 = rand.nextInt(d2 - 1) + 1;
  final common = lcm(d1, d2);
  final scaled1 = n1 * (common ~/ d1);
  final scaled2 = n2 * (common ~/ d2);
  final sumNum = scaled1 + scaled2;
  final sumF = Fraction(sumNum, common);
  final correct = sumF.toCanonical();
  final distractors = fractionDistractors(
    sumF,
    [
      '${n1 + n2}/${d1 + d2}', // tops+tops, bottoms+bottoms misconception
      '${n1 + n2}/$d1', // tops+tops, kept one denom
      '${n1 + n2}/${d1 * d2}', // tops+tops, denoms multiplied
      '$sumNum/${common + 1}',
      '${sumNum + 1}/$common',
    ],
    rand,
  );
  // Walk-through: common bottom, each fraction rewritten, the sum, and a
  // last step to simplify only when there is something to simplify. Every
  // line worked out stays on the board.
  const asking = DiagramMark.asking;
  const worked = DiagramMark.worked;
  final problem = WorkLine('$n1/$d1 + $n2/$d2');
  final unreduced = '$sumNum/$common';
  final rewritten = WorkLine(
    '$scaled1/$common + $scaled2/$common',
    mark: worked,
  );
  final steps = [
    WalkthroughStep(
      prompt:
          'The bottoms must match. What is the smallest number both '
          '$d1 and $d2 go into?',
      answer: '$common',
      distractors: stepDistractors([
        d1 + d2,
        if (d1 * d2 != common) d1 * d2 else common * 2,
        if (max(d1, d2) != common) max(d1, d2) else common + 1,
      ], answer: common),
      diagram: WorkBoardSpec(
        lines: [
          problem,
          const WorkLine('bottom = ?', mark: asking),
        ],
      ),
    ),
    WalkthroughStep(
      prompt: 'Change $n1/$d1 so its bottom is $common. What goes on top?',
      answer: '$scaled1',
      distractors: stepDistractors([
        n1,
        common ~/ d1,
        scaled1 + 1,
      ], answer: scaled1),
      diagram: WorkBoardSpec(
        lines: [
          problem,
          WorkLine('$n1/$d1 = ?/$common', mark: asking),
        ],
      ),
    ),
    WalkthroughStep(
      prompt: 'Change $n2/$d2 so its bottom is $common. What goes on top?',
      answer: '$scaled2',
      distractors: stepDistractors([
        n2,
        common ~/ d2,
        scaled2 + 1,
      ], answer: scaled2),
      diagram: WorkBoardSpec(
        lines: [
          problem,
          WorkLine('$n1/$d1 = $scaled1/$common', mark: worked),
          WorkLine('$n2/$d2 = ?/$common', mark: asking),
        ],
      ),
    ),
    WalkthroughStep(
      prompt: 'Same bottoms now. Add the tops: $scaled1 + $scaled2 = ?',
      answer: '$sumNum',
      distractors: stepDistractors([
        sumNum + 1,
        sumNum - 1,
        scaled1 * scaled2,
      ], answer: sumNum),
      diagram: WorkBoardSpec(
        lines: [
          problem,
          rewritten,
          WorkLine('= ?/$common', mark: asking),
        ],
      ),
      practices: 'add_within_20',
    ),
    WalkthroughStep(
      prompt: correct == unreduced
          ? 'So what is $n1/$d1 + $n2/$d2?'
          : 'Simplify $unreduced to lowest terms.',
      answer: correct,
      distractors: fractionDistractors(sumF, [
        '${n1 + n2}/${d1 + d2}',
        '$sumNum/${common + 1}',
        '${sumNum + 1}/$common',
      ], rand),
      answerFormat: AnswerFormat.fraction,
      diagram: WorkBoardSpec(
        lines: [
          problem,
          rewritten,
          WorkLine('= $unreduced', mark: worked),
          if (correct != unreduced) const WorkLine('= ?', mark: asking),
        ],
      ),
    ),
  ];
  return GeneratedQuestion(
    conceptId: 'add_fractions_unlike_denom',
    prompt: '$n1/$d1 + $n2/$d2 = ?\n(Answer in lowest terms.)',
    correctAnswer: correct,
    distractors: distractors,
    steps: steps,
    explanation: [
      'Common bottom is $common (smallest multiple of $d1 and $d2).',
      '$n1/$d1 = $scaled1/$common; $n2/$d2 = $scaled2/$common.',
      '$scaled1/$common + $scaled2/$common = $sumNum/$common.',
      if (correct != '$sumNum/$common') 'Simplified, that is $correct.',
    ],
    answerFormat: AnswerFormat.fraction,
  );
}

/// Subtract two fractions with different denominators. Result ≥ 0.
/// Canonical = reduced.
GeneratedQuestion subFractionsUnlikeDenom(Random rand) {
  var d1 = 0;
  var d2 = 0;
  var n1 = 0;
  var n2 = 0;
  var common = 0;
  var scaled1 = 0;
  var scaled2 = 1; // forces first loop iteration
  // Loop until denoms differ AND scaled1 > scaled2 so the result is positive.
  while (d1 == d2 || scaled1 <= scaled2) {
    d1 = rand.nextInt(5) + 2;
    d2 = rand.nextInt(5) + 2;
    if (d1 == d2) continue;
    n1 = rand.nextInt(d1 - 1) + 1;
    n2 = rand.nextInt(d2 - 1) + 1;
    common = lcm(d1, d2);
    scaled1 = n1 * (common ~/ d1);
    scaled2 = n2 * (common ~/ d2);
  }
  final diffNum = scaled1 - scaled2;
  final diffF = Fraction(diffNum, common);
  final correct = diffF.toCanonical();
  final distractors = fractionDistractors(
    diffF,
    [
      // Subtracted tops and bottoms separately (0 when tops match — a
      // kid ignoring denominators writes plain 0, not "0/1").
      if (n1 == n2)
        '0'
      else
        '${(n1 - n2).abs()}/${(d1 - d2).abs() == 0 ? d1 : (d1 - d2).abs()}',
      '${n1 - n2}/$d1', // subtracted tops, kept one denom
      '$diffNum/${d1 * d2}', // used the product instead of the LCM
      '${diffNum + 1}/$common',
      '${scaled1 + scaled2}/$common', // added instead of subtracted
    ],
    rand,
  );
  // Walk-through: as for adding — common bottom, each fraction rewritten,
  // the difference, and simplifying only when there is something to simplify.
  const asking = DiagramMark.asking;
  const worked = DiagramMark.worked;
  final problem = WorkLine('$n1/$d1 − $n2/$d2');
  final unreduced = '$diffNum/$common';
  final rewritten = WorkLine(
    '$scaled1/$common − $scaled2/$common',
    mark: worked,
  );
  final steps = [
    WalkthroughStep(
      prompt: 'What is the smallest number both $d1 and $d2 go into?',
      answer: '$common',
      distractors: stepDistractors([
        d1 + d2,
        if (d1 * d2 != common) d1 * d2 else common * 2,
        if (max(d1, d2) != common) max(d1, d2) else common + 1,
      ], answer: common),
      diagram: WorkBoardSpec(
        lines: [
          problem,
          const WorkLine('same bottom = ?', mark: asking),
        ],
      ),
    ),
    // A fraction already over the common bottom needs no rewriting.
    if (d1 != common)
      WalkthroughStep(
        prompt: 'Change $n1/$d1 so its bottom is $common. What goes on top?',
        answer: '$scaled1',
        distractors: stepDistractors([
          n1,
          common ~/ d1,
          scaled1 + 1,
        ], answer: scaled1),
        diagram: WorkBoardSpec(
          lines: [
            problem,
            WorkLine('$n1/$d1 = ?/$common', mark: asking),
          ],
        ),
      ),
    if (d2 != common)
      WalkthroughStep(
        prompt: 'Change $n2/$d2 so its bottom is $common. What goes on top?',
        answer: '$scaled2',
        distractors: stepDistractors([
          n2,
          common ~/ d2,
          scaled2 + 1,
        ], answer: scaled2),
        diagram: WorkBoardSpec(
          lines: [
            problem,
            if (d1 != common)
              WorkLine('$n1/$d1 = $scaled1/$common', mark: worked),
            WorkLine('$n2/$d2 = ?/$common', mark: asking),
          ],
        ),
      ),
    // Nothing to simplify: the take-away itself is the answer.
    if (correct == unreduced)
      WalkthroughStep(
        prompt: 'Now take away the tops. What is the answer?',
        answer: correct,
        distractors: [
          '${scaled1 + scaled2}/$common',
          '$diffNum/${common * 2}',
          '${diffNum + 1}/$common',
        ],
        answerFormat: AnswerFormat.fraction,
        diagram: WorkBoardSpec(
          lines: [
            problem,
            rewritten,
            const WorkLine('= ?', mark: asking),
          ],
        ),
      )
    else ...[
      WalkthroughStep(
        prompt: 'Now take away the tops. What do you get?',
        answer: '$diffNum',
        distractors: stepDistractors([
          scaled1 + scaled2,
          diffNum + 1,
          diffNum - 1,
        ], answer: diffNum),
        diagram: WorkBoardSpec(
          lines: [
            problem,
            rewritten,
            WorkLine('= ?/$common', mark: asking),
          ],
        ),
        practices: scaled1 <= 20 ? 'sub_within_20' : null,
      ),
      WalkthroughStep(
        prompt: 'Simplify $unreduced to lowest terms.',
        answer: correct,
        distractors: [
          '${scaled1 + scaled2}/$common',
          '$diffNum/${common + 1}',
          '${diffNum + 1}/$common',
        ],
        answerFormat: AnswerFormat.fraction,
        diagram: WorkBoardSpec(
          lines: [
            problem,
            rewritten,
            WorkLine('= $unreduced', mark: worked),
            const WorkLine('= ?', mark: asking),
          ],
        ),
      ),
    ],
  ];
  return GeneratedQuestion(
    conceptId: 'sub_fractions_unlike_denom',
    prompt: '$n1/$d1 − $n2/$d2 = ?',
    correctAnswer: correct,
    distractors: distractors,
    steps: steps,
    explanation: [
      'Common bottom is $common (smallest multiple of $d1 and $d2).',
      '$n1/$d1 = $scaled1/$common; $n2/$d2 = $scaled2/$common.',
      '$scaled1/$common − $scaled2/$common = $diffNum/$common.',
      if (correct != '$diffNum/$common') 'Simplified, that is $correct.',
    ],
    answerFormat: AnswerFormat.fraction,
  );
}

/// Wrong choices for a walk-through step whose answer is a fraction or a
/// mixed number: the [slips] worth offering, topped up with near misses.
/// The generator's own `Random` is not touched.
List<String> _mixedStepChoices(Fraction answer, List<String> slips) =>
    fractionDistractors(answer, [
      ...slips,
      (answer + Fraction(1, 1)).toMixed(),
      (answer + Fraction(1, answer.reduce().denominator)).toMixed(),
      (answer + Fraction(2, 1)).toMixed(),
    ], Random(0));

/// How a walk-through's last step takes a mixed-number answer. Typed, the
/// step's answer box shows "3 and 5/12" in large type and grows with it;
/// from six characters on it is wider than a small phone in the flow
/// test's square-glyph font, so a long answer is picked from choices.
StepEntry _mixedAnswerEntry(String answer) =>
    answer.length > 5 ? StepEntry.choices : StepEntry.auto;

/// Prompt of the last step when the fraction part `top/bottom` of a mixed
/// number is still to be simplified: a kid who divides only the fraction
/// must not lose the [wholes].
String _simplifyPartPrompt(int top, int bottom, int wholes) {
  final factor = top.gcd(bottom);
  final rest = switch (wholes) {
    0 => 'What is the answer?',
    1 => 'Keep the 1 whole.',
    _ => 'Keep the $wholes wholes.',
  };
  return 'Divide $top and $bottom by $factor. $rest';
}

/// Walk-through step before simplifying `top/bottom`: the number to divide
/// both by. [lines] is what is already on the work board.
WalkthroughStep _commonFactorStep(
  int top,
  int bottom,
  List<WorkLine> lines, {
  String? story,
}) {
  final factor = top.gcd(bottom);
  return WalkthroughStep(
    prompt: 'What is the biggest number that divides both $top and $bottom?',
    answer: '$factor',
    distractors: stepDistractors([1, bottom, factor + 1], answer: factor),
    diagram: WorkBoardSpec(
      story: story,
      lines: [
        ...lines,
        const WorkLine('divide both by ?', mark: DiagramMark.asking),
      ],
    ),
    practices: 'gcf_two_numbers',
  );
}

/// The walk-through's last steps when the working has reached `top/bottom`
/// and that can still be simplified.
List<WalkthroughStep> _lowestTermsSteps(
  int top,
  int bottom,
  List<WorkLine> lines, {
  String? story,
}) {
  final answer = Fraction(top, bottom);
  final factor = top.gcd(bottom);
  final soFar = [
    ...lines,
    WorkLine('= $top/$bottom', mark: DiagramMark.worked),
  ];
  WalkthroughStep last(String prompt, List<WorkLine> board) => WalkthroughStep(
    prompt: prompt,
    answer: answer.toCanonical(),
    distractors: _mixedStepChoices(answer, [
      if (top % bottom == 0) ...[
        // Took away, read off one of the two numbers, or multiplied.
        '${top - bottom}',
        '$bottom',
        '${top * bottom}',
        '$top',
      ] else ...[
        '${top ~/ factor}/$bottom',
        '$top/${bottom ~/ factor}',
        '${bottom ~/ factor}/${top ~/ factor}',
      ],
    ]),
    answerFormat: AnswerFormat.fraction,
    diagram: WorkBoardSpec(
      story: story,
      lines: [
        ...board,
        const WorkLine('= ?', mark: DiagramMark.asking),
      ],
    ),
  );
  if (top % bottom == 0) {
    return [last('How many wholes is $top/$bottom?', soFar)];
  }
  return [
    _commonFactorStep(top, bottom, soFar, story: story),
    last('Divide the top and the bottom by $factor. What do you get?', [
      ...soFar,
      WorkLine('divide both by $factor', mark: DiagramMark.worked),
    ]),
  ];
}

/// Multiply a whole number by a proper fraction: n × a/b = (n·a)/b,
/// displayed in reduced (whole-when-whole) form.
GeneratedQuestion multFractionByWhole(Random rand) {
  final whole = rand.nextInt(8) + 2; // 2..9
  final denominator = rand.nextInt(7) + 2; // 2..8
  final numerator = rand.nextInt(denominator - 1) + 1; // proper
  final productF = Fraction(whole * numerator, denominator);
  final correct = productF.toCanonical();
  // The prompt demands lowest terms, so every distractor must be in
  // lowest terms too — unreduced choices (6/6, 3/18) failed the stated
  // constraint on sight and gave the answer away.
  final rawCandidates = [
    '$numerator/${whole * denominator}', // multiplied denom instead of num
    '${whole + numerator}/$denominator', // added instead of multiplied
    '${whole * numerator}/${whole * denominator}', // multiplied both
    '${whole * numerator + 1}/$denominator', // off-by-one num
    '${whole * numerator}/${denominator + 1}', // off-by-one denom
  ];
  final distractors = fractionDistractors(
    productF.reduce(),
    [
      for (final c in rawCandidates) Fraction.tryParse(c)?.toCanonical() ?? c,
    ],
    rand,
  );
  final top = whole * numerator;
  final problem = WorkLine('$whole × $numerator/$denominator');
  final steps = [
    WalkthroughStep(
      prompt: 'Multiply the top by the whole number. What do you get?',
      answer: '$top',
      distractors: stepDistractors([
        whole + numerator,
        numerator,
        top + whole,
      ], answer: top),
      diagram: WorkBoardSpec(
        lines: [
          problem,
          WorkLine('top: $whole × $numerator = ?', mark: DiagramMark.asking),
        ],
      ),
      practices: 'mult_facts_within_100',
    ),
    if (top.gcd(denominator) == 1)
      WalkthroughStep(
        prompt: 'The bottom stays the same. So what is the answer?',
        answer: correct,
        distractors: _mixedStepChoices(productF, [
          '$top/${whole * denominator}',
          '${whole + numerator}/$denominator',
          '$top/${denominator + 1}',
        ]),
        answerFormat: AnswerFormat.fraction,
        diagram: WorkBoardSpec(
          lines: [
            problem,
            WorkLine(
              'top: $whole × $numerator = $top',
              mark: DiagramMark.worked,
            ),
            const WorkLine('answer = ?', mark: DiagramMark.asking),
          ],
        ),
      )
    else ...[
      WalkthroughStep(
        prompt: 'The parts stay the same size. What goes on the bottom?',
        answer: '$denominator',
        distractors: stepDistractors([
          whole * denominator,
          whole,
          whole + denominator,
        ], answer: denominator),
        diagram: WorkBoardSpec(
          lines: [
            problem,
            WorkLine('= $top/?', mark: DiagramMark.asking),
          ],
        ),
      ),
      ..._lowestTermsSteps(top, denominator, [problem]),
    ],
  ];
  return GeneratedQuestion(
    conceptId: 'mult_fraction_by_whole',
    prompt: '$whole × $numerator/$denominator = ?\n(Answer in lowest terms.)',
    correctAnswer: correct,
    distractors: distractors,
    steps: steps,
    explanation: [
      'Top × whole: $whole × $numerator = ${whole * numerator}.',
      'Bottom stays the same: $denominator.',
      'Result: ${whole * numerator}/$denominator.',
      if (correct != '${whole * numerator}/$denominator')
        'Simplified, that is $correct.',
    ],
    answerFormat: AnswerFormat.fraction,
  );
}

/// Multiply two proper fractions: (a/b) × (c/d) = (a·c)/(b·d), reduced.
/// Renders an area-grid diagram showing the product as the deepest-shaded
/// rectangle.
GeneratedQuestion multFractionsProper(Random rand) {
  final b = rand.nextInt(4) + 2; // 2..5
  final d = rand.nextInt(4) + 2; // 2..5
  final a = rand.nextInt(b - 1) + 1; // 1..b-1
  final c = rand.nextInt(d - 1) + 1; // 1..d-1
  final productF = Fraction(a * c, b * d);
  final correct = productF.toCanonical();
  final distractors = fractionDistractors(
    productF,
    [
      '${a + c}/${b + d}', // added everything
      '${a * c}/${b + d}', // multiplied top, added bottom
      '${a + c}/${b * d}', // added top, multiplied bottom
      '${a * c + 1}/${b * d}', // off-by-one num
      '${a * c}/${b * d + 1}', // off-by-one denom
    ],
    rand,
  );
  // Walk-through picture: the a × c squares shaded twice (the tops
  // multiplied) and the whole b × d grid (the bottoms multiplied).
  final tops = a * c;
  final bottoms = b * d;
  AreaGridSpec productGrid({
    required DiagramMark overlap,
    DiagramMark whole = DiagramMark.none,
  }) => AreaGridSpec(
    rows: d,
    cols: b,
    shadedRows: c,
    shadedCols: a,
    regions: [
      if (whole != DiagramMark.none)
        AreaGridRegion(rows: d, cols: b, mark: whole),
      AreaGridRegion(
        rows: c,
        cols: a,
        mark: overlap,
        label: overlap == DiagramMark.worked ? '$tops' : '?',
      ),
    ],
    caption: switch (whole) {
      DiagramMark.none => null,
      DiagramMark.asking => '? squares in all',
      DiagramMark.worked => '$bottoms squares in all',
    },
    captionMark: whole,
  );
  final needsSimplifying = correct != '$tops/$bottoms';
  // Wrong last-step choices, none worth the same as the answer or as each
  // other.
  final lastStepDistractors = <String>[];
  for (final s in [
    '${a + c}/${b + d}', // added everything
    '$tops/${b + d}', // added the bottoms
    '${a + c}/$bottoms', // added the tops
    '${tops + 1}/$bottoms',
    // Spares for when the slips above coincide (1/2 × 1/2).
    '$tops/${bottoms + 1}',
    '${tops + 1}/${bottoms + 1}',
  ]) {
    final f = Fraction.tryParse(s)!;
    final taken = lastStepDistractors.any(
      (o) => Fraction.tryParse(o)!.equalsByValue(f),
    );
    if (!taken &&
        !f.equalsByValue(productF) &&
        lastStepDistractors.length < 3) {
      lastStepDistractors.add(s);
    }
  }
  return GeneratedQuestion(
    conceptId: 'mult_fractions_proper',
    prompt: '$a/$b × $c/$d = ?',
    diagram: AreaGridSpec(
      rows: d,
      cols: b,
      shadedRows: c,
      shadedCols: a,
    ),
    correctAnswer: correct,
    distractors: distractors,
    explanation: [
      'Multiply the tops: $a × $c = ${a * c}.',
      'Multiply the bottoms: $b × $d = ${b * d}.',
      'So $a/$b × $c/$d = ${a * c}/${b * d}.',
      if (correct != '${a * c}/${b * d}') 'Simplified, that is $correct.',
    ],
    answerFormat: AnswerFormat.fraction,
    steps: [
      WalkthroughStep(
        prompt:
            '$a/$b\u00A0×\u00A0$c/$d. '
            'Multiply the tops: what is $a\u00A0×\u00A0$c?',
        answer: '$tops',
        distractors: stepDistractors([a + c, bottoms, tops + 1], answer: tops),
        diagram: productGrid(overlap: DiagramMark.asking),
      ),
      WalkthroughStep(
        prompt: 'Multiply the bottoms: what is $b\u00A0×\u00A0$d?',
        answer: '$bottoms',
        distractors: stepDistractors([
          b + d,
          tops,
          bottoms + 1,
        ], answer: bottoms),
        diagram: productGrid(
          overlap: DiagramMark.worked,
          whole: DiagramMark.asking,
        ),
      ),
      WalkthroughStep(
        prompt: needsSimplifying
            ? '$tops of the $bottoms squares is $tops/$bottoms. '
                  'What is that in simplest form?'
            : '$tops of the $bottoms squares. So what is $a/$b\u00A0×\u00A0$c/$d?',
        answer: correct,
        distractors: lastStepDistractors,
        answerFormat: AnswerFormat.fraction,
        diagram: productGrid(
          overlap: DiagramMark.worked,
          whole: DiagramMark.worked,
        ),
      ),
    ],
  );
}

/// Divide a unit fraction by a whole number: (1/n) ÷ m = 1/(n·m).
/// Renders the unit fraction on a bar so kids can see what's being split.
GeneratedQuestion divUnitFractionByWhole(Random rand) {
  final n = rand.nextInt(7) + 2; // 2..8
  final m = rand.nextInt(5) + 2; // 2..6
  final productF = Fraction(1, n * m);
  final correct = productF.toCanonical();
  final distractors = fractionDistractors(
    productF,
    [
      '$m/$n', // inverted (kid divided by 1/m instead)
      '${n * m}/1', // multiplied instead of divided
      '1/${n + m}', // added bottom
      '1/${(n * m) + 1}',
      '1/${(n * m) - 1}',
    ],
    rand,
  );
  return GeneratedQuestion(
    conceptId: 'div_unit_fraction_by_whole',
    prompt: '1/$n ÷ $m = ?',
    // The shaded 1/n is itself split into m slivers (first highlighted),
    // so the whole bar reads as n·m pieces and the answer is countable —
    // a bar showing only the dividend said nothing about ÷ m.
    diagram: FractionBarSpec(
      numerator: 1,
      denominator: n,
      subdivideShaded: m,
    ),
    correctAnswer: correct,
    distractors: distractors,
    explanation: [
      'Splitting 1/$n into $m equal parts makes each part $m times smaller.',
      'New bottom: $n × $m = ${n * m}.',
      'So 1/$n ÷ $m = 1/${n * m}.',
    ],
    answerFormat: AnswerFormat.fraction,
    steps: [
      WalkthroughStep(
        prompt:
            '1/$n ÷ $m: cut each of the $n parts into $m. '
            'How many small pieces in the whole bar?',
        answer: '${n * m}',
        // Added, took one of the two numbers.
        distractors: stepDistractors([n + m, n, m], answer: n * m),
        diagram: FractionBarSpec(
          numerator: 1,
          denominator: n,
          subdivideShaded: m,
          subdivideAll: m,
          count: FractionBarCount.all,
        ),
      ),
      WalkthroughStep(
        prompt:
            'The answer is one small piece. What fraction of the bar is it?',
        answer: '1/${n * m}',
        distractors: [
          // Added the numbers (2 and 2 add to the right bottom, so there
          // the slip offered is the pieces counted as wholes).
          if (n + m != n * m) '1/${n + m}' else '${n * m}/1',
          '$m/$n', // put the two numbers in a fraction
          '1/$n', // the part before the cut
        ],
        answerFormat: AnswerFormat.fraction,
        diagram: FractionBarSpec(
          numerator: 1,
          denominator: n,
          subdivideShaded: m,
          subdivideAll: m,
          found: '${n * m} pieces',
          sliver: DiagramMark.asking,
        ),
      ),
    ],
  );
}

/// Divide a whole number by a unit fraction: m ÷ (1/n) = m·n.
/// Renders the unit fraction on a bar to anchor "how many of these fit
/// into m wholes?".
GeneratedQuestion divWholeByUnitFraction(Random rand) {
  final n = rand.nextInt(7) + 2; // 2..8 (unit-fraction denom)
  final m = rand.nextInt(7) + 2; // 2..8 (whole)
  final product = m * n;
  final productF = Fraction(product, 1);
  final correct = productF.toCanonical(); // bare integer string
  final distractors = fractionDistractors(
    productF,
    [
      '$m/$n', // forgot to invert
      '${m + n}', // added instead of multiplied
      '${(m * n) + 1}',
      '${(m * n) - 1}',
      '${m * n}/$n', // off-by-divisor
    ],
    rand,
  );
  return GeneratedQuestion(
    conceptId: 'div_whole_by_unit_fraction',
    prompt: '$m ÷ 1/$n = ?',
    // m whole bars, each cut into n pieces — the kid counts m·n pieces.
    // The old single bar showed the divisor and anchored on the wrong
    // number entirely.
    diagram: FractionBarSpec(
      numerator: n,
      denominator: n,
      bars: m,
    ),
    correctAnswer: correct,
    distractors: distractors,
    explanation: [
      'How many 1/$n pieces fit in one whole? $n.',
      'And in $m wholes? $m × $n = ${m * n}.',
      'So $m ÷ 1/$n = ${m * n}.',
    ],
    answerFormat: AnswerFormat.fraction,
    steps: [
      WalkthroughStep(
        prompt: 'This bar is 1 whole. How many 1/$n pieces are in it?',
        answer: '$n',
        entry: StepEntry.keypad,
        // One bar on its own, at full size: the stacked bars are drawn too
        // small to count the pieces of one.
        diagram: FractionBarSpec(
          numerator: n,
          denominator: n,
          count: FractionBarCount.all,
        ),
      ),
      WalkthroughStep(
        prompt: '$m bars, $n pieces in each. How many 1/$n pieces in all?',
        answer: '$product',
        // Added, or stopped at one bar.
        distractors: stepDistractors([m + n, n, m], answer: product),
        diagram: FractionBarSpec(
          numerator: n,
          denominator: n,
          bars: m,
          found: '$n',
        ),
      ),
    ],
  );
}

/// Divide two fractions: (a/b) ÷ (c/d) = (a·d)/(b·c), reduced.
/// "Keep, change, flip."
GeneratedQuestion divFractionByFraction(Random rand) {
  final b = rand.nextInt(5) + 2; // 2..6
  final d = rand.nextInt(5) + 2; // 2..6
  final a = rand.nextInt(b - 1) + 1; // proper
  final c = rand.nextInt(d - 1) + 1; // proper
  final productF = Fraction(a * d, b * c);
  final correct = productF.toCanonical();
  final distractors = fractionDistractors(
    productF,
    [
      '${a * c}/${b * d}', // forgot to flip — multiplied directly
      '${b * c}/${a * d}', // inverted answer
      '${a + d}/${b + c}', // added everything
      '${(a * d) + 1}/${b * c}',
      '${a * d}/${(b * c) + 1}',
    ],
    rand,
  );
  final top = a * d;
  final bottom = b * c;
  final problem = WorkLine('$a/$b ÷ $c/$d');
  final flipped = WorkLine('$a/$b × $d/$c', mark: DiagramMark.worked);
  // Slips for the flip: not flipped, flipped the wrong fraction, took the
  // first fraction. None may equal the flipped fraction in value (4/2 next
  // to 2/1 would be a second right answer).
  final flipSlips =
      {
        '$c/$d',
        '$b/$a',
        '$a/$b',
        '$d/$b',
        '$c/$b',
        '${d + 1}/$c',
      }.where((s) {
        final slip = Fraction.tryParse(s)!;
        return slip.numerator * c != slip.denominator * d;
      });
  final steps = [
    WalkthroughStep(
      prompt: 'Change ÷ to × and flip $c/$d. What is $c/$d flipped?',
      answer: '$d/$c',
      distractors: flipSlips.take(3).toList(),
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: WorkBoardSpec(
        lines: [
          problem,
          WorkLine('$a/$b × ?', mark: DiagramMark.asking),
        ],
      ),
    ),
    WalkthroughStep(
      prompt: 'Now multiply the tops. What do you get?',
      answer: '$top',
      distractors: stepDistractors([a * c, a + d, bottom], answer: top),
      diagram: WorkBoardSpec(
        lines: [
          problem,
          flipped,
          WorkLine('top: $a × $d = ?', mark: DiagramMark.asking),
        ],
      ),
      practices: 'mult_facts_within_100',
    ),
    if (top.gcd(bottom) == 1)
      WalkthroughStep(
        prompt: 'Multiply the bottoms too. What is the answer?',
        answer: correct,
        distractors: _mixedStepChoices(productF, [
          '$top/${b * d}',
          '$top/${b + c}',
          '$bottom/$top',
        ]),
        answerFormat: AnswerFormat.fraction,
        diagram: WorkBoardSpec(
          lines: [
            problem,
            flipped,
            WorkLine('= $top/?', mark: DiagramMark.asking),
          ],
        ),
      )
    else ...[
      WalkthroughStep(
        prompt: 'Now multiply the bottoms. What do you get?',
        answer: '$bottom',
        distractors: stepDistractors([b * d, b + c, top], answer: bottom),
        diagram: WorkBoardSpec(
          lines: [
            problem,
            flipped,
            WorkLine('= $top/?', mark: DiagramMark.asking),
          ],
        ),
        practices: 'mult_facts_within_100',
      ),
      ..._lowestTermsSteps(top, bottom, [flipped]),
    ],
  ];
  return GeneratedQuestion(
    conceptId: 'div_fraction_by_fraction',
    prompt: '$a/$b ÷ $c/$d = ?',
    correctAnswer: correct,
    distractors: distractors,
    steps: steps,
    explanation: [
      'Keep, change, flip: $a/$b ÷ $c/$d = $a/$b × $d/$c.',
      'Multiply tops: $a × $d = ${a * d}; bottoms: $b × $c = ${b * c}.',
      'So $a/$b ÷ $c/$d = ${a * d}/${b * c}.',
      if (correct != '${a * d}/${b * c}') 'Simplified, that is $correct.',
    ],
    answerFormat: AnswerFormat.fraction,
  );
}

/// Whole number as a fraction with a given denominator: write `n` as
/// `(n·d)/d`. Form is fixed by the requested denominator, so shape is
/// exactString.
GeneratedQuestion wholeNumberAsFraction(Random rand) {
  final n = rand.nextInt(7) + 2; // 2..8
  final d = rand.nextInt(7) + 2; // 2..8
  final correctNum = n * d;
  final correct = '$correctNum/$d';
  final correctF = Fraction(correctNum, d);
  final distractors = fractionDistractors(
    correctF,
    [
      '$n/$d', // forgot to multiply
      '$d/$n', // swapped
      '${n + d}/$d', // added instead of multiplied
      '$correctNum/${d + 1}',
      '${correctNum + 1}/$d',
    ],
    rand,
  );
  final problem = WorkLine('$n = ?/$d');
  final oneWhole = WorkLine('1 = $d/$d', mark: DiagramMark.worked);
  final fractionSlips = {
    '$n/$d',
    '${n + d}/$d',
    '$d/$correctNum',
    '$correctNum/1',
  }..remove(correct);
  final steps = [
    WalkthroughStep(
      prompt: 'The bottom is $d. How many parts make 1 whole?',
      answer: '$d',
      distractors: stepDistractors([1, d - 1, n], answer: d),
      diagram: WorkBoardSpec(
        lines: [
          problem,
          WorkLine('1 = ?/$d', mark: DiagramMark.asking),
        ],
      ),
    ),
    WalkthroughStep(
      prompt: '$n wholes, $d parts in each. How many parts?',
      answer: '$correctNum',
      distractors: stepDistractors([
        n + d,
        d,
        correctNum + d,
      ], answer: correctNum),
      diagram: WorkBoardSpec(
        lines: [
          problem,
          oneWhole,
          WorkLine('$n wholes = ? parts', mark: DiagramMark.asking),
        ],
      ),
      practices: 'mult_facts_within_100',
    ),
    // Choices only: typed, a plain "$n" would pass as the same value.
    WalkthroughStep(
      prompt: 'So which fraction with bottom $d is the same as $n?',
      answer: correct,
      distractors: fractionSlips.take(3).toList(),
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: WorkBoardSpec(
        lines: [
          problem,
          oneWhole,
          WorkLine('$n wholes = $correctNum parts', mark: DiagramMark.worked),
          WorkLine('$n = ?', mark: DiagramMark.asking),
        ],
      ),
    ),
  ];
  return GeneratedQuestion(
    conceptId: 'whole_number_as_fraction',
    prompt: 'Write $n as a fraction with denominator $d.',
    correctAnswer: correct,
    distractors: distractors,
    steps: steps,
    explanation: [
      '$n is the same as $n wholes.',
      'Each whole = $d/$d, so $n wholes = $n × $d/$d.',
      'Top: $n × $d = $correctNum.',
      'So $n = $correctNum/$d.',
    ],
    answerFormat: AnswerFormat.fraction,
    answerShape: AnswerShape.exactString,
  );
}

String _carryLine(int rawSumTop, int denominator) =>
    'The top ($rawSumTop) is at least $denominator, so one more whole '
    'carries over.';

/// Add two mixed numbers with the same denominator: combine wholes and
/// add the proper parts (handling carry into the whole when the proper
/// sum exceeds 1). Canonical is the reduced mixed-number form.
GeneratedQuestion addMixedLikeDenom(Random rand) {
  final denominator = rand.nextInt(6) + 3; // 3..8
  final w1 = rand.nextInt(4) + 1; // 1..4
  final w2 = rand.nextInt(4) + 1;
  final n1 = rand.nextInt(denominator - 1) + 1;
  final n2 = rand.nextInt(denominator - 1) + 1;
  final improperA = w1 * denominator + n1;
  final improperB = w2 * denominator + n2;
  final sumNum = improperA + improperB;
  final sumF = Fraction(sumNum, denominator);
  final correct = sumF.toMixed();
  final rawSumTop = n1 + n2; // ones-place sum before carry
  final carried = rawSumTop >= denominator;
  final distractors = fractionDistractors(
    sumF,
    [
      // Forgot to carry: kept top sum even when ≥ denominator.
      if (carried) '${w1 + w2} $rawSumTop/$denominator',
      // Doubled denominator misconception.
      '${w1 + w2} $rawSumTop/${denominator * 2}',
      // Added everything indiscriminately.
      '${w1 + w2 + 1} $rawSumTop/$denominator',
      // Off-by-one whole.
      '${w1 + w2} ${n1 + n2 - 1}/$denominator',
    ],
    rand,
  );
  const asking = DiagramMark.asking;
  const worked = DiagramMark.worked;
  final wholes = w1 + w2;
  final problem = WorkLine('$w1 $n1/$denominator + $w2 $n2/$denominator');
  // Parts left over once a whole has been carried out of the tops.
  final left = carried ? rawSumTop - denominator : rawSumTop;
  final totalWholes = carried ? wholes + 1 : wholes;
  final factor = left == 0 ? 1 : left.gcd(denominator);
  final wholesLine = WorkLine(
    // With a fraction still to simplify the wholes are summed on the board,
    // so the last step stays one small thing.
    !carried
        ? 'wholes: $wholes'
        : factor > 1
        ? 'wholes: $wholes + 1 = $totalWholes'
        : 'wholes: $wholes + 1',
    mark: worked,
  );
  final fractionLine = WorkLine(
    left == 0
        ? '$denominator/$denominator = 1 whole'
        : 'fraction: $left/$denominator',
    mark: worked,
  );
  final steps = [
    WalkthroughStep(
      prompt: 'Add the whole numbers first. What do you get?',
      answer: '$wholes',
      distractors: stepDistractors([
        w1 * w2,
        wholes + 1,
        wholes - 1,
      ], answer: wholes),
      diagram: WorkBoardSpec(
        lines: [
          problem,
          WorkLine('wholes: $w1 + $w2 = ?', mark: asking),
        ],
      ),
      practices: 'add_within_10',
    ),
    WalkthroughStep(
      prompt: 'Now add the tops of the fractions. What do you get?',
      answer: '$rawSumTop',
      distractors: stepDistractors([
        n1 * n2,
        rawSumTop + 1,
        rawSumTop - 1,
      ], answer: rawSumTop),
      diagram: WorkBoardSpec(
        lines: [
          problem,
          WorkLine('wholes: $wholes', mark: worked),
          WorkLine('tops: $n1 + $n2 = ?', mark: asking),
        ],
      ),
      practices: 'add_within_20',
    ),
    if (carried && left > 0)
      WalkthroughStep(
        prompt:
            'Take 1 whole ($denominator parts) from $rawSumTop. What is left?',
        answer: '$left',
        distractors: stepDistractors([rawSumTop, denominator], answer: left),
        diagram: WorkBoardSpec(
          lines: [
            problem,
            WorkLine('wholes: $wholes', mark: worked),
            WorkLine(
              '$rawSumTop/$denominator = 1 and ?/$denominator',
              mark: asking,
            ),
          ],
        ),
        practices: 'sub_within_20',
      ),
    if (factor > 1)
      _commonFactorStep(left, denominator, [
        problem,
        wholesLine,
        fractionLine,
      ]),
    WalkthroughStep(
      prompt: factor > 1
          ? _simplifyPartPrompt(left, denominator, totalWholes)
          : left == 0
          ? 'Put the wholes together. What is the answer?'
          : 'Put the wholes and the fraction together.',
      answer: correct,
      distractors: _mixedStepChoices(sumF, [
        if (carried && left > 0) '$wholes $left/$denominator',
        if (carried) '$wholes',
        if (left > 0) '${totalWholes + 1} $left/$denominator',
        '$wholes $rawSumTop/${denominator * 2}',
      ]),
      answerFormat: AnswerFormat.mixedNumber,
      diagram: WorkBoardSpec(
        lines: [
          problem,
          wholesLine,
          fractionLine,
          WorkLine(
            factor > 1 ? '$totalWholes $left/$denominator = ?' : 'answer = ?',
            mark: asking,
          ),
        ],
      ),
    ),
  ];
  return GeneratedQuestion(
    conceptId: 'add_mixed_like_denom',
    prompt: '$w1 $n1/$denominator + $w2 $n2/$denominator = ?',
    correctAnswer: correct,
    distractors: distractors,
    steps: steps,
    explanation: [
      'Add the wholes: $w1 + $w2 = ${w1 + w2}.',
      'Add the tops: $n1 + $n2 = $rawSumTop, over $denominator.',
      if (carried) _carryLine(rawSumTop, denominator),
      'Sum: $correct.',
    ],
    answerFormat: AnswerFormat.mixedNumber,
  );
}

/// Subtract two mixed numbers with the same denominator. Generator
/// guarantees the result is non-negative.
GeneratedQuestion subMixedLikeDenom(Random rand) {
  final denominator = rand.nextInt(6) + 3; // 3..8
  // Build (w1, n1) − (w2, n2) so the value of the first is ≥ the second.
  var w1 = 0;
  var w2 = 0;
  var n1 = 0;
  var n2 = 0;
  var improperA = 0;
  var improperB = 1; // forces first loop iteration
  // n1 != n2 so the item exercises fraction subtraction, not just the
  // whole parts.
  while (improperA <= improperB || n1 == n2) {
    w1 = rand.nextInt(4) + 2; // 2..5
    w2 = rand.nextInt(w1) + 1; // 1..w1
    n1 = rand.nextInt(denominator - 1) + 1;
    n2 = rand.nextInt(denominator - 1) + 1;
    improperA = w1 * denominator + n1;
    improperB = w2 * denominator + n2;
  }
  final diffNum = improperA - improperB;
  final diffF = Fraction(diffNum, denominator);
  final correct = diffF.toMixed();
  final borrowed = n1 < n2;
  final wholeDiff = w1 - w2;
  // Unsimplified difference in the problem's own denominator.
  final rawWholes = borrowed ? w1 - 1 - w2 : w1 - w2;
  final rawTop = borrowed ? n1 + denominator - n2 : n1 - n2;
  final rawMixed = rawWholes == 0
      ? '$rawTop/$denominator'
      : '$rawWholes $rawTop/$denominator';
  final distractors = fractionDistractors(
    diffF,
    [
      // Forgot to borrow: subtracted tops anyway, getting a negative top.
      if (borrowed && wholeDiff > 0)
        '$wholeDiff ${(n1 - n2).abs()}/$denominator',
      // Added the tops instead of subtracting (or treated borrow as add).
      if (wholeDiff > 0) '$wholeDiff ${n1 + n2}/$denominator',
      // Doubled denominator misconception.
      if (wholeDiff > 0) '$wholeDiff ${(n1 - n2).abs()}/${denominator * 2}',
      // Just the whole-part difference, ignoring fractional parts.
      '$wholeDiff',
      // Off-by-one numerator on improper form.
      '${diffNum + 1}/$denominator',
    ],
    rand,
  );
  const asking = DiagramMark.asking;
  const worked = DiagramMark.worked;
  final problem = WorkLine('$w1 $n1/$denominator − $w2 $n2/$denominator');
  // The first fraction's top and wholes once a whole has been traded.
  final topNow = borrowed ? n1 + denominator : n1;
  final wholesNow = borrowed ? w1 - 1 : w1;
  final factor = rawTop.gcd(denominator);
  final traded = WorkLine(
    '$w1 $n1/$denominator = $wholesNow $topNow/$denominator',
    mark: worked,
  );
  final topsLine = WorkLine('fraction: $rawTop/$denominator', mark: worked);
  final wholesLine = WorkLine('wholes: $rawWholes', mark: worked);
  final steps = [
    if (borrowed)
      WalkthroughStep(
        prompt:
            '$n1 is too small to take $n2 away. '
            'Trade 1 whole for $denominator parts. How many parts now?',
        answer: '$topNow',
        distractors: stepDistractors([
          denominator,
          n1 + 10,
          n2 - n1,
        ], answer: topNow),
        diagram: WorkBoardSpec(
          lines: [
            problem,
            WorkLine(
              '$w1 $n1/$denominator = $wholesNow ?/$denominator',
              mark: asking,
            ),
          ],
        ),
        practices: 'add_within_20',
      ),
    WalkthroughStep(
      prompt: 'Take away the tops of the fractions. What is left?',
      answer: '$rawTop',
      distractors: stepDistractors([
        topNow + n2,
        if (borrowed) n2 - n1,
        rawTop + 1,
      ], answer: rawTop),
      diagram: WorkBoardSpec(
        lines: [
          problem,
          if (borrowed) traded,
          WorkLine('tops: $topNow − $n2 = ?', mark: asking),
        ],
      ),
      practices: 'sub_within_20',
    ),
    WalkthroughStep(
      prompt: borrowed
          ? 'You traded 1 of the $w1 wholes. Now take away the wholes.'
          : 'Now take away the whole numbers. What is left?',
      answer: '$rawWholes',
      distractors: stepDistractors([
        w1 - w2,
        wholesNow + w2,
        rawWholes + 1,
      ], answer: rawWholes),
      diagram: WorkBoardSpec(
        lines: [
          problem,
          if (borrowed) traded,
          topsLine,
          WorkLine('wholes: $wholesNow − $w2 = ?', mark: asking),
        ],
      ),
      practices: 'sub_within_10',
    ),
    if (factor > 1)
      _commonFactorStep(rawTop, denominator, [problem, wholesLine, topsLine]),
    WalkthroughStep(
      prompt: factor > 1
          ? _simplifyPartPrompt(rawTop, denominator, rawWholes)
          : rawWholes == 0
          ? 'No wholes are left. So what is the answer?'
          : 'Put the wholes and the fraction together.',
      answer: correct,
      distractors: _mixedStepChoices(diffF, [
        if (borrowed) '${w1 - w2} $rawTop/$denominator',
        if (rawWholes > 0)
          '$rawWholes ${n1 + n2}/$denominator'
        else
          '${n1 + n2}/$denominator',
        '${rawWholes + 1} $rawTop/$denominator',
      ]),
      answerFormat: AnswerFormat.mixedNumber,
      diagram: WorkBoardSpec(
        lines: [
          problem,
          wholesLine,
          topsLine,
          WorkLine(factor > 1 ? '$rawMixed = ?' : 'answer = ?', mark: asking),
        ],
      ),
    ),
  ];
  return GeneratedQuestion(
    conceptId: 'sub_mixed_like_denom',
    prompt: '$w1 $n1/$denominator − $w2 $n2/$denominator = ?',
    correctAnswer: correct,
    distractors: distractors,
    steps: steps,
    explanation: [
      if (borrowed) 'Top: $n1 < $n2 → borrow 1 from the wholes.',
      if (borrowed)
        'Now: ${w1 - 1} − $w2 wholes, ${n1 + denominator} − $n2 tops.'
      else
        '$w1 − $w2 = ${w1 - w2}; $n1 − $n2 = ${n1 - n2}.',
      // Name the unsimplified result before reducing — jumping straight
      // to the reduced form silently changed denominators mid-problem.
      if (rawMixed == correct)
        'Result: $correct.'
      else ...[
        'Result: $rawMixed.',
        'Simplify: $rawMixed = $correct.',
      ],
    ],
    answerFormat: AnswerFormat.mixedNumber,
  );
}

/// Add two mixed numbers with different denominators. Reuses the LCM
/// common-denominator strategy, then re-mixes.
GeneratedQuestion addMixedUnlikeDenom(Random rand) {
  var d1 = 0;
  var d2 = 0;
  while (d1 == d2) {
    d1 = rand.nextInt(5) + 2; // 2..6
    d2 = rand.nextInt(5) + 2;
  }
  final w1 = rand.nextInt(3) + 1; // 1..3
  final w2 = rand.nextInt(3) + 1;
  final n1 = rand.nextInt(d1 - 1) + 1;
  final n2 = rand.nextInt(d2 - 1) + 1;
  final improperA = w1 * d1 + n1;
  final improperB = w2 * d2 + n2;
  final common = lcm(d1, d2);
  final scaledA = improperA * (common ~/ d1);
  final scaledB = improperB * (common ~/ d2);
  final sumNum = scaledA + scaledB;
  final sumF = Fraction(sumNum, common);
  final correct = sumF.toMixed();
  final distractors = fractionDistractors(
    sumF,
    [
      // Added wholes; tops+tops, bottoms+bottoms misconception.
      '${w1 + w2} ${n1 + n2}/${d1 + d2}',
      // Added wholes; multiplied bottoms.
      '${w1 + w2} ${n1 + n2}/${d1 * d2}',
      // Just the wholes — forgot the fractional parts.
      '${w1 + w2}',
      // Off-by-one numerator on improper form.
      '${sumNum + 1}/$common',
    ],
    rand,
  );
  const asking = DiagramMark.asking;
  const worked = DiagramMark.worked;
  final top1 = n1 * (common ~/ d1);
  final top2 = n2 * (common ~/ d2);
  final problem = WorkLine('$w1 $n1/$d1 + $w2 $n2/$d2');
  final rawTop = top1 + top2;
  final carried = rawTop >= common;
  final left = carried ? rawTop - common : rawTop;
  final wholes = w1 + w2;
  final factor = left == 0 ? 1 : left.gcd(common);
  final fractionLine = WorkLine(
    !carried
        ? 'fractions: $rawTop/$common'
        : left == 0
        ? '$rawTop/$common = 1 whole'
        : '$rawTop/$common = 1 $left/$common',
    mark: worked,
  );
  final steps = [
    WalkthroughStep(
      prompt: 'What is the smallest number both $d1 and $d2 go into?',
      answer: '$common',
      distractors: stepDistractors([
        d1 + d2,
        if (d1 * d2 != common) d1 * d2 else common * 2,
        max(d1, d2),
      ], answer: common),
      diagram: WorkBoardSpec(
        lines: [
          problem,
          const WorkLine('both bottoms = ?', mark: asking),
        ],
      ),
    ),
    // A fraction that already has the common bottom needs no step.
    if (d1 != common)
      WalkthroughStep(
        prompt: 'Change $n1/$d1 so its bottom is $common. What goes on top?',
        answer: '$top1',
        distractors: stepDistractors([
          n1,
          common ~/ d1,
          n1 + common - d1,
        ], answer: top1),
        diagram: WorkBoardSpec(
          lines: [
            problem,
            WorkLine('$n1/$d1 = ?/$common', mark: asking),
          ],
        ),
      ),
    if (d2 != common)
      WalkthroughStep(
        prompt: 'Change $n2/$d2 so its bottom is $common. What goes on top?',
        answer: '$top2',
        distractors: stepDistractors([
          n2,
          common ~/ d2,
          n2 + common - d2,
        ], answer: top2),
        diagram: WorkBoardSpec(
          lines: [
            problem,
            if (d1 != common) WorkLine('$n1/$d1 = $top1/$common', mark: worked),
            WorkLine('$n2/$d2 = ?/$common', mark: asking),
          ],
        ),
      ),
    WalkthroughStep(
      prompt: 'Same bottoms now. Add the tops. What do you get?',
      answer: '$rawTop',
      distractors: stepDistractors([
        n1 + n2,
        rawTop + 1,
        rawTop - 1,
      ], answer: rawTop),
      diagram: WorkBoardSpec(
        lines: [
          problem,
          WorkLine('$top1/$common + $top2/$common = ?/$common', mark: asking),
        ],
      ),
      practices: 'add_within_100',
    ),
    if (carried && left > 0)
      WalkthroughStep(
        prompt: 'Take 1 whole ($common parts) from $rawTop. What is left?',
        answer: '$left',
        distractors: stepDistractors([rawTop, common], answer: left),
        diagram: WorkBoardSpec(
          lines: [
            problem,
            WorkLine('$rawTop/$common = 1 and ?/$common', mark: asking),
          ],
        ),
        practices: 'sub_within_100',
      ),
  ];
  // Simplifying gets a step of its own when there is room for one.
  final simplifyStep = factor > 1 && steps.length <= 4;
  if (simplifyStep) {
    steps.add(_commonFactorStep(left, common, [problem, fractionLine]));
  }
  final wholesSum = carried ? '$w1 + $w2 + 1' : '$w1 + $w2';
  final totalWholes = wholes + (carried ? 1 : 0);
  // Everything still to put together in one sum, so that the wholes alone
  // (5 for 5 1/6) do not look like the answer.
  final wholeSum = left == 0
      ? '$wholesSum = ?'
      : carried
      ? '$wholesSum $left/$common = ?'
      : '$wholesSum + $left/$common = ?';
  steps.add(
    WalkthroughStep(
      // With a fraction to simplify the wholes are added on the board, so
      // the step stays one small thing.
      prompt: factor > 1
          ? _simplifyPartPrompt(left, common, totalWholes)
          : left == 0
          ? 'Now add the wholes. What is the answer?'
          : 'Put the wholes and the fraction together.',
      answer: correct,
      distractors: _mixedStepChoices(sumF, [
        if (carried && left > 0) '$wholes $left/$common',
        if (carried) '$wholes',
        '${wholes + (carried ? 1 : 0)} ${n1 + n2}/${d1 + d2}',
        if (left > 0) '${wholes + (carried ? 2 : 1)} $left/$common',
      ]),
      entry: _mixedAnswerEntry(correct),
      answerFormat: AnswerFormat.mixedNumber,
      diagram: WorkBoardSpec(
        lines: [
          problem,
          fractionLine,
          if (factor > 1) WorkLine('wholes: $wholesSum = $totalWholes'),
          WorkLine(
            factor > 1 ? '$totalWholes $left/$common = ?' : wholeSum,
            mark: asking,
          ),
        ],
      ),
    ),
  );
  return GeneratedQuestion(
    conceptId: 'add_mixed_unlike_denom',
    prompt: '$w1 $n1/$d1 + $w2 $n2/$d2 = ?',
    correctAnswer: correct,
    distractors: distractors,
    steps: steps,
    explanation: [
      'Common bottom is $common.',
      '$w1 $n1/$d1 = $scaledA/$common.',
      '$w2 $n2/$d2 = $scaledB/$common.',
      '$scaledA + $scaledB = $sumNum, so the sum is $sumNum/$common.',
      'As a mixed number: $correct.',
    ],
    answerFormat: AnswerFormat.mixedNumber,
  );
}

/// Subtract two mixed numbers with different denominators. Result ≥ 0.
GeneratedQuestion subMixedUnlikeDenom(Random rand) {
  var d1 = 0;
  var d2 = 0;
  var n1 = 0;
  var n2 = 0;
  var w1 = 0;
  var w2 = 0;
  var common = 0;
  var scaledA = 0;
  var scaledB = 1;
  // Loop until denoms differ, both fractional parts are proper, and
  // scaledA > scaledB so the result is strictly positive.
  while (d1 == d2 || scaledA <= scaledB) {
    d1 = rand.nextInt(5) + 2;
    d2 = rand.nextInt(5) + 2;
    if (d1 == d2) continue;
    w1 = rand.nextInt(3) + 2; // 2..4
    w2 = rand.nextInt(w1) + 1; // 1..w1
    n1 = rand.nextInt(d1 - 1) + 1;
    n2 = rand.nextInt(d2 - 1) + 1;
    common = lcm(d1, d2);
    scaledA = (w1 * d1 + n1) * (common ~/ d1);
    scaledB = (w2 * d2 + n2) * (common ~/ d2);
  }
  final diffNum = scaledA - scaledB;
  final diffF = Fraction(diffNum, common);
  final correct = diffF.toMixed();
  final fractionalDiffAbs = (n1 * d2 - n2 * d1).abs();
  final distractors = fractionDistractors(
    diffF,
    [
      // Subtracted wholes; tops−tops, bottoms−bottoms misconception.
      () {
        final dDiff = (d1 - d2).abs() == 0 ? d1 : (d1 - d2).abs();
        return '${w1 - w2} ${(n1 - n2).abs()}/$dDiff';
      }(),
      // Subtracted wholes; multiplied bottoms.
      '${w1 - w2} ${(n1 - n2).abs()}/${d1 * d2}',
      // Just the whole-part difference.
      '${w1 - w2}',
      // Off-by-one numerator on improper form.
      '${diffNum + 1}/$common',
      // Common-bottom found but tops subtracted directly.
      '${w1 - w2} $fractionalDiffAbs/$common',
    ],
    rand,
  );
  const asking = DiagramMark.asking;
  const worked = DiagramMark.worked;
  final top1 = n1 * (common ~/ d1);
  final top2 = n2 * (common ~/ d2);
  final problem = WorkLine('$w1 $n1/$d1 − $w2 $n2/$d2');
  final borrowed = top1 < top2;
  final topNow = borrowed ? top1 + common : top1;
  final wholesNow = borrowed ? w1 - 1 : w1;
  final left = topNow - top2;
  final wholes = wholesNow - w2;
  final factor = left == 0 ? 1 : left.gcd(common);
  final fractionLine = WorkLine('fractions: $left/$common', mark: worked);
  final steps = [
    WalkthroughStep(
      prompt: 'What is the smallest number both $d1 and $d2 go into?',
      answer: '$common',
      distractors: stepDistractors([
        d1 + d2,
        if (d1 * d2 != common) d1 * d2 else common * 2,
        max(d1, d2),
      ], answer: common),
      diagram: WorkBoardSpec(
        lines: [
          problem,
          const WorkLine('both bottoms = ?', mark: asking),
        ],
      ),
    ),
    // A fraction that already has the common bottom needs no step.
    if (d1 != common)
      WalkthroughStep(
        prompt: 'Change $n1/$d1 so its bottom is $common. What goes on top?',
        answer: '$top1',
        distractors: stepDistractors([
          n1,
          common ~/ d1,
          n1 + common - d1,
        ], answer: top1),
        diagram: WorkBoardSpec(
          lines: [
            problem,
            WorkLine('$n1/$d1 = ?/$common', mark: asking),
          ],
        ),
      ),
    if (d2 != common)
      WalkthroughStep(
        prompt: 'Change $n2/$d2 so its bottom is $common. What goes on top?',
        answer: '$top2',
        distractors: stepDistractors([
          n2,
          common ~/ d2,
          n2 + common - d2,
        ], answer: top2),
        diagram: WorkBoardSpec(
          lines: [
            problem,
            if (d1 != common) WorkLine('$n1/$d1 = $top1/$common', mark: worked),
            WorkLine('$n2/$d2 = ?/$common', mark: asking),
          ],
        ),
      ),
    if (borrowed)
      WalkthroughStep(
        prompt: 'Trade 1 whole for $common parts. How many parts now?',
        answer: '$topNow',
        distractors: stepDistractors([
          common,
          top1 + 10,
          top2 - top1,
        ], answer: topNow),
        diagram: WorkBoardSpec(
          lines: [
            problem,
            WorkLine('$top1/$common − $top2/$common', mark: worked),
            WorkLine('$w1 $top1/$common = $wholesNow ?/$common', mark: asking),
          ],
        ),
        practices: 'add_within_100',
      ),
    WalkthroughStep(
      prompt: 'Same bottoms now. Take away the tops. What is left?',
      answer: '$left',
      distractors: stepDistractors([
        topNow + top2,
        (top1 - top2).abs(),
        left + 1,
      ], answer: left),
      diagram: WorkBoardSpec(
        lines: [
          problem,
          if (borrowed)
            WorkLine(
              '$w1 $top1/$common = $wholesNow $topNow/$common',
              mark: worked,
            ),
          WorkLine('$topNow/$common − $top2/$common = ?/$common', mark: asking),
        ],
      ),
      practices: 'sub_within_100',
    ),
  ];
  // Simplifying gets a step of its own when there is room for one.
  final simplifyStep = factor > 1 && steps.length <= 4;
  if (simplifyStep) {
    steps.add(_commonFactorStep(left, common, [problem, fractionLine]));
  }
  // So do the wholes; otherwise they are taken away on the board, and the
  // last step stays one small thing.
  final wholesStep = factor == 1 && left > 0 && steps.length <= 4;
  if (wholesStep) {
    steps.add(
      WalkthroughStep(
        prompt: borrowed
            ? 'You traded 1 of the $w1 wholes. Now take away the wholes.'
            : 'Now take away the wholes. How many wholes are left?',
        answer: '$wholes',
        distractors: stepDistractors([
          w1 - w2,
          wholesNow + w2,
          wholes + 1,
        ], answer: wholes),
        diagram: WorkBoardSpec(
          lines: [
            problem,
            fractionLine,
            WorkLine('wholes: $wholesNow − $w2 = ?', mark: asking),
          ],
        ),
        practices: 'sub_within_10',
      ),
    );
  }
  steps.add(
    WalkthroughStep(
      prompt: factor > 1
          ? _simplifyPartPrompt(left, common, wholes)
          : left == 0
          ? 'No fraction is left. Now take away the wholes.'
          : wholes == 0
          ? 'No wholes are left. So what is the answer?'
          : 'Put the wholes and the fraction together.',
      answer: correct,
      distractors: _mixedStepChoices(diffF, [
        if (borrowed) '${w1 - w2} $left/$common',
        if (left > 0) '${wholes + 1} $left/$common',
        if (left > 0) '${wholesNow + w2} $left/$common',
        '${w1 - w2}',
      ]),
      entry: _mixedAnswerEntry(correct),
      answerFormat: AnswerFormat.mixedNumber,
      diagram: WorkBoardSpec(
        lines: [
          problem,
          fractionLine,
          if (left > 0)
            WorkLine(
              'wholes: $wholesNow − $w2 = $wholes',
              mark: wholesStep ? worked : DiagramMark.none,
            ),
          WorkLine(
            left == 0
                ? 'wholes: $wholesNow − $w2 = ?'
                : factor > 1
                ? '${wholes == 0 ? '' : '$wholes '}$left/$common = ?'
                : 'answer = ?',
            mark: asking,
          ),
        ],
      ),
    ),
  );
  return GeneratedQuestion(
    conceptId: 'sub_mixed_unlike_denom',
    prompt: '$w1 $n1/$d1 − $w2 $n2/$d2 = ?',
    correctAnswer: correct,
    distractors: distractors,
    steps: steps,
    explanation: [
      'Common bottom is $common.',
      '$w1 $n1/$d1 = $scaledA/$common.',
      '$w2 $n2/$d2 = $scaledB/$common.',
      '$scaledA − $scaledB = $diffNum, so the result is $diffNum/$common.',
      'As a mixed number: $correct.',
    ],
    answerFormat: AnswerFormat.mixedNumber,
  );
}

/// Multiply two mixed numbers: convert each to improper, multiply, reduce
/// back to mixed form. Operands chosen small so the answer stays kid-
/// readable.
GeneratedQuestion multMixedNumbers(Random rand) {
  final d1 = rand.nextInt(4) + 2; // 2..5
  final d2 = rand.nextInt(4) + 2;
  final w1 = rand.nextInt(3) + 1; // 1..3
  final w2 = rand.nextInt(3) + 1;
  final n1 = rand.nextInt(d1 - 1) + 1;
  final n2 = rand.nextInt(d2 - 1) + 1;
  final improperA = w1 * d1 + n1;
  final improperB = w2 * d2 + n2;
  final productF = Fraction(improperA * improperB, d1 * d2);
  final correct = productF.toMixed();
  final distractors = fractionDistractors(
    productF,
    [
      // Distributed naively: multiplied wholes, multiplied fractions,
      // glued them back together (a real misconception for this skill).
      '${w1 * w2} ${n1 * n2}/${d1 * d2}',
      // Forgot to convert: multiplied fractions only, ignored wholes.
      '${n1 * n2}/${d1 * d2}',
      // Multiplied wholes only.
      '${w1 * w2}',
      // Off-by-one numerator on the improper-form product.
      '${improperA * improperB + 1}/${d1 * d2}',
    ],
    rand,
  );
  const asking = DiagramMark.asking;
  const worked = DiagramMark.worked;
  final top = improperA * improperB;
  final bottom = d1 * d2;
  final wholes = top ~/ bottom;
  final over = top % bottom;
  final reducible = over != 0 && over.gcd(bottom) > 1;
  final problem = WorkLine('$w1 $n1/$d1 × $w2 $n2/$d2');
  final improper = WorkLine(
    '$improperA/$d1 × $improperB/$d2',
    mark: worked,
  );
  final unreduced = WorkLine('= $top/$bottom', mark: worked);
  final steps = [
    WalkthroughStep(
      prompt: '1 whole is $d1/$d1. How many parts are in $w1 $n1/$d1?',
      answer: '$improperA',
      distractors: stepDistractors([
        w1 + n1,
        w1 * n1,
        w1 * d1,
      ], answer: improperA),
      diagram: WorkBoardSpec(
        lines: [
          problem,
          WorkLine('$w1 $n1/$d1 = ?/$d1', mark: asking),
        ],
      ),
      practices: 'mixed_to_improper',
    ),
    WalkthroughStep(
      prompt: '1 whole is $d2/$d2. How many parts are in $w2 $n2/$d2?',
      answer: '$improperB',
      distractors: stepDistractors([
        w2 + n2,
        w2 * n2,
        w2 * d2,
      ], answer: improperB),
      diagram: WorkBoardSpec(
        lines: [
          problem,
          WorkLine('$w1 $n1/$d1 = $improperA/$d1', mark: worked),
          WorkLine('$w2 $n2/$d2 = ?/$d2', mark: asking),
        ],
      ),
      practices: 'mixed_to_improper',
    ),
    WalkthroughStep(
      prompt: 'Now multiply the tops. What do you get?',
      answer: '$top',
      distractors: stepDistractors([
        improperA + improperB,
        top + improperA,
        top - improperB,
      ], answer: top),
      diagram: WorkBoardSpec(
        lines: [
          problem,
          improper,
          WorkLine('top: $improperA × $improperB = ?', mark: asking),
        ],
      ),
    ),
    WalkthroughStep(
      prompt: 'Multiply the bottoms. What do you get?',
      answer: '$bottom',
      distractors: stepDistractors([d1 + d2, max(d1, d2)], answer: bottom),
      diagram: WorkBoardSpec(
        lines: [
          problem,
          improper,
          WorkLine('= $top/?', mark: asking),
        ],
      ),
      practices: 'mult_facts_within_100',
    ),
    if (over != 0)
      WalkthroughStep(
        prompt: '$bottom parts make 1 whole. How many wholes in $top?',
        answer: '$wholes',
        distractors: stepDistractors([
          wholes + 1,
          wholes - 1,
          over,
        ], answer: wholes),
        diagram: WorkBoardSpec(
          lines: [
            problem,
            unreduced,
            const WorkLine('wholes = ?', mark: asking),
          ],
        ),
      ),
    WalkthroughStep(
      prompt: over == 0
          ? 'How many wholes is $top/$bottom?'
          : reducible
          ? _simplifyPartPrompt(over, bottom, wholes)
          : 'How many parts are left over? What is the answer?',
      answer: correct,
      distractors: _mixedStepChoices(productF, [
        '${w1 * w2} ${n1 * n2}/$bottom',
        if (over != 0) '${wholes + 1} $over/$bottom',
        if (over != 0) '$wholes',
      ]),
      entry: _mixedAnswerEntry(correct),
      answerFormat: AnswerFormat.mixedNumber,
      diagram: WorkBoardSpec(
        lines: [
          problem,
          unreduced,
          // Six steps already: with a fraction still to simplify, the
          // parts left over are worked out on the board.
          if (over != 0)
            WorkLine(
              '$wholes ${wholes == 1 ? 'whole' : 'wholes'} = '
              '${wholes * bottom} parts${reducible ? ', $over left' : ''}',
              mark: worked,
            ),
          WorkLine(
            reducible ? '$wholes $over/$bottom = ?' : 'answer = ?',
            mark: asking,
          ),
        ],
      ),
    ),
  ];
  return GeneratedQuestion(
    conceptId: 'mult_mixed_numbers',
    prompt: '$w1 $n1/$d1 × $w2 $n2/$d2 = ?',
    correctAnswer: correct,
    distractors: distractors,
    steps: steps,
    explanation: [
      'Make them improper: $improperA/$d1 and $improperB/$d2.',
      'Tops: $improperA × $improperB = ${improperA * improperB}.',
      'Bottoms: $d1 × $d2 = ${d1 * d2}.',
      'Product: ${improperA * improperB}/${d1 * d2} = $correct.',
    ],
    answerFormat: AnswerFormat.mixedNumber,
  );
}

/// Multiplication as scaling: without computing, decide whether N × a/b
/// is bigger, smaller, or equal to N. Multiple choice over fixed strings.
GeneratedQuestion multAsScaling(Random rand) {
  final n = rand.nextInt(8) + 2; // 2..9 (the "whole" anchor)
  final denominator = rand.nextInt(6) + 2; // 2..7
  // Choose factor as either proper (< 1), improper > 1, or = 1.
  // Bias to proper/improper because = 1 is the rarer case.
  final flavor = rand.nextInt(5); // 0..4
  final int numerator;
  final String result;
  if (flavor == 0) {
    // Equal: numerator == denominator (factor = 1).
    numerator = denominator;
    result = 'the same';
  } else if (flavor < 3) {
    // Proper fraction (< 1): smaller.
    numerator = rand.nextInt(denominator - 1) + 1;
    result = 'smaller';
  } else {
    // Improper (> 1): bigger.
    numerator = denominator + rand.nextInt(denominator - 1) + 1;
    result = 'bigger';
  }
  // "compared to", not "than" — 'the same than 7' was ungrammatical for
  // the equality case.
  const pool = ['bigger', 'smaller', 'the same', "can't tell"];
  final distractors = pool.where((s) => s != result).toList();
  return GeneratedQuestion(
    conceptId: 'mult_as_scaling',
    prompt:
        'Without computing: $n × $numerator/$denominator is ___ '
        'compared to $n.',
    correctAnswer: result,
    answerFormat: AnswerFormat.string,
    distractors: distractors,
    explanation: [
      if (numerator < denominator) '$numerator/$denominator is less than 1.',
      if (numerator > denominator) '$numerator/$denominator is more than 1.',
      if (numerator == denominator)
        '$numerator/$denominator equals 1 (top = bottom).',
      '× by less than 1 shrinks; × by more than 1 grows; × by 1 keeps it.',
      'So $n × $numerator/$denominator is $result compared to $n.',
    ],
    steps: _scalingSteps(n, numerator, denominator, result, distractors),
  );
}

/// Is the fraction less than, exactly or more than 1? Then what taking that
/// much of [n] does to it.
List<WalkthroughStep> _scalingSteps(
  int n,
  int numerator,
  int denominator,
  String result,
  List<String> distractors,
) {
  final fraction = '$numerator/$denominator';
  final size = switch (numerator.compareTo(denominator)) {
    < 0 => 'less than',
    0 => 'exactly',
    _ => 'more than',
  };
  return [
    WalkthroughStep(
      prompt: 'How big is $fraction?',
      answer: '$size 1',
      distractors: [
        for (final s in ['less than', 'exactly', 'more than'])
          if (s != size) '$s 1',
      ],
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: WorkBoardSpec(
        lines: [
          WorkLine('$n × $fraction'),
          // The yardstick; with top = bottom it would be the answer.
          if (numerator != denominator)
            WorkLine('1 = $denominator/$denominator'),
          WorkLine('$fraction is ? 1', mark: DiagramMark.asking),
        ],
      ),
    ),
    WalkthroughStep(
      prompt: 'So you take $size one $n. What is that compared to $n?',
      answer: result,
      distractors: distractors,
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: WorkBoardSpec(
        lines: [
          WorkLine('$n × $fraction', mark: DiagramMark.asking),
          WorkLine('$fraction is $size 1', mark: DiagramMark.worked),
        ],
      ),
    ),
  ];
}

/// Fraction as division — CCSS framing. "Y kids share X cookies equally"
/// → X/Y per kid. Reuses the word-problem name & edible-item pools so the
/// scenario reads naturally.
///
/// Constrained to X < Y so the canonical answer is always a *proper*
/// fraction (no mixed-number input needed).
GeneratedQuestion fractionAsDivision(Random rand) {
  final kids = rand.nextInt(6) + 3; // 3..8
  final cookies = rand.nextInt(kids - 1) + 1; // 1..kids-1 → proper fraction
  final name = pickRandom(wordProblemNames, rand);
  final item = pickRandom(edibleWordProblemItems, rand);
  final correctF = Fraction(cookies, kids);
  final correct = correctF.toCanonical();
  final distractors = fractionDistractors(
    correctF,
    [
      '$kids/$cookies', // swapped — sharing is kids ÷ cookies misconception
      '${kids - cookies}/$kids', // subtracted instead of dividing
      '$cookies/${kids + 1}',
      '${cookies + 1}/$kids',
    ],
    rand,
  );
  final story =
      '$name has $cookies $item to share equally among '
      '$kids friends. How much does each friend get?';
  final sharing = WorkLine('$cookies ÷ $kids', mark: DiagramMark.worked);
  final onePart = WorkLine('1 ÷ $kids = 1/$kids', mark: DiagramMark.worked);
  final steps = [
    WalkthroughStep(
      prompt: 'Which one shares them equally?',
      answer: '$cookies ÷ $kids',
      distractors: [
        '$kids ÷ $cookies',
        '$kids − $cookies',
        '$cookies × $kids',
      ],
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: WorkBoardSpec(
        story: story,
        storyHighlights: ['$cookies $item', '$kids friends'],
        lines: const [WorkLine('each friend: ?', mark: DiagramMark.asking)],
      ),
    ),
    WalkthroughStep(
      prompt: cookies > 1
          ? 'Cut just 1 into $kids equal parts. What fraction is one part?'
          : 'Cut it into $kids equal parts. What fraction is one part?',
      answer: '1/$kids',
      distractors: _mixedStepChoices(Fraction(1, kids), [
        '$kids',
        '1/${kids - 1}',
        '1/${kids + 1}',
      ]),
      answerFormat: AnswerFormat.fraction,
      diagram: WorkBoardSpec(
        lines: [
          if (cookies > 1) sharing,
          WorkLine('1 ÷ $kids = ?', mark: DiagramMark.asking),
        ],
      ),
    ),
    if (cookies > 1) ...[
      WalkthroughStep(
        prompt: '1/$kids from each of the $cookies $item. How much in all?',
        answer: '$cookies/$kids',
        distractors: _mixedStepChoices(correctF, [
          '1/${kids * cookies}',
          '$kids/$cookies',
          '$cookies/${kids * cookies}',
        ]),
        answerFormat: AnswerFormat.fraction,
        diagram: WorkBoardSpec(
          lines: [
            onePart,
            WorkLine('$cookies ÷ $kids = ?', mark: DiagramMark.asking),
          ],
        ),
      ),
      if (cookies.gcd(kids) > 1) ..._lowestTermsSteps(cookies, kids, [sharing]),
    ],
  ];
  return GeneratedQuestion(
    conceptId: 'fraction_as_division',
    prompt:
        '$name has $cookies $item to share equally among '
        '$kids friends. How much does each friend get?',
    correctAnswer: correct,
    distractors: distractors,
    steps: steps,
    explanation: [
      'Sharing equally means dividing: $cookies ÷ $kids.',
      'That is $cookies/$kids.',
      if (correct != '$cookies/$kids') 'Simplified, that is $correct.',
    ],
    answerFormat: AnswerFormat.fraction,
  );
}
