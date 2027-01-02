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
        spec.workedResult.isNotEmpty ||
        spec.regrouped.isNotEmpty ||
        spec.askingDigits.isNotEmpty ||
        spec.workLines.isNotEmpty;
    final digitSize = isQuestion ? 34.0 : 24.0;
    final monoStyle = TextStyle(
      fontFamily: 'monospace',
      fontFeatures: const [FontFeature.tabularFigures()],
      fontSize: digitSize,
      height: 1.1,
      color: theme.colorScheme.onSurface,
    );
    if (spec.op == ColumnArithmeticOp.div) {
      return walking
          ? _walkHouse(theme, monoStyle)
          : _house(theme, monoStyle, digitSize);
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
      ...spec.regrouped.keys,
      ...spec.workLines.map((l) => l.place + l.digits.length - 1),
    ].fold<int>(-1, (a, b) => a > b ? a : b);
    final maxDigits = [
      ...[...spec.operands, ?result].map((v) => v.toString().length),
      topPlace + 1,
    ].reduce((a, b) => a > b ? a : b);
    final columnCount = maxDigits + 1; // +1 column for the operator gutter
    // Just wider than a monospace digit — enough that the columns read as
    // columns, tight enough that "10" still reads as ten rather than as a
    // 1 next to a 0. A walk-through opens them up for the boxes, a little
    // less when there are seven columns to fit across a small phone.
    final cellWidth = !walking
        ? digitSize * 0.68
        : columnCount > 6
        ? 40.0
        : 46.0;
    final opChar = switch (spec.op) {
      ColumnArithmeticOp.add => '+',
      ColumnArithmeticOp.sub => '−',
      ColumnArithmeticOp.mul => '×',
      ColumnArithmeticOp.div => '÷',
    };

    // Column-from-left k ↔ place value (maxDigits - 1 - k); null for the
    // operator gutter.
    Widget cell(
      Widget? child, {
      int? place,
      double? height,
      bool asking = false,
    }) => Container(
      width: cellWidth,
      height: height,
      alignment: Alignment.center,
      color: asking || (place != null && place == spec.highlightPlace)
          ? kStepAskingSoft
          : null,
      child: child,
    );
    Widget textCell(
      String text,
      TextStyle style, {
      int? place,
      bool asking = false,
    }) => cell(
      Text(text, textAlign: TextAlign.center, style: style),
      place: place,
      asking: asking,
    );

    // A top digit that regrouping has replaced: struck through, with its
    // new value in the row above.
    final struckStyle = monoStyle.copyWith(
      color: theme.colorScheme.outline,
      decoration: TextDecoration.lineThrough,
      decorationColor: kStepWorked,
      decorationThickness: 2,
    );

    // [operand] is the row's index in the operands (null for the result),
    // so single digits can be washed or struck.
    List<Widget> rowFor(String text, {String? leadOp, int? operand}) {
      final padded = text.padLeft(maxDigits);
      return [
        textCell(leadOp ?? '', monoStyle),
        for (final (k, c) in padded.split('').indexed)
          () {
            final place = maxDigits - 1 - k;
            return textCell(
              c,
              operand == 0 && c != ' ' && spec.regrouped.containsKey(place)
                  ? struckStyle
                  : monoStyle,
              place: place,
              asking: spec.askingDigits.any(
                (d) => d.operand == operand && d.place == place,
              ),
            );
          }(),
      ];
    }

    Widget entryBox(int index, {required bool small}) =>
        _entryBox(theme, monoStyle, index, small: small);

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
            final regrouped = spec.regrouped[place];
            return cell(
              Text(
                regrouped != null
                    ? '$regrouped'
                    : v == 0
                    ? ''
                    : '$v',
                style: carryStyle,
              ),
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

    final figure = Padding(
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
              children: rowFor('${spec.operands[i]}', operand: i),
            ),
          // Last operand with operator symbol in the gutter.
          Row(
            mainAxisSize: MainAxisSize.min,
            children: rowFor(
              '${spec.operands.last}',
              leadOp: opChar,
              operand: spec.operands.length - 1,
            ),
          ),
          // Horizontal rule under the operands.
          Container(
            margin: EdgeInsets.symmetric(vertical: walking ? 0 : 4),
            height: walking ? 4 : 2,
            width: columnCount * cellWidth,
            color: theme.colorScheme.onSurface,
          ),
          if (spec.workLines.isNotEmpty)
            // The working under the rule: each row, and a rule under a
            // signed one (the `+` before the total).
            for (final line in spec.workLines) ...[
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  textCell(line.sign ?? '', monoStyle),
                  ..._lineCells(
                    theme,
                    line,
                    monoStyle,
                    columns: maxDigits,
                    cellWidth: cellWidth,
                    height: 46,
                  ),
                ],
              ),
              if (line.sign != null)
                Container(
                  height: 4,
                  width: columnCount * cellWidth,
                  color: theme.colorScheme.onSurface,
                ),
            ]
          else if (walking)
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
    // A product of eight or nine digits is wider than a small phone once
    // the columns open up for the boxes: the whole figure shrinks to fit.
    return FittedBox(fit: BoxFit.scaleDown, child: figure);
  }

  /// An entry box for cell [index] of the step, showing what was typed,
  /// or the ghost answer, or nothing.
  Widget _entryBox(
    ThemeData theme,
    TextStyle mono,
    int index, {
    required bool small,
  }) {
    final typed = stepInput?.typed ?? '';
    final ghost = stepInput?.ghost ?? '';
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
        style: mono.copyWith(
          fontSize: small ? 18 : 26,
          height: 1,
          color: showGhost ? kStepGhost : theme.colorScheme.onSurface,
        ),
      ),
    );
  }

  /// The place of the first character of [line] that is not a space.
  static int _firstPlace(ColumnWorkLine line) {
    final lead = line.digits.length - line.digits.trimLeft().length;
    return line.place + line.digits.length - 1 - lead;
  }

  /// One row of written working as [columns] digit cells, leftmost first.
  /// With [signInline] the row's sign takes the cell before its first
  /// digit (the house has no operator gutter).
  List<Widget> _lineCells(
    ThemeData theme,
    ColumnWorkLine line,
    TextStyle mono, {
    required int columns,
    required double cellWidth,
    required double height,
    bool signInline = false,
  }) {
    final ink = markInk(line.mark) ?? theme.colorScheme.onSurface;
    final first = _firstPlace(line);
    Widget askBox(double width) => Container(
      width: width,
      height: height - 8,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: kStepAskingSoft,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: kStepAsking, width: 2.5),
      ),
      child: Text(
        '?',
        style: mono.copyWith(
          fontSize: mono.fontSize! * 0.7,
          height: 1,
          fontWeight: FontWeight.w700,
          color: kStepAskingDeep,
        ),
      ),
    );
    if (line.digits.trim() == '?') {
      // The whole number is asked for: one wide box, not a digit's cell.
      return [
        Container(
          width: (columns - line.place) * cellWidth,
          height: height,
          alignment: Alignment.center,
          child: askBox((columns - line.place) * cellWidth - 10),
        ),
        SizedBox(width: line.place * cellWidth, height: height),
      ];
    }
    return [
      for (var place = columns - 1; place >= 0; place--)
        () {
          final i = line.digits.length - 1 - (place - line.place);
          final ch = i >= 0 && i < line.digits.length ? line.digits[i] : ' ';
          final Widget? child;
          var wash = false;
          if (ch == '?') {
            // A digit still to be found.
            child = askBox(cellWidth - 10);
          } else if (ch != ' ') {
            wash = line.mark == DiagramMark.asking;
            child = Text(ch, style: mono.copyWith(color: ink));
          } else if (signInline && line.sign != null && place == first + 1) {
            child = Text(line.sign!, style: mono);
          } else {
            child = null;
          }
          return Container(
            width: cellWidth,
            height: height,
            alignment: Alignment.center,
            color: wash ? kStepAskingSoft : null,
            child: child,
          );
        }(),
    ];
  }

  /// The house during a walk-through: the same `divisor ⟌ dividend`, but
  /// in digit cells, so the quotient can be written above the bar one box
  /// at a time and the working (what is taken away, what is left with the
  /// next digit brought down) lines up under the dividend.
  Widget _walkHouse(ThemeData theme, TextStyle mono) {
    const cellWidth = 44.0;
    const rowHeight = 44.0;
    const bracketWidth = 16.0;
    final style = mono.copyWith(fontSize: 30);
    final ink = theme.colorScheme.onSurface;
    final dividend = '${spec.operands[0]}';
    final divisor = '${spec.operands[1]}';
    final columns = dividend.length;
    // Room for the divisor and the bracket, left of the digit cells.
    final divisorWidth = (TextPainter(
      text: TextSpan(text: divisor, style: style),
      textDirection: TextDirection.ltr,
    )..layout()).width;
    final leftWidth = divisorWidth + 8 + bracketWidth;

    int entryIndex(ColumnRow row, int place) => spec.entryCells.indexWhere(
      (c) => c.row == row && c.place == place,
    );
    Widget cell(Widget? child, {bool asking = false}) => Container(
      width: cellWidth,
      height: rowHeight,
      alignment: Alignment.center,
      color: asking ? kStepAskingSoft : null,
      child: child,
    );
    Widget left([Widget? child]) => SizedBox(
      width: leftWidth,
      height: rowHeight,
      child: child == null
          ? null
          : Align(alignment: Alignment.centerRight, child: child),
    );
    Widget boxesRow(ColumnRow row) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        left(),
        for (var place = columns - 1; place >= 0; place--)
          () {
            final e = entryIndex(row, place);
            final done = row == ColumnRow.result
                ? spec.workedResult[place]
                : null;
            return cell(
              e >= 0
                  ? _entryBox(theme, mono, e, small: false)
                  : done == null
                  ? null
                  : Text(
                      '$done',
                      style: style.copyWith(color: kStepWorkedDeep),
                    ),
            );
          }(),
      ],
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // The quotient, above the bar.
          boxesRow(ColumnRow.result),
          Padding(
            padding: EdgeInsets.only(left: leftWidth - 2),
            child: Container(
              height: 3,
              width: columns * cellWidth + 6,
              color: ink,
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              left(
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: divisorWidth + 2,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(divisor, style: style),
                      ),
                    ),
                    const SizedBox(width: 4),
                    CustomPaint(
                      painter: _BracketPainter(color: ink, width: 3),
                      child: const SizedBox(
                        width: bracketWidth,
                        height: rowHeight,
                      ),
                    ),
                  ],
                ),
              ),
              for (final (k, c) in dividend.split('').indexed)
                cell(
                  Text(c, style: style),
                  asking: spec.askingDigits.any(
                    (d) => d.operand == 0 && d.place == columns - 1 - k,
                  ),
                ),
            ],
          ),
          for (final line in spec.workLines) ...[
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // A sign with no cell to sit in goes under the bracket.
                left(
                  line.sign != null && _firstPlace(line) == columns - 1
                      ? Text(line.sign!, style: style)
                      : null,
                ),
                ..._lineCells(
                  theme,
                  line,
                  style,
                  columns: columns,
                  cellWidth: cellWidth,
                  height: rowHeight,
                  signInline: true,
                ),
              ],
            ),
            if (line.sign != null)
              // A rule under what is taken away, as wide as its digits.
              Padding(
                padding: EdgeInsets.only(
                  left:
                      leftWidth +
                      (columns - 1 - _firstPlace(line)) * cellWidth -
                      4,
                ),
                child: Container(
                  height: 3,
                  width: (_firstPlace(line) - line.place + 1) * cellWidth + 8,
                  color: ink,
                ),
              ),
          ],
          if (spec.entryCells.any((c) => c.row == ColumnRow.work))
            boxesRow(ColumnRow.work),
          if (spec.notes.isNotEmpty) const SizedBox(height: 10),
          for (var i = 0; i < spec.notes.length; i += 2)
            SizedBox(
              width: leftWidth + columns * cellWidth,
              child: Row(
                children: [
                  for (final note in spec.notes.skip(i).take(2))
                    Expanded(
                      child: Text(
                        note,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleMedium,
                      ),
                    ),
                ],
              ),
            ),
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
