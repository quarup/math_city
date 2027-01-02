import 'dart:math';

import 'package:math_city/domain/questions/distractors.dart';
import 'package:math_city/domain/questions/generated_question.dart';
import 'package:math_city/domain/questions/word_problems/word_problem_framework.dart';

/// Additional dataset/optional word-problem generators that template
/// cleanly: length, money, liquid-volume, multi-step mult/div, area-
/// perimeter, multi-step unit conversion, and the two judgment-item
/// stats concepts (`statistical_question`, `sampling_representativeness`).

// ─────────────────────────────────────────────────────────────────────────
// length_word_problems (G2)
// ─────────────────────────────────────────────────────────────────────────

const _lengthItems = [
  ('rope', 'cm'),
  ('ribbon', 'cm'),
  ('string', 'cm'),
  ('plank', 'cm'),
  ('hose', 'm'),
];

/// First step of a one-operation story: choose what to do with its two
/// numbers, with the sentence that says so lit up.
WalkthroughStep _chooseOperationStep({
  required String prompt,
  required String story,
  required String highlight,
  required int a,
  required int b,
  required bool isAdd,
}) => WalkthroughStep(
  prompt: prompt,
  answer: isAdd ? '$a + $b' : '$a − $b',
  distractors: [
    if (isAdd) '$a − $b' else '$a + $b',
    // Equal numbers would repeat one of the texts above.
    if (a != b) '$b − $a',
  ],
  entry: StepEntry.choices,
  answerFormat: AnswerFormat.string,
  diagram: WorkBoardSpec(story: story, storyHighlights: [highlight]),
);

/// "Maria has a rope that is 25 cm long. She buys 15 cm more. How long
/// is the rope now?" → 40. Single-step length word problem, balanced
/// 50/50 between + and −.
GeneratedQuestion lengthWordProblems(Random rand) {
  final item = _lengthItems[rand.nextInt(_lengthItems.length)];
  final isAdd = rand.nextBool();
  final name = pickRandom(wordProblemNames, rand);
  // Spell the unit out in prose — 'in 31 cm?' read awkwardly.
  final unit = switch (item.$2) {
    'cm' => 'centimeters',
    'm' => 'meters',
    _ => item.$2,
  };
  late int a;
  late int b;
  late int correct;
  late String prompt;
  if (isAdd) {
    a = rand.nextInt(60) + 10; // 10..69
    b = rand.nextInt(30) + 5; // 5..34
    correct = a + b;
    prompt =
        '$name has a ${item.$1} that is $a $unit long. '
        '$name attaches $b $unit more. '
        'How long is the ${item.$1} now, in $unit?';
  } else {
    a = rand.nextInt(60) + 30; // 30..89
    b = rand.nextInt(a - 5) + 3; // 3..(a-3)
    if (b > 30) b = 30;
    correct = a - b;
    prompt =
        '$name has a ${item.$1} that is $a $unit long. '
        '$name cuts off $b $unit. '
        'How long is the ${item.$1} now, in $unit?';
  }
  final change = isAdd ? 'attaches $b $unit more' : 'cuts off $b $unit';
  final steps = [
    _chooseOperationStep(
      prompt: 'Which one tells how long the ${item.$1} is now?',
      story: prompt,
      highlight: change,
      a: a,
      b: b,
      isAdd: isAdd,
    ),
    WalkthroughStep(
      prompt: isAdd
          ? '$b $unit longer. How long is the ${item.$1} now?'
          : '$b $unit shorter. How long is the ${item.$1} now?',
      answer: '$correct',
      distractors: stepDistractors([
        if (isAdd) (a - b).abs() else a + b,
        correct + 10,
        if (correct > 10) correct - 10,
      ], answer: correct),
      diagram: WorkBoardSpec(
        story: prompt,
        lines: [
          WorkLine(
            '$a ${isAdd ? "+" : "−"} $b = ?',
            mark: DiagramMark.asking,
          ),
        ],
      ),
      practices: !isAdd
          ? 'sub_within_100'
          : (correct <= 100 ? 'add_within_100' : null),
    ),
  ];
  return GeneratedQuestion(
    conceptId: 'length_word_problems',
    prompt: prompt,
    correctAnswer: '$correct',
    distractors: integerDistractorsWith(
      correct,
      rand,
      misconception: isAdd ? (a - b).abs() : a + b,
    ),
    steps: steps,
    explanation: [
      '$a ${isAdd ? "+" : "−"} $b = $correct $unit.',
    ],
  );
}

// ─────────────────────────────────────────────────────────────────────────
// liquid_volume_mass (G3)
// ─────────────────────────────────────────────────────────────────────────

/// "A pitcher holds 1500 mL of juice. Maria pours out 400 mL. How much
/// is left?" — single-step subtraction word problem with liquid volume
/// or mass. CCSS 3.MD.A.2.
GeneratedQuestion liquidVolumeMass(Random rand) {
  const scenarios = [
    ('pitcher', 'pours out', 'mL', 'of juice'),
    ('bottle', 'drinks', 'mL', 'of water'),
    ('tank', 'drains', 'L', 'of water'),
    ('bag', 'spills', 'g', 'of flour'),
    ('jar', 'removes', 'g', 'of sugar'),
  ];
  final s = scenarios[rand.nextInt(scenarios.length)];
  final name = pickRandom(wordProblemNames, rand);
  final start = rand.nextInt(900) + 100; // 100..999
  final removed = rand.nextInt(start - 50) + 25; // 25..(start-25)
  final correct = start - removed;
  final story =
      'A ${s.$1} has $start ${s.$3} ${s.$4}. $name ${s.$2} $removed ${s.$3}. '
      'How much is left, in ${s.$3}?';
  final taken = '$name ${s.$2} $removed ${s.$3}';
  // Walk-through: choose the subtraction, then take the amount away one
  // place at a time.
  final parts = [
    removed ~/ 100 * 100,
    removed % 100 ~/ 10 * 10,
    removed % 10,
  ].where((p) => p > 0).toList();
  final steps = [
    _chooseOperationStep(
      prompt: 'Which one tells how much is left?',
      story: story,
      highlight: taken,
      a: start,
      b: removed,
      isAdd: false,
    ),
  ];
  final done = <WorkLine>[];
  var left = start;
  for (final (i, part) in parts.indexed) {
    final after = left - part;
    steps.add(
      WalkthroughStep(
        prompt: parts.length == 1
            ? 'Take the $part ${s.$3} away. How much is left?'
            : i == 0
            ? 'Take $removed away in parts. First the $part: what is left?'
            : 'Now take away $part more. How much is left?',
        answer: '$after',
        distractors: stepDistractors([
          left + part,
          after + 10,
          if (after >= 10) after - 10,
        ], answer: after),
        diagram: WorkBoardSpec(
          // With two lines worked the board holds every number, and the
          // story would only squeeze the working small.
          story: done.length < 2 ? story : null,
          storyHighlights: [if (done.length < 2) '$removed ${s.$3}'],
          lines: [
            ...done,
            WorkLine('$left − $part = ?', mark: DiagramMark.asking),
          ],
        ),
        practices: 'sub_within_1000',
      ),
    );
    done.add(WorkLine('$left − $part = $after', mark: DiagramMark.worked));
    left = after;
  }
  return GeneratedQuestion(
    conceptId: 'liquid_volume_mass',
    prompt: story,
    correctAnswer: '$correct',
    distractors: integerDistractorsWith(
      correct,
      rand,
      misconception: start + removed,
    ),
    steps: steps,
    explanation: ['$start − $removed = $correct ${s.$3}.'],
  );
}

// ─────────────────────────────────────────────────────────────────────────
// mult_div_word_2step (G4)
// ─────────────────────────────────────────────────────────────────────────

/// The choose-then-work steps of a two-part story: which operation a lit
/// piece of it asks for.
WalkthroughStep _chooseSumStep({
  required String prompt,
  required String story,
  required String highlight,
  required String answer,
  required List<String> slips,
  List<WorkLine> done = const [],
}) => WalkthroughStep(
  prompt: prompt,
  answer: answer,
  distractors: slips,
  entry: StepEntry.choices,
  answerFormat: AnswerFormat.string,
  diagram: WorkBoardSpec(
    story: story,
    storyHighlights: [highlight],
    lines: done,
  ),
);

/// One sum of a two-part story, written under what is already worked out.
WalkthroughStep _storySumStep({
  required String prompt,
  required String story,
  required String sum,
  required int result,
  required List<int> slips,
  List<WorkLine> done = const [],
  String? practices,
}) => WalkthroughStep(
  prompt: prompt,
  answer: '$result',
  distractors: stepDistractors(slips, answer: result),
  diagram: WorkBoardSpec(
    story: story,
    lines: [
      ...done,
      WorkLine('$sum = ?', mark: DiagramMark.asking),
    ],
  ),
  practices: practices,
);

/// Two-step word problem. Flavor 0: mult-then-sub (a × b − c) using
/// a multiplication context from [multContextsV1] to set up the
/// product, then a subtraction context from [addSubContextsV1] to
/// take away c. Flavor 1: add-then-divide ((a + b) ÷ c). CCSS 4.OA.A.3.
GeneratedQuestion multDivWord2step(Random rand) {
  final name = pickRandom(wordProblemNames, rand);
  final flavor = rand.nextInt(2);
  if (flavor == 0) {
    // a × b − c, framed via a mult context + a sub context.
    final a = rand.nextInt(7) + 3; // 3..9
    final b = rand.nextInt(8) + 4; // 4..11
    final c = rand.nextInt(a * b - 5) + 3; // 3..(a*b-3)
    final correct = a * b - c;

    // Pick a mult context first; the sub context must use the same
    // item pool (subset of edibles if the mult context demands it).
    final multCtx = pickRandom(multContextsV1, rand);
    final subCtxPool = addSubContextsV1
        .where((c) => c.op == WordProblemOp.sub)
        .where(
          (c) =>
              !multCtx.requiresEdibleItems ||
              c.requiresEdibleItems
              // sub `eats` requires edibles; only block when the mult
              // context is bakes (edibles) and the sub context would
              // otherwise pick a non-edible verb.
              ||
              !c.requiresEdibleItems,
        )
        .toList();
    final subCtx = pickRandom(subCtxPool, rand);
    final items = (multCtx.requiresEdibleItems || subCtx.requiresEdibleItems)
        ? pickRandom(edibleWordProblemItems, rand)
        : pickRandom(wordProblemItems, rand);

    final setup = composeMultActionSentence(
      name: name,
      items: items,
      a: a,
      b: b,
      context: multCtx,
    );
    final subAction = subCtx.action
        .replaceAll('{Name}', name)
        .replaceAll('{b}', '$c')
        .replaceAll('{items}', items);
    final prompt =
        '$setup Then $subAction '
        'How many $items does $name have left?';
    final product = a * b;
    final firstDone = [
      WorkLine('$a × $b = $product', mark: DiagramMark.worked),
    ];
    final steps = [
      _chooseSumStep(
        prompt: 'Which one counts the $items in the orange part?',
        story: prompt,
        highlight: setup,
        answer: '$a × $b',
        slips: ['$a + $b', '$a ÷ $b'],
      ),
      _storySumStep(
        prompt: '$b groups of $a. How many $items is that?',
        story: prompt,
        sum: '$a × $b',
        result: product,
        slips: [a + b, product + a, product - a],
        practices: b <= 10 ? 'mult_facts_within_100' : null,
      ),
      _chooseSumStep(
        prompt: 'Now the next part. What do you do with $product and $c?',
        story: prompt,
        highlight: subAction,
        answer: '$product − $c',
        slips: ['$product + $c', '$product × $c'],
        done: firstDone,
      ),
      _storySumStep(
        prompt: '$c fewer. How many $items are left?',
        story: prompt,
        sum: '$product − $c',
        result: correct,
        slips: [product + c, correct + 10, correct - 1],
        done: firstDone,
        practices: 'sub_within_100',
      ),
    ];

    return GeneratedQuestion(
      conceptId: 'mult_div_word_2step',
      prompt: prompt,
      correctAnswer: '$correct',
      distractors: integerDistractorsWith(
        correct,
        rand,
        misconception: a * b + c, // wrong sign on the second step
      ),
      steps: steps,
      explanation: [
        '$a × $b = ${a * b}',
        '${a * b} − $c = $correct',
      ],
    );
  } else {
    // (a + b) ÷ c — re-rolls until exactly divisible.
    late int a;
    late int b;
    late int c;
    do {
      a = rand.nextInt(40) + 10; // 10..49
      b = rand.nextInt(40) + 10;
      c = rand.nextInt(5) + 2; // 2..6
    } while ((a + b) % c != 0);
    final correct = (a + b) ~/ c;
    final total = a + b;
    final picked = '$name picks $a apples on Monday and $b apples on Tuesday';
    final shared = 'puts them equally into $c baskets';
    final story = '$picked. $name $shared. How many apples per basket?';
    final firstDone = [
      WorkLine('$a + $b = $total', mark: DiagramMark.worked),
    ];
    final steps = [
      _chooseSumStep(
        prompt: 'How do you find the apples from both days?',
        story: story,
        highlight: picked,
        answer: '$a + $b',
        slips: ['$a − $b', '$a × $b'],
      ),
      _storySumStep(
        prompt: "Monday's and Tuesday's apples together. How many?",
        story: story,
        sum: '$a + $b',
        result: total,
        slips: [total + 10, total - 10, (a - b).abs()],
        practices: total <= 100 ? 'add_within_100' : null,
      ),
      _chooseSumStep(
        prompt: 'Now share them. What do you do with $total and $c?',
        story: story,
        highlight: shared,
        answer: '$total ÷ $c',
        slips: ['$total − $c', '$total × $c'],
        done: firstDone,
      ),
      _storySumStep(
        prompt: 'Each of the $c baskets gets the same. How many in each?',
        story: story,
        sum: '$total ÷ $c',
        result: correct,
        slips: [total - c, correct + 1, correct - 1],
        done: firstDone,
        practices: correct <= 10 ? 'div_facts_within_100' : null,
      ),
    ];
    return GeneratedQuestion(
      conceptId: 'mult_div_word_2step',
      prompt: story,
      correctAnswer: '$correct',
      distractors: integerDistractorsWith(
        correct,
        rand,
        misconception: (a + b) - c,
      ),
      steps: steps,
      explanation: [
        '$a + $b = ${a + b}',
        '${a + b} ÷ $c = $correct',
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────
// area_perimeter_word (G4)
// ─────────────────────────────────────────────────────────────────────────

/// "A garden is 7 m long and 5 m wide. What is the area?" → 35. Or
/// "...What is the perimeter?" → 24. Square/rectangular gardens with
/// integer sides.
GeneratedQuestion areaPerimeterWord(Random rand) {
  final length = rand.nextInt(11) + 4; // 4..14
  final width = rand.nextInt(11) + 4;
  final askArea = rand.nextBool();
  final correct = askArea ? length * width : 2 * (length + width);
  final ask = askArea ? 'area, in square meters' : 'perimeter, in meters';
  final story =
      'A garden is $length m long and $width m wide. '
      'What is its $ask?';
  const inside = 'the space inside it';
  const around = 'the distance all the way around it';
  final measure = askArea ? 'area' : 'perimeter';
  final meaning = WalkthroughStep(
    prompt: 'What does the $measure of the garden tell you?',
    answer: askArea ? inside : around,
    distractors: [if (askArea) around else inside, 'how long one side is'],
    entry: StepEntry.choices,
    answerFormat: AnswerFormat.string,
    diagram: WorkBoardSpec(story: story, storyHighlights: [measure]),
  );
  final half = length + width;
  final steps = [
    meaning,
    if (askArea) ...[
      _chooseSumStep(
        prompt:
            '1 m squares fill it: $width rows of $length. What counts them?',
        story: story,
        highlight: '$length m long and $width m wide',
        answer: '$length × $width',
        slips: ['$length + $width', '2 × $length + 2 × $width'],
      ),
      _storySumStep(
        prompt: '$width rows of $length. How many square meters is that?',
        story: story,
        sum: '$length × $width',
        result: correct,
        slips: [2 * half, half, correct + length],
        practices: length <= 10 && width <= 10 ? 'mult_facts_within_100' : null,
      ),
    ] else ...[
      _storySumStep(
        prompt: 'One $length m side, then one $width m side. How far is that?',
        story: story,
        sum: '$length + $width',
        result: half,
        slips: [length * width, half + 1, half - 1],
        practices: half <= 20 ? 'add_within_20' : null,
      ),
      _storySumStep(
        prompt: 'The other two sides match these. How far all around?',
        story: story,
        sum: '$half + $half',
        result: correct,
        slips: [half, length * width, correct - 2],
        done: [
          WorkLine('$length + $width = $half', mark: DiagramMark.worked),
        ],
        practices: 'add_within_100',
      ),
    ],
  ];
  return GeneratedQuestion(
    conceptId: 'area_perimeter_word',
    prompt: story,
    correctAnswer: '$correct',
    distractors: integerDistractorsWith(
      correct,
      rand,
      // Misconception: gave the other measure.
      misconception: askArea ? 2 * (length + width) : length * width,
    ),
    steps: steps,
    explanation: [
      if (askArea) ...[
        'Area = length × width',
        '$length × $width = $correct m²',
      ] else ...[
        'Perimeter = 2 × (length + width)',
        '2 × ($length + $width) = $correct m',
      ],
    ],
  );
}

// ─────────────────────────────────────────────────────────────────────────
// convert_units_multistep (G5)
// ─────────────────────────────────────────────────────────────────────────

/// "A rope is 3 m 25 cm long. How long is it in cm?" → 325. Two-step
/// unit conversion within a system; tests CCSS 5.MD.A.1.
GeneratedQuestion convertUnitsMultistep(Random rand) {
  // Each row carries its own measurement verb — one "is X long / how
  // long" template for all five pairs produced "a bag is 9 kg 786 g
  // long", a mass described as a length.
  const conversions = [
    ('m', 'cm', 100, 'A rope is', 'long', 'How long is it'),
    ('km', 'm', 1000, 'A road is', 'long', 'How long is it'),
    ('hr', 'min', 60, 'A movie is', 'long', 'How long is it'),
    ('min', 's', 60, 'A song lasts', '', 'How long is it'),
    ('kg', 'g', 1000, 'A bag weighs', '', 'How much is that'),
  ];
  final c = conversions[rand.nextInt(conversions.length)];
  final big = rand.nextInt(8) + 2; // 2..9
  final small = rand.nextInt(c.$3 - 50) + 25; // ensure < big-unit threshold
  final correct = big * c.$3 + small;
  final tail = c.$5.isEmpty ? '' : ' ${c.$5}';
  final story =
      '${c.$4} $big ${c.$1} $small ${c.$2}$tail. '
      '${c.$6} in ${c.$2}?';
  final factor = c.$3;
  final whole = big * factor;
  final oneUnit = WorkLine(
    '1 ${c.$1} = $factor ${c.$2}',
    mark: DiagramMark.worked,
  );
  final steps = [
    WalkthroughStep(
      prompt: 'How many ${c.$2} make 1 ${c.$1}?',
      answer: '$factor',
      distractors: factor == 60
          ? const ['100', '24', '10']
          : stepDistractors([10, 100, 1000, 60], answer: factor),
      entry: StepEntry.choices,
      diagram: WorkBoardSpec(
        story: story,
        lines: [
          WorkLine('1 ${c.$1} = ? ${c.$2}', mark: DiagramMark.asking),
        ],
      ),
    ),
    WalkthroughStep(
      prompt:
          'Each ${c.$1} is $factor ${c.$2}. How many ${c.$2} in $big ${c.$1}?',
      answer: '$whole',
      distractors: stepDistractors([
        big + factor,
        whole + factor,
        whole - factor,
      ], answer: whole),
      diagram: WorkBoardSpec(
        story: story,
        storyHighlights: ['$big ${c.$1}'],
        lines: [
          oneUnit,
          WorkLine('$big × $factor = ?', mark: DiagramMark.asking),
        ],
      ),
      practices: factor == 60 ? 'mult_1digit_by_multiple_of_10' : null,
    ),
    WalkthroughStep(
      prompt: 'Now put on the extra $small ${c.$2}. How many ${c.$2} in all?',
      answer: '$correct',
      distractors: stepDistractors([
        big + small,
        whole,
        correct + factor,
      ], answer: correct),
      diagram: WorkBoardSpec(
        story: story,
        storyHighlights: ['$small ${c.$2}'],
        lines: [
          oneUnit,
          WorkLine('$big × $factor = $whole', mark: DiagramMark.worked),
          WorkLine('$whole + $small = ?', mark: DiagramMark.asking),
        ],
      ),
      practices: correct <= 1000 ? 'add_within_1000' : null,
    ),
  ];
  return GeneratedQuestion(
    conceptId: 'convert_units_multistep',
    prompt: story,
    correctAnswer: '$correct',
    distractors: integerDistractorsWith(
      correct,
      rand,
      misconception: big + small, // forgot to convert
    ),
    steps: steps,
    explanation: [
      '$big ${c.$1} = $big × ${c.$3} = ${big * c.$3} ${c.$2}.',
      '${big * c.$3} + $small = $correct ${c.$2}.',
    ],
  );
}

// ─────────────────────────────────────────────────────────────────────────
// statistical_question (G6)
// ─────────────────────────────────────────────────────────────────────────

const _statisticalQuestions = [
  // (statistical, non-statistical-counterpart) pairs. Short: four of them
  // have to fit a small phone under the prompt.
  ('How tall are the kids?', 'How tall is Maria?'),
  ('How old are the teachers?', 'How old is Mateo?'),
  ('How hot was each day?', 'How hot is today?'),
  ('How fast are the runners?', 'How fast is Ana?'),
  ('How heavy are the dogs?', 'How heavy is Rex?'),
];

/// "Which is a statistical question?" → MC, exactly one stat among
/// four candidates. CCSS 6.SP.A.1.
GeneratedQuestion statisticalQuestion(Random rand) {
  // Pick one pair as the "stat" answer, then take 3 non-stat from the
  // remaining pairs as distractors.
  final idx = rand.nextInt(_statisticalQuestions.length);
  final stat = _statisticalQuestions[idx].$1;
  // 3 non-stat distractors from other pairs.
  final others = List<int>.generate(_statisticalQuestions.length, (k) => k)
    ..removeAt(idx)
    ..shuffle(rand);
  final distractors = others
      .take(3)
      .map((k) => _statisticalQuestions[k].$2)
      .toList();
  return GeneratedQuestion(
    conceptId: 'statistical_question',
    prompt: 'Which is a statistical question (one whose answers vary)?',
    correctAnswer: stat,
    answerFormat: AnswerFormat.string,
    distractors: distractors,
    explanation: [
      'A statistical question is one whose answers vary.',
      '"$stat" asks about a whole group, and each one can differ.',
    ],
    steps: _statisticalQuestionSteps(
      statIndex: idx,
      otherIndex: others.first,
    ),
  );
}

/// Who or what each question of a [_statisticalQuestions] pair asks about:
/// the words that decide whether its answers vary.
const _statisticalSubjects = [
  ('the kids', 'Maria'),
  ('the teachers', 'Mateo'),
  ('each day', 'today'),
  ('the runners', 'Ana'),
  ('the dogs', 'Rex'),
];

/// One of the wrong choices, then the right one: what kind of answer does
/// each get? Then the pick between those two.
List<WalkthroughStep> _statisticalQuestionSteps({
  required int statIndex,
  required int otherIndex,
}) {
  const one = 'one number';
  const vary = 'numbers that vary';
  const prompt = 'What kind of answer does this question get?';
  final stat = _statisticalQuestions[statIndex].$1;
  final statSubject = _statisticalSubjects[statIndex].$1;
  final otherSubject = _statisticalSubjects[otherIndex].$2;
  final otherLine = WorkLine('$otherSubject: $one', mark: DiagramMark.worked);
  return [
    WalkthroughStep(
      prompt: prompt,
      answer: one,
      distractors: const [vary],
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: WorkBoardSpec(
        story: _statisticalQuestions[otherIndex].$2,
        storyHighlights: [otherSubject],
      ),
    ),
    WalkthroughStep(
      prompt: 'And this question?',
      answer: vary,
      distractors: const [one],
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: WorkBoardSpec(
        story: stat,
        storyHighlights: [statSubject],
        lines: [otherLine],
      ),
    ),
    WalkthroughStep(
      prompt: 'Statistical means the answers vary. Which one is it?',
      answer: stat,
      distractors: [_statisticalQuestions[otherIndex].$2],
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: WorkBoardSpec(
        lines: [
          otherLine,
          WorkLine('$statSubject: $vary', mark: DiagramMark.worked),
        ],
      ),
    ),
  ];
}

// ─────────────────────────────────────────────────────────────────────────
// sampling_representativeness (G7)
// ─────────────────────────────────────────────────────────────────────────

const _samplingScenarios = [
  // (scenario, isBiased)
  (
    'A school surveys only members of its track team to find the favorite '
        'sport of students.',
    true,
  ),
  (
    'A grocery store surveys only customers buying coffee to find what '
        'drink shoppers prefer.',
    true,
  ),
  (
    'A teacher surveys every fifth student on a random roster to find the '
        'favorite school lunch.',
    false,
  ),
  (
    'A town surveys only people leaving a fast-food restaurant to ask '
        'what people eat for dinner.',
    true,
  ),
  (
    'A scientist randomly selects 100 of the 1000 fish in a pond to '
        'estimate the average length.',
    false,
  ),
];

/// "Is this sample fair?" — Yes/No. Hard-coded scenario list mixing
/// biased and unbiased examples. CCSS 7.SP.A.1.
GeneratedQuestion samplingRepresentativeness(Random rand) {
  final index = rand.nextInt(_samplingScenarios.length);
  final s = _samplingScenarios[index];
  final isBiased = s.$2;
  final correct = isBiased ? 'No' : 'Yes';
  final distractors = [
    if (isBiased) 'Yes' else 'No',
    'Only if the sample is bigger',
    "Can't tell",
  ];
  return GeneratedQuestion(
    conceptId: 'sampling_representativeness',
    prompt: '${s.$1} Is this a fair (representative) sample?',
    correctAnswer: correct,
    answerFormat: AnswerFormat.string,
    distractors: distractors,
    explanation: [
      if (isBiased)
        'The sample is drawn from a group already biased toward one answer.'
      else
        'The sample is drawn fairly across the population.',
    ],
    steps: _samplingSteps(index, correct, distractors),
  );
}

/// Per scenario of [_samplingScenarios]: the words that say how the sample
/// is taken, the question about them, who could be picked, and the slips.
const _samplingWays = [
  (
    'only members of its track team',
    'Who could get asked, out of all the students?',
    'only the track team',
    ['any student'],
  ),
  (
    'only customers buying coffee',
    'Who could get asked, out of all the shoppers?',
    'only coffee buyers',
    ['any shopper'],
  ),
  (
    'every fifth student on a random roster',
    'Who could get asked, out of all the students?',
    'any student',
    ['only fifth graders'],
  ),
  (
    'only people leaving a fast-food restaurant',
    'Who could get asked, out of the whole town?',
    'only fast-food eaters',
    ['anyone in town'],
  ),
  (
    'randomly selects',
    'Which of the fish in the pond could get picked?',
    'any fish',
    ['only the longest fish'],
  ),
];

/// Who could be picked at all, then whether that is fair.
List<WalkthroughStep> _samplingSteps(
  int index,
  String correct,
  List<String> distractors,
) {
  final story = _samplingScenarios[index].$1;
  final (how, prompt, picked, slips) = _samplingWays[index];
  final everyone = _samplingScenarios[index].$2 ? slips.first : picked;
  return [
    WalkthroughStep(
      prompt: prompt,
      answer: picked,
      distractors: slips,
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: WorkBoardSpec(story: story, storyHighlights: [how]),
    ),
    WalkthroughStep(
      prompt: 'In a fair sample, $everyone could get picked. Is this fair?',
      answer: correct,
      distractors: distractors,
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: WorkBoardSpec(
        story: story,
        lines: [WorkLine('picked from: $picked', mark: DiagramMark.worked)],
      ),
    ),
  ];
}
