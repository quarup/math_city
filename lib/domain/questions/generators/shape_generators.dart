import 'dart:math';

import 'package:math_city/domain/questions/diagram_spec.dart';
import 'package:math_city/domain/questions/distractors.dart';
import 'package:math_city/domain/questions/generated_question.dart';

/// Shape-widget generators:
///   K-G2 recognition — identify_shape_2d, identify_shape_3d,
///                      shape_attributes_basic, identify_polygons.
///   G3-G8 classification / properties — classify_quadrilaterals,
///                      line_of_symmetry, classify_2d_hierarchy,
///                      pythagorean_apply_3d.

// ─────────────────────────────────────────────────────────────────────────
// identify_shape_2d (K)
// ─────────────────────────────────────────────────────────────────────────

/// The pool of 2D kinds that kindergarten kids should recognize by
/// name. Triangles are collapsed to a single "triangle" answer in the
/// display, but four visual variants appear so the kid learns that
/// "triangle" isn't just one specific picture.
const List<ShapeKind> _shapes2dPool = [
  ShapeKind.circle,
  ShapeKind.triangleEquilateral,
  ShapeKind.triangleIsosceles,
  ShapeKind.triangleScalene,
  ShapeKind.square,
  ShapeKind.rectangle,
  ShapeKind.pentagon,
  ShapeKind.hexagon,
];

const List<String> _displayNames2d = [
  'circle',
  'triangle',
  'square',
  'rectangle',
  'pentagon',
  'hexagon',
];

/// "What is this shape?" — pick a 2D kind, render it, MC over the six
/// kindergarten-grade 2D names. CCSS K.G.A.2.
GeneratedQuestion identifyShape2d(Random rand) {
  final kind = _shapes2dPool[rand.nextInt(_shapes2dPool.length)];
  final answer = kind.displayName;
  final distractors = stringDistractorsFromPool(answer, _displayNames2d, rand);
  // Walk-through: the feature that decides the name (no corners; how many
  // sides; for 4 sides, whether they are all the same length), then the
  // name.
  WalkthroughStep nameStep(String prompt, ShapeSpec diagram) => WalkthroughStep(
    prompt: prompt,
    answer: answer,
    distractors: distractors,
    entry: StepEntry.choices,
    answerFormat: AnswerFormat.string,
    diagram: diagram,
  );
  final sides = kind.sideCount;
  final steps = switch (answer) {
    'circle' => [
      _yesNoStep(
        'Look around the edge. Does this shape have any corners?',
        isYes: false,
        diagram: ShapeSpec(kind: kind, outlineMark: DiagramMark.asking),
      ),
      nameStep(
        'It is round, with no corners. What is its name?',
        ShapeSpec(kind: kind, outlineMark: DiagramMark.worked),
      ),
    ],
    'square' || 'rectangle' => [
      _countSidesStep(kind),
      _yesNoStep(
        'It has 4 sides. Are all 4 the same length?',
        isYes: answer == 'square',
        diagram: ShapeSpec(
          kind: kind,
          sideMarks: _marks(sides, DiagramMark.asking),
        ),
      ),
      nameStep(
        answer == 'square'
            ? '4 sides, all the same length. What is its name?'
            : '4 sides: 2 long and 2 short. What is its name?',
        ShapeSpec(kind: kind, sideMarks: _marks(sides, DiagramMark.worked)),
      ),
    ],
    _ => [
      _countSidesStep(kind),
      nameStep(
        'It has $sides sides, and ${_sidesPrefix[sides]}. What is its name?',
        _sidesCounted(kind),
      ),
    ],
  };
  return GeneratedQuestion(
    conceptId: 'identify_shape_2d',
    prompt: 'What is the name of this shape?',
    diagram: ShapeSpec(kind: kind),
    correctAnswer: answer,
    distractors: distractors,
    steps: steps,
    answerFormat: AnswerFormat.string,
    explanation: [
      switch (answer) {
        'circle' => 'It is perfectly round with no corners — a circle.',
        'triangle' => 'It has 3 sides and 3 corners — a triangle.',
        'square' => '4 equal sides and 4 square corners — a square.',
        'rectangle' =>
          '4 square corners, with 2 long and 2 short sides — a rectangle.',
        'pentagon' => 'It has 5 sides — a pentagon.',
        _ => 'It has 6 sides — a hexagon.',
      },
    ],
  );
}

// Walk-through helpers shared by the shape generators below.

List<DiagramMark> _marks(int n, DiagramMark mark) => List.filled(n, mark);

/// What the start of a polygon's name says about its sides.
const Map<int, String> _sidesPrefix = {
  3: '"tri" means three',
  4: '"quad" means four',
  5: '"penta" means five',
  6: '"hexa" means six',
};

/// [kind] with its sides counted: green, numbered 1 to n.
ShapeSpec _sidesCounted(ShapeKind kind) => ShapeSpec(
  kind: kind,
  sideMarks: _marks(kind.sideCount, DiagramMark.worked),
  sideLabels: [for (var i = 1; i <= kind.sideCount; i++) '$i'],
);

/// "How many sides?", counted off the picture: every side orange, the
/// first one numbered so the kid has a place to start and to stop.
WalkthroughStep _countSidesStep(ShapeKind kind, {bool cornerUp = false}) {
  final n = kind.sideCount;
  return WalkthroughStep(
    prompt: 'Start at side 1 and count. How many sides?',
    answer: '$n',
    distractors: stepDistractors([n + 1, n - 1], answer: n),
    entry: StepEntry.keypad,
    diagram: ShapeSpec(
      kind: kind,
      cornerUp: cornerUp,
      sideMarks: _marks(n, DiagramMark.asking),
      sideLabels: const ['1'],
    ),
  );
}

WalkthroughStep _yesNoStep(
  String prompt, {
  required bool isYes,
  required DiagramSpec diagram,
}) => WalkthroughStep(
  prompt: prompt,
  answer: isYes ? 'Yes' : 'No',
  distractors: [if (isYes) 'No' else 'Yes'],
  entry: StepEntry.choices,
  answerFormat: AnswerFormat.string,
  diagram: diagram,
);

/// A quadrilateral with a square corner laid in each corner (asking) or
/// with what that found (worked), and optionally its measured sides.
ShapeSpec _quadChecked(
  ShapeKind kind, {
  DiagramMark corners = DiagramMark.none,
  DiagramMark sides = DiagramMark.none,
  bool lengths = false,
}) => ShapeSpec(
  kind: kind,
  cornerMarks: _marks(4, corners),
  sideMarks: _marks(4, sides),
  sideLabels: [
    if (lengths)
      for (final u in kShapeSideUnits[kind]!) '$u',
  ],
);

// ─────────────────────────────────────────────────────────────────────────
// identify_shape_3d (K)
// ─────────────────────────────────────────────────────────────────────────

const List<ShapeKind> _shapes3dPool = [
  ShapeKind.cube,
  ShapeKind.sphere,
  ShapeKind.cylinder,
  ShapeKind.cone,
];

const List<String> _displayNames3d = ['cube', 'sphere', 'cylinder', 'cone'];

/// "What is this 3D shape?" — show one of cube/sphere/cylinder/cone in
/// schematic 2D outline, MC over the four kindergarten 3D names.
/// CCSS K.G.A.3.
GeneratedQuestion identifyShape3d(Random rand) {
  final kind = _shapes3dPool[rand.nextInt(_shapes3dPool.length)];
  final answer = kind.displayName;
  // _displayNames3d has exactly 4 entries (cube/sphere/cylinder/cone)
  // so removing the correct one always leaves 3 distinct distractors.
  final distractors = stringDistractorsFromPool(answer, _displayNames3d, rand);
  // Walk-through: look at the flat faces (what shape, how many, any at
  // all), then the name.
  const asking = DiagramMark.asking;
  const worked = DiagramMark.worked;
  WalkthroughStep flatEnds(int n) => WalkthroughStep(
    prompt: 'Count the orange flat faces. How many are there?',
    answer: '$n',
    distractors: stepDistractors([3 - n, 0, 3], answer: n),
    entry: StepEntry.keypad,
    diagram: ShapeSpec(kind: kind, faceMark: asking),
  );
  final feature = switch (kind) {
    ShapeKind.cube => WalkthroughStep(
      prompt: 'Look at the orange face. What shape is it?',
      answer: 'square',
      distractors: const ['circle', 'triangle'],
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: ShapeSpec(kind: kind, faceMark: asking),
    ),
    ShapeKind.sphere => _yesNoStep(
      'Does this shape have any flat faces?',
      isYes: false,
      diagram: ShapeSpec(kind: kind, outlineMark: asking),
    ),
    ShapeKind.cylinder => flatEnds(2),
    _ => flatEnds(1),
  };
  final steps = [
    feature,
    WalkthroughStep(
      prompt: switch (kind) {
        ShapeKind.cube => 'Every face is a flat square. What is its name?',
        ShapeKind.sphere => 'Round all over, like a ball. What is its name?',
        ShapeKind.cylinder =>
          'Two flat circle ends and a curved side. What is its name?',
        _ => 'One flat circle end, rising to a point. What is its name?',
      },
      answer: answer,
      distractors: distractors,
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: ShapeSpec(
        kind: kind,
        faceMark: kind == ShapeKind.sphere ? DiagramMark.none : worked,
        outlineMark: kind == ShapeKind.sphere ? worked : DiagramMark.none,
      ),
    ),
  ];
  return GeneratedQuestion(
    conceptId: 'identify_shape_3d',
    prompt: 'What is the name of this 3D shape?',
    diagram: ShapeSpec(kind: kind),
    correctAnswer: answer,
    distractors: distractors,
    steps: steps,
    answerFormat: AnswerFormat.string,
    explanation: [
      switch (answer) {
        'cube' => 'All flat square faces — a cube.',
        'sphere' => 'Perfectly round all over, like a ball — a sphere.',
        'cylinder' => 'Two flat circle ends with a curved side — a cylinder.',
        _ => 'One flat circle end rising to a point — a cone.',
      },
    ],
  );
}

// ─────────────────────────────────────────────────────────────────────────
// shape_attributes_basic (G1)
// ─────────────────────────────────────────────────────────────────────────

/// "How many sides does this shape have?" Drawn as a regular polygon
/// with N sides ∈ {3, 4, 5, 6, 8} so the kid sees a clean figure with
/// no visual ambiguity. Misconception distractor: ±1 (kids miscount
/// corners). CCSS 1.G.A.1.
GeneratedQuestion shapeAttributesBasic(Random rand) {
  // Heptagon (7) is excluded — not part of the K-G1 curriculum
  // vocabulary; including it would just generate "answer 7" without
  // anchoring to a named shape kids would recognize later.
  const sidesPool = <int>[3, 4, 5, 6, 8];
  final n = sidesPool[rand.nextInt(sidesPool.length)];
  return GeneratedQuestion(
    conceptId: 'shape_attributes_basic',
    prompt: 'How many sides does this shape have?',
    diagram: PolygonSpec(sides: n),
    correctAnswer: '$n',
    // Misconception: kids often miscount by ±1, especially on hexagons
    // and octagons. integerDistractors already biases toward ±1.
    distractors: integerDistractors(n, rand),
    // Walk-through: counting is the whole question, so one step shows how
    // not to lose count: the sides stand out and the first is numbered.
    steps: [
      _countSidesStep(
        switch (n) {
          3 => ShapeKind.triangleEquilateral,
          4 => ShapeKind.square,
          5 => ShapeKind.pentagon,
          6 => ShapeKind.hexagon,
          _ => ShapeKind.octagon,
        },
        cornerUp: true,
      ),
    ],
    explanation: ['Count the sides one by one — there are $n.'],
  );
}

// ─────────────────────────────────────────────────────────────────────────
// identify_polygons (G2)
// ─────────────────────────────────────────────────────────────────────────

/// "What kind of polygon is this?" — distinguishes triangle / quad /
/// pentagon / hexagon by name, drawn from a wider pool than
/// `identify_shape_2d` so the kid practises mapping side-count to a
/// formal name. CCSS 2.G.A.1.
GeneratedQuestion identifyPolygons(Random rand) {
  // Each row: (kind, formal polygon name).
  const pool = <(ShapeKind, String)>[
    (ShapeKind.triangleRight, 'triangle'),
    (ShapeKind.triangleEquilateral, 'triangle'),
    (ShapeKind.triangleIsosceles, 'triangle'),
    (ShapeKind.triangleScalene, 'triangle'),
    (ShapeKind.square, 'quadrilateral'),
    (ShapeKind.rectangle, 'quadrilateral'),
    (ShapeKind.parallelogram, 'quadrilateral'),
    (ShapeKind.rhombus, 'quadrilateral'),
    (ShapeKind.trapezoid, 'quadrilateral'),
    (ShapeKind.pentagon, 'pentagon'),
    (ShapeKind.hexagon, 'hexagon'),
  ];
  final row = pool[rand.nextInt(pool.length)];
  final kind = row.$1;
  final answer = row.$2;
  final distractors = stringDistractorsFromPool(
    answer,
    const ['triangle', 'quadrilateral', 'pentagon', 'hexagon'],
    rand,
  );
  final sides = kind.sideCount;
  return GeneratedQuestion(
    conceptId: 'identify_polygons',
    prompt: 'What kind of polygon is this?',
    diagram: ShapeSpec(kind: kind),
    correctAnswer: answer,
    distractors: distractors,
    // Walk-through: count the sides, then the name that says that number.
    steps: [
      _countSidesStep(kind),
      WalkthroughStep(
        prompt:
            'It has $sides sides, and ${_sidesPrefix[sides]}. '
            'What is its name?',
        answer: answer,
        distractors: distractors,
        entry: StepEntry.choices,
        answerFormat: AnswerFormat.string,
        diagram: _sidesCounted(kind),
      ),
    ],
    answerFormat: AnswerFormat.string,
    explanation: [
      'This polygon has ${kind.sideCount} sides, so it is a $answer.',
    ],
  );
}

// ─────────────────────────────────────────────────────────────────────────
// classify_quadrilaterals (G3)
// ─────────────────────────────────────────────────────────────────────────

/// "What is the most specific name for this quadrilateral?" — five
/// specific quad names (square / rectangle / parallelogram / rhombus /
/// trapezoid). Drawn at the canonical orientation for each so kids can
/// rely on a stable visual cue. CCSS 3.G.A.1.
///
/// The prompt asks for the MOST SPECIFIC name because the hierarchy makes
/// broader names true too: a square is also a rectangle, a rhombus and a
/// parallelogram, so "what kind is this?" would have three of the four
/// choices correct.
GeneratedQuestion classifyQuadrilaterals(Random rand) {
  const pool = <ShapeKind>[
    ShapeKind.square,
    ShapeKind.rectangle,
    ShapeKind.parallelogram,
    ShapeKind.rhombus,
    ShapeKind.trapezoid,
  ];
  const squareNote =
      'That is also a rectangle, a rhombus and a parallelogram — but '
      '"square" says the most about it.';
  const parallelogramNote =
      'Two pairs of parallel sides, no right angles, and the sides are '
      'not all equal — a parallelogram.';
  const explanations = <ShapeKind, List<String>>{
    ShapeKind.square: [
      'All 4 sides are equal AND all 4 angles are right angles.',
      squareNote,
    ],
    ShapeKind.rectangle: [
      '4 right angles, but the sides are not all equal.',
      'It is also a parallelogram, but "rectangle" is more specific.',
    ],
    ShapeKind.parallelogram: [parallelogramNote],
    ShapeKind.rhombus: [
      'All 4 sides are equal but there are no right angles.',
      'It is also a parallelogram, but "rhombus" is more specific.',
    ],
    ShapeKind.trapezoid: [
      'Exactly one pair of parallel sides — a trapezoid.',
    ],
  };
  final kind = pool[rand.nextInt(pool.length)];
  final answer = kind.displayName;
  final distractors = stringDistractorsFromPool(
    answer,
    const ['square', 'rectangle', 'parallelogram', 'rhombus', 'trapezoid'],
    rand,
  );
  // Walk-through: the two checks that tell the names apart (right angles?
  // all sides equal?), then the name. A trapezoid is told by its parallel
  // sides instead: one pair is, the other is not. A parallelogram fails both
  // checks just as a trapezoid would, so its last step names the parallel
  // sides too.
  const asking = DiagramMark.asking;
  const worked = DiagramMark.worked;
  const none = DiagramMark.none;
  final rightAngles = kind == ShapeKind.square || kind == ShapeKind.rectangle;
  final equalSides = kind == ShapeKind.square || kind == ShapeKind.rhombus;
  WalkthroughStep nameStep(String prompt, ShapeSpec diagram) => WalkthroughStep(
    prompt: prompt,
    answer: answer,
    distractors: distractors,
    entry: StepEntry.choices,
    answerFormat: AnswerFormat.string,
    diagram: diagram,
  );
  final steps = kind == ShapeKind.trapezoid
      ? [
          _yesNoStep(
            'Look at the two orange sides. Are they parallel?',
            isYes: true,
            diagram: ShapeSpec(
              kind: kind,
              sideMarks: const [asking, none, asking, none],
            ),
          ),
          _yesNoStep(
            'Now the other two sides. Are they parallel?',
            isYes: false,
            diagram: ShapeSpec(
              kind: kind,
              sideMarks: const [worked, asking, worked, asking],
            ),
          ),
          nameStep(
            'Exactly one pair of parallel sides. What is the most specific '
            'name?',
            ShapeSpec(
              kind: kind,
              sideMarks: const [worked, none, worked, none],
            ),
          ),
        ]
      : [
          _yesNoStep(
            'Try the orange square in each corner. Are all 4 right angles?',
            isYes: rightAngles,
            diagram: _quadChecked(kind, corners: asking),
          ),
          _yesNoStep(
            'The sides are measured. Are all 4 the same length?',
            isYes: equalSides,
            diagram: _quadChecked(
              kind,
              corners: worked,
              sides: asking,
              lengths: true,
            ),
          ),
          nameStep(
            switch (kind) {
              ShapeKind.square =>
                '4 right angles and 4 equal sides. What is the most specific '
                    'name?',
              ShapeKind.rectangle =>
                '4 right angles, but the sides are not all equal. What is the '
                    'most specific name?',
              ShapeKind.rhombus =>
                '4 equal sides, but no right angles. What is the most specific '
                    'name?',
              _ =>
                'Opposite sides are parallel, but not all equal. No right '
                    'angles. Most specific name?',
            },
            _quadChecked(kind, corners: worked, sides: worked, lengths: true),
          ),
        ];
  return GeneratedQuestion(
    conceptId: 'classify_quadrilaterals',
    prompt: 'What is the most specific name for this quadrilateral?',
    diagram: ShapeSpec(kind: kind),
    correctAnswer: answer,
    distractors: distractors,
    steps: steps,
    answerFormat: AnswerFormat.string,
    explanation: explanations[kind]!,
  );
}

// ─────────────────────────────────────────────────────────────────────────
// line_of_symmetry (G4)
// ─────────────────────────────────────────────────────────────────────────

/// Lines-of-symmetry count for each shape kind we draw, at the
/// canonical orientation the Shape widget renders. Circle is excluded
/// (infinite) so the answer pool stays a clean integer.
const Map<ShapeKind, int> _symmetryCounts = {
  ShapeKind.triangleEquilateral: 3,
  ShapeKind.triangleIsosceles: 1,
  ShapeKind.triangleScalene: 0,
  // The right triangle as we draw it (right angle at the bottom-left,
  // legs equal? no — the canonical shape has unequal legs) is
  // effectively scalene → 0 lines of symmetry.
  ShapeKind.triangleRight: 0,
  ShapeKind.square: 4,
  ShapeKind.rectangle: 2,
  ShapeKind.parallelogram: 0,
  ShapeKind.rhombus: 2,
  // Our trapezoid is an isosceles trapezoid (vertices symmetric about
  // the vertical centreline) → 1 line of symmetry.
  ShapeKind.trapezoid: 1,
  ShapeKind.pentagon: 5,
  ShapeKind.hexagon: 6,
  ShapeKind.octagon: 8,
};

/// "How many lines of symmetry does this shape have?" — integer
/// answer. Pool spans 0..8 across the supported kinds. CCSS 4.G.A.3.
String _symmetryLine(String shape, int n) =>
    'This $shape (as drawn) has $n line${n == 1 ? '' : 's'} of symmetry.';

/// The lines of symmetry of each shape as the Shape widget draws it, as
/// pairs of outline points (see `ShapeFold`: even numbers are corners, odd
/// numbers the middles of sides).
List<(int, int)> _symmetryFolds(ShapeKind kind) => switch (kind) {
  ShapeKind.triangleEquilateral => const [(4, 1), (0, 3), (2, 5)],
  ShapeKind.triangleIsosceles => const [(4, 1)],
  ShapeKind.square => const [(1, 5), (3, 7), (0, 4), (2, 6)],
  ShapeKind.rectangle => const [(1, 5), (3, 7)],
  ShapeKind.rhombus => const [(0, 4), (2, 6)],
  ShapeKind.trapezoid => const [(1, 5)],
  // A regular polygon: each outline point pairs with the one opposite.
  ShapeKind.pentagon || ShapeKind.hexagon || ShapeKind.octagon => [
    for (var k = 0; k < kind.sideCount; k++) (k, k + kind.sideCount),
  ],
  _ => const [],
};

/// The fold the walk-through tries first: the one kids get wrong where
/// there is one (a square's diagonal works, a rectangle's does not), else
/// the most natural one.
const Map<ShapeKind, (int, int)> _foldToTry = {
  ShapeKind.triangleEquilateral: (4, 1),
  ShapeKind.triangleIsosceles: (4, 1),
  ShapeKind.triangleScalene: (4, 1),
  ShapeKind.triangleRight: (0, 3),
  ShapeKind.square: (0, 4),
  ShapeKind.rectangle: (0, 4),
  ShapeKind.parallelogram: (1, 5),
  ShapeKind.rhombus: (0, 4),
  ShapeKind.trapezoid: (1, 5),
  ShapeKind.pentagon: (0, 5),
  ShapeKind.hexagon: (0, 6),
  ShapeKind.octagon: (1, 9),
};

GeneratedQuestion lineOfSymmetry(Random rand) {
  final pool = _symmetryCounts.keys.toList();
  final kind = pool[rand.nextInt(pool.length)];
  final n = _symmetryCounts[kind]!;
  final distractors = integerDistractors(n, rand);
  // Walk-through: fold the shape along one line and see whether the
  // halves match (the fold a kid is most likely to get wrong for this
  // shape), then count every fold that works.
  final (tryFrom, tryTo) = _foldToTry[kind]!;
  final fits = _symmetryFolds(kind).any(
    (f) => f == (tryFrom, tryTo) || f == (tryTo, tryFrom),
  );
  final steps = [
    _yesNoStep(
      'Fold on the dashed line. Do the two halves match?',
      isYes: fits,
      diagram: ShapeSpec(
        kind: kind,
        folds: [ShapeFold(tryFrom, tryTo, showFolded: true)],
      ),
    ),
    WalkthroughStep(
      prompt: n == 0
          ? 'No fold makes the halves match. How many lines of symmetry '
                'does it have?'
          : n == 1
          ? 'No other fold works. How many lines of symmetry does it have?'
          : fits
          ? 'Every dashed fold makes matching halves. How many lines of '
                'symmetry?'
          : 'That fold fails. Only the dashed folds work. How many lines of '
                'symmetry?',
      answer: '$n',
      distractors: distractors,
      diagram: ShapeSpec(
        kind: kind,
        folds: [
          for (final (i, (from, to)) in _symmetryFolds(kind).indexed)
            ShapeFold(
              from,
              to,
              mark: n == 1 ? DiagramMark.worked : DiagramMark.asking,
              // Numbered, so that a line is counted once and not once per
              // end.
              label: n == 1 ? null : '${i + 1}',
            ),
        ],
      ),
    ),
  ];
  assert(_symmetryFolds(kind).length == n, 'folds of $kind');
  return GeneratedQuestion(
    conceptId: 'line_of_symmetry',
    prompt: 'How many lines of symmetry does this shape have?',
    diagram: ShapeSpec(kind: kind),
    correctAnswer: '$n',
    distractors: distractors,
    steps: steps,
    explanation: [_symmetryLine(kind.displayName, n)],
  );
}

// ─────────────────────────────────────────────────────────────────────────
// classify_2d_hierarchy (G5)
// ─────────────────────────────────────────────────────────────────────────

/// "Is every {child} also a {parent}?" — true/false hierarchy items.
/// CCSS 5.G.B.4. The diagram shows an instance of the *child* shape so
/// the kid sees a concrete example. Pool covers the classic quad-
/// hierarchy facts.
GeneratedQuestion classify2dHierarchy(Random rand) {
  // (childKind, childWord, parentWord, isTrue).
  const facts = <(ShapeKind, String, String, bool)>[
    (ShapeKind.square, 'square', 'rectangle', true),
    (ShapeKind.square, 'square', 'parallelogram', true),
    (ShapeKind.square, 'square', 'rhombus', true),
    (ShapeKind.rectangle, 'rectangle', 'parallelogram', true),
    (ShapeKind.rectangle, 'rectangle', 'square', false),
    (ShapeKind.rhombus, 'rhombus', 'parallelogram', true),
    (ShapeKind.rhombus, 'rhombus', 'square', false),
    (ShapeKind.parallelogram, 'parallelogram', 'rectangle', false),
    (ShapeKind.parallelogram, 'parallelogram', 'rhombus', false),
    (ShapeKind.trapezoid, 'trapezoid', 'parallelogram', false),
  ];
  final fact = facts[rand.nextInt(facts.length)];
  final (kind, child, parent, isTrue) = fact;
  final answer = isTrue ? 'True' : 'False';
  // Walk-through: what the bigger family needs, checked on the shape that
  // is drawn, then the verdict. For "is a square" the check is the one
  // the shape fails. Parallel sides are checked a pair at a time: one pair
  // is given, the other is the one that tells a trapezoid apart.
  const asking = DiagramMark.asking;
  const worked = DiagramMark.worked;
  final check = switch (parent) {
    'rectangle' => 0,
    'rhombus' => 1,
    'square' => child == 'rectangle' ? 1 : 0,
    _ => 2,
  };
  final need = const [
    '4 right angles',
    '4 equal sides',
    '2 pairs of parallel sides',
  ][check];
  ShapeSpec checked(DiagramMark mark) => switch (check) {
    0 => _quadChecked(kind, corners: mark),
    1 => _quadChecked(kind, sides: mark, lengths: true),
    _ => ShapeSpec(
      kind: kind,
      sideMarks: [
        for (var i = 0; i < 4; i++)
          i.isEven
              ? worked
              // What was found stays green; sides that turned out not to be
              // parallel go back to plain.
              : mark == worked && !isTrue
              ? DiagramMark.none
              : mark,
      ],
    ),
  };
  final steps = [
    _yesNoStep(
      check == 2
          ? 'The green sides are parallel. In every $child, are the orange '
                'sides parallel too?'
          : 'A $parent needs $need. Does every $child have them?',
      isYes: isTrue,
      diagram: checked(asking),
    ),
    WalkthroughStep(
      prompt: check == 2
          ? 'So, True or False: every $child is a $parent ($need).'
          : 'So, True or False: every $child is a $parent.',
      answer: answer,
      distractors: [if (isTrue) 'False' else 'True'],
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: checked(worked),
    ),
  ];
  return GeneratedQuestion(
    conceptId: 'classify_2d_hierarchy',
    prompt: 'True or False: every $child is a $parent.',
    diagram: ShapeSpec(kind: kind),
    correctAnswer: answer,
    steps: steps,
    // A "True or False" prompt gets exactly True and False — padding
    // with 'Only sometimes'/'Cannot tell' contradicted the binary
    // framing.
    distractors: [if (isTrue) 'False' else 'True'],
    answerFormat: AnswerFormat.string,
    explanation: [
      if (isTrue)
        'Every $child meets the defining attributes of a $parent.'
      else
        'Not every $child fits — they fail a defining attribute of a $parent.',
    ],
  );
}

// ─────────────────────────────────────────────────────────────────────────
// pythagorean_apply_3d (G8)
// ─────────────────────────────────────────────────────────────────────────

/// 3D Pythagorean triples (l, w, h, body diagonal) where
/// l² + w² + h² is a perfect square — the body diagonal is an integer.
/// All four corners ≥ 1. Kept small so the kid can compute by hand.
const List<(int, int, int, int)> _pyth3dTriples = [
  (1, 2, 2, 3),
  (2, 3, 6, 7),
  (1, 4, 8, 9),
  (4, 4, 7, 9),
  (4, 8, 8, 12),
  (2, 6, 9, 11),
  (3, 4, 12, 13),
  (1, 6, 18, 19),
  (6, 6, 7, 11),
];

/// "A box has length l, width w, height h. What is the length of the
/// diagonal from one corner to the opposite corner?" — answer
/// √(l² + w² + h²). CCSS 8.G.B.8.
///
/// The diagram is a schematic cube (the Shape widget doesn't yet take
/// box dimensions); the numbers in the prompt do the visual work.
GeneratedQuestion pythagoreanApply3d(Random rand) {
  final t = _pyth3dTriples[rand.nextInt(_pyth3dTriples.length)];
  final (l, w, h, d) = t;
  // Walk-through: square each edge, add, then find the number whose
  // square that is. The squares collect in a line under the box.
  const asking = DiagramMark.asking;
  const worked = DiagramMark.worked;
  final sumOfSquares = l * l + w * w + h * h;
  // The box with the first [done] edges squared; [now] is the edge being
  // squared (0 length, 1 width, 2 height), if any.
  Box3DSpec squaring(int done, {int? now}) {
    DiagramMark edgeMark(int i) => i == now
        ? asking
        : i < done
        ? worked
        : DiagramMark.none;
    final edges = [l, w, h];
    return Box3DSpec(
      length: l,
      width: w,
      height: h,
      lengthMark: edgeMark(0),
      widthMark: edgeMark(1),
      heightMark: edgeMark(2),
      caption: [
        for (var i = 0; i < 3; i++) ...[
          if (i > 0) const WorkLine(' + '),
          if (i < done)
            WorkLine('${edges[i] * edges[i]}', mark: worked)
          else
            WorkLine('${edges[i]}²', mark: edgeMark(i)),
        ],
        if (done == 3 && now == null)
          const WorkLine(' = ?', mark: asking)
        else
          const WorkLine(' = diagonal²'),
      ],
    );
  }

  return GeneratedQuestion(
    conceptId: 'pythagorean_apply_3d',
    prompt:
        'A rectangular box has the dimensions shown. What is the length '
        'of the diagonal from one corner to the opposite corner?',
    diagram: Box3DSpec(length: l, width: w, height: h),
    correctAnswer: '$d',
    // Misconception: kids often forget the third dimension and compute
    // √(l² + w²) instead. Surface a magnitude-near distractor.
    distractors: integerDistractorsWith(
      d,
      rand,
      misconception: d - 1,
    ),
    explanation: [
      'Use the 3D Pythagorean theorem: diagonal = √($l² + $w² + $h²) = $d.',
    ],
    steps: [
      WalkthroughStep(
        prompt: 'Square each edge. Start with the length: what is $l × $l?',
        answer: '${l * l}',
        distractors: stepDistractors([2 * l, l + 2], answer: l * l),
        diagram: squaring(0, now: 0),
      ),
      WalkthroughStep(
        prompt: 'Now the width. What is $w × $w?',
        answer: '${w * w}',
        distractors: stepDistractors([2 * w, w + 2], answer: w * w),
        diagram: squaring(1, now: 1),
      ),
      WalkthroughStep(
        prompt: 'Now the height. What is $h × $h?',
        answer: '${h * h}',
        distractors: stepDistractors([2 * h, h + 2], answer: h * h),
        diagram: squaring(2, now: 2),
      ),
      WalkthroughStep(
        prompt: 'Add the three squares. What do they make?',
        answer: '$sumOfSquares',
        distractors: stepDistractors([
          l * l + w * w,
          l + w + h,
          sumOfSquares + 10,
        ], answer: sumOfSquares),
        diagram: squaring(3),
      ),
      WalkthroughStep(
        prompt:
            'The diagonal times itself is $sumOfSquares. '
            'How long is the diagonal?',
        answer: '$d',
        distractors: stepDistractors([d - 1, d + 1, l + w + h], answer: d),
        diagram: Box3DSpec(
          length: l,
          width: w,
          height: h,
          lengthMark: worked,
          widthMark: worked,
          heightMark: worked,
          diagonalMark: asking,
          diagonalLabel: '?',
          caption: [
            WorkLine(
              '${l * l} + ${w * w} + ${h * h} = $sumOfSquares',
              mark: worked,
            ),
          ],
        ),
      ),
    ],
  );
}
