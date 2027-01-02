import 'dart:math';

import 'package:math_city/domain/questions/diagram_spec.dart';
import 'package:math_city/domain/questions/distractors.dart';
import 'package:math_city/domain/questions/generated_question.dart';

/// Small K-G2 generators that ride on existing widgets:
///   positional_words (K, text-only),
///   partition_circle_rect_halves (G1, FractionBar),
///   estimate_length (G2, text-only).

// ─────────────────────────────────────────────────────────────────────────
// positional_words (K)
// ─────────────────────────────────────────────────────────────────────────

/// Two labelled objects in a spatial relation, rendered as a
/// [PositionalSceneSpec] so the K kid sees the scene. MC over
/// above / below / beside / inside. CCSS K.G.A.1.
typedef _Scenario = ({
  String prompt,
  String subject,
  String reference,
  PositionRelation relation,
});

// The prompt must NOT state the relation in words ("The toy is in the
// box…" hands over the answer) — the picture is the only source.
const List<_Scenario> _positionalScenarios = [
  // Every subject/reference here has an emoji glyph in the
  // PositionalScene widget, so pre-readers see the objects themselves
  // rather than labelled rectangles they can't decode.
  (
    prompt: 'Look at the picture. Where is the butterfly?',
    subject: 'butterfly',
    reference: 'flower',
    relation: PositionRelation.above,
  ),
  (
    prompt: 'Look at the picture. Where is the cat?',
    subject: 'cat',
    reference: 'chair',
    relation: PositionRelation.below,
  ),
  (
    prompt: 'Look at the picture. Where is the toy?',
    subject: 'toy',
    reference: 'box',
    relation: PositionRelation.inside,
  ),
  (
    prompt: 'Look at the picture. Where is the lamp?',
    subject: 'lamp',
    reference: 'bed',
    relation: PositionRelation.beside,
  ),
  (
    prompt: 'Look at the picture. Where is the bird?',
    subject: 'bird',
    reference: 'tree',
    relation: PositionRelation.above,
  ),
  (
    prompt: 'Look at the picture. Where is the dog?',
    subject: 'dog',
    reference: 'sofa',
    relation: PositionRelation.below,
  ),
  (
    prompt: 'Look at the picture. Where is the doll?',
    subject: 'doll',
    reference: 'teddy bear',
    relation: PositionRelation.beside,
  ),
  (
    prompt: 'Look at the picture. Where is the pencil?',
    subject: 'pencil',
    reference: 'case',
    relation: PositionRelation.inside,
  ),
];

String _relationWord(PositionRelation r) => switch (r) {
  PositionRelation.above => 'above',
  PositionRelation.below => 'below',
  PositionRelation.beside => 'beside',
  PositionRelation.inside => 'inside',
};

GeneratedQuestion positionalWords(Random rand) {
  final s = _positionalScenarios[rand.nextInt(_positionalScenarios.length)];
  final answer = _relationWord(s.relation);
  final questionDistractors = stringDistractorsFromPool(
    answer,
    const ['above', 'below', 'beside', 'inside'],
    rand,
  );
  // Walk-through: say where it is in everyday words, then match the
  // position word to them.
  // Short, so each choice stays on one line on a small phone.
  String plain(PositionRelation r) => switch (r) {
    PositionRelation.above => 'higher up',
    PositionRelation.below => 'lower down',
    PositionRelation.beside => 'next to it',
    PositionRelation.inside => 'in it',
  };
  final plainFull = switch (s.relation) {
    PositionRelation.above => 'higher up than the ${s.reference}',
    PositionRelation.below => 'lower down than the ${s.reference}',
    PositionRelation.beside => 'next to the ${s.reference}',
    PositionRelation.inside => 'in the ${s.reference}',
  };
  PositionalSceneSpec scene(DiagramMark mark) => PositionalSceneSpec(
    subjectLabel: s.subject,
    referenceLabel: s.reference,
    relation: s.relation,
    subjectMark: mark,
  );
  return GeneratedQuestion(
    conceptId: 'positional_words',
    prompt: s.prompt,
    diagram: PositionalSceneSpec(
      subjectLabel: s.subject,
      referenceLabel: s.reference,
      relation: s.relation,
    ),
    correctAnswer: answer,
    distractors: questionDistractors,
    steps: [
      WalkthroughStep(
        prompt: 'Look at the ${s.reference}. Where is the ${s.subject}?',
        answer: plain(s.relation),
        distractors: [
          for (final r in PositionRelation.values)
            if (r != s.relation) plain(r),
        ],
        entry: StepEntry.choices,
        answerFormat: AnswerFormat.string,
        diagram: scene(DiagramMark.asking),
      ),
      WalkthroughStep(
        prompt:
            'The ${s.subject} is $plainFull. '
            'Which word says that?',
        answer: answer,
        distractors: questionDistractors,
        entry: StepEntry.choices,
        answerFormat: AnswerFormat.string,
        diagram: scene(DiagramMark.worked),
      ),
    ],
    answerFormat: AnswerFormat.string,
    explanation: ['The ${s.subject} is $answer the ${s.reference}.'],
  );
}

// ─────────────────────────────────────────────────────────────────────────
// partition_circle_rect_halves (G1)
// ─────────────────────────────────────────────────────────────────────────

/// "Is this shape divided into halves?" — show a rectangle (via
/// FractionBar) partitioned into 2, 3, 4, or 6 equal parts; answer
/// Yes iff the denominator is 2. CCSS 1.G.A.3.
GeneratedQuestion partitionCircleRectHalves(Random rand) {
  const denoms = <int>[2, 3, 4, 6];
  final denom = denoms[rand.nextInt(denoms.length)];
  // Always shade exactly one part so the visual is unambiguous.
  final isHalves = denom == 2;
  // Reasoned yes/no — "Only sometimes" / "Cannot tell" are never true of
  // one specific picture and reduced the item to a coin flip.
  const yesChoice = 'Yes — 2 equal parts';
  final noChoice = 'No — it has $denom parts, not 2';
  return GeneratedQuestion(
    conceptId: 'partition_circle_rect_halves',
    prompt: 'Is this shape divided into halves?',
    diagram: FractionBarSpec(numerator: 1, denominator: denom),
    correctAnswer: isHalves ? yesChoice : noChoice,
    distractors: [if (isHalves) 'No — the parts are not equal' else yesChoice],
    steps: [
      WalkthroughStep(
        prompt: 'How many equal parts is the shape cut into?',
        answer: '$denom',
        entry: StepEntry.keypad,
        diagram: FractionBarSpec(
          numerator: 1,
          denominator: denom,
          count: FractionBarCount.all,
        ),
      ),
      WalkthroughStep(
        prompt: 'Halves are 2 equal parts. Is it cut into halves?',
        answer: isHalves ? yesChoice : noChoice,
        distractors: [
          if (isHalves) 'No — the parts are not equal' else yesChoice,
        ],
        entry: StepEntry.choices,
        answerFormat: AnswerFormat.string,
        diagram: FractionBarSpec(
          numerator: 1,
          denominator: denom,
          found: '$denom equal parts',
        ),
      ),
    ],
    answerFormat: AnswerFormat.string,
    explanation: [
      if (isHalves)
        'Yes — the shape is divided into 2 equal parts (halves).'
      else
        'No — halves means 2 equal parts, not $denom.',
    ],
  );
}

// ─────────────────────────────────────────────────────────────────────────
// estimate_length (G2)
// ─────────────────────────────────────────────────────────────────────────

/// "About how {long|tall} is {object}?" — MC over plausible
/// lengths in centimetres or metres, with distractors that swap the
/// unit or shift the number by a factor of ten. CCSS 2.MD.A.3.
/// Each object names the dimension asked about: a doorway has a height, a
/// width and a depth, so "how long" alone leaves the kid guessing.
const List<(SceneObject, String, String, String, List<String>)>
_estimateScenarios = [
  // (drawing, object, dimension, correct answer, MC pool — must include
  // the correct)
  (
    SceneObject.bed,
    'a bed',
    'long',
    '2 metres',
    ['2 metres', '2 centimetres', '20 metres', '20 centimetres'],
  ),
  (
    SceneObject.fork,
    'a fork',
    'long',
    '20 centimetres',
    ['20 centimetres', '20 metres', '2 centimetres', '2 metres'],
  ),
  (
    SceneObject.crayon,
    'a crayon',
    'long',
    '9 centimetres',
    ['9 centimetres', '9 metres', '90 centimetres', '1 centimetre'],
  ),
  (
    SceneObject.swimmingPool,
    'a swimming pool',
    'long',
    '25 metres',
    ['25 metres', '25 centimetres', '2 metres', '250 metres'],
  ),
  (
    SceneObject.pictureBook,
    'a picture book',
    'tall',
    '25 centimetres',
    ['25 centimetres', '25 metres', '2 centimetres', '2 metres'],
  ),
  (
    SceneObject.car,
    'a car',
    'long',
    '4 metres',
    ['4 metres', '4 centimetres', '40 metres', '40 centimetres'],
  ),
  (
    SceneObject.pencil,
    'a new pencil',
    'long',
    '18 centimetres',
    ['18 centimetres', '2 centimetres', '2 metres', '18 metres'],
  ),
  (
    SceneObject.doorway,
    'a doorway',
    'tall',
    '2 metres',
    ['2 metres', '2 centimetres', '20 metres', '50 centimetres'],
  ),
  (
    SceneObject.paperClip,
    'a paper clip',
    'long',
    '3 centimetres',
    ['3 centimetres', '3 metres', '30 centimetres', '1 metre'],
  ),
  (
    SceneObject.schoolBus,
    'a school bus',
    'long',
    '12 metres',
    ['12 metres', '12 centimetres', '1 metre', '120 metres'],
  ),
  (
    SceneObject.notebookPaper,
    'a sheet of notebook paper',
    'long',
    '30 centimetres',
    ['30 centimetres', '30 metres', '3 centimetres', '3 metres'],
  ),
  (
    SceneObject.marker,
    'a marker',
    'long',
    '13 centimetres',
    ['13 centimetres', '13 metres', '130 centimetres', '1 centimetre'],
  ),
];

/// "20 metres" as centimetres, for drawing it to scale.
int _centimetresIn(String length) {
  final [number, unit] = length.split(' ');
  return int.parse(number) * (unit.startsWith('metre') ? 100 : 1);
}

GeneratedQuestion estimateLength(Random rand) {
  final s = _estimateScenarios[rand.nextInt(_estimateScenarios.length)];
  final (drawing, object, dimension, answer, pool) = s;
  final distractors = stringDistractorsFromPool(answer, pool, rand);

  // Walk-through: nothing to work out, only a feel for size to build. So
  // the object is drawn to scale beside something the kid knows, first to
  // settle the unit, then with a ruler along it. A wrong answer already
  // given is drawn at the same scale.
  final lengthCm = _centimetresIn(answer);
  final inMetres = lengthCm >= 100;
  ScaleSceneSpec scene({required bool showRuler}) => ScaleSceneSpec(
    object: drawing,
    lengthCm: lengthCm,
    tall: dimension == 'tall',
    candidates: {for (final c in pool) c: _centimetresIn(c)},
    showRuler: showRuler,
  );
  final thing = object.replaceFirst(RegExp('^an? '), 'the ');
  final steps = [
    WalkthroughStep(
      prompt: inMetres
          ? 'A metre is one big step. '
                'Is $thing metres or centimetres $dimension?'
          : 'A finger is 1 centimetre wide. '
                'Is $thing metres or centimetres $dimension?',
      answer: inMetres ? 'metres' : 'centimetres',
      distractors: [if (inMetres) 'centimetres' else 'metres'],
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: scene(showRuler: false),
    ),
    WalkthroughStep(
      prompt: 'Look at the ruler. About how $dimension is $thing?',
      answer: answer,
      distractors: distractors,
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: scene(showRuler: true),
    ),
  ];

  return GeneratedQuestion(
    conceptId: 'estimate_length',
    prompt: 'About how $dimension is $object?',
    correctAnswer: answer,
    distractors: distractors,
    answerFormat: AnswerFormat.string,
    // "Typically, a paper clip…", not the old "A typical a paper clip…"
    // (the object strings carry their own article).
    explanation: ['Typically, $object is about $answer $dimension.'],
    steps: steps,
  );
}
