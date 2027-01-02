import 'package:math_city/domain/questions/diagram_spec.dart';
import 'package:math_city/domain/questions/distractors.dart';
import 'package:math_city/domain/questions/generated_question.dart';

/// The walk-through of a times-table fact shown as `a × b` (plan.md Phase
/// 15, *Recall and names*): a known fact plus a bit, on an array whose
/// rows are split the same way. One to three steps; the last one is the
/// fact.
///
/// The strategy comes from the numbers. Whichever factor has the easiest
/// one counts the groups (`k`), the other is the size of a group (`m`):
///
/// * ×10: `m` tens, as ten-rods.
/// * ×2: a double.
/// * ×9: ten groups, take one away (on a work board).
/// * ×4: two rows, doubled.
/// * ×3: two rows and one more.
/// * ×5: jumps of five along a number line.
/// * ×6: five rows and one more.
/// * ×7: five rows and two rows.
/// * 8 × 8: double, double, double.
///
/// The others are an array of `k` rows of `m`, split the same way. An
/// array is never more than 9 squares wide: the widget is squeezed beyond
/// that on a small phone, and its marks are not. That is why ×10 and ×9
/// are not drawn as rows of ten.
///
/// Draws nothing from a `Random`, so adding it to a generator leaves every
/// seed's question as it was.
List<WalkthroughStep> multFactSteps(int a, int b) {
  const easiestFirst = [10, 2, 9, 4, 3, 5, 6, 7, 8];
  final k = easiestFirst.firstWhere((f) => f == a || f == b);
  final m = k == a ? b : a;
  final correct = a * b;
  final fact = '$a\u00A0×\u00A0$b';
  // The groups are counted by the first number (3 × 4 is 3 rows of 4), as
  // the kid learned them. When the easy number comes second, say first that
  // the fact can be turned round.
  final turned = a != k;
  final sameAs = '$fact is the same as $k\u00A0×\u00A0$m';
  final opening = turned
      ? '$sameAs: $k\u00A0rows of\u00A0$m.'
      : '$fact is $k rows of $m.';

  // The fact's own array: k rows of m.
  AreaGridSpec rowsOfM(List<AreaGridRegion> regions) => AreaGridSpec(
    rows: k,
    cols: m,
    shadedRows: k,
    shadedCols: m,
    // The two brackets cost 30 px; 9 squares and a bracket do not fit.
    rowsMark: m < 9 ? DiagramMark.worked : DiagramMark.none,
    colsMark: m < 9 ? DiagramMark.worked : DiagramMark.none,
    regions: regions,
  );

  AreaGridRegion band(int row, int rows, DiagramMark mark, [String? label]) =>
      AreaGridRegion(row: row, rows: rows, cols: m, mark: mark, label: label);

  // "Start with `rows` rows": a smaller fact of the same table.
  WalkthroughStep startWith(int rows) => WalkthroughStep(
    prompt: turned
        ? '$opening How many in $rows\u00A0rows?'
        : '$opening Start with $rows rows: what is $rows\u00A0×\u00A0$m?',
    answer: '${rows * m}',
    distractors: stepDistractors([
      rows + m, // added
      rows * m + m, // one row too many
      rows * m - m, // one row short
    ], answer: rows * m),
    diagram: rowsOfM([band(0, rows, DiagramMark.asking, '?')]),
  );

  // The two parts found and written on the array; their sum is the fact.
  WalkthroughStep addParts(int topRows, String lead) {
    final top = topRows * m;
    final rest = correct - top;
    return WalkthroughStep(
      prompt: '$lead What is $top\u00A0+\u00A0$rest?',
      answer: '$correct',
      distractors: stepDistractors([
        correct + m, // one row too many
        correct - m, // one row short
        correct + 10,
      ], answer: correct),
      diagram: rowsOfM([
        band(0, k, DiagramMark.asking),
        band(0, topRows, DiagramMark.worked, '$top'),
        band(topRows, k - topRows, DiagramMark.worked, '$rest'),
      ]),
    );
  }

  switch (k) {
    case 10:
      return [
        WalkthroughStep(
          // m tens is m × 10, so here it is 10 × m that is turned round.
          prompt: a == 10 && m != 10
              ? '$fact is the same as $m\u00A0×\u00A010: $m\u00A0tens. '
                    'What number is that?'
              : '$fact is $m tens. What number is $m tens?',
          answer: '$correct',
          distractors: stepDistractors([
            10 + m, // added
            correct + 10,
            correct - 10,
          ], answer: correct),
          diagram: BaseTenBlocksSpec(
            tens: m,
            tensMark: DiagramMark.asking,
            tensLabel: '?',
          ),
        ),
      ];
    case 2:
      return [
        WalkthroughStep(
          prompt: '$opening What is $m\u00A0+\u00A0$m?',
          answer: '$correct',
          distractors: stepDistractors([
            m + 2, // added the 2
            correct + m, // one row too many
            correct + 1,
          ], answer: correct),
          diagram: rowsOfM([
            band(0, 2, DiagramMark.asking),
            band(0, 1, DiagramMark.worked, '$m'),
            band(1, 1, DiagramMark.worked, '$m'),
          ]),
        ),
      ];
    case 9:
      return [
        WalkthroughStep(
          prompt: turned
              ? '$sameAs. Start with 10 groups of $m. How many is that?'
              : 'Start with 10 groups of $m. How many is that?',
          answer: '${10 * m}',
          distractors: stepDistractors([
            10 + m, // added
            10 * m + 10,
            10 * m - 10,
          ], answer: 10 * m),
          diagram: WorkBoardSpec(
            lines: [
              WorkLine('$fact = ?'),
              WorkLine('10\u00A0×\u00A0$m = ?', mark: DiagramMark.asking),
            ],
          ),
        ),
        WalkthroughStep(
          prompt: '9 groups is one group of $m less. How many is that?',
          answer: '$correct',
          distractors: stepDistractors([
            10 * m - 10, // took a ten away
            10 * m + m, // added the group
            correct + 1,
          ], answer: correct),
          diagram: WorkBoardSpec(
            lines: [
              WorkLine('$fact = ?'),
              WorkLine(
                '10\u00A0×\u00A0$m = ${10 * m}',
                mark: DiagramMark.worked,
              ),
              WorkLine('${10 * m} − $m = ?', mark: DiagramMark.asking),
            ],
          ),
        ),
      ];
    case 5:
      return [
        WalkthroughStep(
          // m jumps of 5 is m × 5, so here it is 5 × m that is turned round.
          prompt: a == 5 && m != 5
              ? '$fact is the same as $m\u00A0×\u00A05: $m\u00A0jumps of 5. '
                    'Where do you land?'
              : '$fact is $m jumps of 5. Count by fives: where do you land?',
          answer: '$correct',
          distractors: stepDistractors([
            correct + 5, // one jump too many
            correct - 5, // one jump short
            m + 5, // added
          ], answer: correct),
          diagram: NumberLineSpec(
            min: 0,
            max: correct,
            divisions: m,
            hops: [
              for (var i = 0; i < m; i++)
                NumberLineHop(
                  from: 5 * i,
                  to: 5 * i + 5,
                  mark: i == m - 1 ? DiagramMark.asking : DiagramMark.none,
                ),
            ],
            labelledValues: [for (var i = 0; i < m; i++) 5 * i],
            ticks: [
              NumberLineTick(
                value: correct,
                mark: DiagramMark.asking,
                label: '?',
              ),
            ],
          ),
        ),
      ];
    case 4:
      return [startWith(2), addParts(2, 'The other 2 rows are the same.')];
    case 3:
      return [startWith(2), addParts(2, 'One more row of $m.')];
    case 6:
      return [startWith(5), addParts(5, 'One more row of $m.')];
    case 7:
      return [
        startWith(5),
        WalkthroughStep(
          prompt: 'Now the other 2 rows: what is 2\u00A0×\u00A0$m?',
          answer: '${2 * m}',
          distractors: stepDistractors([
            2 + m, // added
            3 * m, // one row too many
            2 * m - 1,
          ], answer: 2 * m),
          diagram: rowsOfM([
            band(0, 5, DiagramMark.worked, '${5 * m}'),
            band(5, 2, DiagramMark.asking, '?'),
          ]),
        ),
        addParts(5, 'Add the two parts.'),
      ];
    default:
      // 8 × 8, the only fact left: double, double, double.
      return [
        startWith(2),
        WalkthroughStep(
          prompt:
              '4 rows is double 2 rows. '
              'What is ${2 * m}\u00A0+\u00A0${2 * m}?',
          answer: '${4 * m}',
          distractors: stepDistractors([
            3 * m, // one row short
            5 * m, // one row too many
            4 * m + 10,
          ], answer: 4 * m),
          diagram: rowsOfM([
            band(0, 2, DiagramMark.worked, '${2 * m}'),
            band(2, 2, DiagramMark.asking, '?'),
          ]),
        ),
        addParts(4, '8 rows is double 4 rows.'),
      ];
  }
}
