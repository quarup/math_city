import 'package:flutter/material.dart';
import 'package:math_city/domain/questions/diagram_spec.dart';
import 'package:math_city/presentation/theme/walkthrough_colors.dart';

/// Renders a [ColumnArithmeticSpec] as a stacked column-arithmetic
/// layout: operands right-aligned, operator symbol left of the last
/// operand, horizontal rule, then the result. Small carry/borrow
/// annotations sit above each column when [ColumnArithmeticSpec.carries]
/// has a non-zero entry for that column. Division is drawn as the
/// long-division house instead: `divisor ⟌ dividend` with the quotient
/// (or nothing) above the bar.
///
/// Used both as the question itself for multi-digit ± × ÷ (result null, so
/// the answer row is left blank) and on the explanation screen afterwards,
/// where the filled-in result and the carry marks show the
/// column-by-column regrouping. On the scratch pad the same spec is drawn
/// by `PaperFigure`, aligned to the paper's squares.
class ColumnArithmetic extends StatelessWidget {
  const ColumnArithmetic({required this.spec, this.stepInput, super.key});

  final ColumnArithmeticSpec spec;

  /// What the player has typed into [ColumnArithmeticSpec.entryCells]
  /// during a walk-through step (null outside one).
  final DiagramStepInput? stepInput;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // A question column is the focal point of its screen; the explanation
    // one sits underneath the worked steps, so it stays smaller.
    final isQuestion = spec.result == null;
    // A walk-through step: the kid writes on the sum, so the columns open
    // up to make room for the boxes.
    final walking =
        spec.highlightPlace != null ||
        spec.entryCells.isNotEmpty ||
        spec.workedResult.isNotEmpty;
    final digitSize = isQuestion ? 34.0 : 24.0;
    // Just wider than a monospace digit — enough that the columns read as
    // columns, tight enough that "10" still reads as ten rather than as a
    // 1 next to a 0.
    final cellWidth = walking ? 46.0 : digitSize * 0.68;
    final monoStyle = TextStyle(
      fontFamily: 'monospace',
      fontFeatures: const [FontFeature.tabularFigures()],
      fontSize: digitSize,
      height: 1.1,
      color: theme.colorScheme.onSurface,
    );
    if (spec.op == ColumnArithmeticOp.div) {
      return _house(theme, monoStyle, digitSize);
    }
    final carryStyle = monoStyle.copyWith(
      fontSize: walking ? 19 : digitSize / 2,
      color: walking ? kStepWorkedDeep : theme.colorScheme.primary,
      fontWeight: FontWeight.w700,
    );

    final result = spec.result;
    final topPlace = [
      ...spec.entryCells.map((c) => c.place),
      ...spec.workedResult.keys,
    ].fold<int>(-1, (a, b) => a > b ? a : b);
    final maxDigits = [
      ...[...spec.operands, ?result].map((v) => v.toString().length),
      topPlace + 1,
    ].reduce((a, b) => a > b ? a : b);
    final columnCount = maxDigits + 1; // +1 column for the operator gutter
    final opChar = switch (spec.op) {
      ColumnArithmeticOp.add => '+',
      ColumnArithmeticOp.sub => '−',
      ColumnArithmeticOp.mul => '×',
      ColumnArithmeticOp.div => '÷',
    };

    // Column-from-left k ↔ place value (maxDigits - 1 - k); null for the
    // operator gutter.
    Widget cell(Widget? child, {int? place, double? height}) => Container(
      width: cellWidth,
      height: height,
      alignment: Alignment.center,
      color: place != null && place == spec.highlightPlace
          ? kStepAskingSoft
          : null,
      child: child,
    );
    Widget textCell(String text, TextStyle style, {int? place}) => cell(
      Text(text, textAlign: TextAlign.center, style: style),
      place: place,
    );

    List<Widget> rowFor(String text, {String? leadOp}) {
      final padded = text.padLeft(maxDigits);
      return [
        textCell(leadOp ?? '', monoStyle),
        for (final (k, c) in padded.split('').indexed)
          textCell(c, monoStyle, place: maxDigits - 1 - k),
      ];
    }

    // An entry box for cell [index] of the step, showing what was typed,
    // or the ghost answer, or nothing.
    final typed = stepInput?.typed ?? '';
    final ghost = stepInput?.ghost ?? '';
    Widget entryBox(int index, {required bool small}) {
      final has = index < typed.length;
      final showGhost = !has && index < ghost.length;
      final active = index == typed.length;
      return Container(
        width: small ? 28 : 38,
        height: small ? 30 : 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(small ? 7 : 9),
          border: Border.all(
            color: active ? kStepActive : theme.colorScheme.outlineVariant,
            width: 3,
          ),
          boxShadow: active
              ? const [BoxShadow(color: kStepActiveGlow, spreadRadius: 4)]
              : null,
        ),
        child: Text(
          has
              ? typed[index]
              : showGhost
              ? ghost[index]
              : '',
          style: monoStyle.copyWith(
            fontSize: small ? 18 : 26,
            height: 1,
            color: showGhost ? kStepGhost : theme.colorScheme.onSurface,
          ),
        ),
      );
    }

    int entryIndex(ColumnRow row, int place) => spec.entryCells.indexWhere(
      (c) => c.row == row && c.place == place,
    );

    // Carry row: the carry out of place i is written above place i + 1.
    List<Widget> carryRow() {
      final height = walking ? 38.0 : null;
      return [
        cell(null, height: height), // operator gutter
        for (var k = 0; k < maxDigits; k++)
          () {
            final place = maxDigits - 1 - k;
            final e = entryIndex(ColumnRow.carry, place);
            if (e >= 0) {
              return cell(
                entryBox(e, small: true),
                place: place,
                height: height,
              );
            }
            final v = place >= 1 && place - 1 < spec.carries.length
                ? spec.carries[place - 1]
                : 0;
            return cell(
              Text(v == 0 ? '' : '$v', style: carryStyle),
              place: place,
              height: height,
            );
          }(),
      ];
    }

    // Result row while walking: a box, a digit already written (green),
    // or nothing yet.
    List<Widget> walkResultRow() => [
      cell(null, height: 50),
      for (var k = 0; k < maxDigits; k++)
        () {
          final place = maxDigits - 1 - k;
          final e = entryIndex(ColumnRow.result, place);
          final done = spec.workedResult[place];
          return cell(
            e >= 0
                ? entryBox(e, small: false)
                : done == null
                ? null
                : Text(
                    '$done',
                    style: monoStyle.copyWith(color: kStepWorkedDeep),
                  ),
            place: place,
            height: 50,
          );
        }(),
    ];

    final showCarries =
        spec.carries.any((c) => c != 0) ||
        spec.entryCells.any((c) => c.row == ColumnRow.carry) ||
        // Keep the figure from jumping when the carry appears mid-walk.
        walking;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showCarries)
            Row(mainAxisSize: MainAxisSize.min, children: carryRow()),
          // Top operands.
          for (var i = 0; i < spec.operands.length - 1; i++)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: rowFor('${spec.operands[i]}'),
            ),
          // Last operand with operator symbol in the gutter.
          Row(
            mainAxisSize: MainAxisSize.min,
            children: rowFor('${spec.operands.last}', leadOp: opChar),
          ),
          // Horizontal rule under the operands.
          Container(
            margin: EdgeInsets.symmetric(vertical: walking ? 0 : 4),
            height: walking ? 4 : 2,
            width: columnCount * cellWidth,
            color: theme.colorScheme.onSurface,
          ),
          if (walking)
            Row(mainAxisSize: MainAxisSize.min, children: walkResultRow())
          else if (result != null)
            Row(mainAxisSize: MainAxisSize.min, children: rowFor('$result'))
          else
            // Blank space under the rule, the way a worksheet leaves it.
            // A `?` here reads as a fifth digit sitting in the column, and
            // in keypad mode it collides with the `?` in the answer field.
            // The row is still reserved so the figure doesn't stop dead at
            // the rule.
            SizedBox(height: digitSize * 1.1),
        ],
      ),
    );
  }

  /// `68 ⟌ 5372`: the divisor, a curved bracket, the dividend under a bar,
  /// and the quotient (when known) right-aligned above the bar.
  Widget _house(ThemeData theme, TextStyle mono, double digitSize) {
    final dividend = '${spec.operands[0]}';
    final divisor = '${spec.operands[1]}';
    final result = spec.result;
    final ink = theme.colorScheme.onSurface;
    final rowHeight = digitSize * 1.15;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(divisor, style: mono),
          SizedBox(width: digitSize * 0.15),
          CustomPaint(
            painter: _BracketPainter(color: ink, width: digitSize * 0.08),
            child: SizedBox(width: digitSize * 0.5, height: rowHeight),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              SizedBox(
                height: rowHeight,
                child: result == null ? null : Text('$result', style: mono),
              ),
              Container(
                height: digitSize * 0.08,
                width: dividend.length * digitSize * 0.68 + digitSize * 0.3,
                color: ink,
              ),
              Padding(
                padding: EdgeInsets.only(left: digitSize * 0.15),
                child: Text(dividend, style: mono),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// The curve of a long-division bracket, from the bar's left end down and
/// slightly outward to the baseline.
class _BracketPainter extends CustomPainter {
  const _BracketPainter({required this.color, required this.width});

  final Color color;
  final double width;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = width
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final path = Path()
      ..moveTo(size.width, 0)
      ..quadraticBezierTo(0, size.height * 0.4, size.width * 0.55, size.height);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_BracketPainter old) =>
      old.color != color || old.width != width;
}
