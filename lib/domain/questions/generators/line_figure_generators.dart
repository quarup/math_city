import 'dart:math';

import 'package:math_city/domain/questions/diagram_spec.dart';
import 'package:math_city/domain/questions/distractors.dart';
import 'package:math_city/domain/questions/generated_question.dart';

/// G4 lines / rays / segments + parallel/perpendicular generators on
/// the LineFigure widget, plus a classify-quadrilateral-by-lines
/// generator on the Shape widget.

// ─────────────────────────────────────────────────────────────────────────
// identify_lines_rays_segments (G4)
// ─────────────────────────────────────────────────────────────────────────

/// "Is this a line, a ray, or a line segment?" — 3-way MC. CCSS 4.G.A.1.
GeneratedQuestion identifyLinesRaysSegments(Random rand) {
  const pool = <LineFigureKind>[
    LineFigureKind.line,
    LineFigureKind.ray,
    LineFigureKind.segment,
  ];
  final kind = pool[rand.nextInt(pool.length)];
  final answer = kind.displayName;
  final distractors = stringDistractorsFromPool(
    answer,
    const ['line', 'ray', 'line segment', 'point'],
    rand,
  );
  // Walk-through: count the ends that stop at a dot, then the name.
  final endpoints = switch (kind) {
    LineFigureKind.line => 0,
    LineFigureKind.ray => 1,
    _ => 2,
  };
  return GeneratedQuestion(
    conceptId: 'identify_lines_rays_segments',
    prompt: 'What kind of figure is this?',
    diagram: LineFigureSpec(kind: kind),
    correctAnswer: answer,
    distractors: distractors,
    steps: [
      WalkthroughStep(
        prompt: 'How many ends stop at a dot? (An arrow keeps going.)',
        answer: '$endpoints',
        distractors: stepDistractors(const [0, 1, 2], answer: endpoints),
        entry: StepEntry.keypad,
        diagram: LineFigureSpec(kind: kind, endsMark: DiagramMark.asking),
      ),
      WalkthroughStep(
        prompt: switch (endpoints) {
          0 => 'No end stops: it goes on forever both ways. What is it?',
          1 => 'One end stops and the other goes on forever. What is it?',
          _ => 'Both ends stop at a dot. What is it?',
        },
        answer: answer,
        distractors: distractors,
        entry: StepEntry.choices,
        answerFormat: AnswerFormat.string,
        diagram: LineFigureSpec(kind: kind, endsMark: DiagramMark.worked),
      ),
    ],
    answerFormat: AnswerFormat.string,
    explanation: [
      switch (kind) {
        LineFigureKind.line =>
          'Arrows on both ends mean the figure extends forever — a line.',
        LineFigureKind.ray =>
          'A dot on one end and an arrow on the other — a ray.',
        LineFigureKind.segment =>
          'Dots on both ends — a line segment with two endpoints.',
        _ => '',
      },
    ],
  );
}

// ─────────────────────────────────────────────────────────────────────────
// parallel_perpendicular_lines (G4)
// ─────────────────────────────────────────────────────────────────────────

/// "Are these two lines parallel, perpendicular, or just intersecting?"
/// 3-way MC. CCSS 4.G.A.1.
GeneratedQuestion parallelPerpendicularLines(Random rand) {
  const pool = <LineFigureKind>[
    LineFigureKind.parallelLines,
    LineFigureKind.perpendicularLines,
    LineFigureKind.intersectingLines,
  ];
  final kind = pool[rand.nextInt(pool.length)];
  final answer = kind.displayName;
  final distractors = stringDistractorsFromPool(
    answer,
    // Pool of 4 so removing the correct one still leaves 3
    // distinct distractors.
    const ['parallel', 'perpendicular', 'intersecting', 'overlapping'],
    rand,
  );
  // Walk-through: do the lines meet? If they do, is it at a right angle?
  // Then the word.
  const asking = DiagramMark.asking;
  const worked = DiagramMark.worked;
  final meet = kind != LineFigureKind.parallelLines;
  WalkthroughStep yesNo(
    String prompt,
    LineFigureSpec diagram, {
    required bool isYes,
  }) => WalkthroughStep(
    prompt: prompt,
    answer: isYes ? 'Yes' : 'No',
    distractors: [if (isYes) 'No' else 'Yes'],
    entry: StepEntry.choices,
    answerFormat: AnswerFormat.string,
    diagram: diagram,
  );
  final steps = [
    yesNo(
      'The arrows mean the lines go on forever. Do they ever meet?',
      LineFigureSpec(kind: kind, linesMark: asking),
      isYes: meet,
    ),
    if (meet)
      yesNo(
        'Try the orange square where they meet. Is it a right angle?',
        LineFigureSpec(kind: kind, linesMark: worked, crossingMark: asking),
        isYes: kind == LineFigureKind.perpendicularLines,
      ),
    WalkthroughStep(
      prompt: switch (kind) {
        LineFigureKind.parallelLines =>
          'They never meet and stay the same distance apart. Which word '
              'fits best?',
        LineFigureKind.perpendicularLines =>
          'They meet at a right angle. Which word fits best?',
        _ => 'They meet, but not at a right angle. Which word fits best?',
      },
      answer: answer,
      distractors: distractors,
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: LineFigureSpec(
        kind: kind,
        linesMark: worked,
        crossingMark: meet ? worked : DiagramMark.none,
        gapMark: meet ? DiagramMark.none : worked,
      ),
    ),
  ];
  return GeneratedQuestion(
    conceptId: 'parallel_perpendicular_lines',
    // "best" matters: perpendicular lines are also intersecting, so a
    // plain "describe this pair" would have two true choices.
    prompt: 'Which word best describes this pair of lines?',
    diagram: LineFigureSpec(kind: kind),
    correctAnswer: answer,
    distractors: distractors,
    steps: steps,
    answerFormat: AnswerFormat.string,
    explanation: [
      switch (kind) {
        LineFigureKind.parallelLines =>
          'Parallel lines never meet and stay the same distance apart.',
        LineFigureKind.perpendicularLines =>
          'Perpendicular lines meet at a right angle (90°) — that is the '
              'best description, even though they do intersect.',
        LineFigureKind.intersectingLines =>
          'Intersecting lines cross at one point but not at a right angle.',
        _ => '',
      },
    ],
  );
}

// ─────────────────────────────────────────────────────────────────────────
// classify_2d_by_lines_angles (G4)
// ─────────────────────────────────────────────────────────────────────────

/// "Does this quadrilateral have all right angles?" — Yes/No
/// classification of a shape by its line/angle attributes.
/// CCSS 4.G.A.2.
///
/// Two question variants share the same pool (Yes/No + 2 confidence-
/// builder distractors):
///   - "all right angles?" — true for square + rectangle
///   - "all sides equal?"  — true for square + rhombus
GeneratedQuestion classify2dByLinesAngles(Random rand) {
  const quads = <ShapeKind>[
    ShapeKind.square,
    ShapeKind.rectangle,
    ShapeKind.parallelogram,
    ShapeKind.rhombus,
    ShapeKind.trapezoid,
  ];
  final kind = quads[rand.nextInt(quads.length)];
  // Question flavour: 0 = right angles, 1 = equal sides.
  final flavour = rand.nextInt(2);
  late final bool isTrue;
  late final String prompt;
  late final String reason;
  if (flavour == 0) {
    isTrue = kind == ShapeKind.square || kind == ShapeKind.rectangle;
    prompt = 'Does this quadrilateral have all right angles?';
    // Name the check — "it does" restated the verdict without saying
    // what to look at.
    reason = isTrue
        ? 'check each corner of the ${kind.displayName}: all four are '
              'square 90° corners.'
        : 'check each corner of the ${kind.displayName}: some corners '
              'are not square 90° corners.';
  } else {
    isTrue = kind == ShapeKind.square || kind == ShapeKind.rhombus;
    prompt = 'Does this quadrilateral have all sides the same length?';
    reason = isTrue
        ? 'compare the sides of the ${kind.displayName}: all four are '
              'the same length.'
        : 'compare the sides of the ${kind.displayName}: they are not '
              'all the same length.';
  }
  // Reasoned yes/no about the drawn shape — the filler choices were
  // never correct, and the explanation now talks about the shape ON
  // SCREEN rather than "a description".
  final answer = isTrue ? 'Yes' : 'No';
  // Walk-through: the check itself, made on the picture. For angles, a
  // square corner laid in each corner (count where it fits, then the
  // verdict); for sides, the measured lengths, which give the verdict
  // at once.
  const asking = DiagramMark.asking;
  const worked = DiagramMark.worked;
  List<DiagramMark> all(DiagramMark mark) => List.filled(4, mark);
  WalkthroughStep verdict(String stepPrompt, ShapeSpec diagram) =>
      WalkthroughStep(
        prompt: stepPrompt,
        answer: answer,
        distractors: [if (isTrue) 'No' else 'Yes'],
        entry: StepEntry.choices,
        answerFormat: AnswerFormat.string,
        diagram: diagram,
      );
  final fitting = isTrue ? 4 : 0;
  final steps = flavour == 0
      ? [
          WalkthroughStep(
            prompt:
                'The orange square shows a right angle. '
                'In how many corners does it fit exactly?',
            answer: '$fitting',
            distractors: stepDistractors(const [0, 2, 4], answer: fitting),
            entry: StepEntry.keypad,
            diagram: ShapeSpec(kind: kind, cornerMarks: all(asking)),
          ),
          verdict(
            isTrue
                ? 'All 4 corners fit the square. Does it have all right '
                      'angles?'
                : 'No corner fits the square. Does it have all right angles?',
            ShapeSpec(kind: kind, cornerMarks: all(worked)),
          ),
        ]
      : [
          verdict(
            'The sides are measured. Are all 4 the same length?',
            ShapeSpec(
              kind: kind,
              sideMarks: all(asking),
              sideLabels: [for (final u in kShapeSideUnits[kind]!) '$u'],
            ),
          ),
        ];
  return GeneratedQuestion(
    conceptId: 'classify_2d_by_lines_angles',
    prompt: prompt,
    diagram: ShapeSpec(kind: kind),
    correctAnswer: answer,
    distractors: [if (isTrue) 'No' else 'Yes'],
    steps: steps,
    answerFormat: AnswerFormat.string,
    explanation: ['${isTrue ? 'Yes' : 'No'} — $reason'],
  );
}
