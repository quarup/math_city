import 'dart:math';

import 'package:math_city/domain/questions/diagram_spec.dart';
import 'package:math_city/domain/questions/distractors.dart';
import 'package:math_city/domain/questions/generated_question.dart';

/// G1 + G7 geometry generators that ride on existing widgets:
///   compose_shapes (G1, Shape),
///   cross_section_3d (G7, Shape),
///   scale_drawing (G7, text-only / Shape).

// ─────────────────────────────────────────────────────────────────────────
// compose_shapes (G1)
// ─────────────────────────────────────────────────────────────────────────

/// "This {result} is cut into two pieces that are the same. What shape is
/// each piece?" The diagram renders the *result* shape with the cut
/// dashed across it. CCSS 1.G.A.2.
///
/// Hardcoded compositions:
///   - Rectangle composed of 2 squares (side-by-side)
///   - Hexagon composed of 2 trapezoids (cut through the top and bottom
///     corners)
///   - Rhombus composed of 2 triangles (cut between the side corners)
///   - Square composed of 2 right triangles (along the diagonal)
///
/// The cut is drawn, so a Grade 1 child names the pieces they can see
/// rather than imagining the split.
const List<(ShapeKind, String)> _compositions = [
  (ShapeKind.rectangle, 'square'),
  (ShapeKind.hexagon, 'trapezoid'),
  (ShapeKind.rhombus, 'triangle'),
  (ShapeKind.square, 'triangle'),
];

GeneratedQuestion composeShapes(Random rand) {
  final c = _compositions[rand.nextInt(_compositions.length)];
  final resultName = c.$1.displayName;
  final partName = c.$2;
  final questionDistractors = stringDistractorsFromPool(
    partName,
    [
      'square',
      // A square is a rectangle too, so it can't be a wrong answer.
      if (partName != 'square') 'rectangle',
      'triangle',
      'trapezoid',
      'hexagon',
      'circle',
    ],
    rand,
  );
  // Walk-through: count the sides of one piece (the cut is one of them),
  // then name it.
  final partSides = partName == 'triangle' ? 3 : 4;
  final partLook = switch (partName) {
    'square' => '4 sides, all the same length.',
    'trapezoid' => '4 sides, and two of them slant.',
    _ => '3 sides.',
  };
  return GeneratedQuestion(
    conceptId: 'compose_shapes',
    prompt:
        'This $resultName is cut into two pieces that are the same. '
        'What shape is each piece?',
    diagram: ShapeSpec(kind: c.$1, showHalvingCut: true),
    correctAnswer: partName,
    distractors: questionDistractors,
    steps: [
      WalkthroughStep(
        prompt:
            'How many sides does the orange piece have? '
            'Count the dashed cut too.',
        answer: '$partSides',
        entry: StepEntry.keypad,
        diagram: ShapeSpec(
          kind: c.$1,
          showHalvingCut: true,
          pieceMark: DiagramMark.asking,
        ),
      ),
      WalkthroughStep(
        prompt: '$partLook What shape is it?',
        answer: partName,
        distractors: questionDistractors,
        entry: StepEntry.choices,
        answerFormat: AnswerFormat.string,
        diagram: ShapeSpec(
          kind: c.$1,
          showHalvingCut: true,
          pieceMark: DiagramMark.asking,
        ),
      ),
    ],
    answerFormat: AnswerFormat.string,
    explanation: [
      'Each piece is a $partName.',
      'Two ${partName}s that are the same, put together, make a $resultName.',
    ],
  );
}

// ─────────────────────────────────────────────────────────────────────────
// cross_section_3d (G7)
// ─────────────────────────────────────────────────────────────────────────

/// "If you slice {solid} horizontally, what 2D shape do you see at
/// the cut?" CCSS 7.G.A.3.
///
/// Hardcoded for the 4 K-grade 3D solids we draw plus a `cube` cut
/// diagonally (skipped to keep answers clean). Horizontal cuts only.
const List<(ShapeKind, String)> _crossSections = [
  (ShapeKind.cube, 'square'),
  (ShapeKind.cylinder, 'circle'),
  (ShapeKind.cone, 'circle'),
  (ShapeKind.sphere, 'circle'),
];

GeneratedQuestion crossSection3d(Random rand) {
  final c = _crossSections[rand.nextInt(_crossSections.length)];
  final solidName = c.$1.displayName;
  final sliceName = c.$2;
  final questionDistractors = stringDistractorsFromPool(
    sliceName,
    [
      'square',
      'circle',
      'triangle',
      // A square is a rectangle too, so it can't be a wrong answer.
      if (sliceName == 'square') 'hexagon' else 'rectangle',
    ],
    rand,
  );
  // Walk-through: picture the cut from above and look at its edge.
  final round = sliceName == 'circle';
  final cut = ShapeSpec(kind: c.$1, sliceMark: DiagramMark.asking);
  return GeneratedQuestion(
    conceptId: 'cross_section_3d',
    prompt:
        'You slice this $solidName horizontally. What 2D shape do you see '
        'at the cut?',
    diagram: ShapeSpec(kind: c.$1),
    correctAnswer: sliceName,
    distractors: questionDistractors,
    steps: [
      if (round)
        WalkthroughStep(
          prompt:
              'You cut it straight across. '
              'From above, what is the edge of the cut like?',
          answer: 'Round all the way',
          distractors: const ['Straight, with corners', 'Round, with a point'],
          entry: StepEntry.choices,
          answerFormat: AnswerFormat.string,
          diagram: cut,
        )
      else
        WalkthroughStep(
          prompt:
              'You cut it straight across. '
              'From above, how many sides does the cut have?',
          answer: '4',
          entry: StepEntry.keypad,
          diagram: cut,
        ),
      WalkthroughStep(
        prompt: round
            ? 'The cut is round all the way. What 2D shape is it?'
            : 'The cut has 4 sides, all the same length. What 2D shape is it?',
        answer: sliceName,
        distractors: questionDistractors,
        entry: StepEntry.choices,
        answerFormat: AnswerFormat.string,
        diagram: cut,
      ),
    ],
    answerFormat: AnswerFormat.string,
    explanation: [
      'A horizontal slice through a $solidName is a $sliceName.',
    ],
  );
}

// ─────────────────────────────────────────────────────────────────────────
// scale_drawing (G7)
// ─────────────────────────────────────────────────────────────────────────

/// "On a scale drawing, 1 centimetre represents s metres. The drawing of
/// a park is d centimetres long. How long is the actual park?" → d × s
/// metres.
/// CCSS 7.G.A.1.
///
/// Two question flavours drawn 50/50: forward (drawing → real) and
/// inverse (real → drawing).
GeneratedQuestion scaleDrawing(Random rand) {
  // Scale (1 small-unit = s big-units) ∈ {5, 10, 20, 25, 50}.
  const scales = [5, 10, 20, 25, 50];
  final s = scales[rand.nextInt(scales.length)];
  // 50/50 a park drawn in metres or a road on a map in kilometres —
  // real lengths run 10..500, so each object keeps them realistic.
  final inKm = rand.nextBool();
  const small = 'centimetre';
  const smalls = 'centimetres';
  final bigs = inKm ? 'kilometres' : 'metres';
  final thing = inKm ? 'road' : 'park';
  // Forward: drawing length ∈ 2..10 → real = d × s.
  // Inverse: real length that is a multiple of s (so the drawing
  // length comes out a whole number).
  final forward = rand.nextInt(2) == 0;
  final short = inKm ? 'km' : 'm';
  if (forward) {
    final d = rand.nextInt(9) + 2; // 2..10
    final answer = d * s;
    // Error-based distractors (off by one drawing unit, added instead of
    // multiplied): ±1 jitter made the correct answer the only round
    // number on screen, so it could be picked without scaling anything.
    final candidates = <String>[
      '${(d + 1) * s}',
      '${(d - 1) * s}',
      '${d + s}',
      '${answer + s}',
    ];
    final distractors = <String>[];
    final seen = <String>{'$answer'};
    for (final c in candidates) {
      if (distractors.length >= 3) break;
      if (seen.add(c)) distractors.add(c);
    }
    final prompt =
        'On a scale drawing, 1 $small represents $s $bigs. The drawing of '
        'a $thing is $d $smalls long. How long is the actual $thing, '
        'in $bigs?';
    final scaleLine = WorkLine('1 cm = $s $short');
    return GeneratedQuestion(
      conceptId: 'scale_drawing',
      prompt: prompt,
      steps: [
        WalkthroughStep(
          prompt: '1 cm is $s $short. Which finds how far $d cm is?',
          answer: '$d × $s',
          distractors: [
            '$d + $s',
            '${max(d, s)} − ${min(d, s)}',
            '${max(d, s)} ÷ ${min(d, s)}',
          ],
          entry: StepEntry.choices,
          answerFormat: AnswerFormat.string,
          diagram: WorkBoardSpec(
            story: prompt,
            storyHighlights: [
              '1 $small represents $s $bigs',
              '$d $smalls',
            ],
            lines: [scaleLine],
          ),
        ),
        WalkthroughStep(
          prompt: 'So how many $short long is the real $thing?',
          answer: '$answer',
          distractors: stepDistractors([
            (d - 1) * s,
            (d + 1) * s,
            d + s,
          ], answer: answer),
          diagram: WorkBoardSpec(
            story: prompt,
            lines: [
              scaleLine,
              WorkLine('$d cm = ? $short'),
              WorkLine('$d × $s = ?', mark: DiagramMark.asking),
            ],
          ),
        ),
      ],
      correctAnswer: '$answer',
      distractors: distractors,
      explanation: [
        '$d $smalls × $s $bigs per $small = $answer $bigs.',
      ],
    );
  } else {
    final d = rand.nextInt(9) + 2; // 2..10
    final real = d * s;
    final prompt =
        'A $thing is $real $bigs long. On a scale drawing where 1 $small '
        'represents $s $bigs, how many $smalls long is the drawing of '
        'the $thing?';
    final scaleLine = WorkLine('1 cm = $s $short');
    return GeneratedQuestion(
      conceptId: 'scale_drawing',
      prompt: prompt,
      correctAnswer: '$d',
      distractors: integerDistractorsWith(
        d,
        rand,
        // Misconception: multiplied instead of divided.
        misconception: real * s,
      ),
      steps: [
        WalkthroughStep(
          prompt: 'Each cm covers $s $short. Which finds how many cm you need?',
          answer: '$real ÷ $s',
          distractors: ['$real × $s', '$real − $s', '$real + $s'],
          entry: StepEntry.choices,
          answerFormat: AnswerFormat.string,
          diagram: WorkBoardSpec(
            story: prompt,
            storyHighlights: [
              '$real $bigs',
              '1 $small represents $s $bigs',
            ],
            lines: [scaleLine],
          ),
        ),
        WalkthroughStep(
          prompt: 'How many ${s}s does it take to make $real?',
          answer: '$d',
          distractors: stepDistractors([d + 1, d - 1, d * 10], answer: d),
          diagram: WorkBoardSpec(
            story: prompt,
            lines: [
              scaleLine,
              WorkLine('? cm = $real $short'),
              WorkLine('$real ÷ $s = ?', mark: DiagramMark.asking),
            ],
          ),
          practices: s <= 10 && d <= 10 ? 'div_facts_within_100' : null,
        ),
      ],
      explanation: [
        '$real $bigs ÷ $s $bigs per $small = $d $smalls.',
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────
// volume_unit_cubes (G5)
// ─────────────────────────────────────────────────────────────────────────

/// "A rectangular prism is made of unit cubes. It is l × w × h cubes
/// large. How many unit cubes does it contain?" → l·w·h. CCSS 5.MD.C.3.
///
/// Text-only with a schematic cube diagram (the Shape:cube widget
/// doesn't yet take dimensions — the numbers in the prompt do the
/// visual work, like `pythagorean_apply_3d`).
GeneratedQuestion volumeUnitCubes(Random rand) {
  final l = rand.nextInt(5) + 2; // 2..6
  final w = rand.nextInt(5) + 2;
  final h = rand.nextInt(4) + 2; // 2..5
  final v = l * w * h;
  return GeneratedQuestion(
    conceptId: 'volume_unit_cubes',
    prompt:
        'A rectangular prism is built from unit cubes with these '
        'dimensions. How many unit cubes does it contain?',
    diagram: Box3DSpec(
      length: l,
      width: w,
      height: h,
      showUnitGrid: true,
    ),
    correctAnswer: '$v',
    distractors: integerDistractorsWith(
      v,
      rand,
      // Misconception: added the dimensions instead of multiplying.
      misconception: l + w + h,
    ),
    explanation: [
      'Count the cubes: $l × $w × $h = $v.',
    ],
    steps: [
      WalkthroughStep(
        prompt: 'Look at the top layer. How many cubes are in it?',
        answer: '${l * w}',
        distractors: stepDistractors([l + w, l * h, l], answer: l * w),
        diagram: Box3DSpec(
          length: l,
          width: w,
          height: h,
          showUnitGrid: true,
          topLayerMark: DiagramMark.asking,
        ),
      ),
      WalkthroughStep(
        prompt: 'How many layers are stacked up?',
        answer: '$h',
        entry: StepEntry.keypad,
        diagram: Box3DSpec(
          length: l,
          width: w,
          height: h,
          showUnitGrid: true,
          topLayerMark: DiagramMark.worked,
          topLayerLabel: '${l * w}',
          heightMark: DiagramMark.asking,
        ),
      ),
      WalkthroughStep(
        prompt: '$h layers of ${l * w} cubes. How many cubes in all?',
        answer: '$v',
        distractors: stepDistractors([
          l * w + h,
          l + w + h,
          l * w * (h - 1),
        ], answer: v),
        diagram: Box3DSpec(
          length: l,
          width: w,
          height: h,
          showUnitGrid: true,
          topLayerMark: DiagramMark.worked,
          topLayerLabel: '${l * w}',
          heightMark: DiagramMark.worked,
        ),
      ),
    ],
  );
}

// ─────────────────────────────────────────────────────────────────────────
// surface_area_from_net (G6)
// ─────────────────────────────────────────────────────────────────────────

/// "A cube has edge length s. What is its total surface area?" → 6·s².
/// CCSS 6.G.A.4 (surface area of right rectangular prism via nets —
/// kept to the cube case in v1 since the Shape widget renders a cube,
/// not an unfolded net).
GeneratedQuestion surfaceAreaFromNet(Random rand) {
  final s = rand.nextInt(8) + 2; // 2..9 → s² ∈ 4..81, sa ∈ 24..486
  final sa = 6 * s * s;
  // Walk-through: the area of one face, how many faces, then all of them.
  const asking = DiagramMark.asking;
  const worked = DiagramMark.worked;
  // Faces in net order: top, left, front, right, back, bottom.
  const front = 2;
  return GeneratedQuestion(
    conceptId: 'surface_area_from_net',
    prompt:
        'This is the net of a cube whose edge length is $s units. What '
        'is the total surface area of the cube?',
    diagram: Net3DSpec(edgeLength: s),
    correctAnswer: '$sa',
    distractors: integerDistractorsWith(
      sa,
      rand,
      // Misconception: computed volume (s³) instead of surface area.
      misconception: s * s * s,
    ),
    explanation: [
      'A cube has 6 faces, each of area $s × $s = ${s * s}.',
      'Total surface area = 6 × ${s * s} = $sa.',
    ],
    steps: [
      WalkthroughStep(
        prompt:
            'Each face is a square, $s by $s. What is the area of one face?',
        answer: '${s * s}',
        distractors: stepDistractors([4 * s, 2 * s, 6 * s], answer: s * s),
        diagram: Net3DSpec(
          edgeLength: s,
          faceMarks: [
            for (var i = 0; i < 6; i++) i == front ? asking : DiagramMark.none,
          ],
          faceLabels: [for (var i = 0; i < 6; i++) i == front ? '?' : ''],
        ),
      ),
      WalkthroughStep(
        prompt: 'How many faces does the net have in all?',
        answer: '6',
        entry: StepEntry.keypad,
        diagram: Net3DSpec(
          edgeLength: s,
          // Every face is counted, the one already measured too; its
          // area stays green.
          faceMarks: const [asking, asking, asking, asking, asking, asking],
          faceLabels: [
            for (var i = 0; i < 6; i++) i == front ? '${s * s}' : '',
          ],
          labelMarks: [
            for (var i = 0; i < 6; i++) i == front ? worked : asking,
          ],
        ),
      ),
      WalkthroughStep(
        prompt: '6 faces of ${s * s} each. What is the total surface area?',
        answer: '$sa',
        distractors: stepDistractors([
          s * s * s,
          4 * s * s,
          s * s + 6,
        ], answer: sa),
        diagram: Net3DSpec(
          edgeLength: s,
          faceMarks: const [worked, worked, worked, worked, worked, worked],
          faceLabels: [for (var i = 0; i < 6; i++) '${s * s}'],
        ),
      ),
    ],
  );
}

// ─────────────────────────────────────────────────────────────────────────
// area_polygon_decompose (G6)
// ─────────────────────────────────────────────────────────────────────────

/// "A polygon can be split into a rectangle of area A and a triangle
/// of area B. What is the total area?" → A + B. CCSS 6.G.A.1.
///
/// Text-only decomposition: the prompt gives each part's DIMENSIONS
/// (not its precomputed area), so the kid computes w·h and b·h/2 and
/// sums — stating both areas reduced the item to one addition. Still
/// no diagram — the generic unlabelled trapezoid it used to show had
/// no split line and didn't match the described rectangle-plus-triangle
/// decomposition, which misleads more than a blank space does.
GeneratedQuestion areaPolygonDecompose(Random rand) {
  final w = rand.nextInt(7) + 3; // 3..9
  final h = rand.nextInt(6) + 2; // 2..7
  final rectArea = w * h;
  // Even base so the triangle area is a whole number.
  final base = (rand.nextInt(4) + 1) * 2; // 2, 4, 6, 8
  final triH = rand.nextInt(5) + 2; // 2..6
  final triArea = base * triH ~/ 2;
  final total = rectArea + triArea;
  final prompt =
      'A polygon is split into a rectangle $w units by $h units and a '
      'triangle with base $base units and height $triH units. What is '
      'the total area of the polygon, in square units?';
  final distractors = integerDistractorsWith(
    total,
    rand,
    // Misconception: forgot the ÷2 on the triangle.
    misconception: rectArea + base * triH,
  );
  return GeneratedQuestion(
    conceptId: 'area_polygon_decompose',
    prompt: prompt,
    correctAnswer: '$total',
    distractors: distractors,
    steps: _decomposeAreaSteps(w, h, base, triH),
    explanation: [
      'Rectangle: $w × $h = $rectArea square units.',
      'Triangle: $base × $triH ÷ 2 = $triArea square units.',
      'Total: $rectArea + $triArea = $total square units.',
    ],
  );
}

/// Walk-through: the rectangle, the triangle (a box, then half of it),
/// then the two together.
List<WalkthroughStep> _decomposeAreaSteps(
  int w,
  int h,
  int base,
  int triH,
) {
  const asking = DiagramMark.asking;
  const worked = DiagramMark.worked;
  final rect = w * h;
  final box = base * triH;
  final tri = box ~/ 2;
  final total = rect + tri;
  final rectPiece = 'rectangle $w units by $h units';
  final triPiece = 'base $base units and height $triH units';
  // Only the two shapes: the whole question above a three-line board is
  // too much for a phone with the number pad up.
  final story = 'A $rectPiece and a triangle with $triPiece.';
  final rectDone = WorkLine('rectangle: $w × $h = $rect', mark: worked);
  return [
    WalkthroughStep(
      prompt: 'Start with the rectangle. What is its area?',
      answer: '$rect',
      distractors: stepDistractors([w + h, 2 * (w + h)], answer: rect),
      diagram: WorkBoardSpec(
        story: story,
        storyHighlights: [rectPiece],
        lines: [WorkLine('rectangle: $w × $h = ?', mark: asking)],
      ),
      practices: 'area_rectangle_formula',
    ),
    WalkthroughStep(
      prompt:
          'The triangle fits in a box: base times height. '
          'What is the area of the box?',
      answer: '$box',
      distractors: stepDistractors([base + triH, box + base], answer: box),
      diagram: WorkBoardSpec(
        story: story,
        storyHighlights: [triPiece],
        lines: [
          rectDone,
          WorkLine('box: $base × $triH = ?', mark: asking),
        ],
      ),
      practices: 'mult_facts_within_100',
    ),
    WalkthroughStep(
      prompt: 'The triangle is half of that box. What is its area?',
      answer: '$tri',
      distractors: stepDistractors([box, box * 2, box - 2], answer: tri),
      diagram: WorkBoardSpec(
        story: story,
        storyHighlights: [triPiece],
        lines: [
          rectDone,
          WorkLine('box: $base × $triH = $box', mark: worked),
          WorkLine('triangle: $box ÷ 2 = ?', mark: asking),
        ],
      ),
    ),
    WalkthroughStep(
      prompt: 'Put the two pieces together. What is the total area?',
      answer: '$total',
      distractors: stepDistractors([
        rect + box,
        rect,
        total + 10,
      ], answer: total),
      diagram: WorkBoardSpec(
        story: story,
        lines: [
          rectDone,
          WorkLine('triangle: $tri', mark: worked),
          WorkLine('$rect + $tri = ?', mark: asking),
        ],
      ),
      practices: total <= 20 ? 'add_within_20' : 'add_within_100',
    ),
  ];
}
