import 'dart:math';

import 'package:math_city/domain/questions/diagram_spec.dart';
import 'package:math_city/domain/questions/distractors.dart';
import 'package:math_city/domain/questions/generated_question.dart';

/// G4 protractor generators using the new Protractor widget:
/// measure_angle_protractor, draw_angle_protractor.

// ─────────────────────────────────────────────────────────────────────────
// measure_angle_protractor (G4)
// ─────────────────────────────────────────────────────────────────────────

/// Show an angle drawn over a protractor (with tick labels); kid reads
/// the measure. CCSS 4.MD.C.6.
///
/// Angle drawn to the nearest 5°, in [15, 165] so the kid can't guess
/// "90 or 180" trivially. Misconception distractor: read the wrong scale
/// (180 − a, since protractors carry both directions of tick labels).
/// Walk-through for reading an angle of [a]° off the protractor: the flat
/// ray sits on 0, follow the scale to the last printed number before the
/// other ray (numbers are printed every 20°), then count on by 5s along
/// the ticks. Shared by both protractor concepts, which show the same
/// picture.
List<WalkthroughStep> _protractorSteps(int a) {
  const worked = DiagramMark.worked;
  const asking = DiagramMark.asking;
  final last = a - a % 20;
  final first = WalkthroughStep(
    prompt: 'What number on the scale is the flat ray on?',
    answer: '0',
    distractors: stepDistractors([180, 90, a], answer: 0),
    diagram: ProtractorSpec(angleDeg: a, baseRayMark: asking),
  );
  List<String> finalChoices(Iterable<int> slips) => stepDistractors([
    ...slips,
    // Read the scale from the other end.
    180 - a,
    a + 5,
    a - 5,
  ], answer: a);
  if (last == a) {
    // The ray points straight at a printed number.
    return [
      first,
      WalkthroughStep(
        prompt:
            'Go along the scale from 0 to the other ray. '
            'What number is that ray on?',
        answer: '$a',
        distractors: finalChoices([a + 20, a - 20]),
        diagram: ProtractorSpec(
          angleDeg: a,
          baseRayMark: worked,
          rayMark: asking,
          scaleMarks: const {0: worked},
        ),
      ),
    ];
  }
  final countOn = WalkthroughStep(
    prompt:
        'Count on from $last by 5s, one for each tick, up to the ray. '
        'Where do you stop?',
    answer: '$a',
    distractors: finalChoices([
      // Counted each tick as 1.
      last + (a - last) ~/ 5,
      // Jumped to the next printed number.
      last + 20,
    ]),
    diagram: ProtractorSpec(
      angleDeg: a,
      baseRayMark: worked,
      rayMark: asking,
      scaleMarks: {0: worked, last: worked},
      countFromDeg: last,
    ),
  );
  // Under 20° there is no printed number to pass: count on from 0.
  if (last == 0) return [first, countOn];
  return [
    first,
    WalkthroughStep(
      prompt:
          'Go along the scale from 0 to the other ray. '
          'What is the last number you pass?',
      answer: '$last',
      // Read off the scale: four choices would give it away.
      entry: StepEntry.keypad,
      diagram: ProtractorSpec(
        angleDeg: a,
        baseRayMark: worked,
        rayMark: asking,
        scaleMarks: const {0: worked},
      ),
    ),
    countOn,
  ];
}

GeneratedQuestion measureAngleProtractor(Random rand) {
  int a;
  do {
    a = (rand.nextInt(31) + 3) * 5; // 15..165, step 5
  } while (a == 90); // skip trivial right angle
  return GeneratedQuestion(
    conceptId: 'measure_angle_protractor',
    prompt: 'What is the measure of this angle, in degrees?',
    diagram: ProtractorSpec(angleDeg: a),
    correctAnswer: '$a',
    distractors: integerDistractorsWith(
      a,
      rand,
      // Misconception: read the outer scale (which protractors print
      // for the other direction). 180 − a is the most common kid error.
      misconception: 180 - a,
    ),
    explanation: ['The second ray crosses the $a° tick.'],
    steps: _protractorSteps(a),
  );
}

// ─────────────────────────────────────────────────────────────────────────
// draw_angle_protractor (G4)
// ─────────────────────────────────────────────────────────────────────────

/// "An angle measures $a°. Which protractor figure shows it drawn
/// correctly?" — we don't have a 4-choice picture-MC infrastructure yet,
/// so this is shaped instead as the inverse of the measure task: the
/// diagram is labelled inside the wedge with the target angle, and the
/// kid types the measure value back. This drills the same "match angle
/// measure to figure" skill while staying inside the text-answer UI.
///
/// CCSS 4.MD.C.6.
GeneratedQuestion drawAngleProtractor(Random rand) {
  int a;
  do {
    a = (rand.nextInt(31) + 3) * 5; // 15..165, step 5
  } while (a == 90);
  final scaleWarning =
      'Start from the 0 on the first ray. Counting from the 180 end '
      'would wrongly give ${180 - a}°.';
  return GeneratedQuestion(
    conceptId: 'draw_angle_protractor',
    // No label inside the wedge — printing the answer there reduced the
    // task to reading it back. The kid reads the scale where the second
    // ray crosses instead, so the 180−a wrong-scale trap is real.
    prompt:
        'A student drew this angle with a protractor. Read the scale: '
        'what angle did they draw, in degrees?',
    diagram: ProtractorSpec(angleDeg: a),
    correctAnswer: '$a',
    distractors: integerDistractorsWith(
      a,
      rand,
      misconception: 180 - a,
    ),
    explanation: [
      'One ray points at 0°; the other crosses the scale at $a°.',
      scaleWarning,
    ],
    steps: _protractorSteps(a),
  );
}
