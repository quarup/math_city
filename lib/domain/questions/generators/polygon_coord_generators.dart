import 'dart:math';

import 'package:math_city/domain/questions/diagram_spec.dart';
import 'package:math_city/domain/questions/generated_question.dart';

/// Polygon-on-coordinate-plane generators (`geometry` category, G6 + G8).
///
/// `polygon_on_coordinate_plane` (G6) shows one axis-aligned rectangle
/// or right triangle and asks for its perimeter or area.
///
/// `transformations_translation` (G8) shows a preimage triangle + its
/// image after translating by (Δx, Δy); asks for the image coordinates
/// of one labelled vertex.
///
/// `transformations_reflection` (G8) shows the preimage + its reflection
/// across the x-axis or y-axis; asks for the image coords of a vertex.

const _minus = '−'; // U+2212

String _signed(int n) => n >= 0 ? '$n' : '$_minus${-n}';

String _coord(int x, int y) => '(${_signed(x)}, ${_signed(y)})';

/// Three unique string distractors that differ from [correct].
List<String> _distinctStrings(String correct, List<String> candidates) {
  final out = <String>[];
  final seen = <String>{correct};
  for (final c in candidates) {
    if (out.length >= 3) break;
    if (seen.add(c)) out.add(c);
  }
  if (out.length < 3) {
    throw StateError(
      'distractor pool exhausted: correct="$correct" candidates=$candidates',
    );
  }
  return out;
}

/// Three unique stringified-integer distractors.
List<String> _distinctIntStrings(int correct, List<String> candidates) {
  final out = <String>[];
  final seen = <String>{'$correct'};
  for (final c in candidates) {
    if (out.length >= 3) break;
    if (seen.add(c)) out.add(c);
  }
  for (var i = 1; out.length < 3 && i < 30; i++) {
    for (final delta in <int>[i, -i]) {
      final v = correct + delta;
      if (v < 0) continue;
      final s = '$v';
      if (seen.add(s)) out.add(s);
      if (out.length >= 3) break;
    }
  }
  return out.take(3).toList();
}

/// Up to three wrong choices for a walk-through step on the plane: the
/// [slips] in order, without repeats and without the [right] answer.
List<String> _planeStepChoices(String right, Iterable<String> slips) {
  final out = <String>[];
  for (final s in slips) {
    if (s != right && !out.contains(s) && out.length < 3) out.add(s);
  }
  return out;
}

// ─────────────────────────────────────────────────────────────────────────
// polygon_on_coordinate_plane (Grade 6)
// ─────────────────────────────────────────────────────────────────────────

/// Show an axis-aligned rectangle plotted with labelled vertices A/B/C/D
/// on a 4-quadrant `[-6, 6]` plane. Ask either "perimeter" or "area"
/// (50/50). Side lengths are integers in [2, 6] so the answer is always
/// a clean integer.
GeneratedQuestion polygonOnCoordinatePlane(Random rand) {
  // Bottom-left corner (lx, ly) ∈ [-5, 5]; width w, height h ∈ [2, 6]
  // with the rectangle fitting inside [-6, 6]².
  final w = rand.nextInt(5) + 2;
  final h = rand.nextInt(5) + 2;
  final lx = rand.nextInt(13 - w) - 6; // [-6, 6-w]
  final ly = rand.nextInt(13 - h) - 6; // [-6, 6-h]
  final vertices = [
    CoordinatePlanePoint(x: lx, y: ly, label: 'A'),
    CoordinatePlanePoint(x: lx + w, y: ly, label: 'B'),
    CoordinatePlanePoint(x: lx + w, y: ly + h, label: 'C'),
    CoordinatePlanePoint(x: lx, y: ly + h, label: 'D'),
  ];

  final askArea = rand.nextBool();
  final perimeter = 2 * (w + h);
  final area = w * h;
  final correct = askArea ? area : perimeter;
  final prompt = askArea
      ? 'What is the area of rectangle ABCD?'
      : 'What is the perimeter of rectangle ABCD?';

  // Misconception distractors:
  //   - the OTHER quantity (kid computed area vs perimeter mix-up)
  //   - w + h (forgot to double for perimeter; or used as area)
  //   - 2*w*h
  final candidates = <String>[
    '${askArea ? perimeter : area}',
    '${w + h}',
    '${2 * w * h}',
    '${w * h + (w + h)}',
  ];

  // Walk-through picture: the sides measured so far. The labels sit
  // outside the rectangle (AB under it, BC right, CD over it, DA left).
  CoordinatePlaneSpec plane({
    required DiagramMark ab,
    DiagramMark bc = DiagramMark.none,
    bool allFour = false,
  }) => CoordinatePlaneSpec(
    minX: -6,
    maxX: 6,
    minY: -6,
    maxY: 6,
    points: vertices,
    polygons: [
      CoordinatePlanePolygon(vertices: vertices),
    ],
    segments: [
      CoordinatePlaneSegment(
        x1: lx,
        y1: ly,
        x2: lx + w,
        y2: ly,
        mark: ab,
        label: ab == DiagramMark.worked ? '$w' : '?',
      ),
      if (bc != DiagramMark.none)
        CoordinatePlaneSegment(
          x1: lx + w,
          y1: ly,
          x2: lx + w,
          y2: ly + h,
          mark: bc,
          label: bc == DiagramMark.worked ? '$h' : '?',
        ),
      if (allFour) ...[
        CoordinatePlaneSegment(
          x1: lx,
          y1: ly + h,
          x2: lx + w,
          y2: ly + h,
          mark: DiagramMark.worked,
          label: '$w',
          labelFlipped: true,
        ),
        CoordinatePlaneSegment(
          x1: lx,
          y1: ly,
          x2: lx,
          y2: ly + h,
          mark: DiagramMark.worked,
          label: '$h',
          labelFlipped: true,
        ),
      ],
    ],
  );
  final questionDistractors = _distinctIntStrings(correct, candidates);

  return GeneratedQuestion(
    conceptId: 'polygon_on_coordinate_plane',
    prompt: prompt,
    diagram: CoordinatePlaneSpec(
      minX: -6,
      maxX: 6,
      minY: -6,
      maxY: 6,
      points: vertices,
      polygons: [
        CoordinatePlanePolygon(
          vertices: vertices,
        ),
      ],
    ),
    correctAnswer: '$correct',
    distractors: questionDistractors,
    explanation: askArea
        ? [
            'Width = $w (from A to B).',
            'Height = $h (from B to C).',
            'Area = w × h = $w × $h = $area.',
          ]
        : [
            'Width = $w (from A to B).',
            'Height = $h (from B to C).',
            'Perimeter = 2(w + h) = 2($w + $h) = $perimeter.',
          ],
    steps: [
      WalkthroughStep(
        prompt: 'Count the squares from A to B. How long is that side?',
        answer: '$w',
        distractors: _planeStepChoices('$w', [
          '$h',
          '${w + 1}',
          '${w - 1}',
        ]),
        entry: StepEntry.choices,
        diagram: plane(ab: DiagramMark.asking),
      ),
      WalkthroughStep(
        prompt: 'Count the squares from B to C. How long is that side?',
        answer: '$h',
        distractors: _planeStepChoices('$h', [
          '$w',
          '${h + 1}',
          '${h - 1}',
        ]),
        entry: StepEntry.choices,
        diagram: plane(ab: DiagramMark.worked, bc: DiagramMark.asking),
      ),
      if (askArea)
        WalkthroughStep(
          prompt:
              'Area is one side times the other. What is '
              '$w\u00A0×\u00A0$h?',
          answer: '$area',
          distractors: questionDistractors,
          entry: StepEntry.choices,
          diagram: plane(ab: DiagramMark.worked, bc: DiagramMark.worked),
        )
      else ...[
        WalkthroughStep(
          prompt: 'Add the two sides you found. What is $w\u00A0+\u00A0$h?',
          answer: '${w + h}',
          distractors: _planeStepChoices('${w + h}', [
            '$area',
            '${w + h + 1}',
            '${w + h - 1}',
          ]),
          entry: StepEntry.choices,
          diagram: plane(ab: DiagramMark.worked, bc: DiagramMark.worked),
        ),
        WalkthroughStep(
          prompt:
              'The other two sides match, so that is half the way around. '
              'What is 2\u00A0×\u00A0${w + h}?',
          answer: '$perimeter',
          distractors: questionDistractors,
          entry: StepEntry.choices,
          diagram: plane(
            ab: DiagramMark.worked,
            bc: DiagramMark.worked,
            allFour: true,
          ),
        ),
      ],
    ],
  );
}

/// The walk-through picture of a `transformations_*` question: the
/// triangle with the asked vertex (index [asked]) marked, whatever
/// [segments] the step shows, and the image point once it is on the plot.
CoordinatePlaneSpec _transformPlane({
  required int bound,
  required List<List<int>> pre,
  required int asked,
  required DiagramMark mark,
  List<CoordinatePlaneSegment> segments = const [],
  List<int>? image,
  ({int minX, int maxX, int minY, int maxY})? frame,
}) {
  const labels = ['A', 'B', 'C'];
  final points = [
    for (var i = 0; i < 3; i++)
      CoordinatePlanePoint(
        x: pre[i][0],
        y: pre[i][1],
        label: i == asked && mark == DiagramMark.worked
            ? '${labels[i]} ${_coord(pre[i][0], pre[i][1])}'
            : labels[i],
        mark: i == asked ? mark : DiagramMark.none,
      ),
  ];
  return CoordinatePlaneSpec(
    minX: frame?.minX ?? -bound,
    maxX: frame?.maxX ?? bound,
    minY: frame?.minY ?? -bound,
    maxY: frame?.maxY ?? bound,
    points: [
      ...points,
      if (image != null)
        CoordinatePlanePoint(
          x: image[0],
          y: image[1],
          label: "${labels[asked]}'",
          mark: DiagramMark.asking,
          guides: false,
        ),
    ],
    polygons: [
      CoordinatePlanePolygon(
        vertices: [
          for (var i = 0; i < 3; i++)
            CoordinatePlanePoint(x: pre[i][0], y: pre[i][1]),
        ],
      ),
    ],
    segments: segments,
  );
}

/// The first walk-through step of every `transformations_*` question:
/// read the asked vertex off the plane.
WalkthroughStep _whereIsVertex(String label, List<int> p, DiagramSpec plane) {
  final x = p[0];
  final y = p[1];
  return WalkthroughStep(
    prompt: 'Where is point $label?',
    answer: _coord(x, y),
    distractors: _planeStepChoices(_coord(x, y), [
      _coord(y, x),
      _coord(x + 1, y),
      _coord(x, y + 1),
      _coord(x - 1, y),
    ]),
    entry: StepEntry.choices,
    answerFormat: AnswerFormat.string,
    diagram: plane,
    practices: 'plot_four_quadrants',
  );
}

// ─────────────────────────────────────────────────────────────────────────
// transformations_translation (Grade 8)
// ─────────────────────────────────────────────────────────────────────────

/// Show a preimage triangle on a `[-8, 8]` plane and ask for the image
/// coordinates of one labelled vertex (A or B or C) under a translation
/// rule. The image itself is NOT drawn — it would hand over the answer.
GeneratedQuestion transformationsTranslation(Random rand) {
  // Preimage: 3 vertices on a small triangle inside [-5, 5]² so the
  // translated image fits in [-8, 8]² even for the largest translations.
  late List<List<int>> pre;
  for (var attempt = 0; attempt < 200; attempt++) {
    pre = [
      [rand.nextInt(11) - 5, rand.nextInt(11) - 5],
      [rand.nextInt(11) - 5, rand.nextInt(11) - 5],
      [rand.nextInt(11) - 5, rand.nextInt(11) - 5],
    ];
    // Reject degenerate (collinear / duplicate) cases.
    if (_looksLikeTriangle(pre)) break;
  }

  // Translation vector — non-zero, each component in [-3, 3].
  late int dx;
  late int dy;
  do {
    dx = rand.nextInt(7) - 3;
    dy = rand.nextInt(7) - 3;
  } while (dx == 0 && dy == 0);

  final image = [
    for (final v in pre) [v[0] + dx, v[1] + dy],
  ];

  // Pick which labelled vertex to ask about (A/B/C).
  final askIdx = rand.nextInt(3);
  const labels = ['A', 'B', 'C'];
  final askedLabel = labels[askIdx];
  final correct = _coord(image[askIdx][0], image[askIdx][1]);

  // Misconception distractors:
  //   - applied translation in WRONG direction (subtracted Δ)
  //   - swapped Δx and Δy
  //   - asked-vertex coords with only one component shifted
  final pv = pre[askIdx];
  final candidates = <String>[
    _coord(pv[0] - dx, pv[1] - dy),
    _coord(pv[0] + dy, pv[1] + dx),
    _coord(pv[0] + dx, pv[1]),
    _coord(pv[0], pv[1] + dy),
    _coord(pv[0], pv[1]), // forgot to translate at all
  ];

  final ruleStr = '(x, y) → (x ${_pmComponent(dx)}, y ${_pmComponent(dy)})';

  // Labelled preimage points (A/B/C) so the kid can identify which
  // vertex is which on the diagram.
  final preLabelled = [
    for (var i = 0; i < 3; i++)
      CoordinatePlanePoint(x: pre[i][0], y: pre[i][1], label: labels[i]),
  ];

  final iv = image[askIdx];
  CoordinatePlaneSpec plane(
    DiagramMark mark, {
    DiagramMark across = DiagramMark.none,
    DiagramMark up = DiagramMark.none,
    bool showImage = false,
  }) => _transformPlane(
    bound: 8,
    pre: pre,
    asked: askIdx,
    mark: mark,
    image: showImage ? iv : null,
    segments: [
      // The slide across, then the slide up (or down), from the vertex.
      // Once the image point is there, the new x and y are in the prompt,
      // and the room beside the slide is for the point's name.
      if (across != DiagramMark.none)
        CoordinatePlaneSegment(
          x1: pv[0],
          y1: pv[1],
          x2: iv[0],
          y2: pv[1],
          mark: across,
          label: showImage
              ? null
              : across == DiagramMark.worked
              ? _signed(iv[0])
              : '?',
          labelFlipped: dy < 0,
        ),
      if (up != DiagramMark.none)
        CoordinatePlaneSegment(
          x1: iv[0],
          y1: pv[1],
          x2: iv[0],
          y2: iv[1],
          mark: up,
          label: showImage ? null : '?',
          labelFlipped: dx < 0,
        ),
    ],
  );
  final questionDistractors = _distinctStrings(correct, candidates);

  return GeneratedQuestion(
    conceptId: 'transformations_translation',
    prompt:
        'Translate the triangle by the rule $ruleStr. '
        "What are the coordinates of $askedLabel'?",
    diagram: CoordinatePlaneSpec(
      minX: -8,
      maxX: 8,
      minY: -8,
      maxY: 8,
      points: preLabelled,
      // Only the preimage is drawn: rendering the image too let the
      // answer be read straight off the grid instead of computed.
      polygons: [
        CoordinatePlanePolygon(vertices: preLabelled),
      ],
    ),
    correctAnswer: correct,
    distractors: questionDistractors,
    explanation: [
      'Translating: add ${_signed(dx)} to x, add ${_signed(dy)} to y.',
      '${_coord(pv[0], pv[1])} → ${_coord(pv[0] + dx, pv[1] + dy)}.',
    ],
    answerFormat: AnswerFormat.string,
    steps: [
      _whereIsVertex(askedLabel, pv, plane(DiagramMark.asking)),
      WalkthroughStep(
        prompt:
            'The rule says x ${_pmComponent(dx)}. The x of $askedLabel is '
            '${_signed(pv[0])}. What is the new x?',
        answer: _signed(iv[0]),
        distractors: _planeStepChoices(_signed(iv[0]), [
          _signed(pv[0] - dx),
          _signed(pv[0] + dy),
          _signed(iv[1]),
          _signed(iv[0] + 1),
          _signed(iv[0] - 1),
        ]),
        entry: StepEntry.choices,
        answerFormat: AnswerFormat.string,
        diagram: plane(DiagramMark.worked, across: DiagramMark.asking),
      ),
      WalkthroughStep(
        prompt:
            'The rule says y ${_pmComponent(dy)}. The y of $askedLabel is '
            '${_signed(pv[1])}. What is the new y?',
        answer: _signed(iv[1]),
        distractors: _planeStepChoices(_signed(iv[1]), [
          _signed(pv[1] - dy),
          _signed(pv[1] + dx),
          _signed(iv[0]),
          _signed(iv[1] + 1),
          _signed(iv[1] - 1),
        ]),
        entry: StepEntry.choices,
        answerFormat: AnswerFormat.string,
        diagram: plane(
          DiagramMark.worked,
          across: DiagramMark.worked,
          up: DiagramMark.asking,
        ),
      ),
      WalkthroughStep(
        prompt:
            'The new x is ${_signed(iv[0])} and the new y is '
            "${_signed(iv[1])}. What are the coordinates of $askedLabel'?",
        answer: correct,
        distractors: questionDistractors,
        entry: StepEntry.choices,
        answerFormat: AnswerFormat.string,
        diagram: plane(
          DiagramMark.worked,
          across: DiagramMark.worked,
          up: DiagramMark.worked,
          showImage: true,
        ),
      ),
    ],
  );
}

/// Format a signed delta for inline use: "+ 3", "− 3", or "+ 0".
String _pmComponent(int d) {
  if (d >= 0) return '+ $d';
  return '$_minus ${-d}';
}

bool _looksLikeTriangle(List<List<int>> pts) {
  // Distinct vertices.
  final keys = pts.map((p) => '${p[0]},${p[1]}').toSet();
  if (keys.length < 3) return false;
  final ax = pts[0][0];
  final ay = pts[0][1];
  final bx = pts[1][0];
  final by = pts[1][1];
  final cx = pts[2][0];
  final cy = pts[2][1];
  final cross = (bx - ax) * (cy - ay) - (by - ay) * (cx - ax);
  // Twice the area over the longest side is the smallest height. Under 1.5
  // squares the "triangle" looks like a line.
  final longest = [
    (bx - ax) * (bx - ax) + (by - ay) * (by - ay),
    (cx - bx) * (cx - bx) + (cy - by) * (cy - by),
    (ax - cx) * (ax - cx) + (ay - cy) * (ay - cy),
  ].reduce(max);
  return 4 * cross * cross >= 9 * longest;
}

// ─────────────────────────────────────────────────────────────────────────
// transformations_reflection (Grade 8)
// ─────────────────────────────────────────────────────────────────────────

/// Show a preimage triangle; ask for one vertex's coordinates after
/// reflecting across the x-axis OR the y-axis (50/50). The reflected
/// image is not drawn — it would hand over the answer.
GeneratedQuestion transformationsReflection(Random rand) {
  // Choose axis. Constrain preimage to one side of that axis so the
  // reflection is visibly distinct (avoids the "point is on the axis,
  // doesn't move" degenerate case for the asked vertex).
  final acrossX = rand.nextBool(); // true → reflect across x-axis
  // For reflection across x-axis: keep y > 0 so the image visibly jumps
  // to the other side. For y-axis: keep x > 0. Force the OTHER axis to
  // also be non-zero so the "negate both coords" misconception distractor
  // ((-x, -y)) never collides with the correct reflection ((x, -y) or
  // (-x, y)): collision requires the non-reflected coord to be 0.
  int pickNonZero() {
    final n = rand.nextInt(11) - 5; // -5..5
    return n == 0 ? (rand.nextBool() ? 1 : -1) : n;
  }

  int sampleX() => acrossX ? pickNonZero() : rand.nextInt(5) + 1;
  int sampleY() => acrossX ? rand.nextInt(5) + 1 : pickNonZero();
  late List<List<int>> pre;
  for (var attempt = 0; attempt < 200; attempt++) {
    pre = [
      [sampleX(), sampleY()],
      [sampleX(), sampleY()],
      [sampleX(), sampleY()],
    ];
    if (_looksLikeTriangle(pre)) break;
  }

  final image = [
    for (final v in pre) acrossX ? [v[0], -v[1]] : [-v[0], v[1]],
  ];

  final askIdx = rand.nextInt(3);
  const labels = ['A', 'B', 'C'];
  final askedLabel = labels[askIdx];
  final pv = pre[askIdx];
  final iv = image[askIdx];
  final correct = _coord(iv[0], iv[1]);

  // Misconception distractors:
  //   - reflected across the OTHER axis
  //   - negated both coords (rotated 180° instead)
  //   - swapped coords (reflected across y = x — a different axis)
  //   - unchanged (forgot to reflect)
  final candidates = <String>[
    if (acrossX) _coord(-pv[0], pv[1]) else _coord(pv[0], -pv[1]),
    _coord(-pv[0], -pv[1]),
    _coord(pv[1], pv[0]),
    _coord(pv[0], pv[1]),
  ];

  final preLabelled = [
    for (var i = 0; i < 3; i++)
      CoordinatePlanePoint(x: pre[i][0], y: pre[i][1], label: labels[i]),
  ];
  final axisName = acrossX ? 'x-axis' : 'y-axis';

  // How far the vertex is from the mirror line, and the foot of the
  // straight path from it to that line.
  final gap = acrossX ? pv[1].abs() : pv[0].abs();
  final foot = acrossX ? [pv[0], 0] : [0, pv[1]];
  CoordinatePlaneSpec plane(
    DiagramMark mark, {
    DiagramMark toAxis = DiagramMark.none,
    DiagramMark beyond = DiagramMark.none,
    bool showImage = false,
  }) => _transformPlane(
    bound: 6,
    pre: pre,
    asked: askIdx,
    mark: mark,
    image: showImage ? iv : null,
    segments: [
      if (toAxis != DiagramMark.none)
        CoordinatePlaneSegment(
          x1: pv[0],
          y1: pv[1],
          x2: foot[0],
          y2: foot[1],
          mark: toAxis,
          // Not beside the new point, where a length reads as its name.
          label: toAxis != DiagramMark.worked
              ? '?'
              : showImage
              ? ''
              : '$gap',
        ),
      if (beyond != DiagramMark.none)
        CoordinatePlaneSegment(
          x1: foot[0],
          y1: foot[1],
          x2: iv[0],
          y2: iv[1],
          mark: beyond,
          label: beyond != DiagramMark.worked
              ? '?'
              : showImage
              ? ''
              : '$gap',
        ),
    ],
  );
  final moved = acrossX ? 'y' : 'x';
  final kept = acrossX ? 'x' : 'y';
  final movedNow = acrossX ? iv[1] : iv[0];
  final keptNow = acrossX ? iv[0] : iv[1];
  final questionDistractors = _distinctStrings(correct, candidates);

  return GeneratedQuestion(
    conceptId: 'transformations_reflection',
    prompt:
        'Reflect the triangle across the $axisName. '
        "What are the coordinates of $askedLabel'?",
    diagram: CoordinatePlaneSpec(
      minX: -6,
      maxX: 6,
      minY: -6,
      maxY: 6,
      points: preLabelled,
      // Only the preimage is drawn: rendering the image too let the
      // answer be read straight off the grid instead of computed.
      polygons: [
        CoordinatePlanePolygon(vertices: preLabelled),
      ],
    ),
    correctAnswer: correct,
    distractors: questionDistractors,
    explanation: [
      if (acrossX)
        'Reflecting across the x-axis flips the SIGN of y; x stays.'
      else
        'Reflecting across the y-axis flips the SIGN of x; y stays.',
      '${_coord(pv[0], pv[1])} → ${_coord(iv[0], iv[1])}.',
    ],
    answerFormat: AnswerFormat.string,
    steps: [
      _whereIsVertex(askedLabel, pv, plane(DiagramMark.asking)),
      WalkthroughStep(
        prompt: 'The $axisName is the mirror. How far from it is $askedLabel?',
        answer: '$gap',
        distractors: _planeStepChoices('$gap', [
          '${keptNow.abs()}',
          '${gap + 1}',
          '${gap - 1}',
          '${2 * gap}',
        ]),
        entry: StepEntry.choices,
        diagram: plane(DiagramMark.worked, toAxis: DiagramMark.asking),
      ),
      WalkthroughStep(
        prompt:
            "$askedLabel' is $gap from the mirror on the other side. "
            'What is its $moved?',
        answer: _signed(movedNow),
        distractors: _planeStepChoices(_signed(movedNow), [
          _signed(-movedNow),
          _signed(keptNow),
          _signed(-keptNow),
          '0',
        ]),
        entry: StepEntry.choices,
        answerFormat: AnswerFormat.string,
        diagram: plane(
          DiagramMark.worked,
          toAxis: DiagramMark.worked,
          beyond: DiagramMark.asking,
        ),
      ),
      WalkthroughStep(
        prompt:
            'The $kept stays ${_signed(keptNow)} and the $moved is now '
            "${_signed(movedNow)}. What are the coordinates of $askedLabel'?",
        answer: correct,
        distractors: questionDistractors,
        entry: StepEntry.choices,
        answerFormat: AnswerFormat.string,
        diagram: plane(
          DiagramMark.worked,
          toAxis: DiagramMark.worked,
          beyond: DiagramMark.worked,
          showImage: true,
        ),
      ),
    ],
  );
}

// ─────────────────────────────────────────────────────────────────────────
// transformations_rotation (Grade 8)
// ─────────────────────────────────────────────────────────────────────────

/// Show a preimage triangle; ask for one vertex's coordinates after a
/// rotation about the origin by 90°, 180°, or 270° (each CCW; equivalent
/// CW phrasings are not used to keep the explanation single-rule). The
/// rotated image is not drawn — it would hand over the answer.
///
/// Rotation rules about the origin:
///   - 90°  CCW: (x, y) → (−y,  x)
///   - 180°    : (x, y) → (−x, −y)
///   - 270° CCW: (x, y) → ( y, −x)
GeneratedQuestion transformationsRotation(Random rand) {
  final degrees = const [90, 180, 270][rand.nextInt(3)];

  // Preimage in a small box so the rotated image stays inside [-6, 6]².
  int pickNonZero() {
    final n = rand.nextInt(9) - 4; // -4..4
    return n == 0 ? (rand.nextBool() ? 1 : -1) : n;
  }

  late List<List<int>> pre;
  for (var attempt = 0; attempt < 200; attempt++) {
    pre = [
      [pickNonZero(), pickNonZero()],
      [pickNonZero(), pickNonZero()],
      [pickNonZero(), pickNonZero()],
    ];
    if (_looksLikeTriangle(pre)) break;
  }

  List<int> rotate(List<int> p) {
    switch (degrees) {
      case 90:
        return [-p[1], p[0]];
      case 180:
        return [-p[0], -p[1]];
      case 270:
        return [p[1], -p[0]];
      default:
        throw StateError('unreachable: degrees=$degrees');
    }
  }

  final image = pre.map(rotate).toList();

  final askIdx = rand.nextInt(3);
  const labels = ['A', 'B', 'C'];
  final askedLabel = labels[askIdx];
  final pv = pre[askIdx];
  final iv = image[askIdx];
  final correct = _coord(iv[0], iv[1]);

  // Misconception distractors: the wrong rotations.
  final r90 = [-pv[1], pv[0]];
  final r180 = [-pv[0], -pv[1]];
  final r270 = [pv[1], -pv[0]];
  final candidates = <String>[
    // The OTHER two rotations.
    if (degrees != 90) _coord(r90[0], r90[1]),
    if (degrees != 180) _coord(r180[0], r180[1]),
    if (degrees != 270) _coord(r270[0], r270[1]),
    // Unchanged (forgot to rotate).
    _coord(pv[0], pv[1]),
    // Swapped without sign change (almost-rotation).
    _coord(pv[1], pv[0]),
  ];

  final preLabelled = [
    for (var i = 0; i < 3; i++)
      CoordinatePlanePoint(x: pre[i][0], y: pre[i][1], label: labels[i]),
  ];

  // Walk-through picture: the arm from the origin to the vertex, and at
  // the end the arm to its image, so the turn can be seen.
  CoordinatePlaneSpec plane(DiagramMark mark, {bool showImage = false}) =>
      _transformPlane(
        bound: 6,
        pre: pre,
        asked: askIdx,
        mark: mark,
        image: showImage ? iv : null,
        segments: [
          CoordinatePlaneSegment(
            x1: 0,
            y1: 0,
            x2: pv[0],
            y2: pv[1],
            mark: DiagramMark.none,
          ),
          if (showImage)
            CoordinatePlaneSegment(
              x1: 0,
              y1: 0,
              x2: iv[0],
              y2: iv[1],
              mark: DiagramMark.asking,
            ),
        ],
      );
  final questionDistractors = _distinctStrings(correct, candidates);
  final ruleArrow = switch (degrees) {
    90 => '(x, y) → (−y, x)',
    180 => '(x, y) → (−x, −y)',
    _ => '(x, y) → (y, −x)',
  };
  // One step per coordinate the rule changes the sign of.
  WalkthroughStep flipStep(String name, int old) => WalkthroughStep(
    prompt:
        'The rule is $ruleArrow. The $name of $askedLabel is '
        '${_signed(old)}. What is −$name?',
    answer: _signed(-old),
    distractors: _planeStepChoices(_signed(-old), [
      _signed(old),
      _signed(name == 'x' ? pv[1] : pv[0]),
      _signed(name == 'x' ? -pv[1] : -pv[0]),
      _signed(-old + 1),
    ]),
    entry: StepEntry.choices,
    answerFormat: AnswerFormat.string,
    diagram: plane(DiagramMark.worked),
  );
  final lastPrompt = switch (degrees) {
    90 =>
      'The new x is −y, so ${_signed(iv[0])}. The new y is the old x. '
          "What are the coordinates of $askedLabel'?",
    180 =>
      'The new x is ${_signed(iv[0])} and the new y is ${_signed(iv[1])}. '
          "What are the coordinates of $askedLabel'?",
    _ =>
      'The new x is the old y. The new y is −x, so ${_signed(iv[1])}. '
          "What are the coordinates of $askedLabel'?",
  };

  return GeneratedQuestion(
    conceptId: 'transformations_rotation',
    prompt:
        'Rotate the triangle $degrees° counter-clockwise about the '
        "origin. What are the coordinates of $askedLabel'?",
    diagram: CoordinatePlaneSpec(
      minX: -6,
      maxX: 6,
      minY: -6,
      maxY: 6,
      points: preLabelled,
      // Only the preimage is drawn: rendering the image too let the
      // answer be read straight off the grid instead of computed.
      polygons: [
        CoordinatePlanePolygon(vertices: preLabelled),
      ],
    ),
    correctAnswer: correct,
    distractors: questionDistractors,
    explanation: [
      _rotationRule(degrees),
      '${_coord(pv[0], pv[1])} → ${_coord(iv[0], iv[1])}.',
    ],
    answerFormat: AnswerFormat.string,
    steps: [
      _whereIsVertex(askedLabel, pv, plane(DiagramMark.asking)),
      if (degrees != 90) flipStep('x', pv[0]),
      if (degrees != 270) flipStep('y', pv[1]),
      WalkthroughStep(
        prompt: lastPrompt,
        answer: correct,
        distractors: questionDistractors,
        entry: StepEntry.choices,
        answerFormat: AnswerFormat.string,
        diagram: plane(DiagramMark.worked, showImage: true),
      ),
    ],
  );
}

String _rotationRule(int degrees) {
  switch (degrees) {
    case 90:
      return '90° CCW about origin:\n(x, y) → (−y, x).';
    case 180:
      return '180° about origin:\n(x, y) → (−x, −y).';
    case 270:
      return '270° CCW about origin:\n(x, y) → (y, −x).';
  }
  return '';
}

// ─────────────────────────────────────────────────────────────────────────
// transformations_dilation (Grade 8)
// ─────────────────────────────────────────────────────────────────────────

/// Show a preimage triangle; ask for one vertex's coordinates after a
/// dilation by factor k ∈ {2, 3} centered at the origin. The dilated
/// image is not drawn (it would hand over the answer), so the plane only
/// needs to fit the preimage — a tight [-4, 4] grid keeps the triangle
/// large instead of a speck in a [-9, 9] sea.
GeneratedQuestion transformationsDilation(Random rand) {
  final k = rand.nextBool() ? 2 : 3;
  // Preimage box ±3 so dilated image fits inside ±9.
  int pickNonZero() {
    final n = rand.nextInt(7) - 3; // -3..3
    return n == 0 ? (rand.nextBool() ? 1 : -1) : n;
  }

  late List<List<int>> pre;
  for (var attempt = 0; attempt < 200; attempt++) {
    pre = [
      [pickNonZero(), pickNonZero()],
      [pickNonZero(), pickNonZero()],
      [pickNonZero(), pickNonZero()],
    ];
    if (_looksLikeTriangle(pre)) break;
  }

  final image = [
    for (final v in pre) [k * v[0], k * v[1]],
  ];

  final askIdx = rand.nextInt(3);
  const labels = ['A', 'B', 'C'];
  final askedLabel = labels[askIdx];
  final pv = pre[askIdx];
  final iv = image[askIdx];
  final correct = _coord(iv[0], iv[1]);

  // Misconception distractors:
  //   - dilated by k + 1 or k − 1 (off-by-one factor)
  //   - scaled only one coordinate (asymmetric stretch)
  //   - added k to both instead of multiplying
  //   - unchanged
  final candidates = <String>[
    _coord((k + 1) * pv[0], (k + 1) * pv[1]),
    if (k > 1) _coord((k - 1) * pv[0], (k - 1) * pv[1]),
    _coord(k * pv[0], pv[1]),
    _coord(pv[0], k * pv[1]),
    _coord(pv[0] + k, pv[1] + k),
    _coord(pv[0], pv[1]),
  ];

  final preLabelled = [
    for (var i = 0; i < 3; i++)
      CoordinatePlanePoint(x: pre[i][0], y: pre[i][1], label: labels[i]),
  ];

  // Walk-through picture: room for the triangle, the origin and the new
  // point, and how far the asked x and y are from 0.
  final frame = _frameAround([
    pre,
    [
      const [0, 0],
      iv,
    ],
  ]);
  CoordinatePlaneSpec plane(
    DiagramMark mark, {
    List<CoordinatePlaneSegment> segments = const [],
    bool showImage = false,
  }) => _transformPlane(
    bound: 4,
    frame: frame,
    pre: pre,
    asked: askIdx,
    mark: mark,
    segments: segments,
    image: showImage ? iv : null,
  );
  CoordinatePlaneSegment acrossTo(int x, DiagramMark mark) =>
      CoordinatePlaneSegment(
        x1: 0,
        y1: 0,
        x2: x,
        y2: 0,
        mark: mark,
        label: _signed(x),
        labelFlipped: pv[1] < 0,
      );
  CoordinatePlaneSegment upTo(int y, DiagramMark mark, {int at = 0}) =>
      CoordinatePlaneSegment(
        x1: at,
        y1: 0,
        x2: at,
        y2: y,
        mark: mark,
        label: _signed(y),
        labelFlipped: at == 0 ? pv[0] > 0 : iv[0] < 0,
      );
  final questionDistractors = _distinctStrings(correct, candidates);
  WalkthroughStep timesStep(
    String name,
    int old,
    List<CoordinatePlaneSegment> segments,
  ) => WalkthroughStep(
    prompt:
        'Factor $k means times $k. The $name of $askedLabel is '
        '${_signed(old)}. What is the new $name?',
    answer: _signed(k * old),
    distractors: _planeStepChoices(_signed(k * old), [
      _signed(old + k),
      _signed(-k * old),
      _signed((k + 1) * old),
      _signed(old),
    ]),
    entry: StepEntry.choices,
    answerFormat: AnswerFormat.string,
    diagram: plane(DiagramMark.worked, segments: segments),
  );

  return GeneratedQuestion(
    conceptId: 'transformations_dilation',
    prompt:
        'Dilate the triangle by factor $k centered at the origin. '
        "What are the coordinates of $askedLabel'?",
    diagram: CoordinatePlaneSpec(
      minX: -4,
      maxX: 4,
      minY: -4,
      maxY: 4,
      points: preLabelled,
      // Only the preimage is drawn: rendering the image too let the
      // answer be read straight off the grid instead of computed.
      polygons: [
        CoordinatePlanePolygon(vertices: preLabelled),
      ],
    ),
    correctAnswer: correct,
    distractors: questionDistractors,
    explanation: [
      'Dilating by k centered at origin: (x, y) → (k·x, k·y).',
      '${_coord(pv[0], pv[1])} → ${_coord(iv[0], iv[1])}.',
    ],
    answerFormat: AnswerFormat.string,
    steps: [
      _whereIsVertex(askedLabel, pv, plane(DiagramMark.asking)),
      timesStep('x', pv[0], [acrossTo(pv[0], DiagramMark.asking)]),
      timesStep('y', pv[1], [
        acrossTo(iv[0], DiagramMark.worked),
        upTo(pv[1], DiagramMark.asking),
      ]),
      WalkthroughStep(
        prompt:
            'The new x is ${_signed(iv[0])} and the new y is '
            "${_signed(iv[1])}. What are the coordinates of $askedLabel'?",
        answer: correct,
        distractors: questionDistractors,
        entry: StepEntry.choices,
        answerFormat: AnswerFormat.string,
        diagram: plane(
          DiagramMark.worked,
          segments: [
            acrossTo(iv[0], DiagramMark.worked),
            upTo(iv[1], DiagramMark.worked, at: iv[0]),
          ],
          showImage: true,
        ),
      ),
    ],
  );
}

/// The part of the plane that holds [figures] with a square to spare on
/// every side, for a picture that is about the figures and not about
/// where they are: a whole four-quadrant grid made them specks.
({int minX, int maxX, int minY, int maxY}) _frameAround(
  List<List<List<int>>> figures,
) {
  final all = [for (final f in figures) ...f];
  final xs = [for (final v in all) v[0]];
  final ys = [for (final v in all) v[1]];
  return (
    minX: xs.reduce(min) - 1,
    maxX: xs.reduce(max) + 1,
    minY: ys.reduce(min) - 1,
    maxY: ys.reduce(max) + 1,
  );
}

/// Whether the stretches a0–a1 and b0–b1 share more than a point.
/// The walk-throughs below use it so that what they mark on one figure
/// never covers what they mark on the other.
bool _stretchesOverlap(int a0, int a1, int b0, int b1) =>
    min(max(a0, a1), max(b0, b1)) > max(min(a0, a1), min(b0, b1));

// ─────────────────────────────────────────────────────────────────────────
// congruence_via_transformations (Grade 8)
// ─────────────────────────────────────────────────────────────────────────

/// Show preimage + image; ask "Are these two figures congruent?" The
/// image is produced by either a rigid transformation (T / R / Rot —
/// congruent) or a dilation with k > 1 (NOT congruent). 50/50.
GeneratedQuestion congruenceViaTransformations(Random rand) {
  final isCongruent = rand.nextBool();

  int pickNonZero() {
    final n = rand.nextInt(7) - 3; // -3..3
    return n == 0 ? (rand.nextBool() ? 1 : -1) : n;
  }

  late List<List<int>> pre;
  for (var attempt = 0; attempt < 200; attempt++) {
    pre = [
      [pickNonZero(), pickNonZero()],
      [pickNonZero(), pickNonZero()],
      [pickNonZero(), pickNonZero()],
    ];
    if (_looksLikeTriangle(pre)) break;
  }

  late List<List<int>> image;
  var moved = ''; // the rigid move in a kid's word, for the walk-through
  if (isCongruent) {
    // Pick T / R / Rot uniformly.
    final kind = rand.nextInt(3);
    switch (kind) {
      case 0: // Translation
        int dx;
        int dy;
        do {
          dx = rand.nextInt(7) - 3;
          dy = rand.nextInt(7) - 3;
        } while (dx == 0 && dy == 0);
        image = [
          for (final v in pre) [v[0] + dx, v[1] + dy],
        ];
        moved = 'slid';
      case 1: // Reflection across x-axis
        image = [
          for (final v in pre) [v[0], -v[1]],
        ];
        moved = 'flipped';
      default: // Rotation 180°
        image = [
          for (final v in pre) [-v[0], -v[1]],
        ];
        moved = 'turned';
    }
  } else {
    // Dilation by k ∈ {2, 3}.
    final k = rand.nextBool() ? 2 : 3;
    image = [
      for (final v in pre) [k * v[0], k * v[1]],
    ];
  }

  // Short enough for one line on a small phone: longer choices pushed
  // the plane off it.
  const correctYes = 'Yes — identical';
  const correctNo = 'No — different size';
  final correct = isCongruent ? correctYes : correctNo;
  final distractors = [
    if (isCongruent) correctNo else correctYes,
    'Only if reflected',
    'Cannot tell',
  ];

  final preLabelled = [
    for (var i = 0; i < 3; i++)
      CoordinatePlanePoint(x: pre[i][0], y: pre[i][1], label: 'ABC'[i]),
  ];

  // Bounds fit BOTH figures — a fixed grid clipped the transformed image.
  final frame = _frameAround([pre, image]);

  // Walk-through: measure one side of each figure, across or up,
  // whichever is fewest squares (a flat or upright side first), so a
  // tripled copy is still quick to count.
  const sides = [(0, 1), (1, 2), (0, 2)];
  var side = sides.first;
  var axis = 0; // 0: across, 1: up and down
  var sideCost = 1 << 20;
  for (final s in sides) {
    for (final ax in const [0, 1]) {
      final along = (pre[s.$2][ax] - pre[s.$1][ax]).abs();
      if (along == 0) continue;
      // Where the dashed stretch would be drawn (see `sameTrack` below).
      final track = pre[s.$1][1 - ax];
      final imageTrack = image[s.$1][1 - ax] == track
          ? image[s.$2][1 - ax]
          : image[s.$1][1 - ax];
      final covered =
          imageTrack == track &&
          _stretchesOverlap(
            pre[s.$1][ax],
            pre[s.$2][ax],
            image[s.$1][ax],
            image[s.$2][ax],
          );
      final cost =
          2 * along +
          (pre[s.$2][1 - ax] == pre[s.$1][1 - ax] ? 0 : 1) +
          (covered ? 1000 : 0);
      if (cost < sideCost) {
        side = s;
        axis = ax;
        sideCost = cost;
      }
    }
  }
  final sideName = '${'ABC'[side.$1]}${'ABC'[side.$2]}';
  final way = axis == 0 ? 'across' : 'up and down';
  final preAlong = (pre[side.$2][axis] - pre[side.$1][axis]).abs();
  final imageAlong = (image[side.$2][axis] - image[side.$1][axis]).abs();

  // The chosen side of one figure with its stretch across (or up) beside
  // it. A slide along that direction would lay the dashed stretch on top
  // of ABC's, so there it starts from the side's other end.
  final sameTrack = image[side.$1][1 - axis] == pre[side.$1][1 - axis];
  List<CoordinatePlaneSegment> alongOf(
    List<List<int>> figure,
    DiagramMark mark,
    String? label,
  ) {
    final swap = sameTrack && identical(figure, image);
    final p = figure[swap ? side.$2 : side.$1];
    final q = figure[swap ? side.$1 : side.$2];
    return [
      if (p[1 - axis] != q[1 - axis])
        CoordinatePlaneSegment(
          x1: p[0],
          y1: p[1],
          x2: q[0],
          y2: q[1],
          mark: mark,
        ),
      CoordinatePlaneSegment(
        x1: p[0],
        y1: p[1],
        x2: axis == 0 ? q[0] : p[0],
        y2: axis == 0 ? p[1] : q[1],
        mark: mark,
        label: label,
      ),
    ];
  }

  CoordinatePlaneSpec plane([
    List<CoordinatePlaneSegment> segments = const [],
  ]) => CoordinatePlaneSpec(
    minX: frame.minX,
    maxX: frame.maxX,
    minY: frame.minY,
    maxY: frame.maxY,
    points: preLabelled,
    polygons: [
      CoordinatePlanePolygon(vertices: preLabelled),
      CoordinatePlanePolygon(
        vertices: [
          for (var i = 0; i < 3; i++)
            CoordinatePlanePoint(x: image[i][0], y: image[i][1]),
        ],
        style: CoordinatePlanePolygonStyle.dashed,
      ),
    ],
    segments: segments,
  );

  return GeneratedQuestion(
    conceptId: 'congruence_via_transformations',
    prompt: 'Are these two figures congruent?',
    diagram: plane(),
    steps: [
      WalkthroughStep(
        prompt:
            'How many squares $way is it from ${sideName[0]} to '
            '${sideName[1]}?',
        answer: '$preAlong',
        entry: StepEntry.keypad,
        diagram: plane(alongOf(pre, DiagramMark.asking, '?')),
      ),
      WalkthroughStep(
        prompt: 'Now the matching side. How many squares $way?',
        answer: '$imageAlong',
        entry: StepEntry.keypad,
        diagram: plane([
          ...alongOf(pre, DiagramMark.worked, '$preAlong'),
          ...alongOf(image, DiagramMark.asking, '?'),
        ]),
      ),
      WalkthroughStep(
        prompt:
            'Congruent means same shape and same size. '
            '${isCongruent ? 'It only $moved.' : 'It grew.'} '
            'Are they congruent?',
        answer: correct,
        distractors: distractors,
        entry: StepEntry.choices,
        answerFormat: AnswerFormat.string,
        diagram: plane([
          ...alongOf(pre, DiagramMark.worked, '$preAlong'),
          ...alongOf(image, DiagramMark.worked, '$imageAlong'),
        ]),
      ),
    ],
    correctAnswer: correct,
    distractors: distractors,
    explanation: [
      if (isCongruent)
        'Rigid moves (T / R / Rot) preserve size and shape: congruent.'
      else
        'Dilation scales the figure — different size; NOT congruent.',
    ],
    answerFormat: AnswerFormat.string,
  );
}

// ─────────────────────────────────────────────────────────────────────────
// similarity_via_transformations (Grade 8)
// ─────────────────────────────────────────────────────────────────────────

/// Show preimage + image; ask "Are these two figures similar?" The
/// image is produced by either:
///   - a similarity transformation (T / R / Rot / uniform dilation) →
///     similar
///   - a non-uniform stretch like `(x, y) → (k·x, y)` → NOT similar
/// 50/50.
GeneratedQuestion similarityViaTransformations(Random rand) {
  final isSimilar = rand.nextBool();

  int pickNonZero() {
    final n = rand.nextInt(5) - 2; // -2..2
    return n == 0 ? (rand.nextBool() ? 1 : -1) : n;
  }

  late List<List<int>> pre;
  for (var attempt = 0; attempt < 200; attempt++) {
    pre = [
      [pickNonZero(), pickNonZero()],
      [pickNonZero(), pickNonZero()],
      [pickNonZero(), pickNonZero()],
    ];
    if (_looksLikeTriangle(pre)) break;
  }

  late List<List<int>> image;
  if (isSimilar) {
    // Similarity transformation. Pick uniform dilation (most distinctive),
    // translation, or rotation 90° uniformly.
    final kind = rand.nextInt(3);
    switch (kind) {
      case 0: // Dilation by 2
        image = [
          for (final v in pre) [2 * v[0], 2 * v[1]],
        ];
      case 1: // Translation
        image = [
          for (final v in pre) [v[0] + 3, v[1] + 2],
        ];
      default: // Rotation 90° CCW
        image = [
          for (final v in pre) [-v[1], v[0]],
        ];
    }
  } else {
    // Non-uniform stretch: scale x by 2 OR y by 2 but not both.
    if (rand.nextBool()) {
      image = [
        for (final v in pre) [2 * v[0], v[1]],
      ];
    } else {
      image = [
        for (final v in pre) [v[0], 2 * v[1]],
      ];
    }
  }

  // Short enough for one line on a small phone: the old three-line
  // choices covered the prompt and shrank the plane to a thumbnail.
  const correctYes = 'Yes — same shape';
  const correctNo = 'No — stretched';
  final correct = isSimilar ? correctYes : correctNo;
  final distractors = [
    if (isSimilar) correctNo else correctYes,
    'Only if congruent',
    'Cannot tell',
  ];

  final preLabelled = [
    for (var i = 0; i < 3; i++)
      CoordinatePlanePoint(x: pre[i][0], y: pre[i][1], label: 'ABC'[i]),
  ];

  // Bounds fit BOTH figures — a fixed grid can clip a scaled image.
  final frame = _frameAround([pre, image]);

  // Walk-through: take one slanted side (a triangle always has one) and
  // compare how far it goes across and up in each figure. The two legs
  // under a side meet at one of two corners; take the longest side and the
  // corners for which the dashed figure's legs don't lie along ABC's.
  bool legsOverlap(
    (int, int) s, {
    required bool swapPre,
    required bool swapImage,
  }) {
    final p = pre[swapPre ? s.$2 : s.$1];
    final q = pre[swapPre ? s.$1 : s.$2];
    final u = image[swapImage ? s.$2 : s.$1];
    final v = image[swapImage ? s.$1 : s.$2];
    return (p[1] == u[1] && _stretchesOverlap(p[0], q[0], u[0], v[0])) ||
        (q[0] == v[0] && _stretchesOverlap(p[1], q[1], u[1], v[1]));
  }

  const sides = [(0, 1), (1, 2), (0, 2)];
  var side = sides.first;
  var swapPre = false;
  var swapImage = false;
  var sideSize = 0;
  var sideClear = false;
  for (final s in sides) {
    final dx = (pre[s.$2][0] - pre[s.$1][0]).abs();
    final dy = (pre[s.$2][1] - pre[s.$1][1]).abs();
    final size = dx * dy;
    if (size == 0) continue;
    for (final (sp, si) in const [
      (false, false),
      (false, true),
      (true, false),
      (true, true),
    ]) {
      final clear = !legsOverlap(s, swapPre: sp, swapImage: si);
      if (clear == sideClear ? size > sideSize : clear) {
        side = s;
        swapPre = sp;
        swapImage = si;
        sideSize = size;
        sideClear = clear;
      }
    }
  }
  final preAcross = (pre[side.$2][0] - pre[side.$1][0]).abs();
  final preUp = (pre[side.$2][1] - pre[side.$1][1]).abs();
  final imageAcross = (image[side.$2][0] - image[side.$1][0]).abs();
  final imageUp = (image[side.$2][1] - image[side.$1][1]).abs();
  // A quarter turn swaps across and up; every other move multiplies each
  // of them by a whole number.
  final turned =
      (image[side.$2][0] - image[side.$1][0]) ==
          -(pre[side.$2][1] - pre[side.$1][1]) &&
      (image[side.$2][1] - image[side.$1][1]) ==
          (pre[side.$2][0] - pre[side.$1][0]);
  final timesAcross = preAcross == 0 ? 0 : imageAcross ~/ preAcross;
  final timesUp = preUp == 0 ? 0 : imageUp ~/ preUp;

  (List<int>, List<int>) ends(List<List<int>> figure) =>
      (identical(figure, image) ? swapImage : swapPre)
      ? (figure[side.$2], figure[side.$1])
      : (figure[side.$1], figure[side.$2]);
  CoordinatePlaneSegment acrossOf(
    List<List<int>> figure,
    DiagramMark mark,
    String label,
  ) {
    final (p, q) = ends(figure);
    return CoordinatePlaneSegment(
      x1: p[0],
      y1: p[1],
      x2: q[0],
      y2: p[1],
      mark: mark,
      label: label,
    );
  }

  CoordinatePlaneSegment upOf(
    List<List<int>> figure,
    DiagramMark mark,
    String label,
  ) {
    final (p, q) = ends(figure);
    return CoordinatePlaneSegment(
      x1: q[0],
      y1: p[1],
      x2: q[0],
      y2: q[1],
      mark: mark,
      label: label,
    );
  }

  CoordinatePlaneSpec plane([
    List<CoordinatePlaneSegment> segments = const [],
  ]) => CoordinatePlaneSpec(
    minX: frame.minX,
    maxX: frame.maxX,
    minY: frame.minY,
    maxY: frame.maxY,
    points: preLabelled,
    polygons: [
      CoordinatePlanePolygon(vertices: preLabelled),
      CoordinatePlanePolygon(
        vertices: [
          for (var i = 0; i < 3; i++)
            CoordinatePlanePoint(x: image[i][0], y: image[i][1]),
        ],
        style: CoordinatePlanePolygonStyle.dashed,
      ),
    ],
    segments: segments,
  );

  WalkthroughStep verdict(String seen, List<CoordinatePlaneSegment> found) =>
      WalkthroughStep(
        prompt: '$seen Are they similar?',
        answer: correct,
        distractors: distractors,
        entry: StepEntry.choices,
        answerFormat: AnswerFormat.string,
        diagram: plane(found),
      );

  final List<WalkthroughStep>? steps;
  if (sideSize == 0) {
    // No slanted side: only the flat triangle the retry loop gave up on.
    steps = null;
  } else if (turned) {
    final lo = preAcross < preUp ? preAcross : preUp;
    final hi = preAcross < preUp ? preUp : preAcross;
    steps = [
      WalkthroughStep(
        prompt: 'Are the orange lines as long as the dark lines?',
        answer: 'Yes, $lo and $hi again',
        distractors: const ['No, longer', 'No, shorter'],
        entry: StepEntry.choices,
        answerFormat: AnswerFormat.string,
        diagram: plane([
          acrossOf(pre, DiagramMark.none, '$preAcross'),
          upOf(pre, DiagramMark.none, '$preUp'),
          acrossOf(image, DiagramMark.asking, '$imageAcross'),
          upOf(image, DiagramMark.asking, '$imageUp'),
        ]),
      ),
      verdict('Similar means same shape, any size. It only turned.', [
        acrossOf(image, DiagramMark.worked, '$imageAcross'),
        upOf(image, DiagramMark.worked, '$imageUp'),
      ]),
    ];
  } else {
    final acrossFound = acrossOf(image, DiagramMark.worked, '×$timesAcross');
    steps = [
      WalkthroughStep(
        prompt:
            'Look at the orange lines going across. '
            '$preAcross × ? = $imageAcross',
        answer: '$timesAcross',
        entry: StepEntry.keypad,
        diagram: plane([
          acrossOf(pre, DiagramMark.asking, '$preAcross'),
          acrossOf(image, DiagramMark.asking, '$imageAcross'),
        ]),
      ),
      WalkthroughStep(
        prompt:
            'Now the orange lines going up and down. '
            '$preUp × ? = $imageUp',
        answer: '$timesUp',
        entry: StepEntry.keypad,
        diagram: plane([
          acrossFound,
          upOf(pre, DiagramMark.asking, '$preUp'),
          upOf(image, DiagramMark.asking, '$imageUp'),
        ]),
      ),
      verdict(
        'Similar means every length times the same number. '
        'Across ×$timesAcross ${timesAcross != timesUp ? 'but' : 'and'} '
        'up ×$timesUp.',
        [acrossFound, upOf(image, DiagramMark.worked, '×$timesUp')],
      ),
    ];
  }

  return GeneratedQuestion(
    conceptId: 'similarity_via_transformations',
    prompt: 'Are these two figures similar?',
    diagram: plane(),
    steps: steps,
    correctAnswer: correct,
    distractors: distractors,
    explanation: [
      if (isSimilar)
        'T / R / Rot / uniform dilation all produce similar figures.'
      else
        'Stretching one direction warps the shape: NOT similar.',
    ],
    answerFormat: AnswerFormat.string,
  );
}
