import 'dart:math';

import 'package:math_city/domain/questions/distractors.dart';
import 'package:math_city/domain/questions/generated_question.dart';
import 'package:math_city/domain/questions/superscripts.dart';

/// Number-theory generators (Grade 4 / Grade 6): factors, multiples,
/// GCF, LCM. All algorithmic, integer-only. The factors / multiples
/// generators are MC over four candidates (one correct).

// ─────────────────────────────────────────────────────────────────────────
// Shared helpers
// ─────────────────────────────────────────────────────────────────────────

List<String> _wholeDistractors(
  int correct,
  List<String> candidates,
  Random rand,
) {
  final out = <String>[];
  final seen = <String>{'$correct'};
  for (final c in candidates) {
    if (out.length >= 3) break;
    if (seen.add(c)) out.add(c);
  }
  for (var i = 1; out.length < 3 && i < 30; i++) {
    for (final delta in <int>[i, -i]) {
      final v = correct + delta;
      if (v < 1) continue;
      final s = '$v';
      if (seen.add(s)) out.add(s);
      if (out.length >= 3) break;
    }
  }
  return out.take(3).toList();
}

int _gcd(int a, int b) {
  var x = a.abs();
  var y = b.abs();
  while (y != 0) {
    final t = y;
    y = x % y;
    x = t;
  }
  return x;
}

// ─────────────────────────────────────────────────────────────────────────
// factors_of_n (Grade 4)
// ─────────────────────────────────────────────────────────────────────────

/// "Which of these is a factor of 24?" → MC over four candidates,
/// exactly one of which divides n. Excludes the trivial 1 and n itself
/// so the kid has to actually do divisibility.
GeneratedQuestion factorsOfN(Random rand) {
  // Pick n with at least one non-trivial factor in [2, 9].
  int n;
  List<int> factors;
  do {
    n = rand.nextInt(50) + 12; // 12..61
    factors = <int>[
      for (var i = 2; i < n; i++)
        if (n % i == 0 && i <= 9) i,
    ];
  } while (factors.isEmpty);
  final factor = factors[rand.nextInt(factors.length)];
  // Pick three non-factors in the same 2..9 range.
  final nonFactors = <int>[
    for (var i = 2; i <= 9; i++)
      if (n % i != 0) i,
  ]..shuffle(rand);
  final distractors = nonFactors.take(3).map((v) => '$v').toList();

  // Walk-through: try one number that leaves something over, then the one
  // that does not, then say which is the factor.
  final miss = int.parse(distractors.first);
  final leftOver = n % miss;
  final tried = WorkLine(
    '$n ÷ $miss: $leftOver left over',
    mark: DiagramMark.worked,
  );
  final steps = [
    WalkthroughStep(
      prompt: 'Put $n into groups of $miss. How many are left over?',
      answer: '$leftOver',
      distractors: stepDistractors([
        miss - leftOver,
        n ~/ miss,
        0,
      ], answer: leftOver),
      entry: StepEntry.choices,
      diagram: WorkBoardSpec(
        lines: [
          WorkLine(
            '$n ÷ $miss: ? left over',
            mark: DiagramMark.asking,
          ),
        ],
      ),
    ),
    WalkthroughStep(
      prompt: 'Now groups of $factor. How many groups make $n?',
      answer: '${n ~/ factor}',
      distractors: stepDistractors([
        n - factor,
        n ~/ factor + 1,
        n ~/ factor - 1,
      ], answer: n ~/ factor),
      entry: StepEntry.choices,
      diagram: WorkBoardSpec(
        lines: [
          tried,
          WorkLine('? × $factor = $n', mark: DiagramMark.asking),
        ],
      ),
    ),
    WalkthroughStep(
      prompt: 'A factor leaves nothing over. Which is a factor of $n?',
      answer: '$factor',
      distractors: distractors,
      entry: StepEntry.choices,
      diagram: WorkBoardSpec(
        lines: [
          tried,
          WorkLine(
            '${n ~/ factor} × $factor = $n',
            mark: DiagramMark.worked,
          ),
        ],
      ),
    ),
  ];

  return GeneratedQuestion(
    conceptId: 'factors_of_n',
    prompt: 'Which of these is a factor of $n?',
    correctAnswer: '$factor',
    distractors: distractors,
    steps: steps,
    explanation: [
      '$n ÷ $factor = ${n ~/ factor}, with no remainder.',
      'So $factor is a factor of $n.',
    ],
    // "Which of these" only means something against the choices, and $n has
    // several factors — on a keypad every other one is right too.
    multipleChoiceOnly: true,
  );
}

// ─────────────────────────────────────────────────────────────────────────
// multiples_of_n (Grade 4)
// ─────────────────────────────────────────────────────────────────────────

/// "Which of these is a multiple of 7?" → MC over four candidates,
/// exactly one of which is divisible by n.
GeneratedQuestion multiplesOfN(Random rand) {
  final n = rand.nextInt(8) + 2; // 2..9
  final k = rand.nextInt(8) + 2; // 2..9
  final correct = n * k; // multiple of n
  // Pick three non-multiples in a nearby range.
  final candidates = <int>{};
  while (candidates.length < 3) {
    final v = rand.nextInt(50) + 5; // 5..54
    if (v == correct || v % n == 0) continue;
    candidates.add(v);
  }
  final distractors = candidates.map((v) => '$v').toList();

  // Walk-through: count by n to see what a multiple is, then test a wrong
  // number and the right one for something left over.
  const worked = DiagramMark.worked;
  const asking = DiagramMark.asking;
  final counted = WorkLine('$n, ${n * 2}, ${n * 3}, …', mark: worked);
  // A number below n would make a confusing "left over" to work out.
  final miss = candidates.where((v) => v > n).firstOrNull;
  final leftOver = miss == null ? 0 : miss % n;
  final missLine = miss == null
      ? null
      : WorkLine('$miss ÷ $n: $leftOver left over', mark: worked);
  final steps = [
    WalkthroughStep(
      prompt: 'Multiples of $n: count by $n. What comes after ${n * 2}?',
      answer: '${n * 3}',
      distractors: stepDistractors([
        n * 2 + 1,
        n * 4,
        n * 2 + 2,
      ], answer: n * 3),
      entry: StepEntry.choices,
      diagram: WorkBoardSpec(
        lines: [WorkLine('$n, ${n * 2}, ?', mark: asking)],
      ),
    ),
    if (miss != null)
      WalkthroughStep(
        prompt: 'Is $miss in the count? Take out ${n}s. What is left over?',
        answer: '$leftOver',
        distractors: stepDistractors([
          n - leftOver,
          miss ~/ n,
          0,
        ], answer: leftOver),
        entry: StepEntry.choices,
        diagram: WorkBoardSpec(
          lines: [
            counted,
            WorkLine('$miss ÷ $n: ? left over', mark: asking),
          ],
        ),
      ),
    WalkthroughStep(
      prompt: 'Now try $correct. Take out ${n}s. What is left over?',
      answer: '0',
      distractors: stepDistractors([1, n - 1, k], answer: 0),
      entry: StepEntry.choices,
      diagram: WorkBoardSpec(
        lines: [
          counted,
          ?missLine,
          WorkLine('$correct ÷ $n: ? left over', mark: asking),
        ],
      ),
    ),
    WalkthroughStep(
      prompt: 'So which number is a multiple of $n?',
      answer: '$correct',
      distractors: distractors,
      entry: StepEntry.choices,
      diagram: WorkBoardSpec(
        lines: [
          counted,
          ?missLine,
          WorkLine('$correct ÷ $n: 0 left over', mark: worked),
        ],
      ),
    ),
  ];

  return GeneratedQuestion(
    conceptId: 'multiples_of_n',
    prompt: 'Which of these is a multiple of $n?',
    correctAnswer: '$correct',
    distractors: distractors,
    steps: steps,
    explanation: [
      '$correct = $n × $k.',
      'So $correct is a multiple of $n.',
    ],
    // Multiples of $n are unbounded — a keypad answer can't be graded.
    multipleChoiceOnly: true,
  );
}

// ─────────────────────────────────────────────────────────────────────────
// prime_or_composite (Grade 4)
// ─────────────────────────────────────────────────────────────────────────

/// "Is 17 prime or composite?" → "prime" or "composite". MC of
/// {prime, composite}. Excludes 1 (neither) and the small primes ≤ 3
/// to keep the kid thinking.
GeneratedQuestion primeOrComposite(Random rand) {
  int n;
  bool isPrime;
  do {
    n = rand.nextInt(48) + 4; // 4..51
    isPrime = _isPrime(n);
  } while (n < 4); // dummy condition for clarity
  final correct = isPrime ? 'prime' : 'composite';
  final distractors = <String>[
    if (isPrime) 'composite' else 'prime',
    'neither',
    'both',
  ];

  return GeneratedQuestion(
    conceptId: 'prime_or_composite',
    prompt: 'Is $n prime or composite?',
    correctAnswer: correct,
    distractors: distractors,
    steps: _primeOrCompositeSteps(n, correct, distractors),
    explanation: [
      if (isPrime)
        '$n has no factors other than 1 and itself — it is prime.'
      else
        '$n has factors besides 1 and itself — it is composite.',
    ],
    answerFormat: AnswerFormat.string,
  );
}

/// Walk-through of `prime_or_composite`: look for a way to make [n] other
/// than 1 × n, then name what was found. A composite number is split by
/// its smallest factor; a prime is shown sitting between two neighbors in
/// each small times table that could have held it.
List<WalkthroughStep> _primeOrCompositeSteps(
  int n,
  String correct,
  List<String> distractors,
) {
  var p = 2;
  while (p * p <= n && n % p != 0) {
    p++;
  }
  WalkthroughStep name(List<WorkLine> lines) => WalkthroughStep(
    prompt:
        'Prime: only 1\u00A0×\u00A0itself. Composite: more ways. '
        'Which is\u00A0$n?',
    answer: correct,
    // The question's choices with "of them" added: four short words would
    // be set two to a row, where "composite" does not fit on a phone.
    distractors: [distractors.first, 'neither of them', 'both of them'],
    entry: StepEntry.choices,
    answerFormat: AnswerFormat.string,
    diagram: WorkBoardSpec(lines: lines),
  );
  if (n % p == 0 && p != n) {
    final q = n ~/ p;
    return [
      WalkthroughStep(
        prompt: 'Try sharing $n into $p equal groups. How many in each?',
        answer: '$q',
        distractors: stepDistractors([
          q + 1,
          q - 1,
          n - p, // took away instead of sharing
        ], answer: q),
        diagram: WorkBoardSpec(
          lines: [
            WorkLine('1 × $n = $n'),
            WorkLine('$p × ? = $n', mark: DiagramMark.asking),
          ],
        ),
      ),
      name([
        WorkLine('1 × $n = $n'),
        WorkLine('$p × $q = $n', mark: DiagramMark.worked),
      ]),
    ];
  }
  // The tables worth trying: a factor pair always has one number whose
  // square is no bigger than n.
  final tables = [
    for (final t in const [2, 3, 5, 7])
      if (t * t <= n) t,
  ];
  final tablesText = switch (tables.length) {
    1 => '${tables.single}',
    2 => '${tables[0]} or ${tables[1]}',
    _ =>
      '${tables.sublist(0, tables.length - 1).join(', ')} '
          'or ${tables.last}',
  };
  return [
    WalkthroughStep(
      prompt: 'Is $n in the times table of $tablesText?',
      answer: 'No',
      distractors: [
        if (tables.length == 1)
          'Yes'
        else
          for (final t in tables) 'Yes, the $t times table',
      ],
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.string,
      diagram: WorkBoardSpec(
        lines: [
          for (final t in tables)
            WorkLine(
              '$t × ${n ~/ t} = ${n - n % t},  '
              '$t × ${n ~/ t + 1} = ${n - n % t + t}',
            ),
        ],
      ),
    ),
    name([
      WorkLine('1 × $n = $n', mark: DiagramMark.worked),
    ]),
  ];
}

bool _isPrime(int n) {
  if (n < 2) return false;
  for (var i = 2; i * i <= n; i++) {
    if (n % i == 0) return false;
  }
  return true;
}

// ─────────────────────────────────────────────────────────────────────────
// exponents_whole_number (Grade 6)
// ─────────────────────────────────────────────────────────────────────────

/// [value] multiplied by itself, written out: `6 × 6 × 6`.
String _times(int value, int count) => List.filled(count, '$value').join(' × ');

/// Wrong readings of `base` to the `exp`, for a "what does it mean?" step.
List<String> _meaningSlips(int base, int exp) {
  final right = _times(base, exp);
  // 2² is the one power where `2 × 2` and `2 + 2` are also right.
  final twoSquared = base == 2 && exp == 2;
  // 2⁴ and 4² are both 16, so swapping the two numbers there is not wrong
  // enough to offer as a wrong choice.
  final swapIsEqual = (base == 2 && exp == 4) || (base == 4 && exp == 2);
  return <String>{
    if (!twoSquared) '$base × $exp',
    if (!twoSquared) List.filled(exp, '$base').join(' + '),
    if (base <= 4 && base != exp && !swapIsEqual) _times(exp, base),
    _times(base, exp + 1),
    _times(base, exp + 2),
  }.where((s) => s != right).take(3).toList();
}

/// "What is 2³?" → 8. Base ∈ [2, 9], exponent ∈ [2, 4] so the answer
/// stays kid-tractable.
GeneratedQuestion exponentsWholeNumber(Random rand) {
  final base = rand.nextInt(8) + 2; // 2..9
  // Cap exponent based on base so n^e doesn't blow up.
  final maxExp = switch (base) {
    2 => 6, // 2^6 = 64
    3 => 4, // 3^4 = 81
    >= 4 && <= 6 => 3, // 6^3 = 216
    _ => 2, // 9^2 = 81
  };
  final exp = rand.nextInt(maxExp - 1) + 2; // 2..maxExp
  var value = 1;
  for (var i = 0; i < exp; i++) {
    value *= base;
  }
  final correct = '$value';

  final candidates = <String>[
    // Misconception: multiplied base × exponent.
    '${base * exp}',
    // Misconception: added base + exponent.
    '${base + exp}',
    // Off by one factor of base.
    '${value * base}',
  ];

  // Walk-through: write the power out, then multiply one factor at a time.
  const worked = DiagramMark.worked;
  const asking = DiagramMark.asking;
  final problem = WorkLine('$base${sup(exp)}');
  final writtenOut = WorkLine('= ${_times(base, exp)}', mark: worked);
  final steps = <WalkthroughStep>[
    // Six factors already take five multiplications; there the board just
    // shows them written out.
    if (exp <= 5)
      WalkthroughStep(
        prompt:
            'The small $exp says how many ${base}s to multiply. '
            'What does $base${sup(exp)} mean?',
        answer: _times(base, exp),
        distractors: _meaningSlips(base, exp),
        answerFormat: AnswerFormat.string,
        entry: StepEntry.choices,
        diagram: WorkBoardSpec(
          lines: [
            problem,
            const WorkLine('= ?', mark: asking),
          ],
        ),
      ),
  ];
  var soFar = base;
  for (var used = 2; used <= exp; used++) {
    final next = soFar * base;
    final rest = List.filled(exp - used + 1, '$base');
    steps.add(
      WalkthroughStep(
        prompt: used > 2
            ? 'One more $base. What do you get now?'
            : exp == 2
            ? 'Multiply the two ${base}s. What do you get?'
            : exp > 5
            ? 'The small $exp says how many ${base}s to multiply. '
                  'What do the first two make?'
            : 'Multiply the first two ${base}s. What do you get?',
        answer: '$next',
        distractors: stepDistractors([
          soFar + base,
          next + base,
          next - base,
        ], answer: next),
        diagram: WorkBoardSpec(
          lines: [
            problem,
            writtenOut,
            // On the last multiplication this row would only say the asked
            // line twice.
            if (used > 2 && used < exp)
              WorkLine('= ${[soFar, ...rest].join(' × ')}', mark: worked),
            WorkLine('$soFar × $base = ?', mark: asking),
          ],
        ),
      ),
    );
    soFar = next;
  }

  return GeneratedQuestion(
    conceptId: 'exponents_whole_number',
    prompt: 'What is $base${sup(exp)}?',
    correctAnswer: correct,
    distractors: _wholeDistractors(value, candidates, rand),
    steps: steps,
    explanation: [
      '$base${sup(exp)} means $base used as a factor $exp times.',
      '${List.filled(exp, '$base').join(' × ')} = $value.',
    ],
  );
}

// ─────────────────────────────────────────────────────────────────────────
// order_of_operations_with_exp (Grade 6)
// ─────────────────────────────────────────────────────────────────────────

/// "$a + $b² = ?" — order of operations with one exponent term. Three
/// shapes: $a + $b², $a × $b², $a − $b².
GeneratedQuestion orderOfOperationsWithExp(Random rand) {
  final a = rand.nextInt(19) + 2; // 2..20
  final b = rand.nextInt(6) + 2; // 2..7 — keep squared values small
  final shape = rand.nextInt(3);
  final bSquared = b * b;
  late int answer;
  late String prompt;
  switch (shape) {
    case 0:
      answer = a + bSquared;
      prompt = '$a + $b² = ?';
    case 1:
      answer = a * bSquared;
      prompt = '$a × $b² = ?';
    case _:
      // Ensure non-negative result.
      if (a < bSquared) return orderOfOperationsWithExp(rand);
      answer = a - bSquared;
      prompt = '$a − $b² = ?';
  }
  final correct = '$answer';

  final candidates = <String>[
    // Misconception: didn't square; used b literally.
    if (shape == 0) '${a + b}' else if (shape == 1) '${a * b}' else '${a - b}',
    // Misconception: did the op first, then squared.
    switch (shape) {
      0 => '${(a + b) * (a + b)}',
      1 => '${(a * b) * (a * b)}',
      _ => a > b ? '${(a - b) * (a - b)}' : '${a + b}',
    },
    // Off by one in the exponent magnitude.
    '${answer + bSquared}',
  ];

  // Walk-through: pick what goes first, work out the square, then finish.
  const worked = DiagramMark.worked;
  const asking = DiagramMark.asking;
  final op = const ['+', '×', '−'][shape];
  final problem = WorkLine('$a $op $b²');
  final squared = WorkLine('$b² = $bSquared', mark: worked);
  final steps = [
    WalkthroughStep(
      prompt: 'Which part do you work out first?',
      answer: '$b²',
      distractors: ['$a $op $b'],
      answerFormat: AnswerFormat.string,
      entry: StepEntry.choices,
      diagram: WorkBoardSpec(
        lines: [WorkLine('$a $op $b²', mark: asking)],
      ),
    ),
    WalkthroughStep(
      prompt: 'Exponents come before ×, ÷, + and −. What is $b²?',
      answer: '$bSquared',
      distractors: stepDistractors([
        b * 2,
        b + 2,
        bSquared + b,
      ], answer: bSquared),
      diagram: WorkBoardSpec(
        lines: [
          problem,
          WorkLine('$b × $b = ?', mark: asking),
        ],
      ),
      practices: 'exponents_whole_number',
    ),
    WalkthroughStep(
      prompt: 'Put $bSquared where $b² was. What is the answer?',
      answer: correct,
      distractors: stepDistractors([
        if (shape == 0) a + b else if (shape == 1) a * b else a - b,
        answer + bSquared,
        answer + 1,
      ], answer: answer),
      diagram: WorkBoardSpec(
        lines: [
          problem,
          squared,
          WorkLine('$a $op $bSquared = ?', mark: asking),
        ],
      ),
    ),
  ];

  return GeneratedQuestion(
    conceptId: 'order_of_operations_with_exp',
    prompt: prompt,
    correctAnswer: correct,
    distractors: _wholeDistractors(answer, candidates, rand),
    steps: steps,
    explanation: [
      'Do the exponent before adding, subtracting, or multiplying.',
      '$b² = $bSquared.',
      switch (shape) {
        0 => 'Then $a + $bSquared = $correct.',
        1 => 'Then $a × $bSquared = $correct.',
        _ => 'Then $a − $bSquared = $correct.',
      },
    ],
  );
}

// ─────────────────────────────────────────────────────────────────────────
// sqrt_perfect_squares (Grade 8)
// ─────────────────────────────────────────────────────────────────────────

/// "√81 = ?" → 9. Root ∈ [2, 15] so the square is in [4, 225].
GeneratedQuestion sqrtPerfectSquares(Random rand) {
  final root = rand.nextInt(14) + 2; // 2..15
  final square = root * root;
  final correct = '$root';

  final candidates = <String>[
    // Misconception: gave the square instead of the root.
    '$square',
    // Misconception: half the square.
    '${square ~/ 2}',
    // Off by one.
    '${root + 1}',
  ];

  return GeneratedQuestion(
    conceptId: 'sqrt_perfect_squares',
    prompt: 'What is √$square?',
    correctAnswer: correct,
    distractors: _wholeDistractors(root, candidates, rand),
    steps: _rootSteps(root, cube: false),
    explanation: [
      '√$square = the number whose square is $square.',
      '$root × $root = $square, so √$square = $root.',
    ],
  );
}

// ─────────────────────────────────────────────────────────────────────────
// cbrt_perfect_cubes (Grade 8)
// ─────────────────────────────────────────────────────────────────────────

/// "∛27 = ?" → 3. Root ∈ [2, 8] so the cube ≤ 512.
GeneratedQuestion cbrtPerfectCubes(Random rand) {
  final root = rand.nextInt(7) + 2; // 2..8
  final cube = root * root * root;
  final correct = '$root';

  final candidates = <String>[
    // Misconception: gave the cube.
    '$cube',
    // Misconception: gave root × 3 (confused with root times exponent).
    '${root * 3}',
    // Off by one.
    '${root + 1}',
  ];

  return GeneratedQuestion(
    conceptId: 'cbrt_perfect_cubes',
    prompt: 'What is ∛$cube?',
    correctAnswer: correct,
    distractors: _wholeDistractors(root, candidates, rand),
    steps: _rootSteps(root, cube: true),
    explanation: [
      '∛$cube = the number whose cube is $cube.',
      '$root × $root × $root = $cube, so ∛$cube = $root.',
    ],
  );
}

/// Walk-through of a square or cube root: the root written as a product
/// with the same number in every blank. A square root past a landmark the
/// kid knows (5 × 5, 10 × 10) is first placed above it; a cube root always
/// starts by trying a number near it, since few kids know the cubes.
List<WalkthroughStep> _rootSteps(int root, {required bool cube}) {
  final times = cube ? 3 : 2;
  int power(int n) => cube ? n * n * n : n * n;
  String product(String n) => [for (var i = 0; i < times; i++) n].join(' × ');
  final target = power(root);
  final question = WorkLine('${cube ? '∛' : '√'}$target = ?');
  // The number to try first: below the root, or above it for some cubes so
  // that "bigger" is not always right. Null for the squares a kid knows
  // cold.
  final landmark = switch (root) {
    2 || 4 when cube => root + 1,
    <= 5 when cube => root - 1,
    > 10 => 10,
    > 5 && < 10 => 5,
    _ => null,
  };
  final landmarkLine = landmark == null
      ? null
      : WorkLine('${product('$landmark')} = ${power(landmark)}');
  final (side, otherSide) = landmark != null && landmark > root
      ? ('Smaller', 'Bigger')
      : ('Bigger', 'Smaller');
  final blanks = cube ? 'all three blanks' : 'both blanks';
  return [
    if (landmark != null)
      WalkthroughStep(
        prompt:
            'Look at ${product('$landmark')}. '
            'Is the missing number bigger or smaller?',
        answer: '$side than $landmark',
        distractors: ['$otherSide than $landmark', 'Exactly $landmark'],
        entry: StepEntry.choices,
        answerFormat: AnswerFormat.string,
        diagram: WorkBoardSpec(
          lines: [
            question,
            landmarkLine!,
            WorkLine('${product('?')} = $target', mark: DiagramMark.asking),
          ],
        ),
      ),
    WalkthroughStep(
      prompt: landmark == null
          ? 'The same number goes in $blanks. Which number?'
          : 'It is ${side.toLowerCase()} than $landmark. '
                'Which number goes in $blanks?',
      answer: '$root',
      distractors: stepDistractors([
        root + 1,
        root - 1,
        target ~/ times, // shared instead of finding the root
      ], answer: root),
      diagram: WorkBoardSpec(
        lines: [
          question,
          if (landmarkLine != null)
            WorkLine(landmarkLine.text, mark: DiagramMark.worked),
          WorkLine('${product('?')} = $target', mark: DiagramMark.asking),
        ],
      ),
    ),
  ];
}

// ─────────────────────────────────────────────────────────────────────────
// scientific_notation_read (Grade 8)
// ─────────────────────────────────────────────────────────────────────────

/// "What is 3.5 × 10⁴?" → 35000. Coefficient at tenths precision in
/// [1.1, 9.9]; exponent ∈ [2, 5] so the result fits comfortably.
GeneratedQuestion scientificNotationRead(Random rand) {
  // Coefficient as scaled int over /10. Pick 11..99 (= 1.1..9.9).
  final coeffTenths = rand.nextInt(89) + 11;
  // Exponent ∈ [2, 5].
  final exp = rand.nextInt(4) + 2;
  // Result = coeffTenths × 10^(exp - 1) since coefficient is /10.
  var value = coeffTenths;
  for (var i = 1; i < exp; i++) {
    value *= 10;
  }
  final correct = '$value';

  final coeffStr = '${coeffTenths ~/ 10}.${coeffTenths % 10}';
  final candidates = <String>[
    // Misconception: off by one power of 10.
    '${value * 10}',
    '${value ~/ 10}',
    // Misconception: just multiplied coefficient by exponent.
    '${coeffTenths * exp ~/ 10}',
  ];

  final shiftStep =
      '$coeffStr × 10${sup(exp)} means shift the decimal point '
      '$exp places right.';
  // Walk-through: how far the point moves, the first move, then the rest.
  const worked = DiagramMark.worked;
  const asking = DiagramMark.asking;
  final problem = WorkLine('$coeffStr × 10${sup(exp)}');
  final places = WorkLine('move $exp places right', mark: worked);
  final firstMove = WorkLine(
    '$coeffStr moved 1 place: $coeffTenths',
    mark: worked,
  );
  final steps = [
    WalkthroughStep(
      prompt: 'How many places right does ×\u00A010${sup(exp)} move the point?',
      answer: '$exp',
      distractors: stepDistractors([exp - 1, exp + 1, 10], answer: exp),
      entry: StepEntry.keypad,
      diagram: WorkBoardSpec(
        lines: [
          problem,
          const WorkLine('move ? places right', mark: asking),
        ],
      ),
    ),
    WalkthroughStep(
      prompt: 'Move the point in $coeffStr one place. What number is that?',
      answer: '$coeffTenths',
      distractors: stepDistractors([
        coeffTenths * 10,
        coeffTenths ~/ 10,
        coeffTenths + 10,
      ], answer: coeffTenths),
      diagram: WorkBoardSpec(
        lines: [
          problem,
          places,
          WorkLine('$coeffStr moved 1 place: ?', mark: asking),
        ],
      ),
    ),
    WalkthroughStep(
      prompt:
          '${exp - 1} more ${exp == 2 ? 'place' : 'places'} to go, '
          'one zero for each. What is the number?',
      answer: correct,
      distractors: stepDistractors([
        value * 10,
        value ~/ 10,
        coeffTenths * exp ~/ 10,
      ], answer: value),
      diagram: WorkBoardSpec(
        lines: [
          problem,
          places,
          firstMove,
          WorkLine('$coeffStr moved $exp places: ?', mark: asking),
        ],
      ),
    ),
  ];

  return GeneratedQuestion(
    conceptId: 'scientific_notation_read',
    prompt: 'What is $coeffStr × 10${sup(exp)} written as a whole number?',
    correctAnswer: correct,
    distractors: _wholeDistractors(value, candidates, rand),
    steps: steps,
    explanation: [
      shiftStep,
      '$coeffStr → $correct.',
    ],
  );
}

// ─────────────────────────────────────────────────────────────────────────
// scientific_notation_write (Grade 8)
// ─────────────────────────────────────────────────────────────────────────

/// "Write 35000 in scientific notation" → "3.5 × 10⁴". MC over four
/// plausibly-similar forms.
GeneratedQuestion scientificNotationWrite(Random rand) {
  final coeffTenths = rand.nextInt(89) + 11; // 1.1..9.9
  final exp = rand.nextInt(4) + 2; // 2..5
  var value = coeffTenths;
  for (var i = 1; i < exp; i++) {
    value *= 10;
  }
  final coeffStr = '${coeffTenths ~/ 10}.${coeffTenths % 10}';
  final correct = '$coeffStr × 10${sup(exp)}';
  // Wrong coefficient: shifted decimal by one place.
  final shiftedCoeff =
      '${coeffTenths * 10 ~/ 10}.${(coeffTenths * 10) % 10 ~/ 1} '
      '× 10${sup(exp)}';
  final distractors = <String>{
    // Off by one in the exponent.
    '$coeffStr × 10${sup(exp + 1)}',
    '$coeffStr × 10${sup(exp - 1)}',
    shiftedCoeff,
  }.where((s) => s != correct).take(3).toList();
  // Fallback distractor if dedup left us short (rare).
  while (distractors.length < 3) {
    final extra =
        '${(coeffTenths + 11) ~/ 10}.${(coeffTenths + 11) % 10} '
        '× 10${sup(exp)}';
    if (extra != correct && !distractors.contains(extra)) {
      distractors.add(extra);
    } else {
      break;
    }
  }

  // Walk-through: the number in front, the places the point moved, then the
  // two put together.
  const worked = DiagramMark.worked;
  const asking = DiagramMark.asking;
  final problem = WorkLine('$value');
  final front = WorkLine('in front: $coeffStr', mark: worked);
  final steps = [
    WalkthroughStep(
      prompt: 'The number in front is between 1 and 10. What is it?',
      answer: coeffStr,
      distractors: ['$coeffTenths', '0.$coeffTenths'],
      answerFormat: AnswerFormat.decimal,
      // The question is answered from choices, so its steps never get a
      // typing block to follow.
      entry: StepEntry.choices,
      diagram: WorkBoardSpec(
        lines: [
          problem,
          const WorkLine('in front: ?', mark: asking),
        ],
      ),
    ),
    WalkthroughStep(
      // "After the 7" would be two places in 770000.
      prompt: 'How many digits come after the first digit of $value?',
      answer: '$exp',
      distractors: stepDistractors([exp - 1, exp + 1], answer: exp),
      entry: StepEntry.keypad,
      diagram: WorkBoardSpec(
        lines: [
          problem,
          front,
          const WorkLine('places moved: ?', mark: asking),
        ],
      ),
    ),
    WalkthroughStep(
      prompt: 'Each place moved is one × 10. How do you write $value?',
      answer: correct,
      distractors: distractors.take(3).toList(),
      answerFormat: AnswerFormat.string,
      entry: StepEntry.choices,
      diagram: WorkBoardSpec(
        lines: [
          problem,
          front,
          WorkLine('places moved: $exp', mark: worked),
          WorkLine('$value = ?', mark: asking),
        ],
      ),
    ),
  ];

  return GeneratedQuestion(
    conceptId: 'scientific_notation_write',
    prompt: 'Write $value in scientific notation.',
    correctAnswer: correct,
    distractors: distractors.take(3).toList(),
    steps: steps,
    explanation: [
      'Move the decimal point until exactly one non-zero digit sits before it.',
      '$value → $coeffStr × 10${sup(exp)}.',
    ],
    answerFormat: AnswerFormat.string,
  );
}

// ─────────────────────────────────────────────────────────────────────────
// integer_exponent_props (Grade 8)
// ─────────────────────────────────────────────────────────────────────────

/// "Simplify: 2³ × 2⁴" → "2⁷". MC over four exponent-rule outcomes:
/// product (aᵐ·aⁿ = aᵐ⁺ⁿ), quotient (aᵐ÷aⁿ = aᵐ⁻ⁿ), or power
/// of a power ((aᵐ)ⁿ = aᵐⁿ).
GeneratedQuestion integerExponentProps(Random rand) {
  final base = rand.nextInt(8) + 2; // 2..9
  final m = rand.nextInt(5) + 2; // 2..6
  final n = rand.nextInt(4) + 2; // 2..5
  final shape = rand.nextInt(3);
  late int newExp;
  late String prompt;
  switch (shape) {
    case 0:
      newExp = m + n;
      prompt = 'Simplify: $base${sup(m)} × $base${sup(n)}';
    case 1:
      // Ensure m > n so the answer is positive.
      if (m <= n) return integerExponentProps(rand);
      newExp = m - n;
      prompt = 'Simplify: $base${sup(m)} ÷ $base${sup(n)}';
    default:
      newExp = m * n;
      prompt = 'Simplify: ($base${sup(m)})${sup(n)}';
  }
  final correct = '$base${sup(newExp)}';
  // Build candidate distractors per shape — the "did the wrong rule"
  // exponent for each case.
  final wrongExp = switch (shape) {
    // For mult: a^m × a^n should be a^(m+n); kid does a^(m·n).
    0 => m * n,
    // For div: a^m ÷ a^n should be a^(m−n); kid does a^(m÷n) (or m+n).
    1 => m + n,
    // For power-of-power: (a^m)^n should be a^(m·n); kid does a^(m+n).
    _ => m + n,
  };
  final candidates = <String>[
    '$base${sup(wrongExp)}',
    // Misconception: did the wrong op on the BASES (doubled the base).
    '${base * 2}${sup(newExp)}',
    // Misconception: an unrelated nearby exponent.
    '$base${sup(newExp + 1)}',
    '$base${sup(newExp > 1 ? newExp - 1 : newExp + 2)}',
  ];
  final distractors = <String>[];
  final seen = <String>{correct};
  for (final c in candidates) {
    if (distractors.length >= 3) break;
    if (seen.add(c)) distractors.add(c);
  }

  // Walk-through: say what a power means, count the factors, write the
  // count back as a power.
  const worked = DiagramMark.worked;
  const asking = DiagramMark.asking;
  final expression = prompt.substring('Simplify: '.length);
  final problem = WorkLine(expression);
  final power = '$base${sup(shape == 2 ? n : m)}';
  final meaning = shape == 2
      ? List.filled(n, '$base${sup(m)}').join(' × ')
      : _times(base, m);
  final factorLines = switch (shape) {
    0 => [
      WorkLine('$base${sup(m)} = ${_times(base, m)}', mark: worked),
      WorkLine('$base${sup(n)} = ${_times(base, n)}'),
    ],
    1 => [
      WorkLine('$base${sup(m)} = ${_times(base, m)}', mark: worked),
      WorkLine('$base${sup(n)} = ${_times(base, n)}'),
    ],
    _ => [
      WorkLine(meaning, mark: worked),
      WorkLine('each $base${sup(m)} = ${_times(base, m)}'),
    ],
  };
  final counted = switch (shape) {
    0 => '${base}s in all: $newExp',
    1 => '${base}s left: $newExp',
    _ => '${base}s in all: $newExp',
  };
  final steps = [
    WalkthroughStep(
      prompt: shape == 2
          ? 'What does ($base${sup(m)})${sup(n)} mean?'
          : 'First, what does $power mean?',
      answer: meaning,
      distractors: shape == 2
          ? <String>{
              '$base${sup(m)} × $n',
              '$base${sup(m)} × $base${sup(n)}',
              List.filled(n, '$base${sup(m)}').join(' + '),
            }.where((s) => s != meaning).toList()
          : _meaningSlips(base, m),
      answerFormat: AnswerFormat.string,
      entry: StepEntry.choices,
      diagram: WorkBoardSpec(
        lines: [
          problem,
          WorkLine(
            shape == 2 ? '= ?' : '$power = ?',
            mark: asking,
          ),
        ],
      ),
    ),
    WalkthroughStep(
      prompt: switch (shape) {
        1 =>
          'Each $base in $base${sup(n)} cancels one in $base${sup(m)}. '
              'How many ${base}s are left?',
        _ => 'How many ${base}s are multiplied together in all?',
      },
      answer: '$newExp',
      distractors: stepDistractors([
        wrongExp,
        if (shape == 1) m else m + n,
        newExp + 1,
      ], answer: newExp),
      entry: StepEntry.keypad,
      diagram: WorkBoardSpec(
        lines: [
          problem,
          ...factorLines,
          WorkLine(
            shape == 1 ? '${base}s left: ?' : '${base}s in all: ?',
            mark: asking,
          ),
        ],
      ),
    ),
    WalkthroughStep(
      prompt: 'Write that as one power. Which is it?',
      answer: correct,
      distractors: distractors,
      answerFormat: AnswerFormat.string,
      entry: StepEntry.choices,
      diagram: WorkBoardSpec(
        lines: [
          problem,
          ...factorLines,
          WorkLine(counted, mark: worked),
        ],
      ),
    ),
  ];

  return GeneratedQuestion(
    conceptId: 'integer_exponent_props',
    prompt: prompt,
    correctAnswer: correct,
    distractors: distractors,
    steps: steps,
    explanation: switch (shape) {
      0 => [
        'aᵐ × aⁿ = a${sup('m+n')}.',
        '$base${sup(m)} × $base${sup(n)} = $base${sup(m + n)}.',
      ],
      1 => [
        'aᵐ ÷ aⁿ = a${sup('m-n')}.',
        '$base${sup(m)} ÷ $base${sup(n)} = $base${sup(m - n)}.',
      ],
      _ => [
        '(aᵐ)ⁿ = a${sup('mn')}.',
        '($base${sup(m)})${sup(n)} = $base${sup(m * n)}.',
      ],
    },
    answerFormat: AnswerFormat.string,
  );
}

// ─────────────────────────────────────────────────────────────────────────
// gcf_two_numbers (Grade 6)
// ─────────────────────────────────────────────────────────────────────────

/// The factors of [n] as board rows (`20: 1, 2, 4, 5, 10, 20`), with
/// [hidden] shown as `?` on the row being asked about. A long list takes two
/// rows so it stays readable on a phone.
List<WorkLine> _factorRows(int n, {int? hidden}) {
  final factors = [
    for (var i = 1; i <= n; i++)
      if (n % i == 0) i,
  ];
  final half = factors.length > 7 ? (factors.length + 1) ~/ 2 : factors.length;
  WorkLine row(List<int> part, {required bool first}) {
    final text = part.map((f) => f == hidden ? '?' : '$f').join(', ');
    return WorkLine(
      first ? '$n: $text' : text,
      mark: part.contains(hidden) ? DiagramMark.asking : DiagramMark.worked,
    );
  }

  return [
    row(factors.sublist(0, half), first: true),
    if (half < factors.length) row(factors.sublist(half), first: false),
  ];
}

/// The step that reads the greatest common factor [g] of [a] and [b] off
/// their two factor lists.
WalkthroughStep _gcfFromListsStep(
  int a,
  int b,
  int g, {
  StepEntry entry = StepEntry.auto,
  String? practices,
}) {
  var smaller = 1;
  for (var d = 2; d < g; d++) {
    if (g % d == 0) smaller = d;
  }
  return WalkthroughStep(
    prompt: 'What is the biggest number in both lists?',
    answer: '$g',
    distractors: stepDistractors([smaller, min(a, b), 1], answer: g),
    diagram: WorkBoardSpec(
      lines: [..._factorRows(a), ..._factorRows(b)],
    ),
    entry: entry,
    practices: practices,
  );
}

/// "Find the GCF of 12 and 18" → 6. Picks two numbers with a clean
/// GCF in [2, 12].
GeneratedQuestion gcfTwoNumbers(Random rand) {
  // Pick GCF and two co-prime cofactors.
  final g = rand.nextInt(11) + 2; // 2..12
  int p;
  int q;
  do {
    p = rand.nextInt(8) + 2; // 2..9
    q = rand.nextInt(8) + 2;
  } while (p == q || _gcd(p, q) != 1);
  final a = g * p;
  final b = g * q;
  final correct = '$g';

  final candidates = <String>[
    // Misconception: gave the LCM instead.
    '${a * b ~/ g}',
    // Misconception: gave one of the inputs.
    '$a',
    '$b',
    // Misconception: gave the sum.
    '${a + b}',
  ];

  // Walk-through: finish each list of factors, then take the biggest number
  // in both.
  final steps = [
    WalkthroughStep(
      prompt: 'Factors come in pairs. What goes with $p to make $a?',
      answer: '$g',
      distractors: stepDistractors([p, a - p, g + 1], answer: g),
      diagram: WorkBoardSpec(
        lines: _factorRows(a, hidden: g),
      ),
    ),
    WalkthroughStep(
      prompt: 'Now $b. What goes with $g to make $b?',
      answer: '$q',
      distractors: stepDistractors([g, b - g, q + 1], answer: q),
      diagram: WorkBoardSpec(
        lines: [
          ..._factorRows(a),
          ..._factorRows(b, hidden: q),
        ],
      ),
    ),
    _gcfFromListsStep(a, b, g),
  ];

  return GeneratedQuestion(
    conceptId: 'gcf_two_numbers',
    // Spelled out, per Common Core 6.NS.B.4 — the standard says "greatest
    // common factor" and never abbreviates. The acronym is classroom
    // shorthand that varies by teacher and textbook.
    prompt: 'What is the greatest common factor of $a and $b?',
    correctAnswer: correct,
    distractors: _wholeDistractors(g, candidates, rand),
    steps: steps,
    explanation: [
      '$a = $g × $p; $b = $g × $q.',
      'Greatest common factor = $g.',
    ],
  );
}

// ─────────────────────────────────────────────────────────────────────────
// distributive_with_gcf (Grade 6)
// ─────────────────────────────────────────────────────────────────────────

/// "Factor out the GCF: 12 + 18" → "6(2 + 3)". Same `g × p / g × q`
/// parametrisation as `gcf_two_numbers` with coprime cofactors so the
/// inside of the parens has no further common factor — that's the
/// "GREATEST common factor" lesson.
GeneratedQuestion distributiveWithGcf(Random rand) {
  final g = rand.nextInt(11) + 2; // 2..12
  int p;
  int q;
  do {
    p = rand.nextInt(8) + 2; // 2..9
    q = rand.nextInt(8) + 2;
  } while (p == q || _gcd(p, q) != 1);
  final a = g * p;
  final b = g * q;
  final correct = '$g($p + $q)';

  // Smallest non-trivial sub-divisor of g (for the "used a non-greatest
  // common factor" misconception). Null if g is prime.
  int? subDivisor;
  for (var d = 2; d < g; d++) {
    if (g % d == 0) {
      subDivisor = d;
      break;
    }
  }

  final candidates = <String>[
    // Misconception: factored g out but forgot to divide either term.
    '$g($a + $b)',
    // Misconception: used a non-greatest common factor (if g is composite).
    if (subDivisor != null)
      '$subDivisor(${a ~/ subDivisor} + ${b ~/ subDivisor})',
    // Misconception: divided only the first operand.
    '$g($p + $b)',
    // Misconception: divided only the second operand.
    '$g($a + $q)',
  ];

  final distractors = <String>[];
  final seen = <String>{correct};
  for (final c in candidates) {
    if (distractors.length >= 3) break;
    if (seen.add(c)) distractors.add(c);
  }
  // Fallback: perturb the inner sum if dedup left us short (happens
  // when g is prime — no subDivisor candidate).
  for (var i = 1; distractors.length < 3 && i < 6; i++) {
    final cand = '$g($p + ${q + i})';
    if (seen.add(cand)) distractors.add(cand);
  }

  // Walk-through: the greatest common factor, each number as that factor
  // times something, then the two put together.
  const worked = DiagramMark.worked;
  const asking = DiagramMark.asking;
  final problem = WorkLine('$a + $b');
  final steps = [
    _gcfFromListsStep(
      a,
      b,
      g,
      entry: StepEntry.choices,
      practices: 'gcf_two_numbers',
    ),
    WalkthroughStep(
      prompt: '$g goes outside. $g times what makes $a?',
      answer: '$p',
      distractors: stepDistractors([a - g, g, p + 1], answer: p),
      entry: StepEntry.choices,
      diagram: WorkBoardSpec(
        lines: [
          problem,
          WorkLine('$a = $g × ?', mark: asking),
        ],
      ),
    ),
    WalkthroughStep(
      prompt: '$g times what makes $b?',
      answer: '$q',
      distractors: stepDistractors([b - g, g, q + 1], answer: q),
      entry: StepEntry.choices,
      diagram: WorkBoardSpec(
        lines: [
          problem,
          WorkLine('$a = $g × $p', mark: worked),
          WorkLine('$b = $g × ?', mark: asking),
        ],
      ),
    ),
    WalkthroughStep(
      prompt: 'Take the $g out of both. How do you write $a + $b?',
      answer: correct,
      distractors: distractors,
      answerFormat: AnswerFormat.string,
      entry: StepEntry.choices,
      diagram: WorkBoardSpec(
        lines: [
          problem,
          WorkLine('$a = $g × $p', mark: worked),
          WorkLine('$b = $g × $q', mark: worked),
          WorkLine('$a + $b = ?', mark: asking),
        ],
      ),
    ),
  ];

  return GeneratedQuestion(
    conceptId: 'distributive_with_gcf',
    // "Factor out the GCF" packed an acronym and a procedure name into four
    // words. Common Core 6.NS.B.4 states this one concretely — "express
    // 36 + 8 as 4 (9 + 2)" — so say what to produce, not what to perform.
    prompt: 'Rewrite $a + $b using the greatest common factor.',
    correctAnswer: correct,
    distractors: distractors,
    steps: steps,
    explanation: [
      'The greatest common factor of $a and $b is $g.',
      '$a = $g × $p; $b = $g × $q.',
      '$a + $b = $correct.',
    ],
    answerFormat: AnswerFormat.string,
  );
}

// ─────────────────────────────────────────────────────────────────────────
// lcm_two_numbers (Grade 6)
// ─────────────────────────────────────────────────────────────────────────

/// `Count by 4: 4, 8, 12` — the first [count] multiples of [n].
String _countBy(int n, int count) =>
    'by $n: ${[for (var i = 1; i <= count; i++) n * i].join(', ')}';

/// "Find the LCM of 4 and 6" → 12. Same `g × p / q` parametrisation
/// as `gcf_two_numbers`; the LCM is `a × b ÷ gcd(a, b)`.
GeneratedQuestion lcmTwoNumbers(Random rand) {
  final g = rand.nextInt(3) + 1; // 1..3 — keep LCMs reasonable
  int p;
  int q;
  do {
    p = rand.nextInt(5) + 2; // 2..6
    q = rand.nextInt(5) + 2;
  } while (p == q || _gcd(p, q) != 1);
  final a = g * p;
  final b = g * q;
  final lcm = a * b ~/ g;
  final correct = '$lcm';

  final candidates = <String>[
    // Misconception: gave the GCF instead.
    '$g',
    // Misconception: gave the product.
    '${a * b}',
    // Misconception: gave one input.
    '$a',
    '$b',
  ];

  // Walk-through: count by each number, then take the first number both
  // counts reach. Each list runs one past it, so its end gives nothing away.
  const worked = DiagramMark.worked;
  const asking = DiagramMark.asking;
  final listA = WorkLine(_countBy(a, lcm ~/ a + 1), mark: worked);
  final listB = WorkLine(_countBy(b, lcm ~/ b + 1), mark: worked);
  WalkthroughStep countStep(int n, List<WorkLine> above) => WalkthroughStep(
    prompt: 'Count by $n. What comes after ${n * 2}?',
    answer: '${n * 3}',
    distractors: stepDistractors([
      n * 4,
      n * 2 + 1,
      n * 2 + 2,
    ], answer: n * 3),
    diagram: WorkBoardSpec(
      lines: [
        ...above,
        WorkLine('by $n: $n, ${n * 2}, ?', mark: asking),
      ],
    ),
  );
  final steps = [
    countStep(a, const []),
    countStep(b, [listA]),
    WalkthroughStep(
      prompt: 'What is the smallest number in both counts?',
      answer: correct,
      distractors: stepDistractors([a * b, g, lcm * 2], answer: lcm),
      diagram: WorkBoardSpec(lines: [listA, listB]),
    ),
  ];

  return GeneratedQuestion(
    conceptId: 'lcm_two_numbers',
    // Spelled out — see the greatest-common-factor prompt above.
    prompt: 'What is the least common multiple of $a and $b?',
    correctAnswer: correct,
    distractors: _wholeDistractors(lcm, candidates, rand),
    steps: steps,
    explanation: [
      'Multiples of $a: $a, ${a * 2}, ${a * 3}, …',
      'Smallest one divisible by $b is $lcm.',
    ],
  );
}
