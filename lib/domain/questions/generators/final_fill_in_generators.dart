import 'dart:math';

import 'package:math_city/domain/questions/diagram_spec.dart';
import 'package:math_city/domain/questions/distractors.dart';
import 'package:math_city/domain/questions/generated_question.dart';

/// Last-mile fill-in generators (Chunk 68): K-G5 concepts that don't
/// yet have their dedicated widget variants (two-array, Box3D, etc.)
/// but can ship text-driven with an existing diagram for context.

// ─────────────────────────────────────────────────────────────────────────
// compare_groups_by_count (K)
// ─────────────────────────────────────────────────────────────────────────

/// "Group A has a {items}. Group B has b {items}. Which group has
/// more?" CCSS K.CC.C.6. Renders the two groups as two rows in a
/// PictureGraph so the kid can see and count.
const List<({String name, String icon})> _comparePoolItems = [
  (name: 'apples', icon: '🍎'),
  (name: 'cookies', icon: '🍪'),
  (name: 'marbles', icon: '⚫'),
  (name: 'crayons', icon: '🖍'),
  (name: 'stickers', icon: '⭐'),
  (name: 'flowers', icon: '🌸'),
];

GeneratedQuestion compareGroupsByCount(Random rand) {
  final item = _comparePoolItems[rand.nextInt(_comparePoolItems.length)];
  // Two distinct counts in 1..10.
  final a = rand.nextInt(10) + 1;
  var b = rand.nextInt(10) + 1;
  while (b == a) {
    b = rand.nextInt(10) + 1;
  }
  final aWins = a > b;
  final answer = aWins ? 'Group A' : 'Group B';
  // Walk-through pictures: the two rows with their marks and counts.
  PictureGraphSpec walk(List<DiagramMark> marks, List<String> notes) =>
      PictureGraphSpec(
        title: 'Comparing ${item.name}',
        rowLabels: const ['Group A', 'Group B'],
        values: [a, b],
        icons: [item.icon, item.icon],
        rowMarks: marks,
        rowNotes: notes,
      );
  return GeneratedQuestion(
    conceptId: 'compare_groups_by_count',
    prompt: 'Which group has more ${item.name}?',
    diagram: PictureGraphSpec(
      title: 'Comparing ${item.name}',
      rowLabels: const ['Group A', 'Group B'],
      values: [a, b],
      icons: [item.icon, item.icon],
    ),
    correctAnswer: answer,
    distractors: stringDistractorsFromPool(
      answer,
      const ['Group A', 'Group B', 'They are equal', 'Cannot tell'],
      rand,
    ),
    answerFormat: AnswerFormat.string,
    explanation: [
      // Name the groups, not just the counts — the choices are group
      // names, so the kid needs the counts mapped back to them.
      'Group A has $a and Group B has $b.',
      '${aWins ? a : b} is more than ${aWins ? b : a}, so $answer has more.',
    ],
    steps: [
      WalkthroughStep(
        prompt: 'Count Group A. How many ${item.name}?',
        answer: '$a',
        entry: StepEntry.keypad,
        diagram: walk(
          const [DiagramMark.asking, DiagramMark.none],
          const ['?', ''],
        ),
      ),
      WalkthroughStep(
        prompt: 'Count Group B. How many ${item.name}?',
        answer: '$b',
        entry: StepEntry.keypad,
        diagram: walk(
          const [DiagramMark.worked, DiagramMark.asking],
          ['$a', '?'],
        ),
      ),
      WalkthroughStep(
        prompt: 'Look at the two numbers. Which group has more ${item.name}?',
        answer: answer,
        distractors: [if (aWins) 'Group B' else 'Group A', 'They are equal'],
        entry: StepEntry.choices,
        answerFormat: AnswerFormat.string,
        diagram: walk(
          const [DiagramMark.worked, DiagramMark.worked],
          ['$a', '$b'],
        ),
      ),
    ],
  );
}

// ─────────────────────────────────────────────────────────────────────────
// measure_length_units (G1)
// ─────────────────────────────────────────────────────────────────────────

/// "The {object} is measured with same-size unit blocks. How many
/// blocks long is it?" — the Ruler widget renders the object bar
/// above ticks at every whole unit; the kid reads the marked length.
/// CCSS 1.MD.A.2.
const List<String> _objectsToMeasure = [
  'pencil',
  'eraser',
  'marker',
  'crayon',
  'ribbon',
];

GeneratedQuestion measureLengthUnits(Random rand) {
  final obj = _objectsToMeasure[rand.nextInt(_objectsToMeasure.length)];
  final marked = rand.nextInt(7) + 2; // 2..8 unit blocks
  // Pick a ruler total just larger than the marked length so the
  // remaining unmarked space is visible too.
  final total = (marked + 2).clamp(6, 12);
  final howLong =
      'Count the same-size blocks in the bar — the $obj is '
      '$marked blocks long.';
  return GeneratedQuestion(
    conceptId: 'measure_length_units',
    prompt:
        'The $obj is measured with same-size unit blocks. How many blocks '
        'long is the $obj?',
    diagram: RulerSpec(
      totalLength: total,
      markedLength: marked,
      unitLabel: 'blocks',
    ),
    correctAnswer: '$marked',
    // Misconception: kids often count the tick marks instead of the
    // intervals between them (off-by-one too high).
    distractors: integerDistractorsWith(
      marked,
      rand,
      misconception: marked + 1,
    ),
    explanation: [howLong],
    steps: [
      WalkthroughStep(
        prompt: 'Which number is under the start of the bar?',
        answer: '0',
        distractors: stepDistractors([1, marked], answer: 0),
        diagram: RulerSpec(
          totalLength: total,
          markedLength: marked,
          unitLabel: 'blocks',
          marks: const [RulerMark(position: 0)],
        ),
      ),
      WalkthroughStep(
        prompt:
            'Count the blocks in the bar. How many blocks long is the $obj?',
        answer: '$marked',
        distractors: stepDistractors(
          [marked + 1, marked - 1],
          answer: marked,
        ),
        diagram: RulerSpec(
          totalLength: total,
          markedLength: marked,
          unitLabel: 'blocks',
          marks: const [RulerMark(position: 0, mark: DiagramMark.worked)],
          barMark: DiagramMark.asking,
        ),
      ),
    ],
  );
}

// ─────────────────────────────────────────────────────────────────────────
// volume_composite (G5)
// ─────────────────────────────────────────────────────────────────────────

/// "A composite figure is made of two rectangular prisms. Prism 1 is
/// l1·w1·h1 cubic units. Prism 2 is l2·w2·h2. What is the total
/// volume?" → V1 + V2. CCSS 5.MD.C.5.c.
///
/// Text-only. No diagram: the Shape widget can't render a two-prism
/// composite, and the single schematic cube it used to show contradicted
/// the prompt — a wrong picture is worse than none.
GeneratedQuestion volumeComposite(Random rand) {
  final l1 = rand.nextInt(4) + 2; // 2..5
  final w1 = rand.nextInt(4) + 2;
  final h1 = rand.nextInt(3) + 2; // 2..4
  final l2 = rand.nextInt(4) + 2;
  final w2 = rand.nextInt(4) + 2;
  final h2 = rand.nextInt(3) + 2;
  final v1 = l1 * w1 * h1;
  final v2 = l2 * w2 * h2;
  final total = v1 + v2;
  // "measures … units" — attaching "cubic units" to the dimensions
  // ("is 4 × 5 × 2 cubic units") was a units error; the volume is cubic,
  // the edge lengths aren't.
  final prompt =
      'A composite figure is made of two rectangular prisms. The first '
      'measures $l1 × $w1 × $h1 units. The second measures '
      '$l2 × $w2 × $h2 units. What is the total volume in cubic units?';

  // The steps show only the two sentences with the sizes, so the story
  // stays readable above the keypad.
  final story =
      'The first measures $l1 × $w1 × $h1 units. The second measures '
      '$l2 × $w2 × $h2 units.';

  // Walk-through: each prism as one layer, then all its layers; then the
  // two volumes together.
  List<WalkthroughStep> prism(
    String which,
    int l,
    int w,
    int h,
    List<WorkLine> done,
  ) {
    final lit = ['The $which measures $l × $w × $h units'];
    final layer = l * w;
    return [
      WalkthroughStep(
        prompt:
            '${which == 'first' ? 'First' : 'Second'} prism: '
            'how many unit cubes are in one $l by $w layer?',
        answer: '$layer',
        distractors: stepDistractors([l + w, layer + w], answer: layer),
        diagram: WorkBoardSpec(
          story: story,
          storyHighlights: lit,
          lines: [
            ...done,
            WorkLine('$l × $w = ?', mark: DiagramMark.asking),
          ],
        ),
      ),
      WalkthroughStep(
        prompt: 'It is $h layers tall. What is the volume of the $which prism?',
        answer: '${layer * h}',
        distractors: stepDistractors([layer + h, layer], answer: layer * h),
        diagram: WorkBoardSpec(
          story: story,
          storyHighlights: lit,
          lines: [
            ...done,
            WorkLine('$l × $w = $layer', mark: DiagramMark.worked),
            WorkLine('$layer × $h = ?', mark: DiagramMark.asking),
          ],
        ),
      ),
    ];
  }

  final first = WorkLine('First prism: $v1', mark: DiagramMark.worked);
  final steps = [
    ...prism('first', l1, w1, h1, const []),
    ...prism('second', l2, w2, h2, [first]),
    WalkthroughStep(
      prompt: 'Put the two prisms together. What is the total volume?',
      answer: '$total',
      distractors: stepDistractors([v1, v2, total + 10], answer: total),
      diagram: WorkBoardSpec(
        lines: [
          first,
          WorkLine('Second prism: $v2', mark: DiagramMark.worked),
          WorkLine('$v1 + $v2 = ?', mark: DiagramMark.asking),
        ],
      ),
    ),
  ];
  return GeneratedQuestion(
    conceptId: 'volume_composite',
    prompt: prompt,
    correctAnswer: '$total',
    distractors: integerDistractorsWith(
      total,
      rand,
      // Misconception: kid computed just one of the two prisms.
      misconception: v1,
    ),
    steps: steps,
    explanation: [
      'Prism 1: $l1 × $w1 × $h1 = $v1.',
      'Prism 2: $l2 × $w2 × $h2 = $v2.',
      'Total: $v1 + $v2 = $total.',
    ],
  );
}
