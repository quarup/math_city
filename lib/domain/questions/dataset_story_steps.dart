import 'dart:math';

import 'package:math_city/domain/questions/dataset_question.dart';
import 'package:math_city/domain/questions/decimal.dart';
import 'package:math_city/domain/questions/distractors.dart';
import 'package:math_city/domain/questions/fraction.dart';
import 'package:math_city/domain/questions/generated_question.dart';
import 'package:math_city/domain/questions/walkthrough.dart';

/// Walk-through steps for bundled questions that carry their own working:
/// word problems, whose worked lines become the steps, and the four
/// concepts served only by the bundled data (`closest_to_target`,
/// `kth_value_in_list`, `sort_rationals`, `function_evaluate_at_point`).
///
/// Null when the concept isn't one of these or the working can't be turned
/// into steps that lead to the answer.
List<WalkthroughStep>? datasetStorySteps(DatasetQuestion q) =>
    switch (q.conceptId) {
      'add_sub_2step_word_problems' ||
      'mult_compare_word' ||
      'mult_div_word_2step' ||
      'fraction_word_problems' => _storySteps(q),
      'sort_rationals' => _sortSteps(q),
      'kth_value_in_list' => _kthSteps(q),
      'closest_to_target' => _closestSteps(q),
      'function_evaluate_at_point' => _functionSteps(q),
      _ => null,
    };

WorkLine _done(String text) => WorkLine(text, mark: DiagramMark.worked);
WorkLine _ask(String text) => WorkLine(text, mark: DiagramMark.asking);

String _signed(int n) => n < 0 ? '−${-n}' : '$n';

/// [stepDistractors] with the true minus sign the questions use.
List<String> _intChoices(Iterable<int> slips, int answer) => [
  for (final s in stepDistractors(slips, answer: answer))
    s.replaceFirst('-', '−'),
];

// ---------------------------------------------------------------------------
// Comparing numbers: sort_rationals, kth_value_in_list, closest_to_target
// ---------------------------------------------------------------------------

/// A number as the question writes it, with its value.
class _Num {
  _Num(this.text, this.value);

  static _Num? parse(String raw) {
    final text = raw.trim();
    final decimal = Decimal.tryParse(text);
    if (decimal != null) {
      return _Num(
        text,
        Fraction(decimal.scaled, pow(10, decimal.scale).toInt()),
      );
    }
    final fraction = Fraction.tryParse(text);
    return fraction == null ? null : _Num(text, fraction);
  }

  static List<_Num>? parseAll(Iterable<String> raw) {
    final out = [for (final r in raw) ?parse(r)];
    return out.length == raw.length ? out : null;
  }

  final String text;
  final Fraction value;

  bool get isFraction => text.contains('/');
  int get sign => value.numerator.sign;

  /// The whole part of its size: 2 for −2.3.
  int get whole => value.numerator.abs() ~/ value.denominator;
}

int _compare(_Num a, _Num b) => (a.value - b.value).numerator;

double _toDouble(Fraction f) => f.numerator / f.denominator;

Fraction _size(Fraction f) => Fraction(f.numerator.abs(), f.denominator);

bool _less(Fraction a, Fraction b) => (a - b).numerator < 0;

/// [f] as a decimal: exact when it ends within three places, else rounded
/// to [places].
Decimal _decimalOf(Fraction f, int places) {
  for (var scale = 0; scale <= 3; scale++) {
    final top = f.numerator * pow(10, scale).toInt();
    if (top % f.denominator == 0) return Decimal(top ~/ f.denominator, scale);
  }
  final top = f.numerator.abs() * pow(10, places).toInt();
  final rounded = (2 * top + f.denominator) ~/ (2 * f.denominator);
  return Decimal(f.numerator < 0 ? -rounded : rounded, places);
}

Fraction _fractionOf(Decimal d) => Fraction(d.scaled, pow(10, d.scale).toInt());

String _show(Decimal d) => d.toString().replaceFirst('-', '−');

/// Whether telling [a] and [b] apart takes more than a look at the signs
/// and the whole parts.
bool _tight(_Num a, _Num b) =>
    a.sign == b.sign &&
    a.sign != 0 &&
    a.whole == b.whole &&
    !(a.value.denominator == 1 && b.value.denominator == 1);

/// Decimal places that keep [numbers] in their order once the fractions
/// among them are rounded; null if five are not enough.
int? _placesFor(List<_Num> numbers) {
  final sorted = [...numbers]..sort(_compare);
  Fraction shown(_Num n, int places) =>
      n.isFraction ? _fractionOf(_decimalOf(n.value, places)) : n.value;
  for (var places = 2; places <= 5; places++) {
    final values = [for (final n in sorted) shown(n, places)];
    var fine = true;
    for (final (i, v) in values.indexed) {
      if (i > 0 && !_less(values[i - 1], v)) fine = false;
      if (v.numerator.sign != sorted[i].sign) fine = false;
    }
    if (fine) return places;
  }
  return null;
}

/// What a fraction turned into a decimal leaves on the board.
String _asDecimal(_Num n, int places) {
  final decimal = _decimalOf(n.value, places);
  final exact = _fractionOf(decimal).equalsByValue(n.value);
  return '${n.text} ${exact ? '=' : '≈'} ${_show(decimal)}';
}

/// The converted fractions as green lines, two to a line.
List<WorkLine> _decimalLines(List<_Num> converted, int places) => [
  for (var i = 0; i < converted.length; i += 2)
    _done(
      converted.skip(i).take(2).map((n) => _asDecimal(n, places)).join(',   '),
    ),
];

/// One step per fraction of [fractions]: which decimal it is (close to).
List<WalkthroughStep> _decimalSteps(
  List<_Num> fractions,
  int places,
  String allNumbers,
) => [
  for (final (i, n) in fractions.indexed)
    _decimalStep(n, places, [
      WorkLine(allNumbers),
      ..._decimalLines(fractions.sublist(0, i), places),
    ]),
];

WalkthroughStep _decimalStep(_Num n, int places, List<WorkLine> lines) {
  final decimal = _decimalOf(n.value, places);
  final exact = _fractionOf(decimal).equalsByValue(n.value);
  final parts = n.text.replaceFirst('−', '').split('/');
  final sign = n.sign < 0 ? '−' : '';
  final size = _toDouble(_size(n.value));
  // The slips: the two numbers either side of a point, the division the
  // wrong way round, the point in the wrong place.
  final choices = <String>[];
  for (final slip in [
    Decimal.tryParse(parts.join('.')),
    _decimalOf(Fraction(int.parse(parts[1]), int.parse(parts[0])), 2),
    _decimalOf(_size(n.value) * Fraction(10, 1), places),
    _decimalOf(_size(n.value) * Fraction(1, 10), places + 1),
    _decimalOf(_size(n.value) * Fraction(2, 1), places),
    _decimalOf(_size(n.value) + Fraction(1, 1), places),
  ]) {
    if (slip == null || slip.scaled == 0 || choices.length == 3) continue;
    final ratio = _toDouble(_fractionOf(slip)) / size;
    final text = '$sign${_show(slip)}';
    if (ratio > 0.75 && ratio < 1.35) continue;
    if (!choices.contains(text)) choices.add(text);
  }
  return WalkthroughStep(
    prompt:
        '${n.text} means $sign${parts[0]} ÷ ${parts[1]}. '
        'Which decimal is it${exact ? '' : ' close to'}?',
    answer: _show(decimal),
    distractors: choices,
    entry: StepEntry.choices,
    answerFormat: AnswerFormat.decimal,
    diagram: WorkBoardSpec(
      lines: [...lines, _ask('${n.text} ${exact ? '=' : '≈'} ?')],
    ),
  );
}

String _list(Iterable<_Num> numbers) => numbers.map((n) => n.text).join(',  ');

/// "Which comes next?" among the numbers left. [sorted] is in the order
/// asked for, [at] how many are already placed.
WalkthroughStep _pickStep({
  required List<_Num> sorted,
  required List<_Num> asWritten,
  required int at,
  required bool ascending,
  required List<WorkLine> lines,
  String? prompt,
  List<String>? choices,
}) {
  final left = sorted.sublist(at);
  final target = left.first;
  final first = ascending ? 'Smallest first.' : 'Biggest first.';
  // Which of the numbers left it is, said so that the size of a negative
  // number doesn't mislead.
  final String which;
  if (ascending && target.sign < 0) {
    which = 'is farthest below 0?';
  } else if (!ascending && target.sign < 0) {
    which = 'is closest to 0?';
  } else {
    which = ascending ? 'is the smallest?' : 'is the biggest?';
  }
  final slips = <_Num>{
    if (left.length > 1) left[1],
    left.last,
    ...left.skip(1),
  }..remove(target);
  final placed = sorted.sublist(0, at);
  return WalkthroughStep(
    prompt:
        prompt ??
        (at == 0
            ? '$first Which number $which'
            : 'Now the next one. Which number left $which'),
    answer: target.text,
    distractors: choices ?? [for (final s in slips.take(3)) s.text],
    entry: StepEntry.choices,
    answerFormat: AnswerFormat.string,
    diagram: WorkBoardSpec(
      lines: [
        ...lines,
        if (placed.isNotEmpty) _done('${_list(placed)},  …'),
        _ask(
          '${at == 0 ? '' : 'Left:  '}'
          '${_list(asWritten.where(left.contains))}',
        ),
      ],
    ),
  );
}

WalkthroughStep _compareStep(
  _Num first,
  _Num second, {
  required bool ascending,
  required List<WorkLine> lines,
}) => WalkthroughStep(
  prompt:
      'Look at these two. Which is ${ascending ? 'smaller' : 'bigger'}, '
      '${second.text} or ${first.text}?',
  answer: first.text,
  distractors: [second.text],
  entry: StepEntry.choices,
  answerFormat: AnswerFormat.string,
  diagram: WorkBoardSpec(
    lines: [...lines, _ask('${second.text}   ?   ${first.text}')],
  ),
);

WorkLine _compared(_Num first, _Num second, {required bool ascending}) =>
    _done('${first.text} ${ascending ? '<' : '>'} ${second.text}');

/// Neighbors in [sorted] that need a close look, the hardest first:
/// fractions, then the smallest gap.
List<int> _tightPairs(List<_Num> sorted, int upTo) {
  int hardness(int i) =>
      sorted[i].isFraction || sorted[i + 1].isFraction ? 0 : 1;
  return [
    for (var i = 0; i < upTo; i++)
      if (_tight(sorted[i], sorted[i + 1])) i,
  ]..sort((a, b) {
    final byKind = hardness(a) - hardness(b);
    if (byKind != 0) return byKind;
    final gapA = _size(sorted[a].value - sorted[a + 1].value);
    final gapB = _size(sorted[b].value - sorted[b + 1].value);
    return (gapA - gapB).numerator;
  });
}

/// Whether the question's own four orders fit a small phone in very wide
/// letters, as the flow test sets them (about 11 to a line). The walk-through
/// ends on the question itself, whose plain list of choices does not scroll;
/// it has room for nine lines in all.
bool _ordersFitSmallPhone(DatasetQuestion q) {
  const lettersPerLine = 11;
  const maxLines = 9;
  var lines = 0;
  for (final order in [q.correctAnswer, ...q.distractors]) {
    var used = lettersPerLine;
    for (final word in order.split(' ')) {
      if (used + 1 + word.length > lettersPerLine) {
        lines++;
        used = word.length;
      } else {
        used += 1 + word.length;
      }
    }
  }
  return lines <= maxLines;
}

/// Turn the hardest fractions into decimals, settle the closest pair, place
/// the numbers from one end, then write the whole order.
List<WalkthroughStep>? _sortSteps(DatasetQuestion q) {
  final match = RegExp(
    r'^Sort (.+) in (ascending|descending) order\.$',
  ).firstMatch(q.prompt);
  if (match == null || !_ordersFitSmallPhone(q)) return null;
  final asWritten = _Num.parseAll(match[1]!.split(', '));
  if (asWritten == null || asWritten.length < 3) return null;
  final ascending = match[2] == 'ascending';
  final sorted = [...asWritten]
    ..sort((a, b) => ascending ? _compare(a, b) : _compare(b, a));
  if (sorted.map((n) => n.text).join(', ') != q.correctAnswer) return null;
  final places = _placesFor(asWritten);
  if (places == null) return null;

  final tight = _tightPairs(sorted, sorted.length - 1);
  final pair = tight.isEmpty ? null : tight.first;
  final converted = [
    if (pair != null)
      for (final n in [sorted[pair], sorted[pair + 1]])
        if (n.isFraction) n,
  ];
  int picksWith(int used) => min(min(sorted.length - 1, 3), 5 - used);
  var picks = picksWith(converted.length);
  // Placing the numbers one by one settles the pair if it gets that far.
  final compare = pair != null && pair >= picks;
  if (compare) picks = picksWith(converted.length + 1);

  final lines = [
    ..._decimalLines(converted, places),
    if (compare)
      _compared(sorted[pair], sorted[pair + 1], ascending: ascending),
  ];
  return [
    ..._decimalSteps(converted, places, _list(asWritten)),
    if (compare)
      _compareStep(
        sorted[pair],
        sorted[pair + 1],
        ascending: ascending,
        lines: [
          WorkLine(_list(asWritten)),
          ..._decimalLines(converted, places),
        ],
      ),
    for (var at = 0; at < picks; at++)
      _pickStep(
        sorted: sorted,
        asWritten: asWritten,
        at: at,
        ascending: ascending,
        lines: lines,
      ),
    // Whole orders take a row each, so a small phone has room for a one-line
    // prompt, two lines on the board and three choices.
    WalkthroughStep(
      prompt: 'All in order, ${ascending ? 'smallest' : 'biggest'} first?',
      answer: q.correctAnswer,
      distractors: q.distractors.take(2).toList(),
      entry: StepEntry.choices,
      answerFormat: AnswerFormat.commaList,
      diagram: WorkBoardSpec(
        lines: [
          if (compare) lines.last,
          _done('${_list(sorted.take(picks))},  …'),
        ],
      ),
    ),
  ];
}

/// The choices of a question that shows its numbers only as choices, in an
/// order that gives nothing away.
List<_Num>? _choiceNumbers(DatasetQuestion q) {
  final texts = [...q.distractors];
  final seed = q.id.codeUnits.fold(0, (sum, c) => sum + c);
  texts.insert(seed % (texts.length + 1), q.correctAnswer);
  return _Num.parseAll(texts);
}

const _ordinals = ['', 'second', 'third', 'fourth'];

/// Order the choices from the end asked about, up to the one asked for.
List<WalkthroughStep>? _kthSteps(DatasetQuestion q) {
  final match = RegExp(
    r'^Which is the (?:(second|third|fourth) )?(smallest|biggest) value\?$',
  ).firstMatch(q.prompt);
  final asWritten = _choiceNumbers(q);
  if (match == null || asWritten == null) return null;
  final k = match[1] == null ? 1 : _ordinals.indexOf(match[1]!) + 1;
  final word = match[2]!;
  final ascending = word == 'smallest';
  final sorted = [...asWritten]
    ..sort((a, b) => ascending ? _compare(a, b) : _compare(b, a));
  final places = _placesFor(asWritten);
  if (places == null || k > sorted.length) return null;
  if (sorted[k - 1].text != q.correctAnswer) return null;

  final converted = <_Num>[];
  for (final i in _tightPairs(sorted, min(k, sorted.length - 1))) {
    for (final n in [sorted[i], sorted[i + 1]]) {
      if (n.isFraction &&
          !converted.contains(n) &&
          converted.length < min(6 - k, 3)) {
        converted.add(n);
      }
    }
  }
  final lines = [
    ..._decimalLines(converted, places),
    if (k == 1) _compared(sorted[0], sorted[1], ascending: ascending),
  ];
  return [
    ..._decimalSteps(converted, places, _list(asWritten)),
    if (k == 1)
      _compareStep(
        sorted[0],
        sorted[1],
        ascending: ascending,
        lines: [
          WorkLine(_list(asWritten)),
          ..._decimalLines(converted, places),
        ],
      ),
    for (var at = 0; at < k - 1; at++)
      _pickStep(
        sorted: sorted,
        asWritten: asWritten,
        at: at,
        ascending: ascending,
        lines: lines,
      ),
    _pickStep(
      sorted: sorted,
      asWritten: asWritten,
      at: k - 1,
      ascending: ascending,
      lines: lines,
      prompt: k == 1
          ? 'So which is the $word of them all?'
          : 'The next one is the ${_ordinals[k - 1]} $word. Which is it?',
      choices: q.distractors,
    ),
  ];
}

/// Find the target's neighbors on each side, then compare how far away they
/// are.
List<WalkthroughStep>? _closestSteps(DatasetQuestion q) {
  final match = RegExp(
    r'^Which is the closest to (.+)\?$',
  ).firstMatch(q.prompt);
  final target = match == null ? null : _Num.parse(match[1]!);
  final numbers = _choiceNumbers(q);
  if (target == null || numbers == null) return null;
  Fraction gap(_Num n) => _size(n.value - target.value);
  final answer = numbers.firstWhere((n) => n.text == q.correctAnswer);
  if (numbers.any((n) => n != answer && !_less(gap(answer), gap(n)))) {
    return null;
  }
  final all = WorkLine(_list(numbers));

  WalkthroughStep last(String prompt, List<WorkLine> lines) => WalkthroughStep(
    prompt: prompt,
    answer: answer.text,
    distractors: q.distractors,
    entry: StepEntry.choices,
    answerFormat: AnswerFormat.string,
    diagram: WorkBoardSpec(
      lines: [...lines, _ask('closest to ${target.text}:  ?')],
    ),
  );

  if (gap(answer).numerator == 0) {
    return [
      WalkthroughStep(
        prompt:
            'One of these numbers is ${target.text} itself. '
            'How far is it from ${target.text}?',
        answer: '0',
        distractors: stepDistractors([1, 2], answer: 0),
        diagram: WorkBoardSpec(
          lines: [all, _ask('from ${target.text} to ${target.text}:  ?')],
        ),
      ),
      last('Nothing can be closer than that. Which number is it?', [
        all,
        _done('${target.text} is 0 away'),
      ]),
    ];
  }

  final sorted = [...numbers]..sort(_compare);
  final below = [
    for (final n in sorted)
      if (_compare(n, target) < 0) n,
  ];
  final above = [
    for (final n in sorted)
      if (_compare(n, target) > 0) n,
  ];

  if (below.isEmpty || above.isEmpty) {
    // All on one side: the closest is the one at that end.
    final bigger = below.isEmpty;
    final nearest = bigger ? sorted[0] : sorted.last;
    final next = bigger ? sorted[1] : sorted[sorted.length - 2];
    final places = _placesFor([...numbers, target]);
    if (places == null) return null;
    final converted = [
      if (target.isFraction) target,
      if (_tight(nearest, next))
        for (final n in [nearest, next])
          if (n.isFraction) n,
    ];
    final side = bigger ? 'bigger' : 'smaller';
    final lines = _decimalLines(converted, places);
    return [
      ..._decimalSteps(converted, places, _list(numbers)),
      WalkthroughStep(
        prompt: 'Are these numbers bigger or smaller than ${target.text}?',
        answer: 'All $side',
        distractors: ['All ${bigger ? 'smaller' : 'bigger'}', 'Some of each'],
        entry: StepEntry.choices,
        answerFormat: AnswerFormat.string,
        diagram: WorkBoardSpec(lines: [...lines, _ask(all.text)]),
      ),
      WalkthroughStep(
        prompt:
            'They are all $side, so find the '
            '${bigger ? 'smallest' : 'biggest'}. '
            'Which is ${bigger ? 'smaller' : 'bigger'}, '
            '${next.text} or ${nearest.text}?',
        answer: nearest.text,
        distractors: [next.text],
        entry: StepEntry.choices,
        answerFormat: AnswerFormat.string,
        diagram: WorkBoardSpec(
          lines: [
            all,
            ...lines,
            _done('all $side than ${target.text}'),
            _ask('${next.text}   ?   ${nearest.text}'),
          ],
        ),
      ),
      last('So which number is closest to ${target.text}?', [
        all,
        ...lines,
        _compared(nearest, next, ascending: bigger),
      ]),
    ];
  }

  final low = below.last;
  final high = above.first;
  final places = _placesFor([low, target, high]);
  if (places == null) return null;
  // No need to work out both distances when one is ten times the other.
  final ratio = _toDouble(gap(low)) / _toDouble(gap(high));
  final plain = ratio >= 10 || ratio <= 0.1;
  final converted = [
    if (target.isFraction) target,
    if (!plain)
      for (final n in [low, high])
        if (n.isFraction) n,
  ];
  // Room for six steps: the neighbors are given when three fractions need
  // turning into decimals.
  final findNeighbors = converted.length < 3;
  final lines = _decimalLines(converted, places);
  final between = '${low.text} < ${target.text} < ${high.text}';

  Fraction shown(_Num n) =>
      n.isFraction ? _fractionOf(_decimalOf(n.value, places)) : n.value;
  Decimal distance(_Num n) => _decimalOf(_size(shown(n) - shown(target)), 9);
  final near = answer == low ? low : high;
  final far = answer == low ? high : low;
  if (!plain &&
      !_less(_fractionOf(distance(near)), _fractionOf(distance(far)))) {
    return null;
  }

  WalkthroughStep distanceStep(_Num n, List<WorkLine> before) {
    final a = _size(shown(n));
    final b = _size(shown(target));
    final bigger = _less(a, b) ? b : a;
    final smaller = _less(a, b) ? a : b;
    final across = n.sign * target.sign < 0;
    final result = distance(n);
    final choices = <String>[];
    final tenth = Fraction(1, pow(10, max(result.scale, 0)).toInt());
    for (final f in [
      if (across) bigger - smaller else bigger + smaller,
      _fractionOf(result) + tenth,
      bigger,
      _fractionOf(result) * Fraction(10, 1),
      _fractionOf(result) + Fraction(1, 1),
    ]) {
      final text = _show(_decimalOf(f, 9));
      if (f.numerator > 0 &&
          choices.length < 3 &&
          !f.equalsByValue(_fractionOf(result)) &&
          !choices.contains(text)) {
        choices.add(text);
      }
    }
    String size(Fraction f) => _show(_decimalOf(f, 9));
    return WalkthroughStep(
      prompt: across
          ? 'From ${target.text} go to 0, then on to ${n.text}. '
                'How far is that?'
          : 'How far is it from ${target.text} to ${n.text}?',
      answer: _show(result),
      distractors: choices,
      answerFormat: AnswerFormat.decimal,
      diagram: WorkBoardSpec(
        lines: [
          ...before,
          _ask(
            '${size(across ? b : bigger)} ${across ? '+' : '−'} '
            '${size(across ? a : smaller)} = ?',
          ),
        ],
      ),
    );
  }

  final lowAway = _done('${low.text} is ${_show(distance(low))} away');
  final highAway = _done('${high.text} is ${_show(distance(high))} away');
  final found = findNeighbors ? _done(between) : WorkLine(between);
  String pairText(_Num a, _Num b) => '${a.text} and ${b.text}';
  return [
    ..._decimalSteps(converted, places, _list(numbers)),
    if (findNeighbors)
      WalkthroughStep(
        prompt: 'Which two numbers is ${target.text} between?',
        answer: pairText(low, high),
        distractors: [
          for (var i = 0; i + 1 < sorted.length; i++)
            if (sorted[i] != low) pairText(sorted[i], sorted[i + 1]),
        ],
        entry: StepEntry.choices,
        answerFormat: AnswerFormat.string,
        diagram: WorkBoardSpec(
          lines: [all, ...lines, _ask('?  <  ${target.text}  <  ?')],
        ),
      ),
    if (!plain) ...[
      distanceStep(low, [...lines, found]),
      distanceStep(high, [...lines, found, lowAway]),
    ],
    last(
      plain
          ? 'Which of its two neighbors is ${target.text} closer to?'
          : 'So which number is closest to ${target.text}?',
      plain ? [all, ...lines, found] : [found, lowAway, highAway],
    ),
  ];
}

// ---------------------------------------------------------------------------
// function_evaluate_at_point
// ---------------------------------------------------------------------------

/// What goes in for the letter, each part of the rule in turn, then the
/// parts together.
List<WalkthroughStep>? _functionSteps(DatasetQuestion q) {
  final match = RegExp(
    r'^Let (\w)\((\w)\) = (.+)\. Calculate \1\((−?\d+)\)\.$',
  ).firstMatch(q.prompt);
  if (match == null) return null;
  final v = match[2]!;
  final rule = match[3]!;
  final terms = RegExp(
    '^(?:(−?\\d*)$v²)?(?:(?:^| )(−|− |\\+ )?(\\d*)$v(?!²))?'
    r'(?:(?:^| )(− |\+ )(\d+))?$',
  ).firstMatch(rule);
  if (terms == null) return null;
  int coefficient(String digits) => digits.isEmpty ? 1 : int.parse(digits);
  final a = terms[1] == null
      ? 0
      : (terms[1]!.startsWith('−') ? -1 : 1) *
            coefficient(terms[1]!.replaceFirst('−', ''));
  final b = terms[3] == null
      ? 0
      : ((terms[2] ?? '').startsWith('−') ? -1 : 1) * coefficient(terms[3]!);
  final c = terms[5] == null
      ? 0
      : (terms[4]!.startsWith('−') ? -1 : 1) * int.parse(terms[5]!);
  final x = int.parse(match[4]!.replaceFirst('−', '-'));
  final total = a * x * x + b * x + c;
  if (_signed(total) != q.correctAnswer) return null;

  final call = '${match[1]}(${_signed(x)})';
  final given = [
    WorkLine('${match[1]}($v) = $rule'),
    _done('$v = ${_signed(x)}'),
  ];
  final xIn = x < 0 ? '(${_signed(x)})' : '$x';
  String times(int k) => k == 1 ? v : (k == -1 ? '−$v' : '${_signed(k)}$v');

  final steps = [
    WalkthroughStep(
      prompt: 'Look at $call. What number goes in for $v?',
      answer: _signed(x),
      distractors: _intChoices([
        -x,
        if (b.abs() > 1) b,
        if (c != 0) c,
        if (a.abs() > 1) a,
      ], x),
      diagram: WorkBoardSpec(lines: [given.first, _ask('$call:   $v = ?')]),
    ),
  ];
  final worked = <WorkLine>[];
  void step(String prompt, String sum, int result, List<int> slips) {
    steps.add(
      WalkthroughStep(
        prompt: prompt,
        answer: _signed(result),
        distractors: _intChoices(slips, result),
        diagram: WorkBoardSpec(
          lines: [...given, ...worked, _ask('$sum = ?')],
        ),
      ),
    );
    worked.add(_done('$sum = ${_signed(result)}'));
  }

  final square = x * x;
  if (a != 0) {
    if (x != 0 || a == 1) {
      step(
        x < 0
            ? '$v² is $v times $v, two negatives. What is it?'
            : '$v² is $v times $v. What is it?',
        '$xIn²',
        square,
        [if (x < 0) -square, 2 * x, if (x > 0) square + x],
      );
    }
    if (a == -1) {
      step(
        'The minus is not part of the square. What is −$v²?',
        '−1 × ${x == 0 ? '0²' : '$square'}',
        -square,
        [square, -2 * x],
      );
    } else if (a != 1) {
      step(
        'What is ${times(a)}²? That is ${_signed(a)} times $v².',
        '${_signed(a)} × ${x == 0 ? '0²' : '$square'}',
        a * square,
        [-a * square, a * x, a + square],
      );
    }
  }
  if (b != 0 && b != 1) {
    step(
      b == -1
          ? '−$v is the opposite of $v. What is it?'
          : 'What is ${times(b)}? That is ${_signed(b)} times $v.',
      '${_signed(b)} × $xIn',
      b * x,
      [-b * x, b + x],
    );
  }

  // Put the parts together, left to right. Parts that are 0 drop out, but
  // one stays so there is something to add to.
  final all = [
    if (a != 0) a * square,
    if (b != 0) b * x,
    if (c != 0) c,
  ];
  final nonZero = [
    for (final part in all)
      if (part != 0) part,
  ];
  final parts = nonZero.length >= 2 || all.length == 1
      ? nonZero
      : [0, ...nonZero];
  // The square and its multiple have done their job.
  if (worked.length > 2 || (a != 0 && a.abs() != 1 && x != 0)) {
    worked.removeAt(0);
  }
  if (parts.length >= 2) {
    var sum = parts.first;
    for (var i = 1; i < parts.length; i++) {
      final isLast = i == parts.length - 1;
      final next = sum + parts[i];
      final String prompt;
      if (!isLast) {
        prompt = 'Put the first two parts together.';
      } else if (parts.first == 0) {
        final zero = all.length == 2 ? 'first part is' : 'other parts are';
        prompt = 'The $zero 0. What is $call?';
      } else {
        final which = i > 1 ? 'last part with them' : 'parts together';
        prompt = 'Put the $which. What is $call?';
      }
      step(
        prompt,
        '${_signed(sum)} ${parts[i] < 0 ? '−' : '+'} ${parts[i].abs()}',
        next,
        [-next, sum - parts[i]],
      );
      if (!isLast) worked.removeRange(0, worked.length - 1);
      sum = next;
    }
  }
  if (steps.length > kMaxWalkthroughSteps) return null;
  return steps;
}

// ---------------------------------------------------------------------------
// Word problems
// ---------------------------------------------------------------------------

/// Items whose working is right but whose story or wording would make an
/// odd or misleading step.
const _skippedStories = <String>{
  'gsm8k_as_0ab9e4a70a',
  'gsm8k_as_43b5482af3',
  'gsm8k_as_b6c303be9e',
  'gsm8k_as_d20522a1b5',
  'gsm8k_as_e60419f0ed',
  'gsm8k_as_f7aad10ccb',
  'gsm8k_mc_03450b09da',
  'gsm8k_mc_04ea7d65bf',
  'gsm8k_mc_21698f8098',
  'gsm8k_mc_2bdd32d09f',
  'gsm8k_mc_656eaeff9f',
  'gsm8k_mc_6af1785641',
  'gsm8k_mc_6c50fcbf8c',
  'gsm8k_mc_7035c66328',
  'gsm8k_mc_8681d59fee',
  'gsm8k_mc_be4bc2da4a',
  'gsm8k_mc_fc17d92598',
  'gsm8k_md_00b7425b5f',
  'gsm8k_md_32c7d920ca',
  'gsm8k_md_3ecef1bf15',
  'gsm8k_md_582d1eec44',
  'gsm8k_md_5bd8ee9afd',
  'gsm8k_md_5dcf893b78',
  'gsm8k_md_85e5fcaf15',
  'gsm8k_fr_0393dd27df',
  'gsm8k_fr_c681411ecc',
};

/// One number of a worked sum: whole, or a fraction below 1 ("2/5 × 40").
class _Operand {
  const _Operand(this.top, [this.bottom = 1]);

  final int top;
  final int bottom;

  bool get isWhole => bottom == 1;
  String get text => isWhole ? '$top' : '$top/$bottom';
}

/// One worked line: its sum, the result, and what the result is.
class _WorkedLine {
  const _WorkedLine(this.operands, this.operators, this.result, this.goal);

  final List<_Operand> operands;

  /// `+ − × ÷`, one between each two operands.
  final List<String> operators;
  final int result;

  /// The question this line answers, in words; null if its sentence doesn't
  /// turn into one.
  final String? goal;
}

/// One sum with two numbers.
class _Sum {
  const _Sum(this.x, this.operator, this.y, this.result);

  final int x;
  final String operator;
  final int y;
  final int result;

  String get left => '$x $operator $y';
}

int? _work(int x, String operator, int y) => switch (operator) {
  '+' => x + y,
  '−' => x - y,
  '×' => x * y,
  _ => y != 0 && x % y == 0 ? x ~/ y : null,
};

const _amount = r'\d+(?:\.\d+)?';
const _unit = r"(?:\s*[A-Za-z€£’'&]+(?:/[A-Za-z]+)?){0,4}";
final _sumPattern = RegExp(
  '[\$€£]?$_amount$_unit(?:\\s*[-+*/]\\s*[\$€£]?$_amount$_unit)+'
  '\\s*=\\s*([\$€£]?)($_amount)(?![\\d/%])',
);
final _sumToken = RegExp('[-+*/](?![A-Za-z])|$_amount');

/// The explanation's typing made even, character for character where it
/// matters: operators as `+ - * /`, no commas inside numbers.
String _evenText(String s) => s
    .replaceAllMapped(RegExp(r'(\d),(?=\d{3}(?!\d))'), (m) => m[1]!)
    .replaceAll(RegExp('[–−]'), '-')
    .replaceAll('×', '*')
    .replaceAll('÷', '/')
    .replaceAllMapped(RegExp(r'\((\d+/\d+)\)'), (m) => m[1]!)
    .replaceAll(RegExp(r'(?<=[\s\d])[xX](?=[\s\d])'), '*')
    .replaceAll('’', "'")
    .replaceAll(RegExp(r'\s+'), ' ');

/// Null when [line] holds a sum that can't be used; an empty list when it
/// holds none.
List<_WorkedLine>? _readLine(String line, String story) {
  final text = _evenText(line);
  final out = <_WorkedLine>[];
  for (final sentence in text.split(
    RegExp(r'(?<=[.!?])(?<!Mr\.|Mrs\.|Ms\.|Dr\.)\s+(?=[A-Z])'),
  )) {
    final equals = '='.allMatches(sentence).length;
    if (equals == 0) continue;
    if (equals > 1) return null;
    final m = _sumPattern.firstMatch(sentence);
    if (m == null || m[2]!.contains('.')) return null;
    final left = m[0]!.substring(0, m[0]!.indexOf('='));
    // Units such as "tickets/ride" are not a division.
    final bare = left.replaceAll(RegExp('/[A-Za-z]+'), '');
    final tokens = [for (final t in _sumToken.allMatches(bare)) t[0]!];
    final operands = <_Operand>[];
    final operators = <String>[];
    for (var i = 0; i < tokens.length; i += 2) {
      final n = int.tryParse(tokens[i]);
      if (n == null) return null;
      // "2/5*40" and "40*2/5" mean two fifths of 40.
      if (i + 2 < tokens.length && tokens[i + 1] == '/') {
        final bottom = int.tryParse(tokens[i + 2]);
        final beforeTimes = i + 3 < tokens.length && tokens[i + 3] == '*';
        final afterTimes = i > 0 && tokens[i - 1] == '*';
        if (bottom != null && n < bottom && (beforeTimes || afterTimes)) {
          operands.add(_Operand(n, bottom));
          i += 2;
          if (i + 1 < tokens.length) operators.add(tokens[i + 1]);
          continue;
        }
      }
      operands.add(_Operand(n));
      if (i + 1 < tokens.length) operators.add(tokens[i + 1]);
    }
    if (operands.length < 2 || operators.length != operands.length - 1) {
      return null;
    }
    final money =
        m[1]!.isNotEmpty ||
        RegExp(r'^\s*[€£]').hasMatch(sentence.substring(m.end));
    out.add(
      _WorkedLine(
        operands,
        [
          for (final o in operators)
            const {'+': '+', '-': '−', '*': '×', '/': '÷'}[o]!,
        ],
        int.parse(m[2]!),
        _goalOf(
          sentence.substring(0, m.start),
          int.parse(m[2]!),
          sentence.substring(m.end),
          story,
          money: money ? (sentence.contains('€') ? 'euros' : 'dollars') : null,
        ),
      ),
    );
  }
  return out;
}

const _numberWords = {
  'one': 1,
  'two': 2,
  'three': 3,
  'four': 4,
  'five': 5,
  'six': 6,
  'seven': 7,
  'eight': 8,
  'nine': 9,
  'ten': 10,
  'eleven': 11,
  'twelve': 12,
  'thirteen': 13,
  'fourteen': 14,
  'fifteen': 15,
  'sixteen': 16,
  'twenty': 20,
  'thirty': 30,
  'forty': 40,
  'fifty': 50,
  'hundred': 100,
};

/// Words of a story that stand for a number without naming it, with the
/// line that says so on the board.
const _hiddenNumbers = <(String, int, String)>[
  ('twice', 2, 'twice = 2 times'),
  ('double', 2, 'double = 2 times'),
  ('doubled', 2, 'doubled = 2 times'),
  ('half', 2, 'half = ÷ 2'),
  ('thrice', 3, 'thrice = 3 times'),
  ('triple', 3, 'triple = 3 times'),
  ('tripled', 3, 'tripled = 3 times'),
  ('a third', 3, 'a third = ÷ 3'),
  ('one-third', 3, 'one-third = ÷ 3'),
  ('a quarter', 4, 'a quarter = ÷ 4'),
  ('a fourth', 4, 'a fourth = ÷ 4'),
  ('a fifth', 5, 'a fifth = ÷ 5'),
  ('one-fifth', 5, 'one-fifth = ÷ 5'),
  ('dozen', 12, '1 dozen = 12'),
  ('week', 7, '1 week = 7 days'),
  ('weeks', 7, '1 week = 7 days'),
  ('weekly', 7, '1 week = 7 days'),
  ('day', 24, '1 day = 24 hours'),
  ('hour', 60, '1 hour = 60 minutes'),
  ('hours', 60, '1 hour = 60 minutes'),
  ('minute', 60, '1 minute = 60 seconds'),
  ('minutes', 60, '1 minute = 60 seconds'),
  ('year', 12, '1 year = 12 months'),
  ('years', 12, '1 year = 12 months'),
  ('year', 52, '1 year = 52 weeks'),
  ('feet', 12, '1 foot = 12 inches'),
  ('foot', 12, '1 foot = 12 inches'),
];

bool _hasWord(String text, String word) => RegExp(
  '(?<![A-Za-z-])${RegExp.escape(word)}(?![A-Za-z])',
  caseSensitive: false,
).hasMatch(text);

/// The numbers a story gives.
class _StoryNumbers {
  _StoryNumbers(String story) : _story = _evenText(story) {
    for (final m in RegExp(
      r'(?<![\d./])\d+(?![\d/]|\.\d)',
    ).allMatches(_story)) {
      whole.add(int.parse(m[0]!));
    }
    for (final MapEntry(key: word, value: n) in _numberWords.entries) {
      if (_hasWord(_story, word)) whole.add(n);
    }
  }

  final String _story;
  final whole = <int>{};

  bool hasFraction(_Operand f) =>
      RegExp('(?<![\\d/])${f.top}/${f.bottom}(?!\\d)').hasMatch(_story) ||
      (f.top == 1 &&
          switch (f.bottom) {
            2 => _hasWord(_story, 'half'),
            3 => RegExp('(?:one|a)[- ]third').hasMatch(_story),
            4 => RegExp('(?:one|a)[- ](?:quarter|fourth)').hasMatch(_story),
            5 => RegExp('(?:one|a)[- ]fifth').hasMatch(_story),
            10 => RegExp('(?:one|a)[- ]tenth').hasMatch(_story),
            _ => false,
          });

  /// How [n], multiplied or divided by, hides in a word of the story.
  String? hint(int n, String operator) {
    for (final (word, value, line) in _hiddenNumbers) {
      if (value != n || !_hasWord(_story, word)) continue;
      if (line.startsWith('1 ')) {
        if (operator == '×' || operator == '÷') return line;
      } else if (line.contains(operator) ||
          (operator == '×' && line.contains('times'))) {
        return line;
      }
    }
    // "Twice as many as Ben" read from the other end.
    for (final (word, value, line) in _hiddenNumbers) {
      if (value == n &&
          !line.startsWith('1 ') &&
          (operator == '×' || operator == '÷') &&
          _hasWord(_story, word)) {
        return '$operator $n undoes "$word"';
      }
    }
    return null;
  }
}

/// The story with each worked line as one or two steps: what to do with the
/// two numbers, then doing it.
List<WalkthroughStep>? _storySteps(DatasetQuestion q) {
  if (_skippedStories.contains(q.id)) return null;
  final answer = int.tryParse(q.correctAnswer);
  if (answer == null) return null;
  final given = _StoryNumbers(q.prompt);

  final read = <_WorkedLine>[];
  for (final line in q.explanation) {
    final worked = _readLine(line, q.prompt);
    if (worked == null) return null;
    read.addAll(worked);
  }
  // A line that only names a number ("a dozen is 1 × 12 = 12") is no step.
  final known = {...given.whole};
  final lines = <_WorkedLine>[];
  for (final line in read) {
    if (!_isRight(line)) return null;
    final trivial =
        line.operands.length == 2 &&
        line.operands.any((o) => o.isWhole && o.top == 1) &&
        (line.operators.single == '×' || line.operators.single == '÷');
    if (trivial) return null;
    lines.add(line);
  }
  if (lines.isEmpty || lines.last.result != answer) return null;
  // Every line has to be used by a later one.
  for (final (i, line) in lines.indexed) {
    if (i == lines.length - 1) break;
    final used = lines
        .skip(i + 1)
        .any((l) => l.operands.any((o) => o.isWhole && o.top == line.result));
    if (!used) return null;
  }

  final question = _storyQuestion(q.prompt);
  final parts = <_Part>[];
  for (final (i, line) in lines.indexed) {
    final isLast = i == lines.length - 1;
    final goal = isLast ? (question ?? line.goal) : line.goal;
    if (goal == null || _pointsNowhere(goal, q.prompt, isLast: isLast)) {
      return null;
    }
    // Two lines asking the same thing would have two answers.
    final core = goal.replaceFirst(RegExp(r'[.?]$'), '');
    if (parts.any((p) => p.goal == goal) ||
        (!isLast &&
            core.startsWith('How many') &&
            question != null &&
            question.startsWith(core))) {
      return null;
    }
    final hints = <String>[];
    for (final (j, o) in line.operands.indexed) {
      if (!o.isWhole) {
        if (!given.hasFraction(o)) return null;
        continue;
      }
      final operator = line.operators[j == 0 ? 0 : j - 1];
      final hint = given.hint(o.top, operator);
      if (known.contains(o.top)) {
        // The story does name this number, but for something else: "half as
        // many" beside a 2, or the 2 of "twice" in 2 × 2.
        final other =
            j == 1 &&
            hint != null &&
            (hint.contains('= ÷') ||
                (hint.contains('times') && o.top == line.operands[0].top));
        if (!other) continue;
      }
      if (hint == null) return null;
      if (!hints.contains(hint)) hints.add(hint);
    }
    // The goal may only speak of numbers the kid has, never of the result.
    for (final m in RegExp(r'\d+').allMatches(goal)) {
      final n = int.parse(m[0]!);
      if (!isLast && (!known.contains(n) || n == line.result)) return null;
    }
    final made = _partsOf(line, goal, hints);
    if (made == null) return null;
    parts.addAll(made);
    known.add(line.result);
  }
  if (parts.length > kMaxWalkthroughSteps) return null;

  // Room for choosing what to do: the later sums first, they are the ones
  // that need the story read again.
  var room = (parts.length <= 3 ? 6 : 5) - parts.length;
  final chosen = <_Part>{};
  for (final part in parts.reversed) {
    if (room > 0 &&
        part.choosable &&
        _choosePrompt(part).length <= _maxChoosePrompt) {
      chosen.add(part);
      room--;
    }
  }

  final steps = <WalkthroughStep>[];
  final done = <WorkLine>[];
  for (final part in parts) {
    final sum = part.sum;
    List<WorkLine> board(WorkLine? asking) {
      final now = [
        for (final note in part.notes) WorkLine(note),
        ?asking,
      ];
      final keep = max(0, 4 - now.length);
      return [...done.skip(max(0, done.length - keep)), ...now];
    }

    final highlights = _numberHighlights(q.prompt, [sum.x, sum.y]);
    if (chosen.contains(part)) {
      steps.add(
        WalkthroughStep(
          prompt: _choosePrompt(part),
          answer: sum.left,
          distractors: _otherSums(sum),
          entry: StepEntry.choices,
          answerFormat: AnswerFormat.string,
          diagram: WorkBoardSpec(
            story: q.prompt,
            storyHighlights: highlights,
            lines: board(null),
          ),
        ),
      );
    }
    steps.add(
      WalkthroughStep(
        prompt: _fitting([part.prompt, part.shortPrompt]),
        answer: '${sum.result}',
        distractors: stepDistractors([
          for (final o in ['+', '−', '×', '÷'])
            if (o != sum.operator)
              if (_work(sum.x, o, sum.y) case final int n
                  when n > 0 && n < 10 * sum.result + 50)
                n,
          sum.result + 10,
          if (sum.result > 10) sum.result - 10,
        ], answer: sum.result),
        // Beside the keypad a small phone has no room to read the story.
        entry: StepEntry.choices,
        diagram: WorkBoardSpec(
          story: q.prompt,
          storyHighlights: chosen.contains(part) ? const [] : highlights,
          lines: board(_ask('${sum.left} = ?')),
        ),
        practices: _practiced(sum),
      ),
    );
    done.add(_done('${sum.left} = ${sum.result}'));
  }
  if (steps.any((s) => s.prompt.length > kMaxStepPromptLength)) return null;
  if (!steps.every(_readsOnSmallPhone)) return null;
  return steps;
}

String _choosePrompt(_Part part) =>
    '${part.goal} What do you do with ${part.sum.x} and ${part.sum.y}?';

/// Longer, and the card runs into the choices on a small phone.
const _maxChoosePrompt = 95;

/// Whether the story stays readable on a small phone (360 × 616) above this
/// step's prompt and choices. The board is scaled down to the height left, so
/// this estimates that height and the board's own at its smallest text size,
/// and allows about a third off.
bool _readsOnSmallPhone(WalkthroughStep step) {
  final board = step.diagram! as WorkBoardSpec;
  final room = 349 - 28 * (step.prompt.length / 24).ceil();
  final natural =
      24 + 21 * (board.story!.length / 36).ceil() + 44 * board.lines.length;
  return room / natural >= 0.65;
}

/// Words a story starts with a capital that name nobody.
const _capitalized = {
  'How', 'What', 'If', 'Then', 'So', 'So far', 'Since', 'When', 'While', //
  'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday',
  'Sunday', 'January', 'February', 'March', 'April', 'May', 'June', 'July',
  'August', 'September', 'October', 'November', 'December', 'Later',
  'Finally', 'Half', 'Some', 'Yesterday', 'Today', 'Now', 'Calculate',
  'Assuming', 'Only', 'Unfortunately', 'However', 'To', 'As', 'Once', 'But',
  'And', 'Twice', 'Currently', 'Next', 'Another', 'Because', 'Until',
};

/// Whether [goal] asks about somebody it doesn't name ("How old is she?"),
/// with more than one person in the story.
bool _pointsNowhere(String goal, String story, {required bool isLast}) {
  if (isLast) return false;
  if (RegExp(
    '^What (?:is|was) (?:his|her|their|its) (?:total |current )?'
    r'(?:number|age|total)\b',
  ).hasMatch(goal)) {
    return true;
  }
  if (!RegExp(
    r'\b(?:do|does|did|is|was|can|will|would|has|have|had|take|takes) '
    r'(?:he|she|him|her)\b',
  ).hasMatch(goal)) {
    return false;
  }
  final names = <String>{
    for (final m in RegExp('[A-Z][a-z]+(?: [A-Z][a-z]+)*').allMatches(story))
      if (!_capitalized.contains(m[0]) &&
          !_commonStarts.contains(m[0]!.toLowerCase()))
        m[0]!.split(' ').first,
  };
  return names.length > 1;
}

String _fitting(List<String> prompts) => prompts.firstWhere(
  (p) => p.length <= kMaxStepPromptLength,
  orElse: () => prompts.last,
);

String? _practiced(_Sum s) => switch (s.operator) {
  '+' when s.result <= 20 => 'add_within_20',
  '+' when s.result <= 100 => 'add_within_100',
  '−' when s.x <= 20 => 'sub_within_20',
  '−' when s.x <= 100 => 'sub_within_100',
  '×' when s.x <= 10 && s.y <= 10 => 'mult_facts_within_100',
  _ => null,
};

/// Evaluates a worked line, × and ÷ before + and −.
bool _isRight(_WorkedLine line) {
  var total = Fraction(0, 1);
  var part = Fraction(line.operands.first.top, line.operands.first.bottom);
  var sign = 1;
  for (final (i, operator) in line.operators.indexed) {
    final o = line.operands[i + 1];
    final value = Fraction(o.top, o.bottom);
    if (operator == '×') {
      part = part * value;
    } else if (operator == '÷') {
      if (o.top == 0) return false;
      part = part / value;
    } else {
      total = total + part * Fraction(sign, 1);
      sign = operator == '+' ? 1 : -1;
      part = value;
    }
  }
  total = total + part * Fraction(sign, 1);
  return total.equalsByValue(Fraction(line.result, 1));
}

/// A sum with two numbers on its way to a goal.
class _Part {
  const _Part({
    required this.sum,
    required this.goal,
    required this.prompt,
    required this.shortPrompt,
    required this.choosable,
    this.notes = const [],
  });

  final _Sum sum;
  final String goal;
  final String prompt;
  final String shortPrompt;

  /// Whether what to do with the two numbers can be asked first.
  final bool choosable;

  /// Plain lines above the sum: the whole sum it is part of, or what a word
  /// of the story means.
  final List<String> notes;
}

/// The sums with two numbers that make up [line].
List<_Part>? _partsOf(_WorkedLine line, String goal, List<String> hints) {
  final operands = [...line.operands];
  final operators = [...line.operators];

  // "2/5 of 40": one fifth first, then two of them.
  final at = operands.indexWhere((o) => !o.isWhole);
  if (at >= 0) {
    if (operands.length != 2 || operators.single != '×') return null;
    final f = operands[at];
    final n = operands[1 - at];
    if (!n.isWhole || n.top % f.bottom != 0) return null;
    final one = _Sum(n.top, '÷', f.bottom, n.top ~/ f.bottom);
    final note = '${f.text} of ${n.top}';
    if (f.top == 1) {
      return [
        _Part(
          sum: one,
          goal: goal,
          prompt: goal,
          shortPrompt: goal,
          choosable: false,
          notes: [note],
        ),
      ];
    }
    final start =
        'First split ${n.top} into ${f.bottom} equal parts. '
        'How big is one part?';
    return [
      _Part(
        sum: one,
        goal: goal,
        prompt: start,
        shortPrompt: start,
        choosable: false,
        notes: [note],
      ),
      _Part(
        sum: _Sum(f.top, '×', one.result, line.result),
        goal: goal,
        prompt: 'Now take ${f.top} of those parts. $goal',
        shortPrompt: 'Now take ${f.top} of those parts. How many is that?',
        choosable: false,
        notes: [note],
      ),
    ];
  }

  final whole = [
    for (final (i, o) in operands.indexed) ...[
      if (i > 0) operators[i - 1],
      o.text,
    ],
  ].join(' ');
  final values = [for (final o in operands) o.top];
  if (values.length == 2) {
    final result = _work(values[0], operators[0], values[1]);
    if (result == null || result < 0) return null;
    return [
      _Part(
        sum: _Sum(values[0], operators[0], values[1], result),
        goal: goal,
        prompt: goal,
        shortPrompt: goal,
        choosable: true,
        notes: hints,
      ),
    ];
  }
  final out = <_Part>[];
  while (values.length > 1) {
    var i = operators.indexWhere((o) => o == '×' || o == '÷');
    if (i < 0) i = 0;
    final sum = _Sum(
      values[i],
      operators[i],
      values[i + 1],
      _work(values[i], operators[i], values[i + 1]) ?? -1,
    );
    if (sum.result < 0) return null;
    final first = out.isEmpty;
    final last = values.length == 2;
    final begin = 'Start with ${sum.x} and ${sum.y}.';
    // Going on from the running total, or a second pair of its own.
    final goesOn = !first && i == 0 && sum.x == out.last.sum.result;
    final next = goesOn
        ? switch (sum.operator) {
            '+' => 'Now add the ${sum.y}.',
            '−' => 'Now take away the ${sum.y}.',
            '×' => 'Now multiply by ${sum.y}.',
            _ => 'Now divide by ${sum.y}.',
          }
        : 'Now ${sum.x} and ${sum.y}.';
    out.add(
      _Part(
        sum: sum,
        goal: goal,
        prompt: first ? '$goal $begin' : (last ? '$next $goal' : next),
        shortPrompt: first ? begin : next,
        choosable: false,
        notes: [
          if (first) ...hints,
          if (!last) whole,
        ],
      ),
    );
    values
      ..[i] = sum.result
      ..removeAt(i + 1);
    operators.removeAt(i);
  }
  return out;
}

/// Two other things to do with the numbers of [s], none worth the same.
List<String> _otherSums(_Sum s) {
  final big = max(s.x, s.y);
  final small = min(s.x, s.y);
  final order = switch (s.operator) {
    '+' => ['−', '×'],
    '−' => ['+', '×'],
    '×' => ['+', '−', '÷'],
    _ => ['×', '−', '+'],
  };
  final out = <String>[];
  for (final o in order) {
    final ordered = o == '−' || o == '÷';
    final x = ordered ? big : s.x;
    final y = ordered ? small : s.y;
    if (_work(x, o, y) == s.result || out.length == 2) continue;
    out.add('$x $o $y');
  }
  return out;
}

/// The places of [numbers] in the story, each with the word after it, where
/// there is no doubt which one is meant.
List<String> _numberHighlights(String story, List<int> numbers) {
  final out = <String>[];
  for (final n in numbers.toSet()) {
    // "3 minutes less than three times": which 3?
    final alsoInWords =
        _numberWords.entries.any(
          (w) => w.value == n && _hasWord(story, w.key),
        ) ||
        _hiddenNumbers.any((h) => h.$2 == n && _hasWord(story, h.$1)) ||
        RegExp('/$n(?!\\d)').hasMatch(story);
    if (alsoInWords) continue;
    final matches = [
      for (final m in RegExp(
        r"(?<![\d.,/A-Za-z$€£])[$€£]?(\d[\d,]*)(?![\d/]|\.\d)(?: [A-Za-z']+)?",
      ).allMatches(story))
        if (m[1]!.replaceAll(',', '') == '$n') m[0]!,
    ];
    if (matches.length == 1) {
      final words = matches.single.replaceFirst(RegExp(r',$'), '').split(' ');
      out.add(
        words.length > 1 && !_nounEnd.contains(words[1]) && words[1] != 'of'
            ? words.join(' ')
            : words.first,
      );
    }
  }
  return out;
}

/// The question a story ends with, as a sentence of its own.
String? _storyQuestion(String story) {
  final sentences = story.trim().split(RegExp(r'(?<=[.!?])\s+'));
  final last = sentences.last.replaceAll(RegExp(r'\s+'), ' ');
  if (sentences.length < 2 && last.length < 20) return null;
  for (final m in RegExp(
    r'(?:^|, )(?:then |so )?((?:how|what|calculate|find|in how|at what)\b.+)$',
    caseSensitive: false,
  ).allMatches(last)) {
    return _sentence(m[1]!);
  }
  return null;
}

String _sentence(String clause) {
  final body = clause.trim().replaceFirst(RegExp(r'\s*[.?]+$'), '');
  final order = RegExp('^(?:calculate|find)', caseSensitive: false);
  return '${body[0].toUpperCase()}${body.substring(1)}'
      '${order.hasMatch(body) ? '.' : '?'}';
}

// What a worked line finds, as a question: "So Joe has 4 + 3 = 7 new
// shirts." asks "How many new shirts does Joe have?"

/// The plain form of the verbs the explanations use. A value with a `*` is
/// for a form that speaks of the past.
const _verbs = {
  'shelved': 'shelve*',
  'answers': 'answer',
  'handed': 'hand*',
  'contained': 'contain*',
  'dropped': 'drop*',
  'find': 'find',
  'taught': 'teach*',
  'logs': 'log',
  'distributes': 'distribute',
  'releases': 'release',
  'posted': 'post*',
  'delivers': 'deliver',
  'purchased': 'purchase*',
  'broke': 'break*',
  'throws': 'throw',
  'distributed': 'distribute*',
  'has': 'have', 'have': 'have', 'had': 'have*', //
  'sold': 'sell*', 'sells': 'sell', 'sell': 'sell',
  'gave': 'give*', 'gives': 'give', 'give': 'give',
  'bought': 'buy*', 'buys': 'buy', 'buy': 'buy',
  'ate': 'eat*', 'eats': 'eat', 'eat': 'eat',
  'made': 'make*', 'makes': 'make', 'make': 'make',
  'got': 'get*', 'gets': 'get', 'get': 'get',
  'spent': 'spend*', 'spends': 'spend', 'spend': 'spend',
  'needs': 'need', 'need': 'need', 'needed': 'need*',
  'caught': 'catch*', 'collected': 'collect*', 'collects': 'collect',
  'answered': 'answer*', 'baked': 'bake*', 'bakes': 'bake',
  'received': 'receive*', 'receives': 'receive', 'used': 'use*',
  'uses': 'use', 'use': 'use', 'ran': 'run*', 'runs': 'run', 'run': 'run',
  'read': 'read*', 'reads': 'read', 'took': 'take*', 'takes': 'take',
  'picked': 'pick*', 'picks': 'pick', 'planted': 'plant*',
  'scored': 'score*', 'scores': 'score', 'earned': 'earn*',
  'earns': 'earn', 'found': 'find*', 'finds': 'find', 'lost': 'lose*',
  'walked': 'walk*', 'walks': 'walk', 'drove': 'drive*',
  'drives': 'drive', 'paid': 'pay*', 'pays': 'pay', 'saved': 'save*',
  'saves': 'save', 'brought': 'bring*', 'brings': 'bring',
  'wrote': 'write*', 'writes': 'write', 'does': 'do', 'did': 'do*',
  'watched': 'watch*', 'watches': 'watch', 'drank': 'drink*',
  'drinks': 'drink', 'owns': 'own', 'owned': 'own*', 'slept': 'sleep*',
  'sleeps': 'sleep', 'counted': 'count*', 'counts': 'count',
  'played': 'play*', 'plays': 'play', 'used up': 'use up*',
  'sent': 'send*', 'sends': 'send', 'shared': 'share*',
  'visited': 'visit*', 'weighs': 'weigh', 'weigh': 'weigh',
  'weighed': 'weigh*', 'grew': 'grow*', 'grows': 'grow',
  'produces': 'produce', 'produced': 'produce*', 'costs': 'cost',
  'contains': 'contain', 'holds': 'hold', 'gained': 'gain*',
  'won': 'win*', 'threw': 'throw*', 'donated': 'donate*',
  'prepared': 'prepare*', 'delivered': 'deliver*', 'served': 'serve*',
  'traveled': 'travel*', 'travels': 'travel', 'left': 'leave*',
  'put': 'put*', 'puts': 'put', 'washed': 'wash*', 'washes': 'wash',
  'built': 'build*', 'cut': 'cut*', 'practices': 'practice',
  'swam': 'swim*', 'swims': 'swim', 'worked': 'work*', 'works': 'work',
  'added': 'add*', 'adds': 'add', 'removed': 'remove*', 'keeps': 'keep',
  'kept': 'keep*', 'completed': 'complete*', 'finished': 'finish*',
  'drew': 'draw*', 'draws': 'draw', 'painted': 'paint*',
  'solved': 'solve*', 'solves': 'solve', 'sees': 'see', 'saw': 'see*',
  'lays': 'lay', 'laid': 'lay*', 'lives': 'live', 'lived': 'live*',
  'feeds': 'feed', 'fed': 'feed*', 'carried': 'carry*',
  'carries': 'carry', 'jumped': 'jump*', 'jumps': 'jump',
  'harvested': 'harvest*', 'harvests': 'harvest', 'ordered': 'order*',
  'returned': 'return*', 'climbed': 'climb*', 'hiked': 'hike*',
  'biked': 'bike*', 'cleaned': 'clean*', 'cleans': 'clean',
  'opened': 'open*', 'packed': 'pack*', 'packs': 'pack',
  'tested': 'test*', 'consumed': 'consume*', 'consumes': 'consume',
  'owes': 'owe', 'charges': 'charge', 'charged': 'charge*',
};

/// Words that end what is counted: "12 cookies | left in the jar".
const _nounEnd = {
  'in', 'on', 'at', 'left', 'remaining', 'that', 'who', 'which', 'for', //
  'from', 'with', 'without', 'after', 'altogether', 'total', 'by', 'during',
  'to', 'each', 'every', 'now', 'combined', 'together', 'per', 'over', 'the',
  'this', 'when', 'because', 'if', 'while', 'than', 'a', 'an', 'his', 'her',
  'their', 'available', 'available,', 'last', 'yesterday', 'today', 'so',
  'tomorrow', 'next', 'and', 'inside', 'as', 'more', 'before', 'between',
  'solving', 'washing', 'spent', 'up', 'currently', 'under', 'around',
  'into', 'out', 'already', 'on.', 'still', 'down', 'away', 'not',
};

const _plurals = {
  'people', 'children', 'men', 'women', 'fish', 'sheep', 'feet', 'kg', //
  'cm', 'dice', 'mice', 'teeth', 'deer', 'geese', 'ml', 'mg',
};

bool _isPlural(String word) {
  final w = word.toLowerCase();
  return _plurals.contains(w) ||
      w == "m&m's" ||
      (w.endsWith('s') && !w.endsWith('ss') && w != 'plus' && w != 'less');
}

/// Verbs that follow a count, beside [_verbs].
const _doing = {
  'are', 'were', 'went', 'remain', 'remained', 'bloomed', 'joined', 'came', //
};

const _commonStarts = {
  'the', 'he', 'she', 'they', 'it', 'each', 'his', 'her', 'their', 'there', //
  'all', 'both', 'in', 'on', 'after', 'at', 'for', 'by', 'when', 'every',
  'a', 'an', 'with', 'before', 'one', 'two', 'three', 'four', 'five', 'six',
  'during', 'from', 'of', 'out', 'without', 'if', 'these', 'this', 'we',
  'find', 'calculate', 'together', 'altogether', 'last', 'first', 'next',
  'originally', 'currently', 'initially',
};

/// The question [before] … [result] … [after] answers, or null when the
/// sentence doesn't turn into a good one.
String? _goalOf(
  String before,
  int result,
  String after,
  String story, {
  String? money,
}) {
  var lead = '';
  var main = before.trim();
  // "He has 16 days left because 31 − 15 = 16": the clause is before the
  // reason, number and all.
  var rest = after.replaceFirst(RegExp('^/[A-Za-z]+'), '').trim();
  final reason = RegExp(
    '^(.*?) (?:\\\$)?$result ([^,]*?),? (?:because|since|as)\$',
  ).firstMatch(main);
  if (reason != null) {
    main = reason[1]!;
    rest = reason[2]!;
  }
  rest = rest.split(RegExp('[,.;:(=]')).first.trim();

  final connector = RegExp(
    '^(?:so|thus|therefore|hence|and|then|next|finally|now|first|second|'
    'also|but|this means that|this means|that means that|that means|'
    'which means that|which means|meaning that|meaning|we know that|'
    'we know|we see that|as a result|consequently|so that|next,|'
    'you know that|you know|additionally|similarly|likewise|secondly|'
    r'lastly|afterwards|afterward|overall|firstly)\b,? +',
    caseSensitive: false,
  );
  String stripped(String s) {
    var t = s.trim();
    while (connector.hasMatch('$t ')) {
      t = '$t '.replaceFirst(connector, '').trim();
      if (t.isEmpty) break;
    }
    return t;
  }

  main = stripped(main);
  final finds = RegExp(
    '^(find|calculate|determine|figure out|find out) ([^,:]+?)(?: by [^:]+)?'
    r'(?:,[^:]*)?:$',
    caseSensitive: false,
  ).firstMatch(main);
  if (finds != null) {
    final what = finds[2]!;
    return _checked('Find $what.', story);
  }
  main = main.replaceFirst(RegExp(r'\s*:$'), '');

  final findsLast = RegExp(
    r'^.* to (?:find|calculate) (?:out )?((?:how|the|his|her|their)\b[^,:]+)$',
  ).firstMatch(main);
  if (findsLast != null && findsLast[1]!.split(' ').length > 3) {
    return _checked('Find ${findsLast[1]}.', story);
  }
  // "On Tuesday he made": the day is a beginning of its own.
  main = main.replaceFirstMapped(
    RegExp(
      r'^((?:[Oo]n|[Ii]n) (?:[A-Z][a-z]+|\d{4}|the \w+ (?:day|week|month|year)))'
      r' (?=(?:he|she|they|there|the|[A-Z][a-z]+)\b)',
    ),
    (m) => '${m[1]}, ',
  );

  if (main.endsWith(',')) main = '$main ';
  final comma = main.lastIndexOf(', ');
  if (comma > 0) {
    lead = main.substring(0, comma).split(', ').last;
    main = stripped(main.substring(comma + 2));
    if (!RegExp(
      '^(?:after|when|in|on|for|with|by|at|during|before|from|out of|'
      'excluding|including|'
      r'without|together|altogether|last)\b',
      caseSensitive: false,
    ).hasMatch(lead)) {
      lead = '';
    }
  }
  final turn = RegExp(
    '^.* (?:so|meaning|which means|which means that|means that|means|thus|'
    r'shows that|shows) (?!much |many |that |far )(.+)$',
  ).firstMatch(main);
  if (turn != null) main = turn[1]!;
  if (main.isEmpty && rest.isEmpty) return null;

  var inAll = false;
  final sumsUp = RegExp(
    '^(?:all together|altogether|together|in total|in all) ',
    caseSensitive: false,
  );
  if (sumsUp.hasMatch(main)) {
    main = main.replaceFirst(sumsUp, '');
    inAll = true;
  }
  final leftWith = RegExp(
    r' (?:(?:is|was|are|were) left with|remains with|remained with)$',
  );
  final keeps = leftWith.hasMatch(main);
  if (keeps) main = main.replaceFirst(leftWith, ' has');
  main = main.replaceFirst(
    RegExp(
      ' (?:currently|therefore|still|also|now|then|normally|actually)'
      r'(?= \w+$)',
    ),
    '',
  );
  final total = RegExp(
    r' (?:(?:for |with )?(?:a|the) (?:combined )?total of|in total)$',
  );
  if (total.hasMatch(main)) {
    main = main.replaceFirst(total, '');
    inAll = true;
  }
  main = main.replaceFirst(
    RegExp(
      r' (?:about|exactly|only|another|an additional|an extra|up to|just)$',
    ),
    '',
  );

  // "The number of stickers left is 12": ask for the number itself.
  final named = RegExp(
    r'^((?:the|his|her|their|its|[A-Z]\w+[’'
    "'"
    r']s) .*?\b(?:number|total|amount|cost|price|sum|'
    'difference|age|distance|length|width|height|weight|average|population|'
    r'remainder|speed|time|area|size|share|salary|pay)\b.*) '
    r'(is|was|are|were|will be)$',
    caseSensitive: false,
  ).firstMatch(main);
  final leadIn = lead.isEmpty ? '' : '${_sentenceStart(lead, story)}, ';
  String asked(String clause) => leadIn.isEmpty
      ? '${clause[0].toUpperCase()}${clause.substring(1)}?'
      : '$leadIn$clause?';
  if (named != null) {
    if (RegExp(' (?:is|are|was|were|which|if) ').hasMatch(named[1]!)) {
      return null;
    }
    return _checked(
      asked('what ${named[2]} ${_lowered(named[1]!)}'),
      story,
    );
  }

  // What is counted, and what follows it.
  final words = rest.isEmpty ? <String>[] : rest.split(' ');
  var end = 0;
  while (end < words.length &&
      (!_nounEnd.contains(words[end].toLowerCase()) ||
          (end == 0 && words[end] == 'more') ||
          // "white and blue marbles", "men and women"
          (end > 0 &&
              words[end] == 'and' &&
              (!_isPlural(words[end - 1]) ||
                  words.skip(end + 1).take(2).any(_isPlural))))) {
    end++;
    final next = end < words.length ? words[end] : '';
    if (_isPlural(words[end - 1]) && next != 'of' && next != 'and') break;
  }
  var noun = words.take(end).join(' ');
  var tail = words.skip(end).join(' ');
  if (noun.endsWith(' of')) {
    noun = noun.substring(0, noun.length - 3);
    noun = '$noun of $tail';
    tail = '';
  }
  if (noun.startsWith('total ')) {
    noun = noun.substring(6);
    inAll = true;
  }
  if (keeps && !tail.contains('left')) tail = 'left $tail'.trim();
  // "28 students played on Thursday": the result is who does it.
  if (main.isEmpty) {
    final at = words.indexWhere(
      (w) => w != 'left' && (_verbs.containsKey(w) || _doing.contains(w)),
    );
    if (at < 1 || at > 4 || !_isPlural(words[at - 1])) return null;
    return _checked(asked('how many $rest'), story);
  }
  final subjectIsAge = RegExp(r'^years? old\b').hasMatch(rest);
  if (subjectIsAge) {
    final m = RegExp(r'^(.+) (is|was|will be|would be)$').firstMatch(main);
    if (m == null) return null;
    final later = rest.replaceFirst(RegExp(r'^years? old\s*'), '');
    final who = _lowered(m[1]!);
    final verb = m[2]!.split(' ');
    return _checked(
      asked(
        'how old ${verb.first} $who'
        '${verb.length > 1 ? ' be' : ''}${later.isEmpty ? '' : ' $later'}',
      ),
      story,
    );
  }
  if (money != null && (noun.isEmpty || noun == 'dollars')) noun = money;
  if (noun.isEmpty) return null;
  if (!_isPlural(noun.split(' of ').first.split(' ').last)) return null;
  if (noun.startsWith('of ')) return null;
  if (inAll &&
      !RegExp(r'\b(?:total|all|altogether|left|that)\b').hasMatch(tail)) {
    tail = 'in all $tail'.trim();
  }
  if (RegExp(r'^(?:and|more)\b').hasMatch(tail)) return null;
  final many = 'how many $noun';
  String ask(String clause) =>
      asked('$many $clause${tail.isEmpty ? '' : ' $tail'}');

  final there = RegExp(
    r'^there (are|were|was|is|will be|would be)$',
    caseSensitive: false,
  ).firstMatch(main);
  if (there != null) {
    final verb = switch (there[1]!.toLowerCase()) {
      'is' || 'are' => 'are there',
      'was' || 'were' => 'were there',
      'will be' => 'will there be',
      _ => 'would there be',
    };
    // "How many are left?", not "How many are there left?"
    final state = RegExp(
      r'^(?:that (?:are|were) )?((?:left|remaining|\w+ed)\b.*)$',
    ).firstMatch(tail);
    if (state != null && there[1]!.length <= 4) {
      return _checked(
        asked('$many ${verb.split(' ').first} ${state[1]}'),
        story,
      );
    }
    return _checked(ask(verb), story);
  }
  final takes = RegExp(
    r'^it (takes|took|will take|would take)(?: (.+))?$',
    caseSensitive: false,
  ).firstMatch(main);
  if (takes != null) {
    final who = takes[2] == null ? '' : ' ${takes[2]}';
    final verb = switch (takes[1]!.toLowerCase()) {
      'takes' => 'does it take',
      'took' => 'did it take',
      'will take' => 'will it take',
      _ => 'would it take',
    };
    return _checked(ask('$verb$who'), story);
  }
  final modal = RegExp(
    r'^(.+?) (can|will|would|should|must|could) (?:only )?(\w+)$',
  ).firstMatch(main);
  if (modal != null && modal[1] != 'we') {
    return _checked(
      ask('${modal[2]} ${_lowered(modal[1]!)} ${modal[3]}'),
      story,
    );
  }
  final needs = RegExp(
    r'^(.+?) (?:still )?(needs|need|needed|wants|has|have|had) to (\w+)$',
  ).firstMatch(main);
  if (needs != null) {
    final who = needs[1]!;
    return _checked(
      ask(
        '${_helper(needs[2]!, who)} ${_lowered(who)} '
        '${_plain(needs[2]!)} to ${needs[3]}',
      ),
      story,
    );
  }
  final perfect = RegExp(
    r'^(.+?) (has|have|had) (?:already )?(\w+ed|sold|eaten|given|made|read|'
    r'run|spent|caught|bought|found|taken|put)$',
  ).firstMatch(main);
  if (perfect != null) {
    return _checked(
      ask('${perfect[2]} ${_lowered(perfect[1]!)} ${perfect[3]}'),
      story,
    );
  }
  final plain = RegExp(
    r'^(.+?) (?:now |then |still |also |only |actually )?(\w+)$',
  ).firstMatch(main);
  if (plain != null && _verbs.containsKey(plain[2])) {
    final who = plain[1]!;
    if (RegExp(
      r'\b(?:who|that|which|because|if|we)\b|'
      r'\b(?:has|have|had|must|would|will|should|could|can|do|does|did)$',
    ).hasMatch(who)) {
      return null;
    }
    return _checked(
      ask('${_helper(plain[2]!, who)} ${_lowered(who)} ${_plain(plain[2]!)}'),
      story,
    );
  }
  return null;
}

String _plain(String verb) => _verbs[verb]!.replaceFirst('*', '');

/// do, does or did, for a question about [verb] as [who] does it.
String _helper(String verb, String who) {
  if (_verbs[verb]!.endsWith('*')) return 'did';
  return _verbs[verb] == verb ? 'do' : 'does';
}

/// [phrase] as it reads inside a sentence.
String _lowered(String phrase) {
  final first = phrase.split(' ').first;
  return _commonStarts.contains(first.toLowerCase())
      ? '${phrase[0].toLowerCase()}${phrase.substring(1)}'
      : phrase;
}

String _sentenceStart(String phrase, String story) =>
    '${phrase[0].toUpperCase()}${phrase.substring(1)}';

/// [goal] unless it names somebody the story doesn't, or doesn't read as
/// one short sentence.
String? _checked(String goal, String story) {
  if (goal.length > kMaxStepPromptLength) return null;
  if (RegExp(r'[=*+$()/"]').hasMatch(goal)) return null;
  // Whoever does it has to come straight after the helping verb.
  const helping =
      r'\b(?:do|does|did|is|was|were|have|has|had|can|will|would)\b';
  if (RegExp(
    'how (?:(?!$helping).)*$helping (?:in|on|at|by|for|before|after|when|if|'
    r'together|currently|with|during|from|therefore|altogether|now|over)\b',
    caseSensitive: false,
  ).hasMatch(goal)) {
    return null;
  }
  if (RegExp(r'\b(?:he|she|they) would\b').hasMatch(goal)) return null;
  for (final (i, word) in goal.split(' ').indexed) {
    final bare = word
        .replaceAll(RegExp(r'^[^A-Za-z]+|[^A-Za-z]+$'), '')
        .replaceFirst(RegExp(r"'s$"), '');
    if (bare.isEmpty || bare[0] != bare[0].toUpperCase()) continue;
    if (i == 0 &&
        (_commonStarts.contains(bare.toLowerCase()) ||
            bare == 'How' ||
            bare == 'What')) {
      continue;
    }
    if (!_hasWord(story, bare) || !story.contains(bare)) return null;
  }
  return goal;
}
