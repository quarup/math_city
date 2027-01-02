import 'dart:math';

import 'package:math_city/domain/questions/column_form.dart';
import 'package:math_city/domain/questions/count_of.dart';
import 'package:math_city/domain/questions/diagram_spec.dart';
import 'package:math_city/domain/questions/distractors.dart';
import 'package:math_city/domain/questions/generated_question.dart';
import 'package:math_city/domain/questions/superscripts.dart';

/// K-G5 place-value and algebra-property fill-in. Text-only single-integer
/// or MC-over-digit-strings answers.

// ─────────────────────────────────────────────────────────────────────────
// Internal helpers
// ─────────────────────────────────────────────────────────────────────────

List<String> _distinctStrings(String correct, List<String> candidates) {
  final out = <String>[];
  final seen = <String>{correct};
  for (final c in candidates) {
    if (out.length >= 3) break;
    if (seen.add(c)) out.add(c);
  }
  // Fallback: if [correct] parses as int, fill with off-by-N ints.
  final asInt = int.tryParse(correct);
  if (asInt != null) {
    for (var k = 1; out.length < 3 && k < 200; k++) {
      for (final delta in <int>[k, -k]) {
        final v = asInt + delta;
        if (v < 0) continue;
        final s = '$v';
        if (seen.add(s)) out.add(s);
        if (out.length >= 3) break;
      }
    }
  }
  return out.take(3).toList();
}

const _onesWords = [
  'zero',
  'one',
  'two',
  'three',
  'four',
  'five',
  'six',
  'seven',
  'eight',
  'nine',
  'ten',
  'eleven',
  'twelve',
  'thirteen',
  'fourteen',
  'fifteen',
  'sixteen',
  'seventeen',
  'eighteen',
  'nineteen',
];

const _tensWords = [
  '',
  '',
  'twenty',
  'thirty',
  'forty',
  'fifty',
  'sixty',
  'seventy',
  'eighty',
  'ninety',
];

String _belowThousand(int value) {
  assert(value >= 0 && value < 1000, 'value out of range: $value');
  if (value == 0) return '';
  var n = value;
  final parts = <String>[];
  if (n >= 100) {
    parts.add('${_onesWords[n ~/ 100]} hundred');
    n %= 100;
  }
  if (n >= 20) {
    if (n % 10 == 0) {
      parts.add(_tensWords[n ~/ 10]);
    } else {
      parts.add('${_tensWords[n ~/ 10]}-${_onesWords[n % 10]}');
    }
  } else if (n > 0) {
    parts.add(_onesWords[n]);
  }
  return parts.join(' ');
}

/// English number-name for `n ∈ [0, 999_999_999]`. Uses hyphenated compound
/// words ("twenty-three") and singular thousand/million groupings.
String numberToWords(int n) {
  if (n == 0) return 'zero';
  final parts = <String>[];
  var remainder = n;
  if (remainder >= 1000000) {
    parts.add('${_belowThousand(remainder ~/ 1000000)} million');
    remainder %= 1000000;
  }
  if (remainder >= 1000) {
    parts.add('${_belowThousand(remainder ~/ 1000)} thousand');
    remainder %= 1000;
  }
  if (remainder > 0) {
    parts.add(_belowThousand(remainder));
  }
  return parts.join(' ');
}

// ─────────────────────────────────────────────────────────────────────────
// decompose_10 (K)
// ─────────────────────────────────────────────────────────────────────────

/// "10 = 3 + ?" — 50/50 with "10 = ? + 3", same arithmetic. Subset of
/// the make-10 partner-pair vocabulary; answer is always 10 − a.
GeneratedQuestion decompose10(Random rand) {
  final a = rand.nextInt(9) + 1; // 1..9
  final correct = 10 - a;
  final blankFirst = rand.nextBool();
  final prompt = blankFirst ? '10 = ___ + $a' : '10 = $a + ___';
  return GeneratedQuestion(
    conceptId: 'decompose_10',
    prompt: prompt,
    correctAnswer: '$correct',
    distractors: integerDistractorsWith(
      correct,
      rand,
      misconception: 10 + a, // added instead of subtracted
    ),
    // Ten counters, the known part counted off in green: the missing part
    // is what is left to count.
    steps: [
      WalkthroughStep(
        prompt:
            'Here are 10 dots. $a ${a == 1 ? 'is' : 'are'} counted. '
            'How many are left?',
        answer: '$correct',
        distractors: stepDistractors([
          a, // gave the part that was counted
          10, // gave the whole
        ], answer: correct),
        diagram: AreaGridSpec.count(
          cols: 5,
          count: 10,
          countedObjects: a,
          askingObjects: correct,
        ),
      ),
    ],
    explanation: [
      'To find the missing part, subtract: 10 − $a = $correct.',
      'Check: $a + $correct = 10.',
    ],
  );
}

// ─────────────────────────────────────────────────────────────────────────
// associative_add (G1)
// ─────────────────────────────────────────────────────────────────────────

/// The two groupings on their own lines — "(3 + 4) + 5 = 12" above
/// "3 + (4 + 5) = ?" — so the kid can see the brackets move. Written
/// inline as one "If …, then …" sentence they run together and the
/// parentheses stop being the point. Analog of commutative_add.
GeneratedQuestion associativeAdd(Random rand) {
  // Three single-digit addends so the sum stays ≤ 27 (a + b + c).
  late int a;
  late int b;
  late int c;
  int sum;
  do {
    a = rand.nextInt(9) + 1; // 1..9
    b = rand.nextInt(9) + 1;
    c = rand.nextInt(9) + 1;
    sum = a + b + c;
  } while (sum > 20);
  final leftFirst = rand.nextBool();
  final lhs = leftFirst ? '($a + $b) + $c' : '$a + ($b + $c)';
  final rhs = leftFirst ? '$a + ($b + $c)' : '($a + $b) + $c';
  return GeneratedQuestion(
    conceptId: 'associative_add',
    prompt: '$lhs = $sum\n$rhs = ___',
    correctAnswer: '$sum',
    distractors: integerDistractorsWith(
      sum,
      rand,
      misconception: sum + 1,
    ),
    // What changed between the two lines, then the sum it leaves alone.
    steps: [
      WalkthroughStep(
        prompt: 'Both lines add $a, $b and $c in that order. What moved?',
        answer: 'Only the parentheses',
        distractors: const ['The numbers', 'The signs', 'Nothing'],
        entry: StepEntry.choices,
        answerFormat: AnswerFormat.string,
        diagram: WorkBoardSpec(
          lines: [
            WorkLine('$lhs = $sum'),
            WorkLine('$rhs = ?'),
          ],
        ),
      ),
      WalkthroughStep(
        prompt: 'Moving the parentheses keeps the sum. What is it?',
        answer: '$sum',
        distractors: stepDistractors([
          sum + 1,
          // Only the sum inside the parentheses.
          if (leftFirst) b + c else a + b,
          sum - 1,
        ], answer: sum),
        diagram: WorkBoardSpec(
          lines: [
            WorkLine('$lhs = $sum'),
            WorkLine('$rhs = ?', mark: DiagramMark.asking),
          ],
        ),
      ),
    ],
    explanation: [
      'Associative: regrouping addends gives the same sum.',
      '$lhs = $rhs = $sum.',
    ],
  );
}

// ─────────────────────────────────────────────────────────────────────────
// add_2digit_multiple_of_10 (G1)
// ─────────────────────────────────────────────────────────────────────────

/// "32 + 40 = ?" — 2-digit number plus a multiple of 10. Re-rolls until
/// the sum stays ≤ 99 so the kid doesn't hit a 3-digit answer they
/// haven't learned yet.
GeneratedQuestion add2digitMultipleOf10(Random rand) {
  late int a;
  late int b;
  do {
    a = rand.nextInt(89) + 10; // 10..98 (avoid 99 to leave room)
    final tens = rand.nextInt(8) + 1; // 10..80
    b = tens * 10;
  } while (a + b > 99);
  final correct = a + b;
  // Tens method, mirroring sub_multiples_of_10's explanation style.
  final tensLine =
      'Only the tens change: '
      '${countOf(a ~/ 10, 'tens')} + ${countOf(b ~/ 10, 'tens')} '
      '= ${countOf(correct ~/ 10, 'tens')}.';
  return GeneratedQuestion(
    conceptId: 'add_2digit_multiple_of_10',
    prompt: '$a + $b = ?',
    correctAnswer: '$correct',
    distractors: integerDistractorsWith(
      correct,
      rand,
      misconception: correct + 10, // added one too many tens
    ),
    steps: _add2digitMultipleOf10Steps(a, b),
    explanation: [
      tensLine,
      'The ones stay ${a % 10}, so $a + $b = $correct.',
    ],
  );
}

/// Walk-through of `a + b` where `b` is whole tens: add the tens, then
/// put the ones of `a` back, which never changed.
List<WalkthroughStep> _add2digitMultipleOf10Steps(int a, int b) {
  final aTens = a ~/ 10;
  final bTens = b ~/ 10;
  final ones = a % 10;
  final tens = aTens + bTens;
  final correct = a + b;
  String tensOf(int n) => n == 1 ? '1 ten' : '$n tens';
  final problem = WorkLine('$a + $b = ?');
  return [
    WalkthroughStep(
      prompt: 'Add the tens first. How many tens in all?',
      answer: '$tens',
      distractors: stepDistractors([
        tens + 1, // one ten too many
        ones + bTens, // added the tens to the ones
        correct, // gave the whole sum
      ], answer: tens),
      diagram: WorkBoardSpec(
        lines: [
          problem,
          WorkLine(
            '${tensOf(aTens)} + ${tensOf(bTens)} = ? tens',
            mark: DiagramMark.asking,
          ),
        ],
      ),
    ),
    WalkthroughStep(
      prompt: ones == 0
          ? 'There are no ones to add. What number is $tens tens?'
          : 'The ones stay $ones. What number is $tens tens and '
                '$ones ${ones == 1 ? 'one' : 'ones'}?',
      answer: '$correct',
      distractors: stepDistractors([
        correct + 10, // one ten too many
        tens + ones, // added the tens and ones as plain numbers
        if (ones != 0) ones * 10 + tens, // digits the wrong way round
      ], answer: correct),
      diagram: WorkBoardSpec(
        lines: [
          WorkLine(
            '${tensOf(aTens)} + ${tensOf(bTens)} = ${tensOf(tens)}',
            mark: DiagramMark.worked,
          ),
          WorkLine('$a + $b = ?', mark: DiagramMark.asking),
        ],
      ),
    ),
  ];
}

// ─────────────────────────────────────────────────────────────────────────
// add_up_to_4_2digit (G2)
// ─────────────────────────────────────────────────────────────────────────

/// "12 + 23 + 14 + 35 = ?" — 3 or 4 two-digit addends. Each addend
/// in [10, 50] so the sum stays ≤ 200 (G2 territory). Set out in stacked
/// columns: three or four addends inline is more than a G2 kid can align
/// mentally. The explanation walks the running total so a student who
/// slipped can find which step went wrong.
GeneratedQuestion addUpTo4TwoDigit(Random rand) {
  final n = rand.nextInt(2) + 3; // 3 or 4 addends
  final addends = <int>[];
  for (var i = 0; i < n; i++) {
    addends.add(rand.nextInt(41) + 10); // 10..50
  }
  final correct = addends.reduce((a, b) => a + b);
  final steps = <String>[];
  var running = addends.first;
  for (final addend in addends.skip(1)) {
    steps.add('$running + $addend = ${running + addend}');
    running += addend;
  }
  return columnForm(
    GeneratedQuestion(
      conceptId: 'add_up_to_4_2digit',
      prompt: '${addends.join(' + ')} = ?',
      correctAnswer: '$correct',
      distractors: integerDistractorsWith(
        correct,
        rand,
        misconception: correct + 10,
      ),
      explanation: steps,
    ),
  );
}

// ─────────────────────────────────────────────────────────────────────────
// add_sub_fluency_within_20 (G2)
// ─────────────────────────────────────────────────────────────────────────

/// Mixed +/− within 20 drilled together — the CCSS "fluently +/− within 20
/// from memory" skill. Single-digit operands for + (so the kid feels the
/// memorization); subtraction picks `a ∈ [10, 18], b ∈ [1, 9]` so the
/// answer stays in [1, 17].
GeneratedQuestion addSubFluencyWithin20(Random rand) {
  final isAdd = rand.nextBool();
  late int a;
  late int b;
  late int correct;
  late String op;
  if (isAdd) {
    op = '+';
    do {
      a = rand.nextInt(9) + 1; // 1..9
      b = rand.nextInt(9) + 1;
    } while (a + b > 18);
    correct = a + b;
  } else {
    op = '−';
    a = rand.nextInt(9) + 10; // 10..18
    b = rand.nextInt(9) + 1; // 1..9
    correct = a - b;
  }
  return GeneratedQuestion(
    conceptId: 'add_sub_fluency_within_20',
    prompt: '$a $op $b = ?',
    correctAnswer: '$correct',
    distractors: integerDistractorsWith(
      correct,
      rand,
      // Misconception: did the other operation.
      misconception: isAdd ? (a - b).abs() : a + b,
    ),
    steps: _fluencyWithin20Steps(a, b, isAdd: isAdd),
    explanation: ['$a $op $b = $correct'],
  );
}

/// Walk-through of a fact within 20. A fact that crosses ten stops at ten
/// on the way (8 + 5 is 2 to reach 10, then 3 more; 13 − 5 is 3 back to
/// 10, then 2 more); any other fact is one hop on a number line. An
/// addition starts from its bigger number. Taking away nearly everything
/// (11 − 9) is counted up from the smaller number instead.
List<WalkthroughStep> _fluencyWithin20Steps(
  int a,
  int b, {
  required bool isAdd,
}) {
  final start = isAdd ? max(a, b) : a;
  final move = isAdd ? min(a, b) : b;
  final end = isAdd ? start + move : start - move;
  final sign = isAdd ? '+' : '−';
  // Only the ten the hop stays inside, so the ticks stay countable.
  final bottom = min(start, end) >= 10 ? 10 : 0;
  final top = max(start, end) <= 10 ? 10 : 20;
  // A fact that crosses ten goes to ten first, then the rest.
  final toTen = isAdd ? 10 - start : start - 10;
  final crosses = toTen > 0 && toTen < move;
  final rest = move - toTen;

  NumberLineSpec line(List<NumberLineHop> hops, int landing) => NumberLineSpec(
    min: bottom,
    max: top,
    divisions: top - bottom,
    markedPoints: [start],
    hops: hops,
    ticks: [
      NumberLineTick(
        value: start,
        mark: DiagramMark.worked,
        label: '$start',
      ),
      NumberLineTick(value: landing, mark: DiagramMark.asking, label: '?'),
    ],
  );

  // Taking away nearly all of it: count up the few hops from b to a. The
  // line shows only the ten around them, so the ticks stay countable.
  if (!isAdd && a - b <= 3) {
    final low = a <= 10 ? 0 : 5;
    return [
      WalkthroughStep(
        prompt: '$a − $b: count up from $b to $a. How many hops?',
        answer: '$end',
        distractors: stepDistractors([
          end + 1, // counted the start as a hop
          if (end > 1) end - 1 else end + 2,
          b, // gave the number taken away
        ], answer: end),
        diagram: NumberLineSpec(
          min: low,
          max: low + 10,
          divisions: 10,
          markedPoints: [b],
          hops: [
            for (var n = b; n < a; n++)
              NumberLineHop(from: n, to: n + 1, mark: DiagramMark.asking),
          ],
          ticks: [
            NumberLineTick(value: b, mark: DiagramMark.worked, label: '$b'),
            NumberLineTick(value: a, mark: DiagramMark.worked, label: '$a'),
          ],
        ),
      ),
    ];
  }
  // The other operation, one hop too many, one hop short.
  final slips = isAdd
      ? [(a - b).abs(), end + 1, end - 1]
      : [a + b, end - 1, end + 1];
  if (!crosses) {
    return [
      WalkthroughStep(
        prompt:
            'Start at $start. Hop ${isAdd ? 'on' : 'back'} $move. '
            'Where do you land?',
        answer: '$end',
        distractors: stepDistractors(slips, answer: end),
        diagram: line([
          NumberLineHop(
            from: start,
            to: end,
            label: '$sign$move',
            mark: DiagramMark.asking,
          ),
        ], end),
      ),
    ];
  }
  // Crossing ten is two small sums, and twenty ticks are too fine to count
  // on a phone: the working goes on a board instead.
  final problem = WorkLine('$a $sign $b = ?');
  return [
    WalkthroughStep(
      prompt: isAdd
          ? 'Start with the bigger number, $start. How many more make 10?'
          : 'How many do you take from $start to get to 10?',
      answer: '$toTen',
      distractors: stepDistractors([
        move, // gave the whole number to add or take away
        toTen + 1,
        if (toTen > 1) toTen - 1 else toTen + 2,
      ], answer: toTen),
      diagram: WorkBoardSpec(
        lines: [
          problem,
          WorkLine('$start $sign ? = 10', mark: DiagramMark.asking),
        ],
      ),
    ),
    WalkthroughStep(
      prompt: isAdd
          ? 'That used $toTen of the $move. Now add the other $rest.'
          : 'That took $toTen of the $move. Now take away the other $rest.',
      answer: '$end',
      distractors: stepDistractors(slips, answer: end),
      diagram: WorkBoardSpec(
        lines: [
          problem,
          WorkLine('$start $sign $toTen = 10', mark: DiagramMark.worked),
          WorkLine('10 $sign $rest = ?', mark: DiagramMark.asking),
        ],
      ),
    ),
  ];
}

// ─────────────────────────────────────────────────────────────────────────
// read_write_3digit (G2)
// ─────────────────────────────────────────────────────────────────────────

/// "Which number is 'four hundred twenty-three'?" → MC of digit strings.
GeneratedQuestion readWrite3digit(Random rand) {
  int n;
  do {
    n = rand.nextInt(900) + 100; // 100..999
  } while (n % 100 == 0); // skip flat hundreds (trivial)
  final correct = '$n';
  final words = numberToWords(n);
  final h = n ~/ 100;
  final t = (n ~/ 10) % 10;
  final o = n % 10;
  // Distractor strategies (skip any that collide with the correct number):
  final candidates = <String>[
    '$o$t$h', // reversed
    '$h$o$t', // swapped tens / ones (forget that order)
    '$t$h$o', // swapped hundreds / tens
    '${h * 1000 + n % 100}', // injected zero ("four thousand twenty-three")
    '${h}0$t$o', // mis-heard the hundred as thousand
  ];
  final distractors = _distinctStrings(correct, candidates);
  final parts =
      '${countOf(h, 'hundreds')}, ${countOf(t, 'tens')}, '
      '${countOf(o, 'ones')} → $correct.';
  return GeneratedQuestion(
    conceptId: 'read_write_3digit',
    prompt: 'Which number is “$words”?',
    correctAnswer: correct,
    distractors: distractors,
    steps: _readWrite3digitSteps(n, words, distractors),
    explanation: [parts],
    // "Which number…" presupposes the choice list — force MC.
    multipleChoiceOnly: true,
  );
}

/// One place at a time off the number name, then the digits together.
List<WalkthroughStep> _readWrite3digitSteps(
  int n,
  String words,
  List<String> distractors,
) {
  final h = n ~/ 100;
  final t = (n ~/ 10) % 10;
  final o = n % 10;
  final hundreds = '${_onesWords[h]} hundred';
  // The word each digit comes from; none where the name skips the place.
  // A teen ("fourteen") gives both the ten and the ones.
  final teen = t == 1 ? _onesWords[10 + o] : null;
  final tensWord = teen ?? (t >= 2 ? _tensWords[t] : null);
  // A highlight lights the first whole word that matches. Where that would
  // be the hundreds ("four hundred four"), take the word before it along.
  final onesWord =
      teen ??
      (o == 0
          ? null
          : o != h
          ? _onesWords[o]
          : t >= 2
          ? '${_tensWords[t]}-${_onesWords[o]}'
          : 'hundred ${_onesWords[o]}');
  final found = [
    WorkLine('hundreds: $h', mark: DiagramMark.worked),
    WorkLine('tens: $t', mark: DiagramMark.worked),
    WorkLine('ones: $o', mark: DiagramMark.worked),
  ];
  WalkthroughStep digit(
    int place,
    String prompt,
    String label,
    int answer,
    String? highlight,
    List<int> slips,
  ) => WalkthroughStep(
    prompt: prompt,
    answer: '$answer',
    distractors: stepDistractors(slips, answer: answer),
    entry: StepEntry.choices,
    diagram: WorkBoardSpec(
      story: words,
      storyHighlights: [?highlight],
      lines: [
        ...found.take(place),
        WorkLine('$label: ?', mark: DiagramMark.asking),
      ],
    ),
  );
  return [
    digit(0, 'How many hundreds does the name say?', 'hundreds', h, hundreds, [
      t,
      o,
    ]),
    digit(
      1,
      tensWord == null
          ? 'The name has no tens word. How many tens is that?'
          : 'How many tens are in $tensWord?',
      'tens',
      t,
      tensWord,
      [o, h],
    ),
    digit(
      2,
      teen != null
          ? '${teen[0].toUpperCase()}${teen.substring(1)} is 1 ten and '
                'how many ones?'
          : o == 0
          ? 'The name has no ones word. How many ones is that?'
          : 'How many ones are left over?',
      'ones',
      o,
      onesWord,
      [t, h],
    ),
    WalkthroughStep(
      prompt: 'Put the digits side by side. Which number is it?',
      answer: '$n',
      distractors: distractors,
      entry: StepEntry.choices,
      diagram: WorkBoardSpec(
        story: words,
        lines: [
          ...found,
          const WorkLine('?', mark: DiagramMark.asking),
        ],
      ),
    ),
  ];
}

// ─────────────────────────────────────────────────────────────────────────
// compare_3digit (G2)
// ─────────────────────────────────────────────────────────────────────────

/// "Which is greater: 437 or 473?" → MC: 437 / 473 / "They are equal".
GeneratedQuestion compare3digit(Random rand) {
  late int a;
  late int b;
  do {
    a = rand.nextInt(900) + 100;
    b = rand.nextInt(900) + 100;
  } while (a == b);
  final isGreater = rand.nextBool();
  final correct = isGreater ? max(a, b) : min(a, b);
  final wrong = isGreater ? min(a, b) : max(a, b);
  return GeneratedQuestion(
    conceptId: 'compare_3digit',
    prompt: 'Which number is ${isGreater ? "greater" : "smaller"}: $a or $b?',
    correctAnswer: '$correct',
    // Only the other number of the pair — numbers that appear nowhere
    // in the prompt could be eliminated without comparing (and confused
    // more than they distracted). Matches compare_2digit.
    distractors: ['$wrong'],
    steps: _compareByPlaceSteps(
      a: a,
      b: b,
      isGreater: isGreater,
      shown: (v) => '$v',
    ),
    explanation: [
      _comparePlaceValueHint(min(a, b), max(a, b)),
      'The ${isGreater ? "greater" : "smaller"} one is $correct.',
    ],
    multipleChoiceOnly: true,
  );
}

/// Place-value comparison hint for two distinct 3-digit numbers: names
/// the highest place where they differ ("3 hundreds is less than
/// 5 hundreds, so 378 < 550").
String _comparePlaceValueHint(int lo, int hi) {
  String counted(int count, String name) =>
      count == 1 ? '1 $name' : '$count ${name}s';
  if (lo ~/ 100 != hi ~/ 100) {
    return 'Compare hundreds: ${counted(lo ~/ 100, 'hundred')} is less than '
        '${counted(hi ~/ 100, 'hundred')}, so $lo < $hi.';
  }
  if ((lo ~/ 10) % 10 != (hi ~/ 10) % 10) {
    return 'Hundreds match, so compare tens: '
        '${counted((lo ~/ 10) % 10, 'ten')} is less than '
        '${counted((hi ~/ 10) % 10, 'ten')}, so $lo < $hi.';
  }
  return 'Hundreds and tens match, so compare ones: '
      '${lo % 10} < ${hi % 10}, so $lo < $hi.';
}

/// Walk-through for two different numbers of the same length: the first
/// place from the left where they differ, the digits there, the number.
List<WalkthroughStep> _compareByPlaceSteps({
  required int a,
  required int b,
  required bool isGreater,
  required String Function(int) shown,
}) {
  const places = [
    'ones',
    'tens',
    'hundreds',
    'thousands',
    'ten-thousands',
    'hundred-thousands',
  ];
  final length = '$a'.length;
  var place = length - 1;
  while ((a ~/ _pow10(place)) % 10 == (b ~/ _pow10(place)) % 10) {
    place--;
  }
  final da = (a ~/ _pow10(place)) % 10;
  final db = (b ~/ _pow10(place)) % 10;
  final word = isGreater ? 'greater' : 'smaller';
  final digit = isGreater ? max(da, db) : min(da, db);
  final answer = isGreater ? max(a, b) : min(a, b);
  final other = isGreater ? min(a, b) : max(a, b);
  final numbers = [WorkLine(shown(a)), WorkLine(shown(b))];
  final name = places[place];
  // The places nearest the right one, highest first.
  final nearby = [for (var p = 0; p < length; p++) p]
    ..remove(place)
    ..sort((x, y) {
      final byDistance = (x - place).abs().compareTo((y - place).abs());
      return byDistance != 0 ? byDistance : y.compareTo(x);
    });
  return [
    WalkthroughStep(
      prompt: 'Start at the left. Which place is different first?',
      // "the tens" alone would sit in the two-column grid and break.
      answer: '$name place',
      distractors: [
        for (final p in nearby.take(length == 3 ? 2 : 3)) '${places[p]} place',
      ],
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: WorkBoardSpec(
        lines: [
          ...numbers,
          const WorkLine('first different: ?', mark: DiagramMark.asking),
        ],
      ),
    ),
    WalkthroughStep(
      prompt: 'In the $name, which digit is $word?',
      answer: '$digit',
      distractors: ['${da + db - digit}'],
      entry: StepEntry.choices,
      diagram: WorkBoardSpec(
        lines: [
          ...numbers,
          WorkLine('$name: $da or $db', mark: DiagramMark.asking),
        ],
      ),
    ),
    WalkthroughStep(
      prompt: 'So which number is $word?',
      answer: shown(answer),
      distractors: [shown(other)],
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: WorkBoardSpec(
        lines: [
          ...numbers,
          // Short: "hundred-thousands: 5 is greater than 1" gets shrunk.
          WorkLine('$name: $digit is $word', mark: DiagramMark.worked),
          WorkLine('$word number: ?', mark: DiagramMark.asking),
        ],
      ),
    ),
  ];
}

// ─────────────────────────────────────────────────────────────────────────
// read_write_multidigit (G4)
// ─────────────────────────────────────────────────────────────────────────

/// "Which number is 'twelve thousand four hundred sixty'?" — 4-6 digit
/// numbers. Skips multiples of 1000 to keep it non-trivial.
GeneratedQuestion readWriteMultidigit(Random rand) {
  final digits = rand.nextInt(3) + 4; // 4..6
  final lo = _pow10(digits - 1);
  final hi = _pow10(digits) - 1;
  int n;
  do {
    n = lo + rand.nextInt(hi - lo + 1);
  } while (n % 1000 == 0);
  final correct = '$n';
  final words = numberToWords(n);
  // Common misconceptions:
  // 1) Heard "thousand" as a separate digit-block, inserted 0 padding.
  // 2) Swap of last two digits.
  // 3) Off-by-power (×10 or ÷10).
  final candidates = <String>[
    '${n * 10}',
    '${n ~/ 10}',
    _swapLastTwo(n),
    _insertZeroAfterThousands(n, digits),
  ];
  final thousands = n ~/ 1000;
  final rest = n % 1000;
  final distractors = _distinctStrings(correct, candidates);
  return GeneratedQuestion(
    conceptId: 'read_write_multidigit',
    prompt: 'Which number is “$words”?',
    correctAnswer: correct,
    distractors: distractors,
    steps: _readWriteMultidigitSteps(n, words, distractors),
    explanation: [
      '"${numberToWords(thousands)} thousand" is ${thousands * 1000}.',
      'The rest of the name says $rest.',
      '${thousands * 1000} + $rest = $correct.',
    ],
    // "Which number…" presupposes the choice list — force MC.
    multipleChoiceOnly: true,
  );
}

/// The name cut at "thousand": each side as a number (the right side padded
/// to three digits when it is short), then the two together.
List<WalkthroughStep> _readWriteMultidigitSteps(
  int n,
  String words,
  List<String> distractors,
) {
  final thousands = n ~/ 1000;
  final rest = n % 1000;
  final thousandsWords = numberToWords(thousands);
  final before = '$thousandsWords thousand';
  final restWords = numberToWords(rest);
  // A highlight finds the first match: when the words after "thousand"
  // also stand before it, take "thousand" along.
  final after = words.indexOf(restWords) < before.length
      ? 'thousand $restWords'
      : restWords;
  final padded = '$rest'.padLeft(3, '0');
  final thousandsLine = WorkLine(
    'thousands: $thousands',
    mark: DiagramMark.worked,
  );
  final restLine = WorkLine('after: $rest', mark: DiagramMark.worked);
  final paddedLine = WorkLine(
    'last three digits: $padded',
    mark: DiagramMark.worked,
  );
  // "three thousand forty-five" written as 345 is the slip a short right
  // side invites.
  final answers = <String>{
    if (rest < 100) '$thousands$rest',
    ...distractors,
  }.take(3).toList();
  return [
    WalkthroughStep(
      prompt: 'What number do the words before “thousand” say?',
      answer: '$thousands',
      // Not thousands × 1000: "six thousand" does say 6000.
      distractors: stepDistractors([
        thousands * 10,
        if (thousands >= 10) thousands ~/ 10,
        if (thousands >= 10) int.parse(_swapLastTwo(thousands)),
        thousands + 1,
      ], answer: thousands),
      entry: StepEntry.choices,
      diagram: WorkBoardSpec(
        story: words,
        storyHighlights: [thousandsWords],
        lines: const [WorkLine('thousands: ?', mark: DiagramMark.asking)],
      ),
    ),
    WalkthroughStep(
      prompt: 'What number do the words after “thousand” say?',
      answer: '$rest',
      distractors: stepDistractors([
        rest * 10,
        if (rest >= 100) rest - rest % 100 + rest % 10 * 10 + rest ~/ 10 % 10,
        if (rest >= 10) rest ~/ 10,
      ], answer: rest),
      entry: StepEntry.choices,
      diagram: WorkBoardSpec(
        story: words,
        storyHighlights: [after],
        lines: [
          thousandsLine,
          const WorkLine('after: ?', mark: DiagramMark.asking),
        ],
      ),
    ),
    if (rest < 100)
      WalkthroughStep(
        prompt: 'The last part needs 3 digits. How do you write $rest?',
        answer: padded,
        distractors: <String>{
          '$rest'.padRight(3, '0'),
          '$rest',
          '00$rest',
          '${rest}00',
        }.where((d) => int.parse(d) != rest || d == '$rest').take(3).toList(),
        entry: StepEntry.choices,
        answerFormat: AnswerFormat.string,
        diagram: WorkBoardSpec(
          story: words,
          lines: [
            thousandsLine,
            restLine,
            const WorkLine(
              'last three digits: ?',
              mark: DiagramMark.asking,
            ),
          ],
        ),
      ),
    WalkthroughStep(
      prompt: 'Thousands first, then the 3 digits. Which number?',
      answer: '$n',
      distractors: answers,
      entry: StepEntry.choices,
      diagram: WorkBoardSpec(
        story: words,
        lines: [
          thousandsLine,
          if (rest < 100) paddedLine else restLine,
          const WorkLine('?', mark: DiagramMark.asking),
        ],
      ),
    ),
  ];
}

String _swapLastTwo(int n) {
  final s = '$n';
  if (s.length < 2) return s;
  final last = s.substring(s.length - 1);
  final secondLast = s.substring(s.length - 2, s.length - 1);
  return s.substring(0, s.length - 2) + last + secondLast;
}

String _insertZeroAfterThousands(int n, int digits) {
  // Surfaces the "ten-thousand four hundred" → "100,400" parse error.
  // Pads an extra leading digit if needed; returns canonical (no commas).
  return '${n}0';
}

// ─────────────────────────────────────────────────────────────────────────
// compare_multidigit (G4)
// ─────────────────────────────────────────────────────────────────────────

/// "Which is greater: 12,345 or 12,453?" — 4-6 digit comparison. Includes
/// commas in the prompt for readability.
GeneratedQuestion compareMultidigit(Random rand) {
  final digits = rand.nextInt(3) + 4; // 4..6
  final lo = _pow10(digits - 1);
  final hi = _pow10(digits) - 1;
  late int a;
  late int b;
  do {
    a = lo + rand.nextInt(hi - lo + 1);
    b = lo + rand.nextInt(hi - lo + 1);
  } while (a == b);
  final isGreater = rand.nextBool();
  final correct = isGreater ? max(a, b) : min(a, b);
  final wrong = isGreater ? min(a, b) : max(a, b);
  return GeneratedQuestion(
    conceptId: 'compare_multidigit',
    prompt:
        'Which number is ${isGreater ? "greater" : "smaller"}: '
        '${_withCommas(a)} or ${_withCommas(b)}?',
    // Choices use the same comma grouping as the prompt, and only the
    // two numbers being compared are offered — off-list values were
    // eliminable without comparing, and the comma-less keypad rejected
    // the prompt's own formatting.
    correctAnswer: _withCommas(correct),
    distractors: [_withCommas(wrong)],
    steps: _compareByPlaceSteps(
      a: a,
      b: b,
      isGreater: isGreater,
      shown: _withCommas,
    ),
    explanation: [
      'Compare digit by digit from the left.',
      '${_withCommas(correct)} is ${isGreater ? "greater" : "smaller"}.',
    ],
    answerFormat: AnswerFormat.string,
    multipleChoiceOnly: true,
  );
}

String _withCommas(int n) {
  final s = '$n';
  final buf = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) buf.write(',');
    buf.write(s[i]);
  }
  return buf.toString();
}

// ─────────────────────────────────────────────────────────────────────────
// place_value_relationship_10x (G5)
// ─────────────────────────────────────────────────────────────────────────

/// "How many tens are in $n hundreds?" → 10n. Same shape walks up the
/// place-value ladder: hundreds → tens, thousands → hundreds, etc.
/// CCSS 5.NBT.A.1: "a digit in one place represents 10× as much as it
/// represents in the place to its right".
GeneratedQuestion placeValueRelationship10x(Random rand) {
  // Bigger place → smaller place: (plural display, smaller place,
  // singular display). Hyphenated "ten-thousands" so "2 ten thousands"
  // stops reading as a typo.
  const pairs = [
    ('hundreds', 'tens', 'hundred'),
    ('thousands', 'hundreds', 'thousand'),
    ('ten-thousands', 'thousands', 'ten-thousand'),
  ];
  final pair = pairs[rand.nextInt(pairs.length)];
  final n = rand.nextInt(8) + 2; // 2..9
  final correct = n * 10;
  return GeneratedQuestion(
    conceptId: 'place_value_relationship_10x',
    prompt: 'How many ${pair.$2} are in $n ${pair.$1}?',
    correctAnswer: '$correct',
    distractors: integerDistractorsWith(
      correct,
      rand,
      misconception: n, // gave the same digit
    ),
    steps: [
      WalkthroughStep(
        prompt: 'How many ${pair.$2} make 1 ${pair.$3}?',
        answer: '10',
        distractors: const ['1', '100', '1000'],
        diagram: WorkBoardSpec(
          lines: [
            WorkLine('1 ${pair.$3} = ? ${pair.$2}', mark: DiagramMark.asking),
          ],
        ),
      ),
      WalkthroughStep(
        prompt: 'There are $n ${pair.$1}. How many ${pair.$2} in all?',
        answer: '$correct',
        distractors: stepDistractors([n, n + 10, n * 100], answer: correct),
        diagram: WorkBoardSpec(
          lines: [
            WorkLine('1 ${pair.$3} = 10 ${pair.$2}', mark: DiagramMark.worked),
            WorkLine('$n ${pair.$1} = ? ${pair.$2}', mark: DiagramMark.asking),
          ],
        ),
        practices: 'mult_facts_10',
      ),
    ],
    explanation: [
      '1 ${pair.$3} = 10 ${pair.$2}.',
      'So $n ${pair.$1} = $n × 10 = $correct ${pair.$2}.',
    ],
  );
}

// ─────────────────────────────────────────────────────────────────────────
// powers_of_10 (G5)
// ─────────────────────────────────────────────────────────────────────────

/// "10⁴ = ?" → 10000. Exponent ∈ [1, 6] so the answer fits without
/// stretching into the millions where the keypad gets awkward.
GeneratedQuestion powersOf10(Random rand) {
  final exp = rand.nextInt(6) + 1; // 1..6
  final correct = _pow10(exp);
  return GeneratedQuestion(
    conceptId: 'powers_of_10',
    prompt: '10${sup(exp)} = ?',
    correctAnswer: '$correct',
    // Plausible slips only: one zero too few / too many, or 10 × exp —
    // jitter like 1001 corresponds to no mistake a kid actually makes.
    // (10 × exp collides with the answer at exp = 1, so filter.)
    distractors: [
      if (exp > 1) '${_pow10(exp - 1)}' else '1',
      '${_pow10(exp + 1)}',
      if (10 * exp != correct) '${10 * exp}' else '${_pow10(exp + 2)}',
    ],
    steps: _powersOf10Steps(exp),
    explanation: [
      '10${sup(exp)} means 10 used as a factor $exp times.',
      'That is a 1 followed by $exp zeros: $correct.',
    ],
  );
}

/// Walk-through of `10ⁿ`: the small number counts the tens multiplied,
/// then the product written out is a 1 with that many zeros.
List<WalkthroughStep> _powersOf10Steps(int exp) {
  final correct = _pow10(exp);
  final power = '10${sup(exp)}';
  final product = [for (var i = 0; i < exp; i++) '10'].join(' × ');
  final slips = stepDistractors([
    _pow10(exp - 1), // one zero too few
    _pow10(exp + 1), // one zero too many
    10 * exp, // multiplied 10 by the small number
  ], answer: correct);
  if (exp == 1) {
    return [
      WalkthroughStep(
        prompt: 'The small 1 says: use 10 just one time. What is $power?',
        answer: '$correct',
        distractors: slips,
        diagram: WorkBoardSpec(
          lines: [WorkLine('$power = ?', mark: DiagramMark.asking)],
        ),
      ),
    ];
  }
  return [
    WalkthroughStep(
      prompt: 'How many 10s does the small number say to multiply?',
      answer: '$exp',
      distractors: stepDistractors([
        10, // gave the big number
        exp + 1,
        exp - 1,
      ], answer: exp),
      diagram: WorkBoardSpec(
        lines: [WorkLine('$power = ?', mark: DiagramMark.asking)],
      ),
    ),
    WalkthroughStep(
      prompt: 'Each 10 puts a zero after the 1. What number is it?',
      answer: '$correct',
      distractors: slips,
      diagram: WorkBoardSpec(
        lines: [
          WorkLine('$power ='),
          WorkLine(product, mark: DiagramMark.worked),
          const WorkLine('= ?', mark: DiagramMark.asking),
        ],
      ),
    ),
  ];
}

int _pow10(int exp) {
  var v = 1;
  for (var i = 0; i < exp; i++) {
    v *= 10;
  }
  return v;
}
