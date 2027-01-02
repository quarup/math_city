import 'dart:math';

import 'package:math_city/domain/questions/column_form.dart';
import 'package:math_city/domain/questions/diagram_spec.dart';
import 'package:math_city/domain/questions/distractors.dart';
import 'package:math_city/domain/questions/generated_question.dart';
import 'package:math_city/domain/questions/generator_registry.dart';

const _minus = '−'; // U+2212 minus sign

String _addConceptIdForN(int n) => switch (n) {
  5 => 'add_within_5',
  10 => 'add_within_10',
  20 => 'add_within_20',
  100 => 'add_within_100',
  1000 => 'add_within_1000',
  _ => throw ArgumentError('Unsupported n: $n'),
};

String _subConceptIdForN(int n) => switch (n) {
  5 => 'sub_within_5',
  10 => 'sub_within_10',
  20 => 'sub_within_20',
  100 => 'sub_within_100',
  1000 => 'sub_within_1000',
  _ => throw ArgumentError('Unsupported n: $n'),
};

/// Above this magnitude the operands are set out in stacked columns
/// rather than inline — three digits is where lining the place values up
/// stops being something a kid can hold in their head.
const _columnLayoutFrom = 1000;

/// "Add within N": a, b ∈ [0, N], sum ≤ N.
QuestionGenerator addWithinN(int n) => (rand) {
  final a = rand.nextInt(n + 1); // 0..N
  final b = rand.nextInt(n - a + 1); // 0..N-a so sum ≤ N
  final correct = a + b;
  final q = GeneratedQuestion(
    conceptId: _addConceptIdForN(n),
    prompt: '$a + $b = ?',
    correctAnswer: correct.toString(),
    distractors: integerDistractors(correct, rand),
    explanation: ['$a + $b = $correct'],
    // The column form writes its own steps on the sum.
    steps: n >= _columnLayoutFrom ? null : additionFactSteps(a, b),
  );
  return n >= _columnLayoutFrom ? columnForm(q) : q;
};

/// "Subtract within N": minuend ≤ N, subtrahend ≤ minuend (no negatives).
QuestionGenerator subWithinN(int n) => (rand) {
  final a = rand.nextInt(n + 1); // 0..N
  final b = rand.nextInt(a + 1); // 0..a
  final correct = a - b;
  final q = GeneratedQuestion(
    conceptId: _subConceptIdForN(n),
    prompt: '$a $_minus $b = ?',
    correctAnswer: correct.toString(),
    distractors: integerDistractors(correct, rand),
    explanation: ['$a $_minus $b = $correct'],
    steps: n >= _columnLayoutFrom ? null : subtractionFactSteps(a, b),
  );
  return n >= _columnLayoutFrom ? columnForm(q) : q;
};

/// A work board with the problem on top and the working under it.
WorkBoardSpec _factBoard(
  String problem,
  List<WorkLine> working, {
  bool askProblem = false,
}) => WorkBoardSpec(
  lines: [
    WorkLine(
      problem,
      mark: askProblem ? DiagramMark.asking : DiagramMark.none,
    ),
    ...working,
  ],
);

WorkLine _asked(String text) => WorkLine(text, mark: DiagramMark.asking);

WorkLine _found(String text) => WorkLine(text, mark: DiagramMark.worked);

/// Step distractors from the named slips, leaving out any below zero.
List<String> _slips(Iterable<int> candidates, {required int answer}) =>
    stepDistractors(candidates.where((c) => c >= 0), answer: answer);

String _tensWord(int n) => n == 1 ? 'ten' : 'tens';

String _onesWord(int n) => n == 1 ? 'one' : 'ones';

/// Walk-through of the mental sum `a + b` (sum at most 100), by the
/// strategy a teacher would pick for these two numbers: count on over
/// counters, make ten on a row of ten, or break apart tens and ones on a
/// work board. One to three steps; the last one is the sum.
///
/// Draws nothing from a `Random`. Shared by the "add within N" facts and
/// `add_2digit_1digit`.
List<WalkthroughStep> additionFactSteps(int a, int b) {
  final sum = a + b;
  final hi = max(a, b);
  final lo = min(a, b);
  final problem = '$a + $b = ?';
  final sumSlips = _slips([sum + 1, sum - 1, hi], answer: sum);

  // Nothing to add.
  if (lo == 0) {
    return [
      WalkthroughStep(
        prompt: hi == 0
            ? 'Nothing, and nothing more. How many is that?'
            : 'Adding 0 adds nothing. How many is $hi and no more?',
        answer: '$sum',
        distractors: _slips([hi + 1, hi + 10], answer: sum),
        diagram: _factBoard(problem, const [], askProblem: true),
      ),
    ];
  }

  // Within 10: count on from the bigger number over counters.
  if (sum <= 10) {
    return [
      WalkthroughStep(
        prompt: a < b
            ? '$a + $b: start at the bigger one, $hi. Count on $lo. How many?'
            : '$a + $b: start at $hi and count on $lo more. How many in all?',
        answer: '$sum',
        distractors: sumSlips,
        diagram: AreaGridSpec.count(
          cols: 5,
          count: sum,
          countedObjects: hi,
          askingObjects: lo,
        ),
      ),
    ];
  }

  // Ten and some more: the row of ten is already full.
  if (hi == 10) {
    return [
      WalkthroughStep(
        prompt: '$a + $b: a full row of 10 and $lo more. How many in all?',
        answer: '$sum',
        distractors: sumSlips,
        diagram: AreaGridSpec.count(
          cols: 10,
          count: sum,
          countedObjects: 10,
          askingObjects: lo,
        ),
      ),
    ];
  }

  // Two single digits that cross ten: make ten first.
  if (hi < 10) {
    final need = 10 - hi;
    final rest = lo - need;
    return [
      WalkthroughStep(
        prompt: '$a + $b: start at $hi. How many more fill the row of 10?',
        answer: '$need',
        distractors: _slips([lo, need + 1, need - 1], answer: need),
        diagram: AreaGridSpec.count(
          cols: 10,
          count: sum,
          countedObjects: hi,
          askingObjects: need,
        ),
        practices: 'make_10_pair',
      ),
      WalkthroughStep(
        prompt:
            'That makes 10. $rest of the $lo '
            '${rest == 1 ? 'is' : 'are'} left. What is 10 and $rest?',
        answer: '$sum',
        distractors: _slips(
          [sum - 1, sum + 1, 10 + lo],
          answer: sum,
        ),
        diagram: AreaGridSpec.count(
          cols: 10,
          count: sum,
          countedObjects: 10,
          askingObjects: rest,
        ),
      ),
    ];
  }

  final hiOnes = hi % 10;
  final hiTens = hi - hiOnes;

  // A two-digit number and a single digit.
  if (lo < 10) {
    if (hiOnes == 0) {
      return [
        WalkthroughStep(
          prompt:
              '${hiTens ~/ 10} ${_tensWord(hiTens ~/ 10)} and '
              '$lo ${_onesWord(lo)}. '
              'What number is that?',
          answer: '$sum',
          distractors: _slips(
            [(hiTens ~/ 10 + lo) * 10, sum + 1, sum - 1],
            answer: sum,
          ),
          diagram: _factBoard(problem, const [], askProblem: true),
        ),
      ];
    }
    final ones = hiOnes + lo;
    if (ones <= 10) {
      return [
        WalkthroughStep(
          prompt: '$hi is $hiTens and $hiOnes. Add the ones first. How many?',
          answer: '$ones',
          distractors: _slips(
            [ones + 1, ones - 1, (hiOnes - lo).abs()],
            answer: ones,
          ),
          diagram: _factBoard(problem, [_asked('$hiOnes + $lo = ?')]),
          practices: 'add_within_10',
        ),
        WalkthroughStep(
          prompt: 'Now put the $hiTens back. What is the sum?',
          answer: '$sum',
          distractors: _slips(
            [sum + 10, sum - 10, sum + 1],
            answer: sum,
          ),
          diagram: _factBoard(problem, [
            _found('$hiOnes + $lo = $ones'),
            _asked('$hiTens + $ones = ?'),
          ]),
        ),
      ];
    }
    // The ones cross the next ten: go up to it, then add what is left.
    final need = 10 - hiOnes;
    final rest = lo - need;
    final next = hiTens + 10;
    return [
      WalkthroughStep(
        prompt: 'How many more does $hi need to make $next?',
        answer: '$need',
        distractors: _slips([lo, need + 1, need - 1], answer: need),
        diagram: _factBoard(problem, [_asked('$hi + ? = $next')]),
      ),
      WalkthroughStep(
        prompt: 'You used $need of the $lo. How many are left to add?',
        answer: '$rest',
        distractors: _slips([lo, rest + 1, need], answer: rest),
        diagram: _factBoard(problem, [
          _found('$hi + $need = $next'),
          _asked('$lo = $need + ?'),
        ]),
      ),
      WalkthroughStep(
        prompt: 'Add what is left to $next. What is the sum?',
        answer: '$sum',
        distractors: _slips(
          [sum - 10, sum + 1, sum - 1],
          answer: sum,
        ),
        diagram: _factBoard(problem, [
          _found('$hi + $need = $next'),
          _found('$lo = $need + $rest'),
          _asked('$next + $rest = ?'),
        ]),
      ),
    ];
  }

  // Two two-digit numbers: tens with tens, ones with ones.
  final aOnes = a % 10;
  final bOnes = b % 10;
  final aTens = a - aOnes;
  final bTens = b - bOnes;
  final tens = aTens + bTens;
  final ones = aOnes + bOnes;
  final tensSlips = _slips(
    [tens + 10, tens - 10, tens ~/ 10],
    answer: tens,
  );
  if (ones == 0) {
    final count = tens ~/ 10;
    final inTens =
        '${aTens ~/ 10} ${_tensWord(aTens ~/ 10)} + '
        '${bTens ~/ 10} ${_tensWord(bTens ~/ 10)}';
    return [
      WalkthroughStep(
        prompt: 'Think in tens. How many tens in all?',
        answer: '$count',
        distractors: _slips(
          [count + 1, count - 1, tens],
          answer: count,
        ),
        diagram: _factBoard(problem, [_asked('$inTens = ? tens')]),
      ),
      WalkthroughStep(
        prompt: '$count tens is what number?',
        answer: '$sum',
        distractors: _slips([count, sum + 10, sum - 10], answer: sum),
        diagram: _factBoard(problem, [
          _found('$inTens = $count tens'),
        ], askProblem: true),
      ),
    ];
  }
  final tensStep = WalkthroughStep(
    prompt:
        'Add the tens first: ${aTens ~/ 10} ${_tensWord(aTens ~/ 10)} and '
        '${bTens ~/ 10} ${_tensWord(bTens ~/ 10)}. What number is that?',
    answer: '$tens',
    distractors: tensSlips,
    diagram: _factBoard(problem, [_asked('tens: $aTens + $bTens = ?')]),
  );
  final tensFound = _found('tens: $aTens + $bTens = $tens');
  if (aOnes == 0 || bOnes == 0) {
    return [
      tensStep,
      WalkthroughStep(
        prompt: 'Now add the $ones too. What is the sum?',
        answer: '$sum',
        distractors: _slips(
          [sum + 10, sum - 10, sum + 1],
          answer: sum,
        ),
        diagram: _factBoard(problem, [tensFound, _asked('$tens + $ones = ?')]),
      ),
    ];
  }
  return [
    tensStep,
    WalkthroughStep(
      prompt: 'Now the ones. How many ones in all?',
      answer: '$ones',
      distractors: _slips(
        [ones + 1, ones - 1, (aOnes - bOnes).abs()],
        answer: ones,
      ),
      diagram: _factBoard(problem, [
        tensFound,
        _asked('ones: $aOnes + $bOnes = ?'),
      ]),
    ),
    WalkthroughStep(
      prompt: 'Put the tens and the ones together. What is the sum?',
      answer: '$sum',
      distractors: _slips(
        [sum + 10, sum - 10, sum + 1],
        answer: sum,
      ),
      diagram: _factBoard(problem, [
        tensFound,
        _found('ones: $aOnes + $bOnes = $ones'),
        _asked('$tens + $ones = ?'),
      ]),
    ),
  ];
}

/// Walk-through of the mental difference `a − b` (`b ≤ a ≤ 100`), by the
/// strategy that suits the two numbers: hops on a number line (back, or
/// up from the smaller number when the two are close), back through the
/// ten, or tens and ones apart on a work board. One to three steps; the
/// last one is the difference.
///
/// Draws nothing from a `Random`. Shared by the "subtract within N" facts
/// and `sub_multiples_of_10`.
List<WalkthroughStep> subtractionFactSteps(int a, int b) {
  final diff = a - b;
  final problem = '$a $_minus $b = ?';
  final diffSlips = _slips([diff + 1, diff - 1, b], answer: diff);

  // Nothing taken away.
  if (b == 0) {
    return [
      WalkthroughStep(
        prompt: a == 0
            ? 'There is nothing, and nothing is taken. How many are left?'
            : 'Taking away 0 takes nothing. How many of the $a are left?',
        answer: '$diff',
        distractors: _slips([0, a + 1], answer: diff),
        diagram: _factBoard(problem, const [], askProblem: true),
      ),
    ];
  }

  // Everything taken away.
  if (diff == 0) {
    return [
      WalkthroughStep(
        prompt: 'Start with $a. Take away all $b. How many are left?',
        answer: '0',
        distractors: _slips([a, 1, a + b], answer: 0),
        diagram: _factBoard(problem, const [], askProblem: true),
      ),
    ];
  }

  // Within 10: hops of one on a number line.
  if (a <= 10) {
    final top = a <= 5 ? 5 : 10;
    // Few to take away: hop back. Numbers close together: count up.
    if (b <= diff) {
      return [
        WalkthroughStep(
          prompt:
              '$a $_minus $b: start at $a and hop back $b. Where do you land?',
          answer: '$diff',
          distractors: diffSlips,
          diagram: NumberLineSpec(
            min: 0,
            max: top,
            divisions: top,
            markedPoints: [a],
            hops: [
              for (var i = 0; i < b; i++)
                NumberLineHop(
                  from: a - i,
                  to: a - i - 1,
                  mark: DiagramMark.asking,
                ),
            ],
          ),
        ),
      ];
    }
    return [
      WalkthroughStep(
        prompt: '$a $_minus $b: count up from $b to $a. How many hops is it?',
        answer: '$diff',
        distractors: diffSlips,
        diagram: NumberLineSpec(
          min: 0,
          max: top,
          divisions: top,
          markedPoints: [b, a],
          hops: [
            for (var i = b; i < a; i++)
              NumberLineHop(from: i, to: i + 1, mark: DiagramMark.asking),
          ],
        ),
      ),
    ];
  }

  final aOnes = a % 10;
  final aTens = a - aOnes;
  final bOnes = b % 10;
  final bTens = b - bOnes;

  // A single digit from a two-digit number.
  if (b < 10) {
    if (aOnes == b) {
      return [
        WalkthroughStep(
          prompt:
              '$a is $aTens and $aOnes. Take away the $aOnes. What is left?',
          answer: '$diff',
          distractors: diffSlips,
          diagram: _factBoard(problem, const [], askProblem: true),
        ),
      ];
    }
    if (aOnes > b) {
      final ones = aOnes - b;
      return [
        WalkthroughStep(
          prompt:
              '$a is $aTens and $aOnes. Take the $b from the $aOnes. '
              'What is left?',
          answer: '$ones',
          distractors: _slips(
            [ones + 1, ones - 1, aOnes + b],
            answer: ones,
          ),
          diagram: _factBoard(problem, [_asked('$aOnes $_minus $b = ?')]),
          practices: 'sub_within_10',
        ),
        WalkthroughStep(
          prompt: 'Now put the $aTens back. What is left in all?',
          answer: '$diff',
          distractors: _slips(
            [diff - 10, diff + 10, diff + 1],
            answer: diff,
          ),
          diagram: _factBoard(problem, [
            _found('$aOnes $_minus $b = $ones'),
            _asked('$aTens + $ones = ?'),
          ]),
        ),
      ];
    }
    if (aOnes == 0) {
      // 50 − 7: open one ten.
      final below = a - 10;
      final ones = 10 - b;
      return [
        WalkthroughStep(
          prompt: '$a is $below and 10. Take the $b from the 10. What is left?',
          answer: '$ones',
          distractors: _slips([b, ones + 1, ones - 1], answer: ones),
          diagram: _factBoard(problem, [_asked('10 $_minus $b = ?')]),
          practices: 'sub_within_10',
        ),
        WalkthroughStep(
          prompt: 'Now put the $below back. What is left in all?',
          answer: '$diff',
          distractors: _slips(
            [diff + 10, diff + 1, diff - 1],
            answer: diff,
          ),
          diagram: _factBoard(problem, [
            _found('10 $_minus $b = $ones'),
            _asked('$below + $ones = ?'),
          ]),
        ),
      ];
    }
    // 13 − 5: back to the ten, then the rest, on a number line.
    // The line shows only the stretch the hops cross, so that a hop of
    // one is still wide enough to see.
    final rest = b - aOnes;
    final lo = diff - 1;
    final hi = a + 1;
    return [
      WalkthroughStep(
        prompt: '$a $_minus $b: first hop back to $aTens. How far is that?',
        answer: '$aOnes',
        distractors: _slips(
          [b, aOnes + 1, aOnes - 1],
          answer: aOnes,
        ),
        diagram: NumberLineSpec(
          min: lo,
          max: hi,
          divisions: hi - lo,
          markedPoints: [a],
          hops: [
            NumberLineHop(
              from: a,
              to: aTens,
              label: '$_minus?',
              mark: DiagramMark.asking,
            ),
          ],
          ticks: [
            NumberLineTick(value: a, label: '$a'),
            NumberLineTick(value: aTens, label: '$aTens'),
          ],
        ),
      ),
      WalkthroughStep(
        prompt:
            '$aOnes of the $b ${aOnes == 1 ? 'is' : 'are'} gone. '
            'Hop back $rest more. Where do you land?',
        answer: '$diff',
        distractors: _slips(
          [aTens + rest, diff + 1, diff - 1],
          answer: diff,
        ),
        diagram: NumberLineSpec(
          min: lo,
          max: hi,
          divisions: hi - lo,
          markedPoints: [a],
          hops: [
            NumberLineHop(
              from: a,
              to: aTens,
              label: '$_minus$aOnes',
              mark: DiagramMark.worked,
            ),
            NumberLineHop(
              from: aTens,
              to: diff,
              label: '$_minus$rest',
              mark: DiagramMark.asking,
            ),
          ],
          ticks: [
            NumberLineTick(value: a, label: '$a'),
            NumberLineTick(
              value: aTens,
              mark: DiagramMark.worked,
              label: '$aTens',
            ),
            NumberLineTick(value: diff, mark: DiagramMark.asking, label: '?'),
          ],
        ),
      ),
    ];
  }

  // Whole tens from whole tens: count in tens.
  if (aOnes == 0 && bOnes == 0) {
    final count = diff ~/ 10;
    final inTens =
        '${a ~/ 10} ${_tensWord(a ~/ 10)} $_minus '
        '${b ~/ 10} ${_tensWord(b ~/ 10)}';
    return [
      WalkthroughStep(
        prompt: 'Think in tens. How many tens are left?',
        answer: '$count',
        distractors: _slips(
          [(a + b) ~/ 10, count + 1, count - 1],
          answer: count,
        ),
        diagram: _factBoard(problem, [_asked('$inTens = ? tens')]),
      ),
      WalkthroughStep(
        prompt: '$count ${_tensWord(count)} is what number?',
        answer: '$diff',
        distractors: _slips(
          [count, diff + 10, diff - 10],
          answer: diff,
        ),
        diagram: _factBoard(problem, [
          _found('$inTens = $count ${_tensWord(count)}'),
        ], askProblem: true),
      ),
    ];
  }

  // Whole tens from a two-digit number: the ones just wait.
  if (bOnes == 0) {
    if (aTens == b) {
      return [
        WalkthroughStep(
          prompt:
              '$a is $aTens and $aOnes. Take away the $aTens. What is left?',
          answer: '$diff',
          distractors: diffSlips,
          diagram: _factBoard(problem, const [], askProblem: true),
        ),
      ];
    }
    final tens = aTens - b;
    return [
      WalkthroughStep(
        prompt:
            '$a is $aTens and $aOnes. Take the $b from the $aTens. '
            'What is left?',
        answer: '$tens',
        distractors: _slips(
          [tens + 10, tens - 10, aTens + b],
          answer: tens,
        ),
        diagram: _factBoard(problem, [_asked('$aTens $_minus $b = ?')]),
      ),
      WalkthroughStep(
        prompt: 'Now put the $aOnes back. What is left in all?',
        answer: '$diff',
        distractors: _slips(
          [diff + 10, diff - 10, diff + 1],
          answer: diff,
        ),
        diagram: _factBoard(problem, [
          _found('$aTens $_minus $b = $tens'),
          _asked('$tens + $aOnes = ?'),
        ]),
      ),
    ];
  }

  // Two-digit take away two-digit: the tens first, then the ones.
  final mid = a - bTens;
  final midOnes = mid % 10;
  final tensStep = WalkthroughStep(
    prompt:
        '$b is $bTens and $bOnes. Take away the $bTens first. What is left?',
    answer: '$mid',
    distractors: _slips(
      [mid + 10, mid - 10, a + bTens],
      answer: mid,
    ),
    diagram: _factBoard(problem, [_asked('$a $_minus $bTens = ?')]),
  );
  final tensFound = _found('$a $_minus $bTens = $mid');
  final lastSlips = _slips(
    [diff + 10, diff + 1, diff - 1],
    answer: diff,
  );
  if (midOnes == 0 && mid >= 20) {
    // 40 − 7: open one ten.
    final below = mid - 10;
    final ones = 10 - bOnes;
    return [
      tensStep,
      WalkthroughStep(
        prompt:
            'Now the $bOnes. $mid is $below and 10. '
            'Take the $bOnes from the 10. What is left?',
        answer: '$ones',
        distractors: _slips(
          [bOnes, ones + 1, ones - 1],
          answer: ones,
        ),
        diagram: _factBoard(problem, [
          tensFound,
          _asked('10 $_minus $bOnes = ?'),
        ]),
        practices: 'sub_within_10',
      ),
      WalkthroughStep(
        prompt: 'Now put the $below back. What is left in all?',
        answer: '$diff',
        distractors: lastSlips,
        diagram: _factBoard(problem, [
          tensFound,
          _found('10 $_minus $bOnes = $ones'),
          _asked('$below + $ones = ?'),
        ]),
      ),
    ];
  }
  if (midOnes == 0 || midOnes >= bOnes) {
    return [
      tensStep,
      WalkthroughStep(
        prompt: 'Now take away the $bOnes. What is left?',
        answer: '$diff',
        distractors: lastSlips,
        diagram: _factBoard(problem, [
          tensFound,
          _asked('$mid $_minus $bOnes = ?'),
        ]),
      ),
    ];
  }
  // The ones cross a ten: down to it, then the rest.
  final midTens = mid - midOnes;
  final rest = bOnes - midOnes;
  return [
    tensStep,
    WalkthroughStep(
      prompt:
          'Now the $bOnes. How many do you take from $mid to reach $midTens?',
      answer: '$midOnes',
      distractors: _slips(
        [bOnes, midOnes + 1, midOnes - 1],
        answer: midOnes,
      ),
      diagram: _factBoard(problem, [
        tensFound,
        _asked('$mid $_minus ? = $midTens'),
      ]),
    ),
    WalkthroughStep(
      prompt:
          '$midOnes of the $bOnes ${midOnes == 1 ? 'is' : 'are'} gone. '
          'Take away $rest more. What is left?',
      answer: '$diff',
      distractors: _slips(
        [midTens + rest, diff + 1, diff - 1],
        answer: diff,
      ),
      diagram: _factBoard(problem, [
        tensFound,
        _found('$mid $_minus $midOnes = $midTens'),
        _asked('$midTens $_minus $rest = ?'),
      ]),
    ),
  ];
}

/// 2-digit + 2-digit, *forced regrouping* (ones digits sum ≥ 10).
GeneratedQuestion addWithCarry(Random rand) {
  final aOnes = rand.nextInt(9) + 1; // 1..9
  // bOnes ∈ [10 - aOnes, 9] so aOnes + bOnes ∈ [10, 18].
  final bOnes = (10 - aOnes) + rand.nextInt(aOnes);
  final aTens = rand.nextInt(8) + 1; // 1..8 (leave room for carry)
  final bTens = rand.nextInt(8) + 1; // 1..8
  final a = aTens * 10 + aOnes;
  final b = bTens * 10 + bOnes;
  final correct = a + b;
  // Set out in columns like its walk-through, which is written on the sum
  // itself; [columnForm] attaches the column-by-column steps.
  return columnForm(
    GeneratedQuestion(
      conceptId: 'add_2digit_carry',
      prompt: '$a + $b = ?',
      correctAnswer: correct.toString(),
      distractors: integerDistractors(correct, rand),
      explanation: [
        // ignore: no_adjacent_strings_in_list — single line wrapped for length
        'Ones: $aOnes + $bOnes = ${aOnes + bOnes} '
            '(write ${(aOnes + bOnes) % 10}, carry 1)',
        'Tens: $aTens + $bTens + 1 = ${aTens + bTens + 1}',
        'Total: $correct',
      ],
      explanationDiagram: ColumnArithmeticSpec(
        operands: [a, b],
        op: ColumnArithmeticOp.add,
        result: correct,
        // carries[0] = carry from the ones place into the tens.
        carries: const [1],
      ),
    ),
  );
}

/// 2-digit − 2-digit, *forced borrow* (minuend ones < subtrahend ones).
GeneratedQuestion subWithBorrow(Random rand) {
  final bOnes = rand.nextInt(8) + 1; // 1..8
  final aOnes = rand.nextInt(bOnes); // 0..bOnes-1 forces borrow
  final bTens = rand.nextInt(8) + 1; // 1..8
  final aTens = bTens + 1 + rand.nextInt(9 - bTens); // > bTens so a > b
  final a = aTens * 10 + aOnes;
  final b = bTens * 10 + bOnes;
  final correct = a - b;
  final distractors = integerDistractors(correct, rand);
  return GeneratedQuestion(
    conceptId: 'sub_2digit_borrow',
    prompt: '$a $_minus $b = ?',
    correctAnswer: correct.toString(),
    distractors: distractors,
    steps: borrowSteps(a, b),
    explanation: [
      'Borrow 1 from the tens of $a (so ones become ${aOnes + 10}).',
      'Ones: ${aOnes + 10} $_minus $bOnes = ${aOnes + 10 - bOnes}',
      'Tens: ${aTens - 1} $_minus $bTens = ${aTens - 1 - bTens}',
      'Total: $correct',
    ],
    explanationDiagram: ColumnArithmeticSpec(
      operands: [a, b],
      op: ColumnArithmeticOp.sub,
      result: correct,
    ),
  );
}

/// Walk-through of `a − b` with a borrow: borrow a ten, take away the ones,
/// then the tens, then put the two digits together.
List<WalkthroughStep> borrowSteps(int a, int b) {
  const asking = DiagramMark.asking;
  const worked = DiagramMark.worked;
  final aOnes = a % 10;
  final bOnes = b % 10;
  final tensLeft = a ~/ 10 - 1;
  final bTens = b ~/ 10;
  final ones = aOnes + 10 - bOnes;
  final tens = tensLeft - bTens;
  final correct = a - b;
  final problem = WorkLine('$a $_minus $b');
  final newOnes = aOnes + 10;
  final tensLine = WorkLine('tens left: $tensLeft', mark: worked);
  final onesDone = WorkLine(
    'ones: $newOnes $_minus $bOnes = $ones',
    mark: worked,
  );
  return [
    WalkthroughStep(
      prompt:
          '$aOnes ${aOnes == 1 ? 'one is' : 'ones are'} not enough to take '
          'away $bOnes. Trade 1 ten. How many tens are left?',
      answer: '$tensLeft',
      distractors: stepDistractors([a ~/ 10, tensLeft - 1], answer: tensLeft),
      diagram: WorkBoardSpec(
        lines: [
          problem,
          const WorkLine('tens left: ?', mark: asking),
        ],
      ),
    ),
    WalkthroughStep(
      prompt:
          'That ten joins the $aOnes ${aOnes == 1 ? 'one' : 'ones'}. '
          'How many ones now?',
      answer: '$newOnes',
      distractors: stepDistractors([aOnes + 1, 10], answer: newOnes),
      diagram: WorkBoardSpec(
        lines: [
          problem,
          tensLine,
          WorkLine('ones: $aOnes + 10 = ?', mark: asking),
        ],
      ),
    ),
    WalkthroughStep(
      prompt: 'Now take away the ones.',
      answer: '$ones',
      distractors: stepDistractors([bOnes - aOnes, ones + 1], answer: ones),
      diagram: WorkBoardSpec(
        lines: [
          problem,
          tensLine,
          WorkLine('ones: $newOnes $_minus $bOnes = ?', mark: asking),
        ],
      ),
      practices: 'sub_within_20',
    ),
    WalkthroughStep(
      prompt: 'Now take away the tens.',
      answer: '$tens',
      distractors: stepDistractors([a ~/ 10 - bTens, tensLeft], answer: tens),
      diagram: WorkBoardSpec(
        lines: [
          problem,
          onesDone,
          WorkLine('tens: $tensLeft $_minus $bTens = ?', mark: asking),
        ],
      ),
      practices: 'sub_within_10',
    ),
    WalkthroughStep(
      prompt:
          '$tens ${tens == 1 ? 'ten' : 'tens'} and $ones '
          '${ones == 1 ? 'one' : 'ones'}. What number is that?',
      answer: '$correct',
      distractors: stepDistractors([
        correct + 10,
        ones * 10 + tens,
        tens + ones,
      ], answer: correct),
      diagram: WorkBoardSpec(
        lines: [
          problem,
          onesDone,
          WorkLine('tens: $tensLeft $_minus $bTens = $tens', mark: worked),
          WorkLine('$a $_minus $b = ?', mark: asking),
        ],
      ),
    ),
  ];
}

/// Multi-digit (3-5 digit) addition.
GeneratedQuestion addMultidigit(Random rand) {
  final digits = rand.nextInt(3) + 3; // 3..5 digits
  final lo = _powerOf10(digits - 1);
  final hi = _powerOf10(digits) - 1;
  final a = lo + rand.nextInt(hi - lo + 1);
  final b = lo + rand.nextInt(hi - lo + 1);
  final correct = a + b;
  return columnForm(
    GeneratedQuestion(
      conceptId: 'add_multidigit_standard_alg',
      prompt: '$a + $b = ?',
      correctAnswer: correct.toString(),
      distractors: _columnDistractors(
        correct,
        _lostCarries(a, b),
        digits,
        rand,
      ),
      explanation: ['$a + $b = $correct'],
    ),
  );
}

/// Multi-digit (3-5 digit) subtraction, no negatives.
GeneratedQuestion subMultidigit(Random rand) {
  final digits = rand.nextInt(3) + 3; // 3..5
  final lo = _powerOf10(digits - 1);
  final hi = _powerOf10(digits) - 1;
  final a = lo + rand.nextInt(hi - lo + 1);
  final b = lo + rand.nextInt(a - lo + 1); // b ≤ a
  final correct = a - b;
  return columnForm(
    GeneratedQuestion(
      conceptId: 'sub_multidigit_standard_alg',
      prompt: '$a $_minus $b = ?',
      correctAnswer: correct.toString(),
      distractors: _columnDistractors(
        correct,
        _lostBorrows(a, b),
        digits,
        rand,
      ),
      explanation: ['$a $_minus $b = $correct'],
    ),
  );
}

/// Wrong totals for a + b in columns: one carry forgotten, then all.
List<int> _lostCarries(int a, int b) {
  final out = <int>[];
  var noCarry = 0;
  var carry = 0;
  final top = '${max(a, b)}'.length - 1;
  for (var p = 0; p <= top; p++) {
    final pow = _powerOf10(p);
    final sum = (a ~/ pow) % 10 + (b ~/ pow) % 10;
    noCarry += (p == top ? sum : sum % 10) * pow;
    carry = (sum + carry) ~/ 10;
    if (p < top && carry > 0) out.add(a + b - pow * 10);
  }
  return [...out, noCarry];
}

/// Wrong answers for a − b in columns: one regrouping forgotten in the
/// column it took from, then the smaller digit always taken from the larger.
List<int> _lostBorrows(int a, int b) {
  final out = <int>[];
  var flipped = 0;
  var borrow = 0;
  for (var p = 0; p < '$a'.length; p++) {
    final pow = _powerOf10(p);
    final da = (a ~/ pow) % 10;
    final db = (b ~/ pow) % 10;
    flipped += (da - db).abs() * pow;
    borrow = da - borrow < db ? 1 : 0;
    if (borrow > 0) out.add(a - b + pow * 10);
  }
  return [...out, flipped];
}

/// Three wrong choices for a sum in columns: up to two of the [slips], then
/// one wrong digit past the ones column, so that working out the ones alone
/// never picks the answer.
List<String> _columnDistractors(
  int correct,
  List<int> slips,
  int digits,
  Random rand,
) {
  final picked = {...slips}..remove(correct);
  final out = (picked.toList()..shuffle(rand)).take(2).toList();
  final near = [
    for (var p = 1; p < digits; p++) ...[
      correct + _powerOf10(p),
      correct - _powerOf10(p),
    ],
  ]..shuffle(rand);
  for (final v in [...near, correct + 1, correct + 2]) {
    if (out.length < 3 && v >= 0 && !out.contains(v)) out.add(v);
  }
  return [for (final v in out..shuffle(rand)) '$v'];
}

int _powerOf10(int n) {
  var v = 1;
  for (var i = 0; i < n; i++) {
    v *= 10;
  }
  return v;
}
