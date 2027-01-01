import 'dart:math';

import 'package:math_city/domain/questions/diagram_spec.dart';
import 'package:math_city/domain/questions/distractors.dart';
import 'package:math_city/domain/questions/generated_question.dart';

/// K-G2 place-value generators using the new BaseTenBlocks widget:
/// teen_numbers_as_ten_plus.

// ─────────────────────────────────────────────────────────────────────────
// teen_numbers_as_ten_plus (K)
// ─────────────────────────────────────────────────────────────────────────

/// "This is 1 ten and some ones. How many ones are there?" The kid
/// is shown 1 tens-rod and `ones` unit cubes, and answers `ones`.
/// CCSS K.NBT.A.1 — compose 11–19 as ten + extras.
GeneratedQuestion teenNumbersAsTenPlus(Random rand) {
  // Teen numbers strictly: 11..19 → tens=1, ones=1..9.
  final ones = rand.nextInt(9) + 1;
  final total = 10 + ones;
  return GeneratedQuestion(
    conceptId: 'teen_numbers_as_ten_plus',
    prompt:
        'This picture shows $total as 1 ten and some ones. How many ones '
        'are there?',
    diagram: BaseTenBlocksSpec(tens: 1, ones: ones),
    correctAnswer: '$ones',
    // Common kid mistake: count the rod as one of the ones (ones + 1)
    // or report the whole number (total = 10 + ones).
    distractors: integerDistractorsWith(
      ones,
      rand,
      misconception: total,
    ),
    explanation: [
      'The rod is the ten; the $ones little cubes are the ones.',
    ],
    steps: [
      WalkthroughStep(
        prompt: 'The tall rod is the ten. How many cubes is it made of?',
        answer: '10',
        distractors: stepDistractors([1, total, 9], answer: 10),
        diagram: BaseTenBlocksSpec(
          tens: 1,
          ones: ones,
          tensMark: DiagramMark.asking,
          tensLabel: '?',
        ),
      ),
      WalkthroughStep(
        prompt: 'The little cubes are the ones. How many little cubes?',
        answer: '$ones',
        distractors: stepDistractors([
          total,
          ones + 1,
          ones - 1,
        ], answer: ones),
        diagram: BaseTenBlocksSpec(
          tens: 1,
          ones: ones,
          tensMark: DiagramMark.worked,
          tensLabel: '10',
          onesMark: DiagramMark.asking,
          onesLabel: '?',
        ),
      ),
    ],
  );
}
