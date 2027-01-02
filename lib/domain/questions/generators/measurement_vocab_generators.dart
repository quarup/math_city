import 'dart:math';

import 'package:math_city/domain/questions/diagram_spec.dart';
import 'package:math_city/domain/questions/distractors.dart';
import 'package:math_city/domain/questions/generated_question.dart';

/// K-G1 measurement-vocabulary generators. `describe_attribute` is
/// text-only; the two comparison generators below render a proportional
/// [LengthBarsSpec] diagram so the kid sees the relative lengths
/// instead of reading them numerically out of the prompt.

// ─────────────────────────────────────────────────────────────────────────
// describe_attribute (K)
// ─────────────────────────────────────────────────────────────────────────

/// "Which attribute would you use to measure a {thing}?" — MC over
/// length / weight / capacity / temperature. CCSS K.MD.A.1.
const List<(String, String)> _attributeScenarios = [
  // Each row: (item phrase, correct attribute).
  ('how tall a tree is', 'length'),
  ('how long a string is', 'length'),
  ('how heavy a book is', 'weight'),
  ('how heavy a watermelon is', 'weight'),
  ('how much water fits in a bucket', 'capacity'),
  ('how much juice is in a bottle', 'capacity'),
  ('how cold the room is', 'temperature'),
  ('how warm a cup of tea is', 'temperature'),
];

GeneratedQuestion describeAttribute(Random rand) {
  final s = _attributeScenarios[rand.nextInt(_attributeScenarios.length)];
  final distractors = stringDistractorsFromPool(
    s.$2,
    const ['length', 'weight', 'capacity', 'temperature'],
    rand,
  );
  return GeneratedQuestion(
    conceptId: 'describe_attribute',
    prompt: 'Which attribute do you measure to find out ${s.$1}?',
    correctAnswer: s.$2,
    distractors: distractors,
    answerFormat: AnswerFormat.string,
    explanation: [
      'To find out ${s.$1}, measure its ${s.$2}.',
    ],
    steps: _attributeSteps(s.$1, s.$2, distractors),
  );
}

/// The tool that finds it out, then what that tool measures.
List<WalkthroughStep> _attributeSteps(
  String wanted,
  String attribute,
  List<String> distractors,
) {
  const tools = {
    'length': 'a measuring tape',
    'weight': 'a scale',
    'capacity': 'a measuring cup',
    'temperature': 'a thermometer',
  };
  final tool = tools[attribute]!;
  // The words that give the attribute away ("tall", "How much").
  final key = wanted.startsWith('how much') ? 'How much' : wanted.split(' ')[1];
  final story = 'H${wanted.substring(1)}';
  return [
    WalkthroughStep(
      prompt: 'Which tool helps you find this out?',
      answer: tool,
      distractors: [
        for (final t in tools.values)
          if (t != tool) t,
      ],
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: WorkBoardSpec(story: story, storyHighlights: [key]),
    ),
    WalkthroughStep(
      prompt: 'What does $tool measure?',
      answer: attribute,
      distractors: distractors,
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: WorkBoardSpec(
        story: story,
        storyHighlights: [key],
        lines: [WorkLine(tool, mark: DiagramMark.worked)],
      ),
    ),
  ];
}

// ─────────────────────────────────────────────────────────────────────────
// compare_two_objects (K)
// ─────────────────────────────────────────────────────────────────────────

/// "Which is longer/heavier?" — length pairs are shown as proportional
/// bars on a [LengthBarsSpec] diagram so the kid compares them visually;
/// weight pairs state the weights in the prompt instead (a longer BAR
/// for a heavier CAT depicts weight as length, which misleads).
/// CCSS K.MD.A.2.
const List<(String, String, String, String, int, int)> _pairScenarios = [
  // (subject1, subject2, unit noun, comparison word, value lo, value hi)
  // Value ranges are per-scenario so the stated measurements stay
  // realistic — an apple at "4 grams" undermined the comparison — and
  // within 20, the numbers this kindergarten concept compares.
  ('the pencil', 'the crayon', 'cm', 'longer', 2, 20),
  ('the rope', 'the string', 'metres', 'longer', 2, 20),
  ('the cat', 'the dog', 'kilograms', 'heavier', 3, 20),
  ('the grape', 'the cherry', 'grams', 'heavier', 4, 12),
  ('the red ribbon', 'the blue ribbon', 'cm', 'longer', 5, 20),
];

GeneratedQuestion compareTwoObjects(Random rand) {
  final p = _pairScenarios[rand.nextInt(_pairScenarios.length)];
  // Two distinct values in the scenario's realistic range.
  final lo = p.$5;
  final span = p.$6 - p.$5 + 1;
  final a = rand.nextInt(span) + lo;
  var b = rand.nextInt(span) + lo;
  while (b == a) {
    b = rand.nextInt(span) + lo;
  }
  final s1Larger = a > b;
  final answer = s1Larger ? p.$1 : p.$2;
  final compWord = p.$4;
  final isLength = compWord == 'longer';
  final bigger = s1Larger ? a : b;
  final smaller = s1Larger ? b : a;
  final other = s1Larger ? p.$2 : p.$1;
  // Weights have no picture: their walk-through keeps the story on a
  // work board.
  final weightStory =
      '${_capitalise(p.$1)} weighs $a ${p.$3}. '
      '${_capitalise(p.$2)} weighs $b ${p.$3}.';
  LengthBarsSpec pairBars({required bool found}) => LengthBarsSpec(
    unit: p.$3,
    bars: [
      for (final (label, length) in [(p.$1, a), (p.$2, b)])
        LengthBar(
          label: label,
          length: length,
          mark: !found
              ? DiagramMark.asking
              : length == bigger
              ? DiagramMark.worked
              : DiagramMark.none,
        ),
    ],
  );
  final steps = [
    WalkthroughStep(
      prompt: 'Which number is bigger, $a or $b?',
      answer: '$bigger',
      distractors: ['$smaller'],
      entry: StepEntry.choices,
      diagram: isLength
          ? pairBars(found: false)
          : WorkBoardSpec(
              story: weightStory,
              storyHighlights: ['$a', '$b'],
            ),
    ),
    WalkthroughStep(
      prompt: '$bigger ${p.$3} is more. So which is $compWord?',
      answer: answer,
      distractors: [other, 'they are the same'],
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: isLength
          ? pairBars(found: true)
          : WorkBoardSpec(
              story: weightStory,
              lines: [
                WorkLine('$bigger > $smaller', mark: DiagramMark.worked),
              ],
            ),
    ),
  ];
  return GeneratedQuestion(
    conceptId: 'compare_two_objects',
    prompt: isLength
        ? 'Which is $compWord?'
        : '${_capitalise(p.$1)} weighs $a ${p.$3}. '
              '${_capitalise(p.$2)} weighs $b ${p.$3}. Which is $compWord?',
    diagram: isLength
        ? LengthBarsSpec(
            unit: p.$3,
            bars: [
              LengthBar(label: p.$1, length: a),
              LengthBar(label: p.$2, length: b),
            ],
          )
        : null,
    correctAnswer: answer,
    distractors: stringDistractorsFromPool(
      answer,
      [p.$1, p.$2, 'they are the same', 'cannot tell'],
      rand,
    ),
    answerFormat: AnswerFormat.string,
    explanation: [
      '${s1Larger ? a : b} > ${s1Larger ? b : a}, so $answer is $compWord.',
    ],
    steps: steps,
  );
}

String _capitalise(String s) =>
    s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

// ─────────────────────────────────────────────────────────────────────────
// order_three_objects_length (G1)
// ─────────────────────────────────────────────────────────────────────────

/// "Which is the shortest/longest?" — the three objects' lengths are
/// shown as proportional bars on a [LengthBarsSpec] diagram. CCSS 1.MD.A.1.
const List<(String, String, String, String)> _tripleScenarios = [
  // (subject1, subject2, subject3, unit noun)
  ('rope A', 'rope B', 'rope C', 'metres'),
  ('the pencil', 'the marker', 'the crayon', 'cm'),
  ('the red ribbon', 'the blue ribbon', 'the green ribbon', 'cm'),
  ('the snake', 'the worm', 'the lizard', 'cm'),
];

GeneratedQuestion orderThreeObjectsLength(Random rand) {
  final s = _tripleScenarios[rand.nextInt(_tripleScenarios.length)];
  // Three distinct lengths in 2..30.
  final lengths = <int>{};
  while (lengths.length < 3) {
    lengths.add(rand.nextInt(29) + 2);
  }
  final lengthList = lengths.toList();
  final entries = [
    (s.$1, lengthList[0]),
    (s.$2, lengthList[1]),
    (s.$3, lengthList[2]),
  ];
  // Question flavour: 0 = shortest, 1 = longest.
  final wantShortest = rand.nextInt(2) == 0;
  final ordered = [...entries]..sort((a, b) => a.$2.compareTo(b.$2));
  final answer = wantShortest ? ordered.first.$1 : ordered.last.$1;
  // Name which object each length belongs to — bare numbers made the
  // kid re-derive the mapping the question was about.
  final barsShown = ordered.map((e) => '${e.$1} is ${e.$2} ${s.$4}').join(', ');
  final answerLength = wantShortest ? ordered.first.$2 : ordered.last.$2;
  final verdict =
      'The ${wantShortest ? 'shortest' : 'longest'} is $answer '
      '($answerLength ${s.$4}).';
  final extreme = wantShortest ? 'shortest' : 'longest';
  LengthBarsSpec tripleBars({required bool found}) => LengthBarsSpec(
    unit: s.$4,
    bars: [
      for (final e in entries)
        LengthBar(
          label: e.$1,
          length: e.$2,
          mark: !found
              ? DiagramMark.asking
              : e.$2 == answerLength
              ? DiagramMark.worked
              : DiagramMark.none,
        ),
    ],
  );
  final steps = [
    WalkthroughStep(
      prompt:
          'Which number is the ${wantShortest ? 'smallest' : 'biggest'}: '
          '${entries[0].$2}, ${entries[1].$2} or ${entries[2].$2}?',
      answer: '$answerLength',
      distractors: [
        for (final e in entries)
          if (e.$2 != answerLength) '${e.$2}',
      ],
      entry: StepEntry.choices,
      diagram: tripleBars(found: false),
    ),
    WalkthroughStep(
      prompt: '$answerLength ${s.$4} is the $extreme. Which one is that?',
      answer: answer,
      distractors: [
        for (final e in entries)
          if (e.$1 != answer) e.$1,
      ],
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: tripleBars(found: true),
    ),
  ];
  return GeneratedQuestion(
    conceptId: 'order_three_objects_length',
    prompt: 'Which is the ${wantShortest ? 'shortest' : 'longest'}?',
    diagram: LengthBarsSpec(
      unit: s.$4,
      bars: [
        for (final e in entries) LengthBar(label: e.$1, length: e.$2),
      ],
    ),
    correctAnswer: answer,
    distractors: stringDistractorsFromPool(
      answer,
      [s.$1, s.$2, s.$3, 'they are all the same'],
      rand,
    ),
    answerFormat: AnswerFormat.string,
    explanation: [
      'The bars show: $barsShown.',
      verdict,
    ],
    steps: steps,
  );
}
