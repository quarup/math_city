import 'package:flutter/material.dart';
import 'package:math_city/domain/questions/diagram_spec.dart';
import 'package:math_city/domain/questions/spoken_text.dart';
import 'package:math_city/presentation/theme/walkthrough_colors.dart';
import 'package:math_city/presentation/widgets/speech.dart';

/// Renders a [TwoWayTableSpec] as a bordered grid with header row +
/// header column + body counts. When [TwoWayTableSpec.showTotals] is
/// true, an extra Total row + Total column display row/column sums and
/// the grand total in the corner.
///
/// In a walk-through step, [TwoWayTableSpec.rowMarks] and
/// [TwoWayTableSpec.colMarks] tint a whole row or column (orange = look
/// here, green = found), and [TwoWayTableSpec.cellMarks] ring one cell.
class TwoWayTable extends StatelessWidget {
  const TwoWayTable({required this.spec, super.key});

  final TwoWayTableSpec spec;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final borderColor = theme.colorScheme.outline;
    final headerStyle =
        (theme.textTheme.labelMedium ?? const TextStyle(fontSize: 12)).copyWith(
          fontWeight: FontWeight.bold,
        );
    final cellStyle =
        theme.textTheme.bodyMedium ?? const TextStyle(fontSize: 14);
    final totalStyle = cellStyle.copyWith(
      fontStyle: FontStyle.italic,
      color: theme.colorScheme.onSurfaceVariant,
    );

    // Compute totals on the fly (used iff spec.showTotals).
    final rowTotals = [
      for (final row in spec.counts) row.reduce((a, b) => a + b),
    ];
    final colTotals = [
      for (var c = 0; c < spec.colLabels.length; c++)
        spec.counts.fold<int>(0, (sum, row) => sum + row[c]),
    ];
    final grandTotal = rowTotals.fold<int>(0, (a, b) => a + b);

    // Grid position of a cell: -1 is the heading row / column, the label
    // count is the Total row / column. Null = unmarked (today's look).
    final totalRow = spec.rowLabels.length;
    final totalCol = spec.colLabels.length;
    Widget cell(
      String text, {
      required int row,
      required int col,
      TextStyle? style,
      Color? fill,
    }) {
      var ringed = DiagramMark.none;
      for (final m in spec.cellMarks) {
        if (m.row == row && m.col == col) ringed = m.mark;
      }
      final band = ringed != DiagramMark.none
          ? ringed
          : spec.rowMarks[row] ?? spec.colMarks[col] ?? DiagramMark.none;
      final heading = row == -1 || col == -1;
      var textStyle = style ?? cellStyle;
      var background = fill;
      if (band != DiagramMark.none) {
        background = band == DiagramMark.asking
            ? kStepAskingSoft
            : kStepWorkedSoft;
        if (heading || ringed != DiagramMark.none) {
          textStyle = textStyle.copyWith(
            color: markInk(band),
            fontWeight: FontWeight.bold,
            fontStyle: FontStyle.normal,
          );
        }
      }
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        color: background,
        // A ring drawn over the cell, so marking it never moves the grid.
        foregroundDecoration: ringed == DiagramMark.none
            ? null
            : BoxDecoration(
                border: Border.all(color: markStroke(ringed)!, width: 2.5),
              ),
        alignment: Alignment.center,
        // Headings are words to hear; the counts are read as numbers.
        child: hasReadableWords(text)
            ? SpokenLabel(text, style: textStyle)
            : Text(text, style: textStyle),
      );
    }

    final headerFill = theme.colorScheme.surfaceContainerHighest;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: SpokenLabel(spec.title, style: headerStyle),
        ),
        Table(
          defaultColumnWidth: const IntrinsicColumnWidth(),
          // Every cell as tall as its row, so the shading fills it.
          defaultVerticalAlignment: TableCellVerticalAlignment.intrinsicHeight,
          border: TableBorder.all(color: borderColor),
          children: [
            TableRow(
              children: [
                cell('', row: -1, col: -1, fill: headerFill),
                for (final (c, col) in spec.colLabels.indexed)
                  cell(
                    col,
                    row: -1,
                    col: c,
                    style: headerStyle,
                    fill: headerFill,
                  ),
                if (spec.showTotals)
                  cell(
                    'Total',
                    row: -1,
                    col: totalCol,
                    style: headerStyle,
                    fill: headerFill,
                  ),
              ],
            ),
            for (var r = 0; r < spec.rowLabels.length; r++)
              TableRow(
                children: [
                  cell(
                    spec.rowLabels[r],
                    row: r,
                    col: -1,
                    style: headerStyle,
                    fill: headerFill,
                  ),
                  for (var c = 0; c < spec.colLabels.length; c++)
                    cell('${spec.counts[r][c]}', row: r, col: c),
                  if (spec.showTotals)
                    cell(
                      '${rowTotals[r]}',
                      row: r,
                      col: totalCol,
                      style: totalStyle,
                    ),
                ],
              ),
            if (spec.showTotals)
              TableRow(
                children: [
                  cell(
                    'Total',
                    row: totalRow,
                    col: -1,
                    style: headerStyle,
                    fill: headerFill,
                  ),
                  for (var c = 0; c < spec.colLabels.length; c++)
                    cell(
                      '${colTotals[c]}',
                      row: totalRow,
                      col: c,
                      style: totalStyle,
                    ),
                  cell(
                    '$grandTotal',
                    row: totalRow,
                    col: totalCol,
                    style: totalStyle,
                  ),
                ],
              ),
          ],
        ),
      ],
    );
  }
}
