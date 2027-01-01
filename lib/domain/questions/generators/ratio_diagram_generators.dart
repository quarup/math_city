import 'dart:math';

import 'package:math_city/domain/questions/diagram_spec.dart';
import 'package:math_city/domain/questions/distractors.dart';
import 'package:math_city/domain/questions/generated_question.dart';

/// G6 ratio generators using the new TapeDiagram and DoubleNumberLine
/// widgets: ratio_table, double_number_line. CCSS 6.RP.A.3.

const List<(String, String)> _ratioContexts = [
  ('scoops of flour', 'scoops of sugar'),
  ('apples', 'oranges'),
  ('red marbles', 'blue marbles'),
  ('spoons of cocoa', 'glasses of milk'),
  ('boys', 'girls'),
];

// ─────────────────────────────────────────────────────────────────────────
// ratio_table (G6)
// ─────────────────────────────────────────────────────────────────────────

/// "A recipe uses a {item1} for every b {item2}. If you have a·k
/// {item1}, how many {item2}?" Answer: b·k.
///
/// The tape diagram shows the unit ratio a:b; the scaled value comes
/// from the prompt. Misconception: added the scale instead of
/// multiplying (a + k or b + k) — the integer-distractor pool covers
/// nearby values which catches this.
GeneratedQuestion ratioTable(Random rand) {
  // Small ratio so the kid can verify by counting unit boxes.
  int a;
  int b;
  do {
    a = rand.nextInt(4) + 2; // 2..5
    b = rand.nextInt(4) + 2;
  } while (a == b);
  final k = rand.nextInt(4) + 2; // 2..5
  final ctx = _ratioContexts[rand.nextInt(_ratioContexts.length)];
  final answer = b * k;

  // Walk-through: how many times the top bar was scaled, then the same
  // for the bottom bar. The sums are written next to the bars' labels.
  TapeDiagramSpec tape({
    required DiagramMark top,
    required String topNote,
    DiagramMark bottom = DiagramMark.none,
    String? bottomNote,
  }) => TapeDiagramSpec(
    topUnits: a,
    bottomUnits: b,
    topLabel: ctx.$1,
    bottomLabel: ctx.$2,
    topMark: top,
    bottomMark: bottom,
    topNote: topNote,
    bottomNote: bottomNote,
  );
  final steps = [
    WalkthroughStep(
      prompt:
          'The top bar is $a ${ctx.$1}. You use ${a * k}. '
          'How many times as many is that?',
      answer: '$k',
      // Subtracted instead; took the bar's own number.
      distractors: stepDistractors([a * k - a, a, k + 1], answer: k),
      diagram: tape(
        top: DiagramMark.asking,
        topNote: '$a × ? = ${a * k}',
      ),
    ),
    WalkthroughStep(
      prompt:
          'So you need $k times as many ${ctx.$2} as the bottom bar. '
          'How many is that?',
      answer: '$answer',
      // Not scaled; added the difference instead of multiplying.
      distractors: stepDistractors(
        [b, a * k + (b - a), b + k],
        answer: answer,
      ),
      diagram: tape(
        top: DiagramMark.worked,
        topNote: '$a × $k = ${a * k}',
        bottom: DiagramMark.asking,
        bottomNote: '$b × $k = ?',
      ),
    ),
  ];

  return GeneratedQuestion(
    conceptId: 'ratio_table',
    prompt:
        'A recipe uses $a ${ctx.$1} for every $b ${ctx.$2}. If you '
        'use ${a * k} ${ctx.$1}, how many ${ctx.$2} do you need?',
    diagram: TapeDiagramSpec(
      topUnits: a,
      bottomUnits: b,
      topLabel: ctx.$1,
      bottomLabel: ctx.$2,
    ),
    correctAnswer: '$answer',
    distractors: integerDistractorsWith(
      answer,
      rand,
      // Misconception: kid uses the unscaled ratio value (didn't apply
      // the multiplier k).
      misconception: b,
    ),
    explanation: [
      'The ratio is $a:$b, so each $a ${ctx.$1} pairs with $b ${ctx.$2}.',
      '${a * k} = $a × $k, so ${ctx.$2} = $b × $k = $answer.',
    ],
    steps: steps,
  );
}

// ─────────────────────────────────────────────────────────────────────────
// double_number_line (G6)
// ─────────────────────────────────────────────────────────────────────────

/// Same proportional reasoning as `ratio_table`, but presented as a
/// double number line with the kid reading the position of one
/// quantity off the other. CCSS 6.RP.A.3.
GeneratedQuestion doubleNumberLine(Random rand) {
  int a;
  int b;
  do {
    a = rand.nextInt(4) + 2; // 2..5
    b = rand.nextInt(4) + 2;
  } while (a == b);
  // Show 5 tick positions: 0..4a on top, 0..3b plus a '?' at the 4th
  // step on the bottom. The asked pair is ON the diagram (asking about
  // a value past the drawn ticks made the question unanswerable from
  // the picture), but the answer itself is masked by the '?'.
  final ctx = _ratioContexts[rand.nextInt(_ratioContexts.length)];
  const k = 4;
  final answer = b * k;

  // Walk-through: find what the bottom line goes up by, then go one more
  // step past the last number printed on it.
  DoubleNumberLineSpec lines({
    required DiagramMark hop,
    DiagramMark blank = DiagramMark.none,
  }) => DoubleNumberLineSpec(
    topValues: [0, a, 2 * a, 3 * a, 4 * a],
    bottomValues: [0, b, 2 * b, 3 * b, 4 * b],
    topLabel: ctx.$1,
    bottomLabel: ctx.$2,
    bottomBlankIndex: 4,
    bottomHopMark: hop,
    bottomHopLabel: hop == DiagramMark.worked ? '+$b' : '+?',
    bottomBlankMark: blank,
  );
  final steps = [
    WalkthroughStep(
      prompt: 'How much does the bottom line go up by at each tick?',
      answer: '$b',
      // Read the top line; read the last number.
      distractors: stepDistractors([a, 3 * b, b + 1], answer: b),
      diagram: lines(hop: DiagramMark.asking),
    ),
    WalkthroughStep(
      prompt:
          'Go up once more from ${3 * b}. '
          'How many ${ctx.$2} go with ${a * k} ${ctx.$1}?',
      answer: '$answer',
      // Stopped at the last number; followed the top line.
      distractors: stepDistractors(
        [3 * b, a * k, 3 * b + a],
        answer: answer,
      ),
      diagram: lines(hop: DiagramMark.worked, blank: DiagramMark.asking),
    ),
  ];

  return GeneratedQuestion(
    conceptId: 'double_number_line',
    prompt:
        'The double number line shows the relationship between '
        '${ctx.$1} and ${ctx.$2}. How many ${ctx.$2} go with ${a * k} '
        '${ctx.$1}?',
    diagram: DoubleNumberLineSpec(
      topValues: [0, a, 2 * a, 3 * a, 4 * a],
      bottomValues: [0, b, 2 * b, 3 * b, 4 * b],
      topLabel: ctx.$1,
      bottomLabel: ctx.$2,
      bottomBlankIndex: 4,
    ),
    correctAnswer: '$answer',
    distractors: integerDistractorsWith(
      answer,
      rand,
      // Misconception: read the last labelled value (3·b) instead of
      // extrapolating to 4·b.
      misconception: 3 * b,
    ),
    explanation: [
      'Each step adds $a ${ctx.$1} on top and $b ${ctx.$2} on the bottom.',
      'After 4 steps: ${a * k} ${ctx.$1} and $answer ${ctx.$2}.',
    ],
    steps: steps,
  );
}
