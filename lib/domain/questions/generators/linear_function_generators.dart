import 'dart:math';

import 'package:math_city/domain/questions/diagram_spec.dart';
import 'package:math_city/domain/questions/generated_question.dart';

/// G8 linear-function generators that build on the `CoordinatePlane`
/// line extension from Chunk 33.
///
/// `identify_linear_vs_nonlinear` shows a table of (x, y) pairs in the
/// prompt and asks whether the relationship is linear; no diagram.
/// `solve_system_by_graphing` draws two lines with a known integer
/// intersection on the coordinate plane and asks for the intersection
/// point.

const _minus = '−'; // U+2212

String _signed(int n) => n >= 0 ? '$n' : '$_minus${-n}';

String _coord(int x, int y) => '(${_signed(x)}, ${_signed(y)})';

// ─────────────────────────────────────────────────────────────────────────
// identify_linear_vs_nonlinear (Grade 8)
// ─────────────────────────────────────────────────────────────────────────

/// "Is this relationship linear or nonlinear?" — show a 4-row table.
/// 50% linear (constant Δy/Δx), 50% nonlinear (Δy/Δx changes). The
/// table itself is the only thing the kid sees — no diagram, no
/// coordinate plane.
GeneratedQuestion identifyLinearVsNonlinear(Random rand) {
  final isLinear = rand.nextBool();
  // x-values are 4 consecutive integers starting at some x0 ∈ [-2, 2].
  // Step is always +1 so the "Δy/Δx is constant" check reduces to
  // "consecutive y-differences are all equal".
  final x0 = rand.nextInt(5) - 2;
  final xs = [for (var i = 0; i < 4; i++) x0 + i];

  late List<int> ys;
  if (isLinear) {
    // y = mx + b with m ∈ {-2, -1, 1, 2} (skip 0 — too obviously linear)
    // and b ∈ [-3, 3].
    final m = const [-2, -1, 1, 2][rand.nextInt(4)];
    final b = rand.nextInt(7) - 3;
    ys = xs.map((x) => m * x + b).toList();
  } else {
    // Nonlinear: y = x² + offset, y = x³ + offset, or |x| + offset.
    // Add a small offset so the table doesn't always start at 0.
    final offset = rand.nextInt(5) - 2;
    switch (rand.nextInt(3)) {
      case 0:
        ys = xs.map((x) => x * x + offset).toList();
      case 1:
        ys = xs.map((x) => x * x * x + offset).toList();
      default:
        ys = xs.map((x) => x.abs() + offset).toList();
    }
    // Safety check: this MIGHT accidentally produce a linear sequence
    // (e.g., y = |x| with x ∈ {0, 1, 2, 3} is monotonic but linear —
    // [0, 1, 2, 3] has constant Δ). Re-roll if so.
    if (_isArithmetic(ys)) return identifyLinearVsNonlinear(rand);
  }

  final correct = isLinear ? 'Linear' : 'Nonlinear';
  // Binary question, binary choices — 'Cannot tell from a table' is
  // never correct (the table is exactly how you tell).
  final distractors = [if (isLinear) 'Nonlinear' else 'Linear'];

  final tableStr = [
    for (var i = 0; i < 4; i++) _coord(xs[i], ys[i]),
  ].join('; ');

  // Walk-through: x goes up by 1 each time, so look at how y changes. Two
  // of the three changes are asked for (for a nonlinear table, two that
  // differ); the third is written in for the verdict.
  final changes = [for (var i = 0; i < 3; i++) ys[i + 1] - ys[i]];
  String change(int d) => d > 0 ? '+$d' : _signed(d);
  final second = isLinear ? 2 : changes.indexWhere((d) => d != changes[0]);
  String jump(int i) => '${_signed(ys[i])} to ${_signed(ys[i + 1])}';
  List<String> changeWrong(int d) => [
    for (final w in {
      if (d != 0) change(-d),
      change(d + 1),
      change(d - 1),
      change(d + 2),
    })
      if (w != change(d)) w,
  ].take(3).toList();
  final xLine = WorkLine('x: ${xs.map(_signed).join(', ')}');
  final yLine = WorkLine('y: ${ys.map(_signed).join(', ')}');
  final steps = <WalkthroughStep>[
    WalkthroughStep(
      prompt: 'x goes up by 1 each time. How does y change from ${jump(0)}?',
      answer: change(changes[0]),
      distractors: changeWrong(changes[0]),
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: WorkBoardSpec(
        lines: [
          xLine,
          yLine,
          WorkLine('${jump(0)}: ?', mark: DiagramMark.asking),
        ],
      ),
    ),
    WalkthroughStep(
      prompt: 'And how does y change from ${jump(second)}?',
      answer: change(changes[second]),
      distractors: changeWrong(changes[second]),
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: WorkBoardSpec(
        lines: [
          xLine,
          yLine,
          WorkLine(
            '${jump(0)}: ${change(changes[0])}',
            mark: DiagramMark.worked,
          ),
          WorkLine('${jump(second)}: ?', mark: DiagramMark.asking),
        ],
      ),
    ),
    WalkthroughStep(
      prompt:
          'Linear means y changes by the same amount every step. '
          'Which is this?',
      answer: correct,
      distractors: distractors,
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: WorkBoardSpec(
        lines: [
          xLine,
          yLine,
          WorkLine(
            'changes in y: ${changes.map(change).join(', ')}',
            mark: DiagramMark.worked,
          ),
        ],
      ),
    ),
  ];

  final deltas = [
    for (var i = 1; i < 4; i++) _signed(ys[i] - ys[i - 1]),
  ].join(', ');

  return GeneratedQuestion(
    conceptId: 'identify_linear_vs_nonlinear',
    // "These (x, y) pairs" — the prompt used to say "Table:" and then
    // render an inline list, which is not a table.
    prompt:
        'These (x, y) pairs come from one relationship: $tableStr. '
        'Is it linear or nonlinear?',
    correctAnswer: correct,
    distractors: distractors,
    explanation: isLinear
        ? [
            'Δy is constant (${_signed(ys[1] - ys[0])} each step).',
            'A constant rate of change means the relationship is linear.',
          ]
        : [
            'Δy varies: $deltas.',
            'A changing rate of change means the relationship is nonlinear.',
          ],
    answerFormat: AnswerFormat.string,
    steps: steps,
  );
}

bool _isArithmetic(List<int> ys) {
  if (ys.length < 2) return true;
  final d = ys[1] - ys[0];
  for (var i = 2; i < ys.length; i++) {
    if (ys[i] - ys[i - 1] != d) return false;
  }
  return true;
}

// ─────────────────────────────────────────────────────────────────────────
// solve_system_by_graphing (Grade 8)
// ─────────────────────────────────────────────────────────────────────────

/// Draw two lines on a `[-6, 6]` four-quadrant plane with a known integer
/// intersection. Ask "Where do the lines intersect?" — 4-choice MC over
/// coordinate strings.
GeneratedQuestion solveSystemByGraphing(Random rand) {
  // Intersection at (a, b) ∈ [-3, 3] × [-3, 3].
  final a = rand.nextInt(7) - 3;
  final b = rand.nextInt(7) - 3;

  // Two distinct slopes from {±1, ±2} so the lines actually cross.
  late int m1;
  late int m2;
  do {
    m1 = const [-2, -1, 1, 2][rand.nextInt(4)];
    m2 = const [-2, -1, 1, 2][rand.nextInt(4)];
  } while (m1 == m2);

  // y-intercepts derived so each line passes through (a, b):
  //   y = m·x + bIntercept  ⇒  bIntercept = b − m·a
  final bInt1 = b - m1 * a;
  final bInt2 = b - m2 * a;

  // Anchor each line at x = a − 2 and x = a + 2 — guaranteed in [-5, 5]
  // since a ∈ [-3, 3]. y at these anchors is b ± 2·m which stays inside
  // [-9, 9] but the renderer clips to the visible rect anyway.
  CoordinatePlaneLine lineFor(int m, int bInt) {
    final x1 = a - 2;
    final x2 = a + 2;
    return CoordinatePlaneLine(
      x1: x1,
      y1: m * x1 + bInt,
      x2: x2,
      y2: m * x2 + bInt,
    );
  }

  final correct = _coord(a, b);
  // Misconception distractors:
  //   - swap (a, b) → (b, a)
  //   - off-by-one in either coord
  //   - "No solution" (the standard "wait, do they cross?" red herring)
  final candidates = <String>[
    if (a != b) _coord(b, a),
    _coord(a + 1, b),
    _coord(a, b + 1),
    _coord(a - 1, b),
    _coord(a, b - 1),
    'No solution',
  ];

  // Walk-through picture: a ring on the crossing, then the way to it
  // from 0, across and up (or down).
  CoordinatePlaneSpec plane({
    required DiagramMark across,
    DiagramMark up = DiagramMark.none,
  }) => CoordinatePlaneSpec(
    minX: -6,
    maxX: 6,
    minY: -6,
    maxY: 6,
    points: [
      CoordinatePlanePoint(
        x: a,
        y: b,
        mark: DiagramMark.asking,
        guides: false,
      ),
    ],
    lines: [
      lineFor(m1, bInt1),
      lineFor(m2, bInt2),
    ],
    segments: [
      CoordinatePlaneSegment(
        x1: 0,
        y1: 0,
        x2: a,
        y2: 0,
        mark: across,
        label: across == DiagramMark.worked ? _signed(a) : '?',
        labelFlipped: b < 0,
      ),
      if (up != DiagramMark.none)
        CoordinatePlaneSegment(
          x1: a,
          y1: 0,
          x2: a,
          y2: b,
          mark: up,
          label: up == DiagramMark.worked ? _signed(b) : '?',
          labelFlipped: a < 0,
        ),
    ],
  );
  List<String> numberChoices(int right, List<int> wrong) {
    final out = <String>[];
    for (final w in wrong) {
      final s = _signed(w);
      if (w != right && !out.contains(s) && out.length < 3) out.add(s);
    }
    return out;
  }

  final questionDistractors = _distinctStrings(correct, candidates);

  return GeneratedQuestion(
    conceptId: 'solve_system_by_graphing',
    prompt: 'At what point do the two lines intersect?',
    diagram: CoordinatePlaneSpec(
      minX: -6,
      maxX: 6,
      minY: -6,
      maxY: 6,
      lines: [
        lineFor(m1, bInt1),
        lineFor(m2, bInt2),
      ],
    ),
    correctAnswer: correct,
    distractors: questionDistractors,
    explanation: [
      'Trace each line. They both pass through ${_coord(a, b)}.',
      'That is the solution to the system.',
    ],
    answerFormat: AnswerFormat.string,
    steps: [
      WalkthroughStep(
        // Left of 0 is a negative x: say which way and ask for it.
        prompt: a > 0
            ? 'Find where the lines cross. How far right of 0 is it?'
            : a < 0
            ? 'The lines cross ${-a} to the left of 0. What is x there?'
            : 'The lines cross on the y-axis. What is x there?',
        answer: _signed(a),
        distractors: numberChoices(a, [-a, b, a + 1, a - 1]),
        entry: StepEntry.choices,
        answerFormat: AnswerFormat.string,
        diagram: plane(across: DiagramMark.asking),
      ),
      WalkthroughStep(
        prompt: b > 0
            ? 'From there, how far up is the crossing?'
            : b < 0
            ? 'From there the crossing is ${-b} down. What is y there?'
            : 'The crossing is on the x-axis. What is y there?',
        answer: _signed(b),
        distractors: numberChoices(b, [-b, a, b + 1, b - 1]),
        entry: StepEntry.choices,
        answerFormat: AnswerFormat.string,
        diagram: plane(across: DiagramMark.worked, up: DiagramMark.asking),
      ),
      WalkthroughStep(
        prompt:
            'x is ${_signed(a)} and y is ${_signed(b)}. x comes first. '
            'At what point do the lines cross?',
        answer: correct,
        distractors: questionDistractors,
        entry: StepEntry.choices,
        answerFormat: AnswerFormat.string,
        diagram: plane(across: DiagramMark.worked, up: DiagramMark.worked),
      ),
    ],
  );
}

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
