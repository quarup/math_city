import 'package:math_city/domain/questions/diagram_spec.dart';
import 'package:math_city/domain/questions/walkthrough.dart';

/// Walk-through steps for written (column) arithmetic: the kid writes on
/// the sum itself, one column at a time, as in a notebook (plan.md
/// Phase 15). Shared by every generator that sets a sum out in columns,
/// and by the bundled dataset items of those concepts, so the two halves
/// of a concept's mix walk through the same way.

const _placeNames = [
  'ones',
  'tens',
  'hundreds',
  'thousands',
  'ten thousands',
  'hundred thousands',
];

int _digitAt(int value, int place) {
  var v = value;
  for (var i = 0; i < place; i++) {
    v ~/= 10;
  }
  return v % 10;
}

int _digitCount(int value) => value.toString().length;

/// Steps for `operands[0] + operands[1] + …` written in columns, or null
/// when it has more columns than a walk-through has steps
/// ([kMaxWalkthroughSteps]).
///
/// One step per column, right to left. A column that carries is written
/// as two digits: the carry above the next column, then the digit under
/// this one. The last column writes whatever is left of the total.
List<WalkthroughStep>? columnAdditionSteps(List<int> operands) {
  final places = operands.map(_digitCount).reduce((a, b) => a > b ? a : b);
  if (places > kMaxWalkthroughSteps) return null;

  final steps = <WalkthroughStep>[];
  final carries = <int>[]; // carries[i] = carry out of place i
  final worked = <int, int>{};
  var carryIn = 0;
  for (var p = 0; p < places; p++) {
    final sum = operands.fold<int>(carryIn, (s, v) => s + _digitAt(v, p));
    final isLast = p == places - 1;
    final digit = sum % 10;
    final carryOut = sum ~/ 10;
    final cells = <ColumnCell>[
      if (isLast && carryOut > 0)
        ColumnCell(ColumnRow.result, p + 1)
      else if (carryOut > 0)
        ColumnCell(ColumnRow.carry, p + 1),
      ColumnCell(ColumnRow.result, p),
    ];
    final name = _placeNames[p];
    final buf = StringBuffer(p == 0 ? 'Add the $name.' : 'Now add the $name.');
    if (carryIn > 0) buf.write(' Remember the $carryIn on top.');
    if (cells.length == 2) buf.write(' Write both digits.');
    steps.add(
      WalkthroughStep(
        prompt: buf.toString(),
        answer: cells.length == 2 ? '$carryOut$digit' : '$digit',
        entry: StepEntry.inPlace,
        diagram: ColumnArithmeticSpec(
          operands: operands,
          op: ColumnArithmeticOp.add,
          result: null,
          carries: List.of(carries),
          highlightPlace: p,
          workedResult: Map.of(worked),
          entryCells: cells,
        ),
        // One column of a two-number sum is a single-digit fact.
        practices: operands.length > 2
            ? null
            : sum <= 10
            ? 'add_within_10'
            : 'add_within_20',
      ),
    );
    worked[p] = digit;
    if (!isLast) carries.add(carryOut);
    carryIn = carryOut;
  }
  return steps;
}
