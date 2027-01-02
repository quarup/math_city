import 'dart:math';

import 'package:math_city/domain/questions/diagram_spec.dart';
import 'package:math_city/domain/questions/distractors.dart';
import 'package:math_city/domain/questions/fraction.dart';
import 'package:math_city/domain/questions/generated_question.dart';

/// Probability generators (Grade 7). All algorithmic; the
/// curriculum-suggested `Spinner` / `Dice` widgets are not needed for
/// the introductory rows since the sample space can be described in
/// words ("Bag has 3 red and 5 blue marbles").

// ─────────────────────────────────────────────────────────────────────────
// probability_zero_to_one (Grade 7)
// ─────────────────────────────────────────────────────────────────────────

/// "An event has probability 0.5. It is most likely…" or
/// "An event is impossible. Its probability is…"
/// Tests the kid's intuition for the 0..1 probability scale via MC.
GeneratedQuestion probabilityZeroToOne(Random rand) {
  // Pick one of a small set of canonical scenarios.
  const scenarios = <(String, String, List<String>)>[
    (
      'An event that is impossible has a probability of:',
      '0',
      ['1', '0.5', '−1'],
    ),
    (
      'An event that is certain to happen has a probability of:',
      '1',
      ['0', '0.5', '100'],
    ),
    (
      'An event with probability 0.5 is best described as:',
      'equally likely',
      ['certain', 'impossible', 'unlikely'],
    ),
    (
      'Which probability means "very unlikely"?',
      '0.1',
      ['0.5', '0.9', '1'],
    ),
    (
      'Which probability means "very likely"?',
      '0.9',
      ['0.1', '0.5', '0'],
    ),
    (
      'A probability of 1.5 is:',
      'not possible',
      ['certain', 'very likely', 'unlikely'],
    ),
  ];
  final index = rand.nextInt(scenarios.length);
  final pick = scenarios[index];

  // Walk-through: the probability line from 0 (never) to 1 (always). The
  // first step finds the place on it in everyday words, the last gives
  // the number or the name.
  NumberLineSpec line(List<NumberLineTick> ticks) => NumberLineSpec(
    min: 0,
    max: 1,
    divisions: 10,
    labelledValues: const [0, 0.5, 1],
    ticks: ticks,
  );
  WalkthroughStep words(
    String prompt,
    String answer,
    List<String> wrong, [
    List<NumberLineTick> ticks = const [],
  ]) => WalkthroughStep(
    prompt: prompt,
    answer: answer,
    distractors: wrong,
    entry: StepEntry.choices,
    answerFormat: AnswerFormat.string,
    diagram: line(ticks),
  );
  WalkthroughStep last(String prompt, List<NumberLineTick> ticks) =>
      words(prompt, pick.$2, pick.$3, ticks);
  const ask = DiagramMark.asking;
  const done = DiagramMark.worked;
  const never = NumberLineTick(value: 0, mark: done, label: '0');
  const always = NumberLineTick(value: 1, mark: done, label: '1');
  const ends = ['Never', 'Half the time', 'Always'];
  List<String> endsBut(String answer) => [
    for (final e in ends)
      if (e != answer) e,
  ];
  final steps = switch (index) {
    0 => [
      words(
        'An event is impossible. How often does it happen?',
        'Never',
        endsBut('Never'),
      ),
      last('Never is the low end of the line. Which number is there?', const [
        NumberLineTick(value: 0, mark: ask, label: '?'),
      ]),
    ],
    1 => [
      words(
        'An event is certain. How often does it happen?',
        'Always',
        endsBut('Always'),
      ),
      last('Always is the high end of the line. Which number is there?', const [
        NumberLineTick(value: 1, mark: ask, label: '?'),
      ]),
    ],
    2 => [
      words(
        '0 is never and 1 is always. Where on the line is 0.5?',
        'In the middle',
        const ['At the low end', 'At the high end'],
      ),
      last(
        'Halfway from never to always: it may happen or not, '
        'with equal chances. That is:',
        const [
          NumberLineTick(value: 0.5, mark: ask, label: '0.5'),
        ],
      ),
    ],
    3 => [
      words(
        'Very unlikely means it almost never happens. Which end is never?',
        '0',
        const ['1', '0.5'],
      ),
      last('0 is never. Which of these numbers is closest to 0?', const [
        never,
      ]),
    ],
    4 => [
      words(
        'Very likely means it almost always happens. Which end is always?',
        '1',
        const ['0', '0.5'],
      ),
      last('1 is always. Which of these numbers is closest to 1?', const [
        always,
      ]),
    ],
    _ => [
      words(
        'Always is the high end of the line. What is the biggest probability?',
        '1',
        const ['1.5', '10', '100'],
        const [NumberLineTick(value: 1, mark: ask, label: '1')],
      ),
      last(
        '1.5 is past the end of the line. So a probability of 1.5 is:',
        const [always],
      ),
    ],
  };

  return GeneratedQuestion(
    conceptId: 'probability_zero_to_one',
    prompt: pick.$1,
    correctAnswer: pick.$2,
    distractors: pick.$3,
    explanation: [
      'Probability is always between 0 and 1.',
      '0 means impossible; 1 means certain; 0.5 means equally likely.',
    ],
    answerFormat: AnswerFormat.string,
    steps: steps,
  );
}

// ─────────────────────────────────────────────────────────────────────────
// probability_simple_event (Grade 7)
// ─────────────────────────────────────────────────────────────────────────

/// "A bag has 3 red marbles and 5 blue marbles. What is P(red)?"
/// Answer is the reduced fraction `count(favorable) / count(total)`.
/// Half the time the framing is bag-of-marbles (text-only); half the
/// time it's a spinner (rendered via [SpinnerSpec]).
GeneratedQuestion probabilitySimpleEvent(Random rand) {
  const colorPairs = <(String, String)>[
    ('red', 'blue'),
    ('green', 'yellow'),
    ('black', 'white'),
    ('purple', 'orange'),
  ];
  final colors = colorPairs[rand.nextInt(colorPairs.length)];
  final useSpinner = rand.nextBool();
  // Spinner stays small (≤8 sectors); bag goes higher.
  final maxFav = useSpinner ? 4 : 7;
  final maxOther = useSpinner ? 4 : 7;
  final a = rand.nextInt(maxFav) + 1 + (useSpinner ? 0 : 1); // ≥1 / ≥2
  final b = rand.nextInt(maxOther) + 1 + (useSpinner ? 0 : 1);
  final total = a + b;
  final reduced = Fraction(a, total).reduce();
  final correct = reduced.toCanonical();

  // Misconception distractors:
  //   - gave the un-reduced fraction (a/(a+b)).
  //   - used count(other) / total.
  //   - used a/b (forgot the total).
  final candidates = <String>[
    '$a/$total',
    Fraction(b, total).reduce().toCanonical(),
    '$a/$b',
  ];

  final out = <String>[];
  final seen = <String>{correct};
  for (final c in candidates) {
    if (out.length >= 3) break;
    if (seen.contains(c)) continue;
    final f = Fraction.tryParse(c);
    if (f != null && f.equalsByValue(reduced)) continue;
    seen.add(c);
    out.add(c);
  }
  // Fallback: ±1 numerator perturbations.
  for (var i = 1; out.length < 3 && i < 10; i++) {
    final cand = '${reduced.numerator + i}/${reduced.denominator}';
    if (seen.add(cand)) out.add(cand);
  }

  final prompt = useSpinner
      ? 'The spinner shown has $total equal sectors. If you spin it once, '
            'what is P(${colors.$1})?'
      : 'A bag has $a ${colors.$1} marbles and $b ${colors.$2} marbles. '
            'You pick one at random. What is P(${colors.$1})?';
  final diagram = useSpinner
      ? SpinnerSpec(
          sectors: [
            for (var i = 0; i < a; i++) colors.$1,
            for (var i = 0; i < b; i++) colors.$2,
          ],
        )
      : null;

  // Walk-through: the two boxes of the fraction, the total on the bottom
  // and the favorable ones on top; then simplify when there is
  // something to simplify. The bag has no picture, so its story goes on
  // a work board.
  final sectors = [
    for (var i = 0; i < a; i++) colors.$1,
    for (var i = 0; i < b; i++) colors.$2,
  ];
  final sumLine = '$a + $b';
  final things = useSpinner ? 'sectors' : 'marbles';
  final steps = <WalkthroughStep>[
    WalkthroughStep(
      prompt: useSpinner
          ? 'How many equal sectors does the spinner have?'
          : 'How many marbles are in the bag in all?',
      answer: '$total',
      entry: StepEntry.inPlace,
      slot: FractionSlot.denominator,
      diagram: useSpinner
          ? SpinnerSpec(sectors: sectors, count: DiagramMark.asking)
          : WorkBoardSpec(
              story: prompt,
              storyHighlights: ['$a ${colors.$1}', '$b ${colors.$2}'],
              lines: [WorkLine('$sumLine = ?', mark: DiagramMark.asking)],
            ),
    ),
    WalkthroughStep(
      prompt: useSpinner
          ? 'How many sectors are ${colors.$1}?'
          : 'How many of the marbles are ${colors.$1}?',
      answer: '$a',
      entry: StepEntry.inPlace,
      slot: FractionSlot.numerator,
      diagram: useSpinner
          ? SpinnerSpec(
              sectors: sectors,
              count: DiagramMark.asking,
              countOnly: colors.$1,
            )
          : WorkBoardSpec(
              story: prompt,
              storyHighlights: ['$a ${colors.$1}'],
              lines: [WorkLine('$sumLine = $total', mark: DiagramMark.worked)],
            ),
    ),
    if ('$a/$total' != correct)
      WalkthroughStep(
        prompt: 'Write $a/$total in simplest form.',
        answer: correct,
        // Shrank only the top, shrank only the bottom (never offered
        // when that makes a fraction of 1 or more), counted the other
        // color, or slipped by one.
        distractors: {
          for (final f in [
            Fraction(reduced.numerator, total),
            if (a < reduced.denominator) Fraction(a, reduced.denominator),
            Fraction(b, total).reduce(),
            if (reduced.numerator + 1 < reduced.denominator)
              Fraction(reduced.numerator + 1, reduced.denominator).reduce(),
            Fraction(reduced.numerator, reduced.denominator + 1).reduce(),
          ])
            if (!f.equalsByValue(reduced)) '${f.numerator}/${f.denominator}',
        }.take(3).toList(),
        answerFormat: AnswerFormat.fraction,
        answerShape: AnswerShape.exactString,
        diagram: useSpinner
            ? SpinnerSpec(
                sectors: sectors,
                count: DiagramMark.worked,
                countOnly: colors.$1,
              )
            : WorkBoardSpec(
                story: prompt,
                lines: [
                  WorkLine('$sumLine = $total', mark: DiagramMark.worked),
                ],
              ),
        practices: 'simplify_fraction',
      ),
  ];

  return GeneratedQuestion(
    conceptId: 'probability_simple_event',
    prompt: prompt,
    diagram: diagram,
    correctAnswer: correct,
    distractors: out.take(3).toList(),
    explanation: [
      'P = ${colors.$1} $things ÷ all $things.',
      '${_capitalized(colors.$1)}: $a; all: $a + $b = $total.',
      // No "reduced =" no-op when the raw fraction is already reduced.
      if ('$a/$total' == correct)
        'P = $correct.'
      else
        '$a/$total reduced = $correct.',
    ],
    answerFormat: AnswerFormat.fraction,
    // Shape `any`: the prompt never demands simplest form, so a typed
    // un-reduced 2/4 must grade correct (the result screen nudges toward
    // the canonical reduced form).
    steps: steps,
  );
}

// ─────────────────────────────────────────────────────────────────────────
// experimental_probability (Grade 7)
// ─────────────────────────────────────────────────────────────────────────

/// "A coin was flipped 20 times and landed heads 12 times. What is the
/// experimental probability of heads?" → reduced fraction (3/5).
GeneratedQuestion experimentalProbability(Random rand) {
  const scenarios = <(String, String, String, String)>[
    ('A coin was flipped', 'times', 'and landed heads', 'heads'),
    ('A die was rolled', 'times', 'and landed on 6', 'a 6'),
    ('A spinner was spun', 'times', 'and landed on red', 'red'),
  ];
  final s = scenarios[rand.nextInt(scenarios.length)];
  // Pick trials and successes so successes < trials and gcd > 1.
  int trials;
  int successes;
  do {
    trials = (rand.nextInt(5) + 2) * 5; // 10, 15, 20, …, 30
    successes = rand.nextInt(trials - 1) + 1; // 1..trials-1
  } while (Fraction(successes, trials).reduce().denominator == trials);
  final reduced = Fraction(successes, trials).reduce();
  final correct = reduced.toCanonical();

  final candidates = <String>[
    '$successes/$trials', // un-reduced
    Fraction(trials - successes, trials).reduce().toCanonical(), // complement
    '$successes/${trials - successes}', // ratio not probability
  ];
  final out = <String>[];
  final seen = <String>{correct};
  for (final c in candidates) {
    if (out.length >= 3) break;
    if (seen.contains(c)) continue;
    final f = Fraction.tryParse(c);
    if (f != null && f.equalsByValue(reduced)) continue;
    seen.add(c);
    out.add(c);
  }
  for (var i = 1; out.length < 3 && i < 10; i++) {
    final cand = '${reduced.numerator + i}/${reduced.denominator}';
    if (seen.add(cand)) out.add(cand);
  }

  return GeneratedQuestion(
    conceptId: 'experimental_probability',
    prompt:
        '${s.$1} $trials ${s.$2} ${s.$3} $successes times. '
        'What is the experimental probability of ${s.$4}?',
    correctAnswer: correct,
    distractors: out.take(3).toList(),
    explanation: [
      'Experimental P = successes ÷ trials.',
      '$successes / $trials reduced = $correct.',
    ],
    answerFormat: AnswerFormat.fraction,
    // Shape `any`: "12 heads out of 20" typed as 12/20 is correct even
    // though the canonical answer is the reduced 3/5.
    steps: _experimentalSteps(
      story:
          '${s.$1} $trials ${s.$2} ${s.$3} $successes times. '
          'What is the experimental probability of ${s.$4}?',
      happened: s.$3.replaceFirst('and landed', 'did it land'),
      outcome: s.$4,
      trials: trials,
      successes: successes,
    ),
  );
}

/// Walk-through for an experimental probability: all the tries, the ones
/// that came up, that fraction, then lowest terms when it has any.
List<WalkthroughStep> _experimentalSteps({
  required String story,
  required String happened,
  required String outcome,
  required int trials,
  required int successes,
}) {
  const asking = DiagramMark.asking;
  const worked = DiagramMark.worked;
  final value = Fraction(successes, trials);
  final reduced = value.reduce();
  final simplest = reduced.toCanonical();
  final raw = '$successes/$trials';
  // Wrong fractions: never one worth the same as the right one.
  List<String> wrong(List<String> candidates) => <String>{
    for (final c in candidates)
      if (!Fraction.tryParse(c)!.equalsByValue(value)) c,
  }.take(3).toList();

  final tries = WorkLine('tries: $trials', mark: worked);
  final got = WorkLine('got $outcome: $successes', mark: worked);
  return [
    WalkthroughStep(
      prompt: 'How many tries were there in all?',
      answer: '$trials',
      entry: StepEntry.keypad,
      diagram: WorkBoardSpec(
        story: story,
        storyHighlights: ['$trials times'],
        lines: const [WorkLine('tries: ?', mark: asking)],
      ),
    ),
    WalkthroughStep(
      prompt: 'How many times $happened?',
      answer: '$successes',
      entry: StepEntry.keypad,
      diagram: WorkBoardSpec(
        story: story,
        storyHighlights: ['$successes ${successes == 1 ? 'time' : 'times'}'],
        lines: [
          tries,
          WorkLine('got $outcome: ?', mark: asking),
        ],
      ),
    ),
    WalkthroughStep(
      prompt: 'What fraction of all the tries gave $outcome?',
      answer: raw,
      distractors: wrong([
        '$successes/${trials - successes}',
        '${trials - successes}/$trials',
        '$trials/$successes',
      ]),
      answerFormat: AnswerFormat.fraction,
      // No story from here on: its numbers are on the board, and the
      // fraction pad leaves too little room for both.
      diagram: WorkBoardSpec(
        lines: [
          tries,
          got,
          const WorkLine('probability = ?', mark: asking),
        ],
      ),
    ),
    if (raw != simplest)
      WalkthroughStep(
        prompt: 'Now write $raw in lowest terms.',
        answer: simplest,
        // Slips: shrank only the top, took the tries that missed, one off.
        distractors: wrong([
          '${reduced.numerator}/$trials',
          Fraction(trials - successes, trials).reduce().toCanonical(),
          if (reduced.numerator + 1 < reduced.denominator)
            '${reduced.numerator + 1}/${reduced.denominator}',
          '${reduced.numerator}/${reduced.denominator + 1}',
        ]),
        answerFormat: AnswerFormat.fraction,
        answerShape: AnswerShape.exactString,
        diagram: WorkBoardSpec(
          lines: [
            tries,
            got,
            WorkLine('probability = $raw', mark: worked),
            WorkLine('$raw = ?', mark: asking),
          ],
        ),
        practices: 'simplify_fraction',
      ),
  ];
}

// ─────────────────────────────────────────────────────────────────────────
// theoretical_vs_experimental (Grade 7)
// ─────────────────────────────────────────────────────────────────────────

/// Two-shape generator that drills the *contrast* between theoretical
/// and experimental probability. Same scenario in both shapes — only
/// the question (THEORETICAL or EXPERIMENTAL) differs — so the
/// "other" probability shows up as the natural misconception
/// distractor.
///
/// Devices are fair (coin / 6-die / 4-spin / 5-spin) so theoretical P
/// is a simple unit fraction. Observed count is forced away from the
/// expected count so the two answers visibly differ.
GeneratedQuestion theoreticalVsExperimental(Random rand) {
  // (preamble, theoreticalNum, theoreticalDen, action phrase, result short)
  // theoretical = num/den is the fixed device probability.
  const scenarios = <(String, int, int, String, String)>[
    ('A fair coin was flipped', 1, 2, 'landed heads', 'heads'),
    ('A fair 6-sided die was rolled', 1, 6, 'showed a 4', 'a 4'),
    ('A 4-color spinner was spun', 1, 4, 'landed on red', 'red'),
    ('A 5-color spinner was spun', 1, 5, 'landed on blue', 'blue'),
  ];
  final s = scenarios[rand.nextInt(scenarios.length)];
  final den = s.$3;
  final numerator = s.$2;

  // Pick trials as a multiple of the denominator so expected =
  // trials × numerator/den is a clean integer.
  final mult = rand.nextInt(8) + 3; // 3..10
  final trials = mult * den;
  final expected = mult * numerator;

  // Observed: stay near expected but ≠ expected, and the resulting
  // reduced experimental fraction must differ from the theoretical
  // (otherwise both shapes give the same answer and the contrast is lost).
  final theoretical = Fraction(numerator, den).reduce();
  var observed = expected + 1; // fallback seed; overwritten below.
  var experimental = Fraction(observed, trials).reduce();
  for (var attempt = 0; attempt < 20; attempt++) {
    final magnitude = rand.nextInt(3) + 2; // 2..4
    final sign = rand.nextBool() ? 1 : -1;
    final candidate = expected + sign * magnitude;
    if (candidate < 1 || candidate >= trials) continue;
    final candFraction = Fraction(candidate, trials).reduce();
    if (candFraction.equalsByValue(theoretical)) continue;
    observed = candidate;
    experimental = candFraction;
    break;
  }
  // If the loop exited without break, the fallback seed (expected + 1)
  // is used. (expected + 1) / trials reduces to num/den only if
  // (expected + 1) × den == num × trials, i.e. expected × den + den ==
  // expected × den, which is impossible. So the seed always satisfies
  // experimental ≠ theoretical.

  final theoreticalStr = theoretical.toCanonical();
  final experimentalStr = experimental.toCanonical();

  final askTheoretical = rand.nextBool();
  final correct = askTheoretical ? theoreticalStr : experimentalStr;
  final preamble =
      '${s.$1} $trials times and ${s.$4} $observed '
      '${observed == 1 ? 'time' : 'times'}.';
  final question = askTheoretical
      ? 'What is the theoretical probability of ${s.$5}?'
      : 'What is the experimental probability of ${s.$5}?';

  // Distractor pool. The PRIMARY misconception distractor is the
  // *other* probability — that's the central confusion this generator
  // tests for.
  final otherAnswer = askTheoretical ? experimentalStr : theoreticalStr;
  // Complement: when asked for theoretical, the complement experimental
  // ((trials-observed)/trials) is a believable wrong choice; when asked
  // for experimental, the complement theoretical ((den-num)/den) is.
  final complement = askTheoretical
      ? Fraction(trials - observed, trials).reduce().toCanonical()
      : Fraction(den - numerator, den).reduce().toCanonical();
  // Un-reduced form of the experimental (a common slip).
  final unreduced = '$observed/$trials';

  final candidates = <String>[
    otherAnswer,
    complement,
    unreduced,
    // Fallback: a different unit fraction. (No scenario has den == 3,
    // so 1/3 is always distinct from the theoretical.)
    '1/3',
  ];

  final out = <String>[];
  final seen = <String>{correct};
  for (final c in candidates) {
    if (out.length >= 3) break;
    if (seen.contains(c)) continue;
    final f = Fraction.tryParse(c);
    if (f != null && f.equalsByValue(Fraction.tryParse(correct)!)) continue;
    seen.add(c);
    out.add(c);
  }
  for (var i = 1; out.length < 3 && i < 10; i++) {
    final cand = '${i + 1}/${den + i}';
    if (seen.add(cand)) out.add(cand);
  }

  return GeneratedQuestion(
    conceptId: 'theoretical_vs_experimental',
    prompt: '$preamble $question',
    correctAnswer: correct,
    distractors: out.take(3).toList(),
    explanation: askTheoretical
        ? [
            'Theoretical probability depends on the device, not the data.',
            'For a fair $numerator-out-of-$den device, P = $theoreticalStr.',
          ]
        : [
            'Experimental P = successes ÷ trials.',
            '$observed / $trials reduced = $experimentalStr.',
          ],
    answerFormat: AnswerFormat.fraction,
    // Shape `any`: a directly-computed 6/16 must grade the same as the
    // reduced 3/8 — the prompt never asks for simplest form.
    steps: askTheoretical
        ? _theoreticalSteps(
            story: '$preamble $question',
            den: den,
            outcome: s.$5,
            trials: trials,
            experimental: experimentalStr,
          )
        : _experimentalSteps(
            story: '$preamble $question',
            happened: s.$4
                .replaceFirst('landed', 'did it land')
                .replaceFirst('showed', 'did it show'),
            outcome: s.$5,
            trials: trials,
            successes: observed,
          ),
  );
}

/// Walk-through for a theoretical probability: set the tries aside and
/// count the device's own equal results.
List<WalkthroughStep> _theoreticalSteps({
  required String story,
  required int den,
  required String outcome,
  required int trials,
  required String experimental,
}) {
  const asking = DiagramMark.asking;
  const worked = DiagramMark.worked;
  final (device, piece, one, many) = switch (den) {
    2 => ('coin', 'coin', 'flip', 'flips'),
    6 => ('die', '6-sided die', 'roll', 'rolls'),
    _ => ('spinner', '$den-color spinner', 'spin', 'spins'),
  };
  final answer = Fraction(1, den);
  final results = WorkLine('equal results: $den', mark: worked);
  return [
    WalkthroughStep(
      prompt: 'Theoretical means what should happen. What do you look at?',
      answer: 'the $device itself',
      distractors: ['the $trials $many that happened'],
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: WorkBoardSpec(story: story),
    ),
    WalkthroughStep(
      prompt: 'How many different results can one $one give?',
      answer: '$den',
      entry: StepEntry.keypad,
      diagram: WorkBoardSpec(
        story: story,
        storyHighlights: [piece],
        lines: const [WorkLine('equal results: ?', mark: asking)],
      ),
    ),
    WalkthroughStep(
      prompt: 'One of them is $outcome. What is the theoretical probability?',
      answer: answer.toCanonical(),
      distractors: <String>{
        for (final c in [experimental, '1/${den + 1}', '${den - 1}/$den'])
          if (!Fraction.tryParse(c)!.equalsByValue(answer)) c,
        '$den/1',
      }.take(3).toList(),
      answerFormat: AnswerFormat.fraction,
      diagram: WorkBoardSpec(
        story: story,
        lines: [
          results,
          const WorkLine('probability = ?', mark: asking),
        ],
      ),
    ),
  ];
}

// ─────────────────────────────────────────────────────────────────────────
// sample_space_list (Grade 7)
// ─────────────────────────────────────────────────────────────────────────

/// "Roll two dice. How many outcomes are in the sample space?" → 36.
/// Pure counting — the kid multiplies the per-trial counts. Three
/// scenario shapes for variety.
GeneratedQuestion sampleSpaceList(Random rand) {
  const scenarios = <(String, int, int)>[
    ('Roll two dice', 6, 6),
    ('Flip a coin three times', 2, 4), // 2 × 4 = 8 (interpret as 2×2×2)
    ('Spin a 4-section spinner twice', 4, 4),
    ('Pick one of 5 hats and one of 3 jackets', 5, 3),
    ('Pick one of 4 shirts and one of 6 pairs of pants', 4, 6),
    ('Flip a coin and roll a die', 2, 6),
  ];
  final pick = scenarios[rand.nextInt(scenarios.length)];
  final total = pick.$2 * pick.$3;
  final correct = '$total';

  final candidates = <String>[
    // Misconception: added counts.
    '${pick.$2 + pick.$3}',
    // Misconception: one of the input counts.
    '${pick.$2}',
    '${pick.$3}',
    // Off-by-1 (sometimes kids confuse outcomes with pairs).
    '${total + 1}',
  ];

  return GeneratedQuestion(
    conceptId: 'sample_space_list',
    prompt: '${pick.$1}. How many outcomes are possible?',
    correctAnswer: correct,
    distractors: <String>[
      ...{
        for (final c in candidates)
          if (c != correct) c,
      }.take(3),
    ],
    explanation: [
      'Multiply the number of choices at each step.',
      '${pick.$2} × ${pick.$3} = $total.',
    ],
    steps: _sampleSpaceSteps(
      story: '${pick.$1}. How many outcomes are possible?',
      first: pick.$2,
      second: pick.$3,
    ),
  );
}

/// Walk-through for [sampleSpaceList]: the choices at each pick, then every
/// one paired with every other.
List<WalkthroughStep> _sampleSpaceSteps({
  required String story,
  required int first,
  required int second,
}) {
  const asking = DiagramMark.asking;
  const worked = DiagramMark.worked;
  final total = first * second;

  WalkthroughStep count(
    String prompt,
    int answer, {
    required List<WorkLine> lines,
    String? lit,
  }) => WalkthroughStep(
    prompt: prompt,
    answer: '$answer',
    entry: StepEntry.keypad,
    diagram: WorkBoardSpec(
      story: story,
      storyHighlights: [?lit],
      lines: lines,
    ),
  );
  WalkthroughStep how(String prompt, List<WorkLine> lines) => WalkthroughStep(
    prompt: prompt,
    answer: '$first × $second',
    distractors: ['$first + $second'],
    entry: StepEntry.choices,
    answerFormat: AnswerFormat.string,
    diagram: WorkBoardSpec(story: story, lines: lines),
  );
  WalkthroughStep work(List<WorkLine> lines) => WalkthroughStep(
    prompt: 'So how many outcomes are possible?',
    answer: '$total',
    distractors: stepDistractors([
      first + second,
      total + first,
      total - first,
    ], answer: total),
    diagram: WorkBoardSpec(
      story: story,
      lines: [
        ...lines,
        WorkLine('$first × $second = ?', mark: asking),
      ],
    ),
    practices: 'mult_facts_within_100',
  );

  // Three coin flips: two flips listed out, then the third doubles them.
  if (story.startsWith('Flip a coin three times')) {
    const one = WorkLine('one flip: 2 ways', mark: worked);
    const two = WorkLine('two flips: 4 ways', mark: worked);
    return [
      count(
        'How many ways can one flip land?',
        2,
        lit: 'coin',
        lines: const [WorkLine('one flip: ? ways', mark: asking)],
      ),
      count(
        'Here is every way two flips can go. How many ways?',
        4,
        lines: const [
          one,
          WorkLine('HH  HT  TH  TT', mark: asking),
        ],
      ),
      how(
        'The third flip can be H or T after each of the 4. How do you count?',
        const [one, two],
      ),
      work(const [one, two]),
    ];
  }

  final (q1, lit1, label1, q2, lit2, label2, pairs) = switch (story) {
    _ when story.startsWith('Roll two dice') => (
      'How many numbers can the first die show?',
      'two dice',
      'first die',
      'How many numbers can the second die show?',
      'two dice',
      'second die',
      'Each first number can go with each second number.',
    ),
    _ when story.startsWith('Spin') => (
      'How many places can the first spin land?',
      '4-section spinner',
      'first spin',
      'How many places can the second spin land?',
      '4-section spinner',
      'second spin',
      'Each first spin can go with each second spin.',
    ),
    _ when story.contains('hats') => (
      'How many hats can you pick from?',
      '5 hats',
      'hats',
      'How many jackets can you pick from?',
      '3 jackets',
      'jackets',
      'Each hat can go with each jacket.',
    ),
    _ when story.contains('shirts') => (
      'How many shirts can you pick from?',
      '4 shirts',
      'shirts',
      'How many pairs of pants can you pick from?',
      '6 pairs of pants',
      'pants',
      'Each shirt can go with each pair of pants.',
    ),
    _ => (
      'How many ways can the coin land?',
      'coin',
      'coin',
      'How many numbers can the die show?',
      'die',
      'die',
      'Each side of the coin can go with each number.',
    ),
  };
  final done1 = WorkLine('$label1: $first', mark: worked);
  final done2 = WorkLine('$label2: $second', mark: worked);
  return [
    count(
      q1,
      first,
      lit: lit1,
      lines: [WorkLine('$label1: ?', mark: asking)],
    ),
    count(
      q2,
      second,
      lit: lit2,
      lines: [
        done1,
        WorkLine('$label2: ?', mark: asking),
      ],
    ),
    how('$pairs How do you count them?', [done1, done2]),
    work([done1, done2]),
  ];
}

String _capitalized(String word) =>
    '${word[0].toUpperCase()}${word.substring(1)}';
