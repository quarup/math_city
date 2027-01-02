import 'dart:math';

import 'package:math_city/domain/questions/diagram_spec.dart';
import 'package:math_city/domain/questions/generated_question.dart';

/// Coordinate-plane generators using the [CoordinatePlaneSpec] /
/// `CoordinatePlane` widget.
///
/// `plot_*_quadrant` show four candidate points labelled A–D and ask
/// "Which point is at (x, y)?" Distractor points are designed to bait the
/// most common misconceptions (swap x/y, off-by-one in either axis).
///
/// `read_first_quadrant` shows a single labelled point A and asks "What
/// are its coordinates?" with the same misconception distractors as
/// answer choices.

const _minus = '−'; // U+2212

String _coord(int x, int y) {
  String fmt(int n) => n >= 0 ? '$n' : '$_minus${-n}';
  return '(${fmt(x)}, ${fmt(y)})';
}

/// Pick three distractor points for a target `(x, y)` so the four points
/// (target + 3 distractors) are pairwise distinct and all lie inside the
/// box `[minX, maxX] × [minY, maxY]`. Distractor strategy: swap, x-off,
/// y-off — falls back to wider deltas if the first picks collide.
List<List<int>> _pickDistractorPoints(
  int x,
  int y,
  Random rand, {
  required int minX,
  required int maxX,
  required int minY,
  required int maxY,
}) {
  // Candidate distractors, ordered by misconception strength.
  final swapped = [y, x];

  bool inBox(int xx, int yy) =>
      xx >= minX && xx <= maxX && yy >= minY && yy <= maxY;

  // Deltas to try in order; shuffle so distractor positions vary across
  // seeds without changing the "off by one in x" / "off by one in y"
  // categories.
  final deltas = <int>[1, -1, 2, -2]..shuffle(rand);

  int? pickXOff() {
    for (final d in deltas) {
      final xx = x + d;
      if (xx == x) continue;
      if (!inBox(xx, y)) continue;
      // Avoid colliding with the swap-distractor.
      if (xx == swapped[0] && y == swapped[1]) continue;
      return xx;
    }
    return null;
  }

  int? pickYOff() {
    for (final d in deltas) {
      final yy = y + d;
      if (yy == y) continue;
      if (!inBox(x, yy)) continue;
      if (x == swapped[0] && yy == swapped[1]) continue;
      return yy;
    }
    return null;
  }

  final xOff = pickXOff();
  final yOff = pickYOff();

  final out = <List<int>>[];
  final seen = <String>{'$x,$y'};
  void tryAdd(List<int> p) {
    final key = '${p[0]},${p[1]}';
    if (seen.add(key)) out.add(p);
  }

  if (inBox(swapped[0], swapped[1])) tryAdd(swapped);
  if (xOff != null) tryAdd([xOff, y]);
  if (yOff != null) tryAdd([x, yOff]);

  // Fallback: any in-box point distinct from those already chosen.
  for (final dx in <int>[1, -1, 2, -2, 3, -3]) {
    if (out.length >= 3) break;
    for (final dy in <int>[1, -1, 2, -2, 3, -3]) {
      if (out.length >= 3) break;
      final p = [x + dx, y + dy];
      if (inBox(p[0], p[1])) tryAdd(p);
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
// plot_first_quadrant (Grade 5)
// ─────────────────────────────────────────────────────────────────────────

/// "Which point is at (3, 5)?" → "B". Diagram shows four labelled
/// points (A, B, C, D) in the first quadrant; one is at the target, the
/// other three are at the swap and off-by-one misconceptions.
GeneratedQuestion plotFirstQuadrant(Random rand) {
  // Target in [1, 8] × [1, 8] with x != y so the swap distractor is
  // genuinely a different point.
  late int x;
  late int y;
  do {
    x = rand.nextInt(8) + 1;
    y = rand.nextInt(8) + 1;
  } while (x == y);

  final distractors = _pickDistractorPoints(
    x,
    y,
    rand,
    minX: 0,
    maxX: 10,
    minY: 0,
    maxY: 10,
  );

  // Shuffle four (point, label) pairs.
  final allPoints = <List<int>>[
    [x, y],
    ...distractors,
  ];
  final labels = ['A', 'B', 'C', 'D'];
  final order = List<int>.generate(4, (i) => i)..shuffle(rand);

  final points = <CoordinatePlanePoint>[];
  late String correctLabel;
  for (var i = 0; i < 4; i++) {
    final p = allPoints[order[i]];
    final label = labels[i];
    points.add(CoordinatePlanePoint(x: p[0], y: p[1], label: label));
    if (order[i] == 0) correctLabel = label;
  }

  CoordinatePlaneSpec plane(List<CoordinatePlaneSegment> segments) =>
      CoordinatePlaneSpec(
        minX: 0,
        maxX: 10,
        minY: 0,
        maxY: 10,
        points: points,
        segments: segments,
      );
  // The steps across that were found, and the grid line to look up along.
  final across = CoordinatePlaneSegment(
    x1: 0,
    y1: 0,
    x2: x,
    y2: 0,
    mark: DiagramMark.worked,
    label: '$x',
  );
  final lookUp = CoordinatePlaneSegment(
    x1: x,
    y1: 0,
    x2: x,
    y2: 10,
    mark: DiagramMark.asking,
  );
  // The steps up that were found: the way ends on the point.
  final wentUp = CoordinatePlaneSegment(
    x1: x,
    y1: 0,
    x2: x,
    y2: y,
    mark: DiagramMark.worked,
    label: '$y',
  );

  return GeneratedQuestion(
    conceptId: 'plot_first_quadrant',
    prompt: 'Which point is at ${_coord(x, y)}?',
    diagram: CoordinatePlaneSpec(
      minX: 0,
      maxX: 10,
      minY: 0,
      maxY: 10,
      points: points,
    ),
    correctAnswer: correctLabel,
    distractors: labels.where((l) => l != correctLabel).toList(),
    explanation: [
      'Find x = $x on the bottom axis, then go up to y = $y.',
      'Point $correctLabel is at ${_coord(x, y)}.',
    ],
    answerFormat: AnswerFormat.string,
    steps: [
      WalkthroughStep(
        prompt:
            'The point is at ${_coord(x, y)}. Start at 0. '
            'How far across do you go?',
        answer: '$x',
        distractors: _planeStepChoices('$x', [
          '$y',
          '${x + y}',
          '${x + 1}',
        ]),
        entry: StepEntry.choices,
        diagram: plane([
          const CoordinatePlaneSegment(
            x1: 0,
            y1: 0,
            x2: 10,
            y2: 0,
            mark: DiagramMark.asking,
          ),
        ]),
      ),
      WalkthroughStep(
        prompt: 'The point is at ${_coord(x, y)}. How far up do you go?',
        answer: '$y',
        distractors: _planeStepChoices('$y', [
          '$x',
          '${x + y}',
          '${y + 1}',
        ]),
        entry: StepEntry.choices,
        diagram: plane([across, lookUp]),
      ),
      WalkthroughStep(
        prompt: '$x across, then $y up. Which point is there?',
        answer: correctLabel,
        distractors: labels.where((l) => l != correctLabel).toList(),
        entry: StepEntry.choices,
        answerFormat: AnswerFormat.string,
        diagram: plane([across, wentUp]),
      ),
    ],
  );
}

// ─────────────────────────────────────────────────────────────────────────
// read_first_quadrant (Grade 5)
// ─────────────────────────────────────────────────────────────────────────

/// "What are the coordinates of point A?" → "(3, 5)". Diagram shows one
/// labelled point A; MC distractors are the swap and off-by-one
/// misconception coordinates.
GeneratedQuestion readFirstQuadrant(Random rand) {
  late int x;
  late int y;
  do {
    x = rand.nextInt(8) + 1;
    y = rand.nextInt(8) + 1;
  } while (x == y);

  final distractorPoints = _pickDistractorPoints(
    x,
    y,
    rand,
    minX: 0,
    maxX: 10,
    minY: 0,
    maxY: 10,
  );

  CoordinatePlaneSpec plane({
    required DiagramMark across,
    DiagramMark up = DiagramMark.none,
    bool guides = false,
  }) => CoordinatePlaneSpec(
    minX: 0,
    maxX: 10,
    minY: 0,
    maxY: 10,
    points: [
      CoordinatePlanePoint(
        x: x,
        y: y,
        label: 'A',
        mark: DiagramMark.asking,
        guides: guides,
      ),
    ],
    segments: [
      CoordinatePlaneSegment(
        x1: 0,
        y1: 0,
        x2: x,
        y2: 0,
        mark: across,
        label: across == DiagramMark.worked ? '$x' : '?',
      ),
      if (up != DiagramMark.none)
        CoordinatePlaneSegment(
          x1: x,
          y1: 0,
          x2: x,
          y2: y,
          mark: up,
          label: up == DiagramMark.worked ? '$y' : '?',
        ),
    ],
  );
  final coordChoices = distractorPoints.map((p) => _coord(p[0], p[1])).toList();

  return GeneratedQuestion(
    conceptId: 'read_first_quadrant',
    prompt: 'What are the coordinates of point A?',
    diagram: CoordinatePlaneSpec(
      minX: 0,
      maxX: 10,
      minY: 0,
      maxY: 10,
      points: [CoordinatePlanePoint(x: x, y: y, label: 'A')],
    ),
    correctAnswer: _coord(x, y),
    distractors: distractorPoints.map((p) => _coord(p[0], p[1])).toList(),
    explanation: [
      'Read the x-coordinate first: A sits above x = $x.',
      'Then the y-coordinate: A sits across from y = $y.',
      'So A = ${_coord(x, y)}.',
    ],
    answerFormat: AnswerFormat.string,
    steps: [
      WalkthroughStep(
        prompt: 'Start at 0. How far across is point A?',
        answer: '$x',
        distractors: _planeStepChoices('$x', ['$y', '${x + 1}', '${x - 1}']),
        entry: StepEntry.choices,
        diagram: plane(across: DiagramMark.asking, guides: true),
      ),
      WalkthroughStep(
        prompt: 'From there, how far up is point A?',
        answer: '$y',
        distractors: _planeStepChoices('$y', ['$x', '${y + 1}', '${y - 1}']),
        entry: StepEntry.choices,
        diagram: plane(across: DiagramMark.worked, up: DiagramMark.asking),
      ),
      WalkthroughStep(
        prompt: 'Across comes first, then up. What are the coordinates of A?',
        answer: _coord(x, y),
        distractors: coordChoices,
        entry: StepEntry.choices,
        answerFormat: AnswerFormat.string,
        diagram: plane(across: DiagramMark.worked, up: DiagramMark.worked),
      ),
    ],
  );
}

// ─────────────────────────────────────────────────────────────────────────
// plot_four_quadrants (Grade 6)
// ─────────────────────────────────────────────────────────────────────────

/// "Which point is at (−2, 3)?" → "C". Same shape as
/// [plotFirstQuadrant] but the target's x and y can each be negative;
/// neither is allowed to be 0 (axis points are visually ambiguous on a
/// small grid).
GeneratedQuestion plotFourQuadrants(Random rand) {
  // Target in [-4, 4] and the distractor box one cell inside the ±5
  // frame, so no dot ever sits on the grid edge (edge dots rendered
  // half-clipped and their labels crowded the frame corner).
  int pickNonZero() {
    final n = rand.nextInt(9) - 4; // -4..4
    return n == 0 ? (rand.nextBool() ? 1 : -1) : n;
  }

  late int x;
  late int y;
  do {
    x = pickNonZero();
    y = pickNonZero();
  } while (x == y);

  final distractors = _pickDistractorPoints(
    x,
    y,
    rand,
    minX: -4,
    maxX: 4,
    minY: -4,
    maxY: 4,
  );

  final allPoints = <List<int>>[
    [x, y],
    ...distractors,
  ];
  final labels = ['A', 'B', 'C', 'D'];
  final order = List<int>.generate(4, (i) => i)..shuffle(rand);

  final points = <CoordinatePlanePoint>[];
  late String correctLabel;
  for (var i = 0; i < 4; i++) {
    final p = allPoints[order[i]];
    final label = labels[i];
    points.add(CoordinatePlanePoint(x: p[0], y: p[1], label: label));
    if (order[i] == 0) correctLabel = label;
  }

  CoordinatePlaneSpec plane(List<CoordinatePlaneSegment> segments) =>
      CoordinatePlaneSpec(
        minX: -5,
        maxX: 5,
        minY: -5,
        maxY: 5,
        points: points,
        segments: segments,
      );
  String signed(int n) => n >= 0 ? '$n' : '$_minus${-n}';
  final wayX = x > 0 ? 'right' : 'left';
  final wayY = y > 0 ? 'up' : 'down';
  const ways = ['left', 'right', 'up', 'down'];
  // The steps across that were found, and the grid line to look along.
  final across = CoordinatePlaneSegment(
    x1: 0,
    y1: 0,
    x2: x,
    y2: 0,
    mark: DiagramMark.worked,
    label: signed(x),
    // Over the axis when the way then goes down.
    labelFlipped: y < 0,
  );
  final lookAlong = CoordinatePlaneSegment(
    x1: x,
    y1: -5,
    x2: x,
    y2: 5,
    mark: DiagramMark.asking,
  );
  // The steps up or down that were found: the way ends on the point.
  final wentAlong = CoordinatePlaneSegment(
    x1: x,
    y1: 0,
    x2: x,
    y2: y,
    mark: DiagramMark.worked,
    label: signed(y),
    labelFlipped: x < 0,
  );

  return GeneratedQuestion(
    conceptId: 'plot_four_quadrants',
    prompt: 'Which point is at ${_coord(x, y)}?',
    diagram: CoordinatePlaneSpec(
      minX: -5,
      maxX: 5,
      minY: -5,
      maxY: 5,
      points: points,
    ),
    correctAnswer: correctLabel,
    distractors: labels.where((l) => l != correctLabel).toList(),
    explanation: [
      'x is ${x >= 0 ? "right" : "left"} of the y-axis.',
      'y is ${y >= 0 ? "above" : "below"} the x-axis.',
      'Point $correctLabel is at ${_coord(x, y)}.',
    ],
    answerFormat: AnswerFormat.string,
    steps: [
      WalkthroughStep(
        prompt:
            'The point is at ${_coord(x, y)}. Start at 0. '
            'Which way do you go for the ${signed(x)}?',
        answer: wayX,
        distractors: ways.where((w) => w != wayX).toList(),
        entry: StepEntry.choices,
        answerFormat: AnswerFormat.string,
        diagram: plane([
          const CoordinatePlaneSegment(
            x1: -5,
            y1: 0,
            x2: 5,
            y2: 0,
            mark: DiagramMark.asking,
          ),
        ]),
      ),
      WalkthroughStep(
        prompt:
            'The point is at ${_coord(x, y)}. '
            'Which way do you go for the ${signed(y)}?',
        answer: wayY,
        distractors: ways.where((w) => w != wayY).toList(),
        entry: StepEntry.choices,
        answerFormat: AnswerFormat.string,
        diagram: plane([across, lookAlong]),
      ),
      WalkthroughStep(
        prompt:
            '${x.abs()} $wayX, then ${y.abs()} $wayY. '
            'Which point is there?',
        answer: correctLabel,
        distractors: labels.where((l) => l != correctLabel).toList(),
        entry: StepEntry.choices,
        answerFormat: AnswerFormat.string,
        diagram: plane([across, wentAlong]),
      ),
    ],
  );
}

// ─────────────────────────────────────────────────────────────────────────
// coord_distance_same_line (Grade 6)
// ─────────────────────────────────────────────────────────────────────────

/// "What is the distance from A to B?" where A and B share one
/// coordinate (same x → vertical line, or same y → horizontal line). The
/// answer is the absolute difference on the *other* axis. Diagram shows
/// both points labelled on a four-quadrant grid.
GeneratedQuestion coordDistanceSameLine(Random rand) {
  final sameX = rand.nextBool();
  // Shared coordinate is anywhere in the range; the *differing* axis
  // picks two distinct values v1 < v2 with v2 − v1 ∈ [2, 8].
  final shared = rand.nextInt(11) - 5; // -5..5
  final diff = rand.nextInt(7) + 2; // 2..8
  // Pick v1 so that v2 = v1 + diff also fits inside [-5, 5].
  final v1 = rand.nextInt(11 - diff) - 5; // -5..(5-diff)
  final v2 = v1 + diff;

  late int ax;
  late int ay;
  late int bx;
  late int by;
  if (sameX) {
    ax = shared;
    bx = shared;
    ay = v1;
    by = v2;
  } else {
    ax = v1;
    bx = v2;
    ay = shared;
    by = shared;
  }
  final correct = diff;

  // Misconception distractors:
  //   - off-by-one in either direction (boundary-miscount)
  //   - sum |v1| + |v2| (added the two coordinates instead of subtracted)
  //   - just one of the coordinates (didn't subtract at all)
  final candidates = <String>[
    '${correct + 1}',
    '${correct - 1}',
    '${v1.abs() + v2.abs()}',
    '${v1.abs()}',
    '${v2.abs()}',
  ];

  // Typeset minus for negatives, parenthesised after the operator so
  // "|5 − -2|" reads as |5 − (−2)|.
  final distanceLine =
      'Distance = '
      '|${v2 < 0 ? "−${-v2}" : "$v2"} − '
      '${v1 < 0 ? "(−${-v1})" : "$v1"}| = $correct.';

  CoordinatePlaneSpec plane({
    DiagramMark a = DiagramMark.none,
    DiagramMark b = DiagramMark.none,
    bool gap = false,
  }) => CoordinatePlaneSpec(
    minX: -5,
    maxX: 5,
    minY: -5,
    maxY: 5,
    points: [
      CoordinatePlanePoint(
        x: ax,
        y: ay,
        label: a == DiagramMark.worked ? 'A ${_coord(ax, ay)}' : 'A',
        mark: a,
      ),
      CoordinatePlanePoint(
        x: bx,
        y: by,
        label: b == DiagramMark.worked ? 'B ${_coord(bx, by)}' : 'B',
        mark: b,
      ),
    ],
    segments: [
      if (gap)
        CoordinatePlaneSegment(
          x1: ax,
          y1: ay,
          x2: bx,
          y2: by,
          mark: DiagramMark.asking,
          label: '?',
        ),
    ],
  );
  List<String> pointChoices(int x, int y) => _planeStepChoices(_coord(x, y), [
    _coord(y, x),
    _coord(x + 1, y),
    _coord(x, y + 1),
    _coord(x - 1, y),
  ]);
  String signed(int n) => n >= 0 ? '$n' : '$_minus${-n}';
  final questionDistractors = _distinctIntStrings(correct, candidates);

  return GeneratedQuestion(
    conceptId: 'coord_distance_same_line',
    prompt: 'What is the distance from A to B?',
    diagram: CoordinatePlaneSpec(
      minX: -5,
      maxX: 5,
      minY: -5,
      maxY: 5,
      points: [
        CoordinatePlanePoint(x: ax, y: ay, label: 'A'),
        CoordinatePlanePoint(x: bx, y: by, label: 'B'),
      ],
    ),
    correctAnswer: '$correct',
    distractors: questionDistractors,
    explanation: [
      if (sameX)
        'A and B have the same x — measure the gap on the y-axis.'
      else
        'A and B have the same y — measure the gap on the x-axis.',
      distanceLine,
    ],
    steps: [
      WalkthroughStep(
        prompt: 'Where is point A?',
        answer: _coord(ax, ay),
        distractors: pointChoices(ax, ay),
        entry: StepEntry.choices,
        answerFormat: AnswerFormat.string,
        diagram: plane(a: DiagramMark.asking),
        practices: 'plot_four_quadrants',
      ),
      WalkthroughStep(
        prompt: 'Where is point B?',
        answer: _coord(bx, by),
        distractors: pointChoices(bx, by),
        entry: StepEntry.choices,
        answerFormat: AnswerFormat.string,
        diagram: plane(a: DiagramMark.worked, b: DiagramMark.asking),
        practices: 'plot_four_quadrants',
      ),
      WalkthroughStep(
        prompt:
            'Both have ${sameX ? 'x' : 'y'} = ${signed(shared)}. How far is '
            'it from ${sameX ? 'y' : 'x'} = ${signed(v1)} to '
            '${sameX ? 'y' : 'x'} = ${signed(v2)}?',
        answer: '$correct',
        distractors: questionDistractors,
        entry: StepEntry.choices,
        diagram: plane(
          a: DiagramMark.worked,
          b: DiagramMark.worked,
          gap: true,
        ),
      ),
    ],
  );
}

// ─────────────────────────────────────────────────────────────────────────
// pythagorean_distance_coords (Grade 8)
// ─────────────────────────────────────────────────────────────────────────

/// "What is the distance from A to B?" where A and B are at the
/// endpoints of a Pythagorean triple's legs. Triples restricted to
/// (3, 4, 5) and (6, 8, 10) so the answer is always an integer; both
/// endpoints kept inside `[-8, 8]`. Diagram shows the two labelled
/// points on a four-quadrant grid.
GeneratedQuestion pythagoreanDistanceCoords(Random rand) {
  // Pick a triple (a, b, c) and a random orientation of the legs.
  final triple = rand.nextBool() ? (3, 4, 5) : (6, 8, 10);
  final a0 = triple.$1;
  final b0 = triple.$2;
  final c = triple.$3;
  // Random orientation: swap legs and/or negate either.
  final dx = (rand.nextBool() ? a0 : b0) * (rand.nextBool() ? 1 : -1);
  final dyRaw = (a0 + b0) - dx.abs(); // the other leg's magnitude
  final dy = dyRaw * (rand.nextBool() ? 1 : -1);

  const lo = -8;
  const hi = 8;
  // Keep both endpoints one cell inside the frame — a dot ON the
  // boundary renders half-clipped against the plot edge.
  const inLo = lo + 1;
  const inHi = hi - 1;
  // Pick ax so that both ax and ax + dx stay in [inLo, inHi].
  final axMin = dx >= 0 ? inLo : inLo - dx;
  final axMax = dx >= 0 ? inHi - dx : inHi;
  final ax = axMin + rand.nextInt(axMax - axMin + 1);
  final ayMin = dy >= 0 ? inLo : inLo - dy;
  final ayMax = dy >= 0 ? inHi - dy : inHi;
  final ay = ayMin + rand.nextInt(ayMax - ayMin + 1);
  final bx = ax + dx;
  final by = ay + dy;

  final absDx = dx.abs();
  final absDy = dy.abs();
  final correct = c;
  final candidates = <String>[
    // Forgot the square root — gave a² + b².
    '${absDx * absDx + absDy * absDy}',
    // Added the legs instead of using the theorem.
    '${absDx + absDy}',
    // Gave one leg.
    '$absDx',
    '$absDy',
    // Off-by-one (boundary miscount).
    '${correct + 1}',
    '${correct - 1}',
  ];

  // The right triangle under the line from A to B: its corner is below
  // the line, so the side labels sit outside the triangle.
  final cornerY = ay < by ? ay : by;
  final leftX = ax < bx ? ax : bx;
  final rightX = ax < bx ? bx : ax;
  final risesRight = (dx > 0) == (dy > 0);
  final cornerX = risesRight ? rightX : leftX;
  CoordinatePlaneSpec plane({
    DiagramMark bottom = DiagramMark.none,
    DiagramMark side = DiagramMark.none,
    DiagramMark slant = DiagramMark.none,
    String work = '',
  }) => CoordinatePlaneSpec(
    footer: work,
    footerMark: DiagramMark.asking,
    minX: lo,
    maxX: hi,
    minY: lo,
    maxY: hi,
    points: [
      CoordinatePlanePoint(x: ax, y: ay, label: 'A'),
      CoordinatePlanePoint(x: bx, y: by, label: 'B'),
    ],
    segments: [
      CoordinatePlaneSegment(
        x1: ax,
        y1: ay,
        x2: bx,
        y2: by,
        mark: slant,
        label: slant == DiagramMark.asking ? '?' : null,
      ),
      CoordinatePlaneSegment(
        x1: leftX,
        y1: cornerY,
        x2: rightX,
        y2: cornerY,
        mark: bottom,
        label: switch (bottom) {
          DiagramMark.none => null,
          DiagramMark.asking => '?',
          DiagramMark.worked => '$absDx',
        },
      ),
      CoordinatePlaneSegment(
        x1: cornerX,
        y1: cornerY,
        x2: cornerX,
        y2: cornerY + absDy,
        mark: side,
        label: switch (side) {
          DiagramMark.none => null,
          DiagramMark.asking => '?',
          DiagramMark.worked => '$absDy',
        },
        labelFlipped: !risesRight,
      ),
    ],
  );
  final sumOfSquares = absDx * absDx + absDy * absDy;
  final questionDistractors = _distinctIntStrings(correct, candidates);

  return GeneratedQuestion(
    conceptId: 'pythagorean_distance_coords',
    prompt: 'What is the distance from A to B?',
    diagram: CoordinatePlaneSpec(
      minX: lo,
      maxX: hi,
      minY: lo,
      maxY: hi,
      points: [
        CoordinatePlanePoint(x: ax, y: ay, label: 'A'),
        CoordinatePlanePoint(x: bx, y: by, label: 'B'),
      ],
    ),
    correctAnswer: '$correct',
    distractors: questionDistractors,
    explanation: [
      'Horizontal leg: $absDx. Vertical leg: $absDy.',
      'a² + b² = ${absDx * absDx + absDy * absDy} = $correct².',
      'Distance = $correct.',
    ],
    steps: [
      WalkthroughStep(
        prompt: 'Make a right triangle. How long is its bottom side?',
        answer: '$absDx',
        distractors: _planeStepChoices('$absDx', [
          '$absDy',
          '${absDx + 1}',
          '${absDx - 1}',
        ]),
        entry: StepEntry.choices,
        diagram: plane(bottom: DiagramMark.asking),
      ),
      WalkthroughStep(
        prompt: 'How long is the side that goes up?',
        answer: '$absDy',
        distractors: _planeStepChoices('$absDy', [
          '$absDx',
          '${absDy + 1}',
          '${absDy - 1}',
        ]),
        entry: StepEntry.choices,
        diagram: plane(bottom: DiagramMark.worked, side: DiagramMark.asking),
      ),
      WalkthroughStep(
        prompt:
            'Square both sides. $absDx² is ${absDx * absDx}. '
            'What is $absDy²?',
        answer: '${absDy * absDy}',
        distractors: _planeStepChoices('${absDy * absDy}', [
          '${2 * absDy}',
          '${absDx * absDy}',
          '${absDy * absDy + absDy}',
        ]),
        entry: StepEntry.choices,
        diagram: plane(
          bottom: DiagramMark.worked,
          side: DiagramMark.worked,
          work: '$absDx² + $absDy² = ${absDx * absDx} + ?',
        ),
      ),
      WalkthroughStep(
        prompt: 'Add the squares of the two sides. What do you get?',
        answer: '$sumOfSquares',
        distractors: _planeStepChoices('$sumOfSquares', [
          '${sumOfSquares + 10}',
          '${sumOfSquares - 10}',
          '${sumOfSquares + 1}',
        ]),
        entry: StepEntry.choices,
        diagram: plane(
          bottom: DiagramMark.worked,
          side: DiagramMark.worked,
          work: '${absDx * absDx} + ${absDy * absDy} = ?',
        ),
      ),
      WalkthroughStep(
        prompt:
            'The distance times itself is $sumOfSquares. '
            'What is the distance?',
        answer: '$correct',
        distractors: questionDistractors,
        entry: StepEntry.choices,
        diagram: plane(
          bottom: DiagramMark.worked,
          side: DiagramMark.worked,
          slant: DiagramMark.asking,
        ),
      ),
    ],
  );
}

/// Three unique stringified-integer distractors that differ from
/// [correct]. Falls back to ±i bumps if the candidate pool dedupes
/// to fewer than 3.
List<String> _distinctIntStrings(int correct, List<String> candidates) {
  final out = <String>[];
  final seen = <String>{'$correct'};
  for (final c in candidates) {
    if (out.length >= 3) break;
    if (seen.add(c)) out.add(c);
  }
  for (var i = 2; out.length < 3 && i < 30; i++) {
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
