import 'dart:math';

import 'package:math_city/domain/questions/distractors.dart';
import 'package:math_city/domain/questions/generated_question.dart';
import 'package:math_city/domain/questions/generators/place_value_extra_generators.dart'
    show numberToWords;
import 'package:math_city/domain/questions/word_problems/word_problem_framework.dart';

/// K read/write numerals (0–20) + a batch of word-problem generators that
/// CCSS treats as dataset-sourced but which can be templated cleanly:
/// `interpret_remainder_word`, `fraction_word_problems`,
/// `multistep_ratio_word`, `rationals_four_op_word`,
/// `word_problem_two_step_eq`, `system_word_problem`.

// ─────────────────────────────────────────────────────────────────────────
// read_numerals_0_20 (K) — words → MC over digit strings
// ─────────────────────────────────────────────────────────────────────────

/// How the ones of a teen number are said in front of "teen", for 13 to
/// 19. Eleven, twelve and the numbers up to ten have no such parts.
const _teenStems = {
  13: 'thir',
  14: 'four',
  15: 'fif',
  16: 'six',
  17: 'seven',
  18: 'eigh',
  19: 'nine',
};

/// Walk-through for 13 to 19 only: the word is the ones and then "teen"
/// for the ten. The other number words are names to know, with no parts
/// to take apart, so they get no steps.
GeneratedQuestion readNumerals0to20(Random rand) {
  final n = rand.nextInt(21); // 0..20
  final correct = '$n';
  final words = numberToWords(n);
  // Distractor strategy: nearby numbers in [0, 20], plus reversed digits
  // for the two-digit cases (no-op for single-digit n).
  final candidates = <String>{};
  // Off-by-1, off-by-10, off-by-2.
  for (final delta in [-1, 1, -2, 2, -10, 10]) {
    final v = n + delta;
    if (v >= 0 && v <= 99) candidates.add('$v');
  }
  // Reverse digits (only meaningful for 10..20).
  if (n >= 10) {
    candidates.add('${n % 10}${n ~/ 10}');
  }
  candidates.remove(correct);
  final list = candidates.toList()..shuffle(rand);
  return GeneratedQuestion(
    conceptId: 'read_numerals_0_20',
    prompt: 'Which number is “$words”?',
    correctAnswer: correct,
    distractors: list.take(3).toList(),
    explanation: ['"$words" is the number $correct.'],
    steps: _teenStems.containsKey(n)
        ? [
            WalkthroughStep(
              prompt: 'A ten and ${n - 10} more. What number is that?',
              answer: correct,
              distractors: list.take(3).toList(),
              entry: StepEntry.choices,
              diagram: WorkBoardSpec(
                lines: [
                  WorkLine(words),
                  WorkLine('“${_teenStems[n]}” is ${n - 10}'),
                  const WorkLine('“teen” is 10'),
                  WorkLine('10 + ${n - 10} = ?', mark: DiagramMark.asking),
                ],
              ),
            ),
          ]
        : null,
    // "Which number…" presupposes the choice list; there is nothing to
    // read the answer against on the keypad band.
    multipleChoiceOnly: true,
  );
}

// ─────────────────────────────────────────────────────────────────────────
// write_numerals_0_20 (K) — "How do you write 17?" → MC over word strings
// ─────────────────────────────────────────────────────────────────────────

/// The wrong words of the last step for the teen number [n]: the
/// question's own ([own]). When all of them are short, the last one gives
/// way to the "twenty-" word with the same ones (17 as "twenty-seven"), a
/// slip the question uses too. One long word makes the screen list the
/// choices one per row; in its two-column grid a word of 7 to 9 letters
/// next to its speaker button wraps and is cut off.
List<String> _teenWordChoices(int n, List<String> own) {
  bool short(String w) => w.length <= 9;
  if (!own.every(short) || !short(numberToWords(n))) return own;
  return [...own.take(own.length - 1), numberToWords(n + 10)];
}

/// Walk-through for 13 to 19 only (see [readNumerals0to20]): split the
/// number into ten and ones, then say the ones first and "teen" after.
GeneratedQuestion writeNumerals0to20(Random rand) {
  final n = rand.nextInt(21); // 0..20
  final correct = numberToWords(n);
  // Distractor pool: word forms of nearby numbers.
  final pool = <String>{};
  for (final delta in [-1, 1, -2, 2, -10, 10]) {
    final v = n + delta;
    if (v >= 0 && v <= 99) pool.add(numberToWords(v));
  }
  pool.remove(correct);
  final list = pool.toList()..shuffle(rand);
  return GeneratedQuestion(
    conceptId: 'write_numerals_0_20',
    prompt: 'How do you write the number $n in words?',
    correctAnswer: correct,
    answerFormat: AnswerFormat.string,
    distractors: list.take(3).toList(),
    explanation: ['$n is written as "$correct".'],
    steps: _teenStems.containsKey(n)
        ? [
            WalkthroughStep(
              prompt: '$n is 10 and how many more?',
              answer: '${n - 10}',
              distractors: stepDistractors([n, 10, 1], answer: n - 10),
              // Not a pad: a hyphen in one of the question's words
              // ("twenty-three") would put a stray − key on it.
              entry: StepEntry.choices,
              diagram: WorkBoardSpec(
                lines: [WorkLine('$n = 10 + ?', mark: DiagramMark.asking)],
              ),
            ),
            WalkthroughStep(
              prompt:
                  'Say the ${n - 10} first, then the ten. '
                  'Which word is $n?',
              answer: correct,
              distractors: _teenWordChoices(n, list.take(3).toList()),
              entry: StepEntry.choices,
              answerFormat: AnswerFormat.string,
              diagram: WorkBoardSpec(
                lines: [
                  WorkLine('$n = 10 + ${n - 10}', mark: DiagramMark.worked),
                  WorkLine('${n - 10} is “${_teenStems[n]}”'),
                  const WorkLine('10 is “teen”'),
                  WorkLine(
                    '“${_teenStems[n]}” + “teen” = ?',
                    mark: DiagramMark.asking,
                  ),
                ],
              ),
            ),
          ]
        : null,
  );
}

// ─────────────────────────────────────────────────────────────────────────
// interpret_remainder_word (G4)
// ─────────────────────────────────────────────────────────────────────────

/// Three remainder-interpretation flavors (CCSS 4.OA.A.3):
///   * "How many full ___?" → answer = quotient (drop the remainder)
///   * "How many ___ are needed?" → answer = quotient + 1 (round up)
///   * "How many leftover ___?" → answer = remainder
GeneratedQuestion interpretRemainderWord(Random rand) {
  final divisor = rand.nextInt(8) + 3; // 3..10
  final quotient = rand.nextInt(8) + 3; // 3..10
  final remainder = rand.nextInt(divisor - 1) + 1; // 1..(divisor-1)
  final dividend = divisor * quotient + remainder;
  final flavor = rand.nextInt(3);
  final name = pickRandom(wordProblemNames, rand);

  String prompt;
  int correct;
  List<String> explanation;
  int misconception;
  switch (flavor) {
    case 0: // drop
      prompt =
          '$name has $dividend cookies. Each box holds $divisor cookies. '
          'How many FULL boxes can $name fill?';
      correct = quotient;
      misconception = quotient + 1;
      explanation = [
        '$dividend ÷ $divisor = $quotient with $remainder left over.',
        'Only $quotient boxes are completely full.',
      ];
    case 1: // round up
      prompt =
          '$dividend students go on a field trip. Each van holds $divisor '
          'students. How many vans are NEEDED?';
      correct = quotient + 1;
      misconception = quotient;
      explanation = [
        '$dividend ÷ $divisor = $quotient with $remainder left over.',
        'The leftover $remainder students still need a van — $correct total.',
      ];
    default: // remainder
      prompt =
          '$name bakes $dividend cookies and packs them into bags of '
          '$divisor. How many cookies are LEFT OVER?';
      correct = remainder;
      misconception = quotient;
      explanation = [
        '$dividend ÷ $divisor = $quotient with $remainder left over.',
        'The leftover is $remainder cookies.',
      ];
  }
  final steps = _remainderSteps(
    story: prompt,
    flavor: flavor,
    dividend: dividend,
    divisor: divisor,
    quotient: quotient,
    remainder: remainder,
  );
  return GeneratedQuestion(
    conceptId: 'interpret_remainder_word',
    prompt: prompt,
    correctAnswer: '$correct',
    distractors: integerDistractorsWith(
      correct,
      rand,
      misconception: misconception,
    ),
    explanation: explanation,
    steps: steps,
  );
}

/// Walk-through: choose the division, fit the groups, see what is left,
/// then read what the question wants from that. The leftover flavor ends
/// at the subtraction.
List<WalkthroughStep> _remainderSteps({
  required String story,
  required int flavor,
  required int dividend,
  required int divisor,
  required int quotient,
  required int remainder,
}) {
  final (perGroup, things, ask) = switch (flavor) {
    0 => ('Each box holds $divisor cookies', 'cookies', 'FULL boxes'),
    1 => ('Each van holds $divisor students', 'students', 'NEEDED'),
    _ => ('bags of $divisor', 'cookies', 'LEFT OVER'),
  };
  final groups = switch (flavor) {
    1 => 'vans',
    0 => 'boxes',
    _ => 'bags',
  };
  final used = divisor * quotient;
  final times = WorkLine(
    '$quotient × $divisor = $used',
    mark: DiagramMark.worked,
  );
  // One line for the last step: a third would shrink the board under the
  // keypad.
  final divided = WorkLine(
    '$dividend ÷ $divisor = $quotient with $remainder left over',
    mark: DiagramMark.worked,
  );
  WorkBoardSpec board(List<WorkLine> lines, [List<String> lit = const []]) =>
      WorkBoardSpec(story: story, storyHighlights: lit, lines: lines);

  return [
    WalkthroughStep(
      prompt: 'What do you do with $dividend and $divisor?',
      answer: '$dividend ÷ $divisor',
      distractors: ['$dividend − $divisor', '$dividend × $divisor'],
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: board(const [], [perGroup]),
    ),
    WalkthroughStep(
      prompt: 'How many ${divisor}s fit into $dividend without going over?',
      answer: '$quotient',
      distractors: stepDistractors([
        quotient + 1,
        quotient - 1,
        remainder,
      ], answer: quotient),
      diagram: board([
        WorkLine('$dividend ÷ $divisor = ?', mark: DiagramMark.asking),
      ]),
    ),
    WalkthroughStep(
      prompt: 'How many $things fill $quotient $groups?',
      answer: '$used',
      distractors: stepDistractors([
        used + divisor,
        used - divisor,
        dividend,
      ], answer: used),
      diagram: board([
        WorkLine('$quotient × $divisor = ?', mark: DiagramMark.asking),
      ]),
    ),
    WalkthroughStep(
      prompt: flavor == 2
          ? 'How many cookies are LEFT OVER?'
          : 'How many $things are left over?',
      answer: '$remainder',
      distractors: stepDistractors([
        quotient,
        divisor - remainder,
        remainder + 1,
      ], answer: remainder),
      diagram: board([
        times,
        WorkLine('$dividend − $used = ?', mark: DiagramMark.asking),
      ]),
    ),
    if (flavor != 2)
      WalkthroughStep(
        prompt: flavor == 0
            ? 'The $remainder left over cannot fill a box. '
                  'How many FULL boxes?'
            : 'The $remainder left over ${remainder == 1 ? 'needs' : 'need'} '
                  'a van too. How many vans?',
        answer: '${flavor == 0 ? quotient : quotient + 1}',
        distractors: stepDistractors([
          if (flavor == 0) quotient + 1 else quotient,
          remainder,
          if (flavor == 0) quotient - 1 else quotient + remainder,
        ], answer: flavor == 0 ? quotient : quotient + 1),
        diagram: board(
          [
            divided,
            WorkLine('$groups = ?', mark: DiagramMark.asking),
          ],
          [ask],
        ),
      ),
  ];
}

// ─────────────────────────────────────────────────────────────────────────
// fraction_word_problems (G5) — fraction +/− framed as a story
// ─────────────────────────────────────────────────────────────────────────

GeneratedQuestion fractionWordProblems(Random rand) {
  // Generate "a/d + b/d = (a+b)/d" or "a/d − b/d = (a−b)/d" with the same
  // denominator so kids only have to deal with the named arithmetic.
  final d = [2, 3, 4, 5, 6, 8][rand.nextInt(6)];
  final isAdd = rand.nextBool();
  late int a;
  late int b;
  late int resultNum;
  if (isAdd) {
    a = rand.nextInt(d - 1) + 1; // 1..d-1
    b = rand.nextInt(d - 1) + 1;
    resultNum = a + b;
  } else {
    a = rand.nextInt(d - 1) + 2; // 2..d-1 (force ≥ 2 so b can be ≥ 1)
    if (a == 1) a = 2;
    b = rand.nextInt(a - 1) + 1; // 1..a-1
    resultNum = a - b;
  }
  final name = pickRandom(wordProblemNames, rand);
  late String prompt;
  late String correct;
  late int misNum;
  if (isAdd) {
    prompt =
        '$name eats $a/$d of a pizza. Then $name eats $b/$d more. '
        'How much pizza did $name eat in all?';
    correct = '$resultNum/$d';
    misNum = a + b + d; // "added the denominators too"
  } else {
    prompt =
        '$name has $a/$d of a pizza. $name eats $b/$d of the pizza. '
        'How much pizza is left?';
    correct = '$resultNum/$d';
    misNum = a - b - 1; // off-by-one in subtraction
    if (misNum < 0) misNum = 0;
  }
  // 4 distinct distractor strings around the correct fraction shape.
  final pool = <String>{
    '${a + b}/${2 * d}', // added both numerator and denominator
    '$a/$d', // gave the first quantity
    '$b/$d', // gave the second
    '${resultNum + 1}/$d', // off-by-one
    if (resultNum >= 1) '${resultNum - 1}/$d',
    '$misNum/$d',
  }..remove(correct);
  final list = pool.toList()..shuffle(rand);

  // Walk-through: choose the operation, then write the top and the bottom
  // of the answer into its two boxes. The story stays on the board.
  final op = isAdd ? '+' : '−';
  final sum = WorkLine('$a/$d $op $b/$d', mark: DiagramMark.worked);
  final steps = [
    WalkthroughStep(
      prompt: 'What do you do with $a/$d and $b/$d?',
      answer: '$a/$d $op $b/$d',
      distractors: [
        '$a/$d ${isAdd ? '−' : '+'} $b/$d',
        // 3/6 − 2/6 and 3/6 × 2/6 are both 1/6: where the product equals
        // the answer, offer the take-away turned around instead.
        if (!isAdd && d * (a - b) == a * b)
          '$b/$d − $a/$d'
        else
          '$a/$d × $b/$d',
      ],
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: WorkBoardSpec(
        story: prompt,
        storyHighlights: [
          if (isAdd)
            'Then $name eats $b/$d more'
          else
            'How much pizza is left?',
        ],
      ),
    ),
    WalkthroughStep(
      prompt:
          'The bottoms match. ${isAdd ? 'Add' : 'Subtract'} the tops. '
          'What goes on top?',
      answer: '$resultNum',
      entry: StepEntry.inPlace,
      slot: FractionSlot.numerator,
      diagram: WorkBoardSpec(
        story: prompt,
        lines: [
          sum,
          WorkLine('top: $a $op $b = ?', mark: DiagramMark.asking),
        ],
      ),
    ),
    WalkthroughStep(
      prompt: 'Same size pieces. What goes on the bottom?',
      answer: '$d',
      entry: StepEntry.inPlace,
      slot: FractionSlot.denominator,
      diagram: WorkBoardSpec(
        story: prompt,
        lines: [
          sum,
          WorkLine('= $resultNum/?', mark: DiagramMark.asking),
        ],
      ),
    ),
  ];
  return GeneratedQuestion(
    conceptId: 'fraction_word_problems',
    prompt: prompt,
    correctAnswer: correct,
    distractors: list.take(3).toList(),
    explanation: [
      'Same bottoms — ${isAdd ? "add" : "subtract"} the tops.',
      if (isAdd)
        '$a/$d + $b/$d = ${a + b}/$d'
      else
        '$a/$d − $b/$d = ${a - b}/$d',
    ],
    // The answer is a fraction; the integer default graded equivalent
    // typed forms wrong.
    answerFormat: AnswerFormat.fraction,
    steps: steps,
  );
}

// ─────────────────────────────────────────────────────────────────────────
// multistep_ratio_word (G7) — unit-rate or scaling word problem
// ─────────────────────────────────────────────────────────────────────────

GeneratedQuestion multistepRatioWord(Random rand) {
  final name = pickRandom(wordProblemNames, rand);
  final kind = rand.nextInt(2);
  if (kind == 0) {
    // Two legs of travel: d = r1·t1 + r2·t2. Two multiplications plus an
    // addition — a single rate × time was not the multi-STEP problem the
    // concept is named for.
    const unit = 'kilometers';
    final rate1 = (rand.nextInt(5) + 6) * 10; // 60..100, step 10
    final time1 = rand.nextInt(3) + 2; // 2..4 hours
    final drawn2 = (rand.nextInt(5) + 4) * 10; // 40..80, step 10
    // Two different speeds, or the two parts are one drive of t1 + t2 hours.
    final rate2 = drawn2 == rate1 ? drawn2 - 20 : drawn2;
    final time2 = rand.nextInt(3) + 1; // 1..3 hours
    final leg1 = rate1 * time1;
    final leg2 = rate2 * time2;
    final correct = leg1 + leg2;
    final hours2 = time2 == 1 ? 'hour' : 'hours';
    final story =
        '$name drives at $rate1 $unit per hour for $time1 hours, then at '
        '$rate2 $unit per hour for $time2 more $hours2. '
        'How many $unit does $name drive in total?';
    final first = '$rate1 $unit per hour for $time1 hours';
    final done1 = WorkLine(
      '$rate1 × $time1 = $leg1',
      mark: DiagramMark.worked,
    );
    // Walk-through: how far in each part (choosing how, once), then both
    // parts together.
    final steps = [
      WalkthroughStep(
        prompt: 'First part. How do you find how far $name goes?',
        answer: '$rate1 × $time1',
        distractors: ['$rate1 + $time1', '$rate1 ÷ $time1'],
        entry: StepEntry.choices,
        answerFormat: AnswerFormat.string,
        diagram: WorkBoardSpec(story: story, storyHighlights: [first]),
      ),
      WalkthroughStep(
        prompt: 'How many $unit is the first part?',
        answer: '$leg1',
        distractors: stepDistractors([
          rate1 + time1,
          leg1 + rate1,
          leg1 - rate1,
        ], answer: leg1),
        diagram: WorkBoardSpec(
          story: story,
          storyHighlights: [first],
          lines: [
            WorkLine('$rate1 × $time1 = ?', mark: DiagramMark.asking),
          ],
        ),
      ),
      WalkthroughStep(
        prompt: 'Now the second part. How many $unit is it?',
        answer: '$leg2',
        distractors: stepDistractors([
          rate2 + time2,
          leg2 + rate2,
          rate1 * time2,
        ], answer: leg2),
        diagram: WorkBoardSpec(
          story: story,
          storyHighlights: ['$rate2 $unit per hour for $time2 more $hours2'],
          lines: [
            done1,
            WorkLine('$rate2 × $time2 = ?', mark: DiagramMark.asking),
          ],
        ),
      ),
      WalkthroughStep(
        prompt: 'How many $unit does $name drive in total?',
        answer: '$correct',
        distractors: stepDistractors([
          leg1,
          correct + 10,
          correct - 10,
        ], answer: correct),
        diagram: WorkBoardSpec(
          story: story,
          // Both parts on one line: a third line would shrink the board
          // under the keypad.
          lines: [
            WorkLine(
              '$rate1 × $time1 = $leg1 and $rate2 × $time2 = $leg2',
              mark: DiagramMark.worked,
            ),
            WorkLine('$leg1 + $leg2 = ?', mark: DiagramMark.asking),
          ],
        ),
      ),
    ];
    return GeneratedQuestion(
      conceptId: 'multistep_ratio_word',
      prompt: story,
      steps: steps,
      correctAnswer: '$correct',
      distractors: integerDistractorsWith(
        correct,
        rand,
        misconception: leg1, // stopped after the first leg
      ),
      explanation: [
        'First leg: $rate1 × $time1 = $leg1 $unit.',
        'Second leg: $rate2 × $time2 = $leg2 $unit.',
        '$leg1 + $leg2 = $correct $unit.',
      ],
    );
  } else {
    // unit-pricing scaling: "n items cost p coins, how much for m items?"
    final small = rand.nextInt(4) + 2; // 2..5
    final pricePerSmall = rand.nextInt(4) + 1; // 1..4 coins
    final smallCost = small * pricePerSmall;
    final scale = rand.nextInt(4) + 2; // 2..5 multiplier
    final big = small * scale;
    final correct = pricePerSmall * big;
    final coinWord = pricePerSmall == 1 ? 'coin' : 'coins';
    final story =
        '$small apples cost $smallCost coins. '
        'At the same price each, how many coins do $big apples cost?';
    final known = '$small apples cost $smallCost coins';
    // Walk-through: the price of one apple first, then as many as asked.
    final steps = [
      WalkthroughStep(
        prompt: 'Which one finds the price of 1 apple?',
        answer: '$smallCost ÷ $small',
        distractors: [
          '$smallCost × $small',
          // 4 − 2 is 2, the same as 4 ÷ 2: a wrong choice must not land
          // on the right number.
          if (smallCost - small == pricePerSmall)
            '$smallCost + $small'
          else
            '$smallCost − $small',
        ],
        entry: StepEntry.choices,
        answerFormat: AnswerFormat.string,
        diagram: WorkBoardSpec(story: story, storyHighlights: [known]),
      ),
      WalkthroughStep(
        prompt: 'How many coins does 1 apple cost?',
        answer: '$pricePerSmall',
        distractors: stepDistractors([
          if (smallCost > small) smallCost - small,
          small,
          pricePerSmall + 1,
        ], answer: pricePerSmall),
        practices: 'div_facts_within_100',
        diagram: WorkBoardSpec(
          story: story,
          storyHighlights: [known],
          lines: [
            WorkLine('$smallCost ÷ $small = ?', mark: DiagramMark.asking),
          ],
        ),
      ),
      WalkthroughStep(
        // Short: the price of one is on the board, and a third line of
        // prompt is one too many above the keypad.
        prompt: 'How many coins do $big apples cost?',
        answer: '$correct',
        distractors: stepDistractors([
          smallCost + scale,
          big + pricePerSmall,
          smallCost + big,
        ], answer: correct),
        diagram: WorkBoardSpec(
          story: story,
          storyHighlights: ['$big apples'],
          lines: [
            WorkLine(
              '$smallCost ÷ $small = $pricePerSmall',
              mark: DiagramMark.worked,
            ),
            WorkLine('$big × $pricePerSmall = ?', mark: DiagramMark.asking),
          ],
        ),
      ),
    ];
    return GeneratedQuestion(
      conceptId: 'multistep_ratio_word',
      prompt: story,
      steps: steps,
      correctAnswer: '$correct',
      distractors: integerDistractorsWith(
        correct,
        rand,
        misconception: smallCost + scale,
      ),
      explanation: [
        'Price per apple: $smallCost ÷ $small = $pricePerSmall $coinWord.',
        '$big apples cost $big × $pricePerSmall = $correct coins.',
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────
// rationals_four_op_word (G7) — temperature/elevation word problem
// ─────────────────────────────────────────────────────────────────────────

GeneratedQuestion rationalsFourOpWord(Random rand) {
  final kind = rand.nextInt(2);
  if (kind == 0) {
    // Temperature change.
    final startTemp = rand.nextInt(31) - 10; // -10..20
    final delta = rand.nextInt(20) - 10; // -10..9
    final actualDelta = delta == 0 ? 5 : delta;
    final correct = startTemp + actualDelta;
    final action = actualDelta >= 0
        ? 'rises by $actualDelta'
        : 'falls by ${-actualDelta}';
    final degrees = actualDelta.abs() == 1 ? 'degree' : 'degrees';
    final story =
        'The temperature is ${_signed(startTemp)}°C in the morning. '
        'By noon it $action $degrees. What is the temperature at noon, in °C?';
    return GeneratedQuestion(
      conceptId: 'rationals_four_op_word',
      prompt: story,
      steps: _signedChangeSteps(
        story: story,
        lit: '$action $degrees',
        start: startTemp,
        delta: actualDelta,
        unit: 'degrees',
        question: 'What is the temperature?',
      ),
      correctAnswer: _signed(correct),
      distractors: _typesetAll(
        integerDistractorsWith(
          correct,
          rand,
          // Misconception: subtracted instead of added.
          misconception: startTemp - actualDelta,
        ),
      ),
      explanation: [_tempLine(startTemp, actualDelta, correct)],
    );
  } else {
    // Elevation.
    final startElev = rand.nextInt(20) - 5; // -5..14
    final descent = rand.nextInt(15) + 5; // 5..19
    final correct = startElev - descent;
    final story =
        'A submarine is at ${_signed(startElev)} m. '
        'It dives $descent m. What is its new depth, in meters?';
    return GeneratedQuestion(
      conceptId: 'rationals_four_op_word',
      prompt: story,
      steps: _signedChangeSteps(
        story: story,
        lit: 'dives $descent m',
        start: startElev,
        delta: -descent,
        unit: 'meters',
        question: 'Where is the submarine?',
      ),
      correctAnswer: _signed(correct),
      distractors: _typesetAll(
        integerDistractorsWith(
          correct,
          rand,
          misconception: startElev + descent, // added instead of subtracted
        ),
      ),
      explanation: ['${_signed(startElev)} − $descent = ${_signed(correct)}.'],
    );
  }
}

/// Walk-through for "start, then up or down by some amount": choose the
/// operation, then move along the number line. A move across zero goes to
/// zero first and then spends the rest; one that stays below zero counts
/// how far below it ends.
List<WalkthroughStep> _signedChangeSteps({
  required String story,
  required String lit,
  required int start,
  required int delta,
  required String unit,
  required String question,
}) {
  final end = start + delta;
  final size = delta.abs();
  final up = delta > 0;
  final way = up ? 'up' : 'down';
  final sum = '${_signed(start)} ${up ? '+' : '−'} $size';
  WorkBoardSpec board(List<WorkLine> lines) =>
      WorkBoardSpec(story: story, lines: lines);
  final asked = WorkLine('$sum = ?', mark: DiagramMark.asking);
  final choose = WalkthroughStep(
    prompt: 'It starts at ${_signed(start)}. Which one fits the story?',
    answer: sum,
    distractors: [
      '${_signed(start)} ${up ? '−' : '+'} $size',
      // 2 + 2 = 2 × 2 and −2 − 2 = −2 × 2: there, divide instead.
      if (start * size == end)
        '${_signed(start)} ÷ $size'
      else
        '${_signed(start)} × $size',
    ],
    entry: StepEntry.choices,
    answerFormat: AnswerFormat.string,
    diagram: WorkBoardSpec(story: story, storyHighlights: [lit]),
  );
  WalkthroughStep last(String prompt, List<WorkLine> done) => WalkthroughStep(
    prompt: prompt,
    answer: _signed(end),
    distractors: _typesetAll(
      stepDistractors([
        // The sign slip only where a sign is in play.
        if (start < 0 || end < 0) -end,
        start - delta,
        end + 1,
        end - 1,
      ], answer: end),
    ),
    diagram: board([...done, asked]),
  );

  if (start * end < 0) {
    final toZero = start.abs();
    final rest = end.abs();
    final side = end < 0 ? 'below' : 'above';
    final first = WorkLine(
      '${_signed(start)} to 0 is $toZero $way',
      mark: DiagramMark.worked,
    );
    return [
      choose,
      WalkthroughStep(
        prompt: 'How many $unit $way is it from ${_signed(start)} to 0?',
        answer: '$toZero',
        distractors: stepDistractors([size, toZero + 1], answer: toZero),
        diagram: board([
          WorkLine('${_signed(start)} to 0 is ?', mark: DiagramMark.asking),
        ]),
      ),
      WalkthroughStep(
        prompt: '$size $way in all, $toZero done. How many more to go?',
        answer: '$rest',
        distractors: stepDistractors([size + toZero, size], answer: rest),
        diagram: board([
          first,
          WorkLine('$size − $toZero = ?', mark: DiagramMark.asking),
        ]),
      ),
      last('Go $rest more $way, $side 0. $question', [
        // One line: a third would shrink the board under the keypad.
        WorkLine(
          '$toZero $way to 0, then $rest more',
          mark: DiagramMark.worked,
        ),
      ]),
    ];
  }

  if (start < 0 && end < 0) {
    final from = -start;
    final below = -end;
    return [
      choose,
      WalkthroughStep(
        prompt:
            '$from below 0, then $size ${up ? 'up' : 'more down'}. '
            'How far below 0 now?',
        answer: '$below',
        distractors: stepDistractors([
          (from - size).abs(),
          from + size,
          size,
        ], answer: below),
        diagram: board([asked]),
      ),
      last('$below below 0. $question', [
        WorkLine('$below below 0', mark: DiagramMark.worked),
      ]),
    ];
  }

  return [
    choose,
    last('Start at ${_signed(start)} and go $way $size. $question', const []),
  ];
}

String _signed(int n) => n < 0 ? '−${-n}' : '$n';

/// [numbers] with the true minus sign, as [_signed] writes it.
List<String> _typesetAll(List<String> numbers) => [
  for (final n in numbers) n.replaceAll('-', '−'),
];

String _tempLine(int start, int delta, int result) =>
    '${_signed(start)} + ${_signed(delta)} = ${_signed(result)}.';

// ─────────────────────────────────────────────────────────────────────────
// word_problem_two_step_eq (G7) — story → solve px + q = r
// ─────────────────────────────────────────────────────────────────────────

GeneratedQuestion wordProblemTwoStepEq(Random rand) {
  final name = pickRandom(wordProblemNames, rand);
  // Build a clean px + q = r with integer x ∈ [2, 9].
  final x = rand.nextInt(8) + 2; // 2..9
  final p = rand.nextInt(4) + 2; // 2..5 (price per item)
  final q = rand.nextInt(8) + 2; // 2..9 (fixed fee)
  final r = p * x + q;
  final story =
      '$name buys some apples at $p coins each, plus '
      'a delivery fee of $q coins. '
      'The total cost is $r coins. How many apples did $name buy?';
  // Walk-through: write the equation, undo the fee, then undo the price.
  final equation = WorkLine('${p}x + $q = $r', mark: DiagramMark.worked);
  final steps = [
    WalkthroughStep(
      prompt: 'x is the number of apples. Which equation fits the story?',
      answer: '${p}x + $q = $r',
      distractors: [
        '${p}x − $q = $r',
        '${p + q}x = $r',
        // With 2 coins each and 2 apples this one is true as well.
        if (p != 2 || x != 2) 'x + ${p + q} = $r',
      ],
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: WorkBoardSpec(
        story: story,
        storyHighlights: [
          '$p coins each',
          'delivery fee of $q coins',
          'total cost is $r coins',
        ],
      ),
    ),
    WalkthroughStep(
      prompt: 'Without the fee, how many coins paid for apples?',
      answer: '${r - q}',
      distractors: stepDistractors([r + q, r - p, r], answer: r - q),
      practices: 'sub_within_100',
      diagram: WorkBoardSpec(
        story: story,
        storyHighlights: ['delivery fee of $q coins'],
        lines: [
          equation,
          WorkLine('$r − $q = ?', mark: DiagramMark.asking),
        ],
      ),
    ),
    WalkthroughStep(
      prompt: 'Each apple costs $p coins. How many apples did $name buy?',
      answer: '$x',
      distractors: stepDistractors([r ~/ p, r - q - p, x + 1], answer: x),
      practices: 'div_facts_within_100',
      diagram: WorkBoardSpec(
        story: story,
        storyHighlights: ['$p coins each'],
        lines: [
          // One worked line: a third line would shrink the board under
          // the keypad.
          WorkLine(
            '${p}x + $q = $r, so ${p}x = ${r - q}',
            mark: DiagramMark.worked,
          ),
          WorkLine('x = ${r - q} ÷ $p = ?', mark: DiagramMark.asking),
        ],
      ),
    ),
  ];
  return GeneratedQuestion(
    conceptId: 'word_problem_two_step_eq',
    prompt: story,
    steps: steps,
    correctAnswer: '$x',
    distractors: integerDistractorsWith(
      x,
      rand,
      // Misconception: divided total without subtracting fee.
      misconception: r ~/ p,
    ),
    explanation: [
      'Let x = number of apples. Then ${p}x + $q = $r.',
      '${p}x = ${r - q}',
      'x = ${r - q} ÷ $p = $x.',
    ],
  );
}

// ─────────────────────────────────────────────────────────────────────────
// system_word_problem (G8) — sum & difference of two unknowns
// ─────────────────────────────────────────────────────────────────────────

GeneratedQuestion systemWordProblem(Random rand) {
  // Two unknowns a > b > 0 with answer-form "the larger number is $a".
  // Sum s = a + b, difference d = a − b. Generate distinct positive a, b.
  late int a;
  late int b;
  do {
    a = rand.nextInt(28) + 12; // 12..39
    b = rand.nextInt(a - 2) + 2; // 2..(a-1)
  } while (a == b || a + b > 50);
  final sum = a + b;
  final diff = a - b;
  // Pick which one we ask for.
  final askLarger = rand.nextBool();
  final correct = askLarger ? a : b;
  final which = askLarger ? 'larger' : 'smaller';
  final story =
      'Two numbers add to $sum. Their difference is $diff. '
      'What is the $which number?';
  // Walk-through: make the two numbers equal (both like the one asked
  // for), then halve.
  final joined = askLarger ? sum + diff : sum - diff;
  final op = askLarger ? '+' : '−';
  final start = WorkLine(
    askLarger
        ? 'larger + (larger − $diff) = $sum'
        : 'smaller + (smaller + $diff) = $sum',
  );
  final steps = [
    WalkthroughStep(
      prompt: askLarger
          ? 'Add $diff to the smaller one. What do the two add to now?'
          : 'Cut the extra $diff off. What do the two add to now?',
      answer: '$joined',
      distractors: stepDistractors([
        if (askLarger) sum - diff else sum + diff,
        sum,
        joined + 1,
      ], answer: joined),
      practices: askLarger ? 'add_within_100' : 'sub_within_100',
      diagram: WorkBoardSpec(
        story: story,
        storyHighlights: ['difference is $diff'],
        lines: [
          start,
          WorkLine('$sum $op $diff = ?', mark: DiagramMark.asking),
        ],
      ),
    ),
    WalkthroughStep(
      prompt: 'Two equal numbers make $joined. What is the $which number?',
      answer: '$correct',
      distractors: stepDistractors([
        if (askLarger) b else a,
        joined,
        correct + 1,
      ], answer: correct),
      diagram: WorkBoardSpec(
        story: story,
        lines: [
          WorkLine('$which + $which = $joined', mark: DiagramMark.worked),
          WorkLine('$which = ?', mark: DiagramMark.asking),
        ],
      ),
    ),
  ];
  return GeneratedQuestion(
    conceptId: 'system_word_problem',
    prompt: story,
    steps: steps,
    correctAnswer: '$correct',
    distractors: integerDistractorsWith(
      correct,
      rand,
      // Misconception: gave the other number.
      misconception: askLarger ? b : a,
    ),
    explanation: [
      'larger = (sum + diff) / 2 = ($sum + $diff) / 2 = $a.',
      'smaller = (sum − diff) / 2 = ($sum − $diff) / 2 = $b.',
    ],
  );
}
