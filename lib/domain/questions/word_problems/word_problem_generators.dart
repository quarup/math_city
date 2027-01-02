import 'dart:math';

import 'package:math_city/domain/questions/distractors.dart';
import 'package:math_city/domain/questions/generated_question.dart';
import 'package:math_city/domain/questions/word_problems/word_problem_framework.dart';

/// 1-step + or − word problem with operands ≥ 2 and result ≥ 2 (so item
/// nouns stay plural).
///
/// Constraints:
///   * Addition: a ∈ [2, 98], b ∈ [2, 100 − a], so a + b ∈ [4, 100].
///   * Subtraction: a ∈ [4, 100], b ∈ [2, a − 2], so a − b ∈ [2, 98].
///
/// Op is chosen by the random `WordProblemContext`, so each invocation
/// surfaces both shapes proportionally to the contexts in `addSubContextsV1`.
///
/// The concept ID is `add_word_problems_within_100` for legacy reasons —
/// the curriculum.md row covers `+/− word problems (100)`. The Dart
/// function is named for what it does.
///
/// Misconception distractor: the opposite operation (added when sub, or
/// subtracted when add). Dropped automatically if it's negative.
GeneratedQuestion addSubWordProblemsWithin100(Random rand) {
  final name = pickRandom(wordProblemNames, rand);
  final context = pickRandom(addSubContextsV1, rand);
  final items = pickWordProblemItem(context, rand);

  final int a;
  final int b;
  final int correct;
  final int misconception;
  final List<String> explanation;

  if (context.op == WordProblemOp.add) {
    a = 2 + rand.nextInt(97); // 2..98
    b = 2 + rand.nextInt(99 - a); // 2..(100 − a)
    correct = a + b;
    misconception = a - b; // operation confusion
    explanation = [
      'Start with $a $items.',
      'Add $b more: $a + $b = $correct.',
      '$name has $correct $items.',
    ];
  } else {
    // Subtraction: ensure result ≥ 2 (plural items) and b ≥ 2.
    a = 4 + rand.nextInt(97); // 4..100
    b = 2 + rand.nextInt(a - 3); // 2..(a − 2)
    correct = a - b;
    misconception = a + b; // operation confusion
    explanation = [
      'Start with $a $items.',
      'Take away $b: $a − $b = $correct.',
      '$name has $correct $items left.',
    ];
  }

  final prompt = composeWordProblem(
    name: name,
    items: items,
    a: a,
    b: b,
    context: context,
  );

  final distractors = integerDistractorsWith(
    correct,
    rand,
    misconception: misconception,
  );

  return GeneratedQuestion(
    conceptId: 'add_word_problems_within_100',
    prompt: prompt,
    correctAnswer: correct.toString(),
    distractors: distractors,
    explanation: explanation,
    steps: _addSubWordSteps(
      story: prompt,
      action: context.action
          .replaceAll('{Name}', name)
          .replaceAll('{b}', '$b')
          .replaceAll('{items}', items),
      items: items,
      adds: context.op == WordProblemOp.add,
      a: a,
      b: b,
    ),
  );
}

/// Walk-through: choose what to do, then do it, tens before ones when the
/// second number has both.
List<WalkthroughStep> _addSubWordSteps({
  required String story,
  required String action,
  required String items,
  required bool adds,
  required int a,
  required int b,
}) {
  final sign = adds ? '+' : '−';
  final verb = adds ? 'add' : 'take away';
  WalkthroughStep work(
    String prompt,
    int from,
    int by,
    List<WorkLine> done,
  ) {
    final result = adds ? from + by : from - by;
    final top = adds ? result : from;
    return WalkthroughStep(
      prompt: prompt,
      answer: '$result',
      distractors: stepDistractors([
        if (!adds) from + by else if (from > by) from - by,
        result + 10,
        result - 1,
        result + 1,
      ], answer: result),
      diagram: WorkBoardSpec(
        story: story,
        lines: [
          ...done,
          WorkLine('$from $sign $by = ?', mark: DiagramMark.asking),
        ],
      ),
      practices: adds
          ? (top <= 20 ? 'add_within_20' : 'add_within_100')
          : (top <= 20 ? 'sub_within_20' : 'sub_within_100'),
    );
  }

  final ones = b % 10;
  final tens = b - ones;
  final middle = adds ? a + tens : a - tens;
  return [
    WalkthroughStep(
      prompt: 'Read the orange part. What do you do with $a and $b?',
      answer: '$a $sign $b',
      distractors: ['$a ${adds ? '−' : '+'} $b', '$a × $b'],
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: WorkBoardSpec(story: story, storyHighlights: [action]),
    ),
    if (tens > 0 && ones > 0) ...[
      work('$b is $tens and $ones. First $verb the $tens.', a, tens, const []),
      work('Now $verb the other $ones.', middle, ones, [
        WorkLine('$a $sign $tens = $middle', mark: DiagramMark.worked),
      ]),
    ] else
      work(
        adds
            ? '$b more. How many $items now?'
            : '$b fewer. How many $items now?',
        a,
        b,
        const [],
      ),
  ];
}

/// Two-step +/− word problem. Picks two contexts from `addSubContextsV1`,
/// generates `a`, `b1`, `b2` so that the intermediate and final results
/// stay within [2, 100], and emits a single prompt that strings both
/// actions together.
///
/// Retries the operand draws up to 50 times until constraints hold; this
/// is fast in practice because the constraints are loose for a, b1, b2
/// chosen from small ranges.
GeneratedQuestion addSub2stepWordProblems(Random rand) {
  final name = pickRandom(wordProblemNames, rand);

  late WordProblemContext ctx1;
  late WordProblemContext ctx2;
  late String items;
  late int a;
  late int b1;
  late int b2;
  late int intermediate;
  late int correct;

  for (var attempt = 0; attempt < 50; attempt++) {
    ctx1 = pickRandom(addSubContextsV1, rand);
    ctx2 = pickRandom(addSubContextsV1, rand);
    // Item must satisfy both contexts' edibility requirements if either
    // uses the eats verb.
    final eats = ctx1.requiresEdibleItems || ctx2.requiresEdibleItems;
    items = eats
        ? pickRandom(edibleWordProblemItems, rand)
        : pickRandom(wordProblemItems, rand);
    a = rand.nextInt(36) + 10; // 10..45
    b1 = rand.nextInt(9) + 2; // 2..10
    b2 = rand.nextInt(9) + 2;
    intermediate = ctx1.op == WordProblemOp.add ? a + b1 : a - b1;
    correct = ctx2.op == WordProblemOp.add
        ? intermediate + b2
        : intermediate - b2;
    if (intermediate >= 2 &&
        intermediate <= 100 &&
        correct >= 2 &&
        correct <= 100) {
      break;
    }
  }

  // Mid-sentence after "Then", so "A friend gives…" starts small.
  String fillAction(WordProblemContext ctx, int b) => ctx.action
      .replaceFirst(RegExp('^A '), 'a ')
      .replaceAll('{Name}', name)
      .replaceAll('{b}', '$b')
      .replaceAll(
        '{items}',
        items,
      );

  final closing = ctx2.op == WordProblemOp.add ? 'have now' : 'have left';
  final prompt =
      '$name has $a $items. '
      'Then ${fillAction(ctx1, b1)} '
      'Then ${fillAction(ctx2, b2)} '
      'How many $items does $name $closing?';

  // Misconception: applied both ops as the first one (e.g. add+add when
  // it should have been add then sub).
  final bothFirstOp = ctx1.op == WordProblemOp.add ? a + b1 + b2 : a - b1 - b2;

  final distractors = integerDistractorsWith(
    correct,
    rand,
    misconception: bothFirstOp,
  );

  // Walk-through: for each action, first choose what to do with the two
  // numbers, then do it. The story stays on the board with the action in
  // question lit up; each finished sum stays under it.
  String sum(int x, WordProblemOp op, int y) =>
      '$x ${op == WordProblemOp.add ? '+' : '−'} $y';
  WalkthroughStep choose(int x, WordProblemContext ctx, int y, String lit) {
    final done = [
      if (x != a)
        WorkLine('${sum(a, ctx1.op, b1)} = $x', mark: DiagramMark.worked),
    ];
    return WalkthroughStep(
      prompt: x == a
          ? 'Look at the orange part. What do you do with $x and $y?'
          : 'Now the next part. What do you do with $x and $y?',
      answer: sum(x, ctx.op, y),
      distractors: [
        sum(
          x,
          ctx.op == WordProblemOp.add ? WordProblemOp.sub : WordProblemOp.add,
          y,
        ),
        '$x × $y',
      ],
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: WorkBoardSpec(
        story: prompt,
        storyHighlights: [lit],
        lines: done,
      ),
    );
  }

  WalkthroughStep work(int x, WordProblemContext ctx, int y, int result) =>
      WalkthroughStep(
        // The sum is on the board; the prompt says what it means.
        prompt: ctx.op == WordProblemOp.add
            ? '$y more. How many $items now?'
            : '$y fewer. How many $items now?',
        answer: '$result',
        distractors: stepDistractors([x, y], answer: result),
        diagram: WorkBoardSpec(
          story: prompt,
          lines: [
            if (x != a)
              WorkLine(
                '${sum(a, ctx1.op, b1)} = $x',
                mark: DiagramMark.worked,
              ),
            WorkLine('${sum(x, ctx.op, y)} = ?', mark: DiagramMark.asking),
          ],
        ),
      );
  final steps = [
    choose(a, ctx1, b1, fillAction(ctx1, b1)),
    work(a, ctx1, b1, intermediate),
    choose(intermediate, ctx2, b2, fillAction(ctx2, b2)),
    work(intermediate, ctx2, b2, correct),
  ];

  return GeneratedQuestion(
    conceptId: 'add_sub_2step_word_problems',
    prompt: prompt,
    correctAnswer: correct.toString(),
    distractors: distractors,
    steps: steps,
    explanation: [
      'Start with $a $items.',
      if (ctx1.op == WordProblemOp.add)
        'After step 1: $a + $b1 = $intermediate.'
      else
        'After step 1: $a − $b1 = $intermediate.',
      if (ctx2.op == WordProblemOp.add)
        'After step 2: $intermediate + $b2 = $correct.'
      else
        'After step 2: $intermediate − $b2 = $correct.',
      '$name has $correct $items.',
    ],
  );
}

/// Multiplicative-comparison word problem ("X has K times as many as Y").
/// Algorithmically generated despite curriculum.md tagging this as
/// `dataset` — the comparison framing is templatable and stays within the
/// word-problem framework's pools.
///
/// Constraints: k ∈ [2, 9], n ∈ [2, 11], so the product k·n ≤ 99 (within
/// 100). Items use the full word-problem pool (not restricted to edibles
/// — the verbs don't require edibility). Prompt template is picked at
/// random from [multCompareTemplatesV1] so kids see varied phrasing of
/// the same multiplicative-comparison concept.
///
/// Misconception distractor: added instead of multiplied (k + n).
GeneratedQuestion multCompareWord(Random rand) {
  // Pick two distinct names — leader (has more) and follower (has less).
  final name1 = pickRandom(wordProblemNames, rand);
  String name2;
  do {
    name2 = pickRandom(wordProblemNames, rand);
  } while (name2 == name1);

  final items = pickRandom(wordProblemItems, rand);
  final k = rand.nextInt(8) + 2; // 2..9
  final n = rand.nextInt(10) + 2; // 2..11
  final correct = k * n;
  final template = pickRandom(multCompareTemplatesV1, rand);
  final prompt = template
      .replaceAll('{Name1}', name1)
      .replaceAll('{Name2}', name2)
      .replaceAll('{k}', '$k')
      .replaceAll('{n}', '$n')
      .replaceAll('{items}', items);

  // Walk-through: who has more, which sum that means, then the sum. The
  // comparison is always the story's first sentence.
  final comparison = prompt.substring(0, prompt.indexOf('. ') + 1);
  final bigger = max(k, n);
  final smaller = min(k, n);
  final steps = [
    WalkthroughStep(
      prompt: 'Read the orange part. Who has more $items?',
      answer: name1,
      distractors: [name2, 'They have the same'],
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: WorkBoardSpec(story: prompt, storyHighlights: [comparison]),
    ),
    WalkthroughStep(
      prompt: 'How do you find how many $items $name1 has?',
      answer: '$k × $n',
      distractors: k == 2 && n == 2
          ? ['$k − $n', '$k ÷ $n']
          : ['$k + $n', '$bigger − $smaller'],
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: WorkBoardSpec(
        story: prompt,
        storyHighlights: [comparison, '$n $items'],
      ),
    ),
    WalkthroughStep(
      prompt: '$k groups of $n. How many $items is that?',
      answer: '$correct',
      distractors: stepDistractors([
        k + n,
        correct + n,
        correct - n,
      ], answer: correct),
      diagram: WorkBoardSpec(
        story: prompt,
        lines: [WorkLine('$k × $n = ?', mark: DiagramMark.asking)],
      ),
      practices: n <= 10 ? 'mult_facts_within_100' : null,
    ),
  ];

  return GeneratedQuestion(
    conceptId: 'mult_compare_word',
    prompt: prompt,
    correctAnswer: correct.toString(),
    distractors: integerDistractorsWith(
      correct,
      rand,
      misconception: k + n, // added instead of multiplied
    ),
    steps: steps,
    explanation: [
      '$name2 has $n $items.',
      '$name1 has $k times as many, so multiply.',
      '$k × $n = $correct.',
      '$name1 has $correct $items.',
    ],
  );
}
