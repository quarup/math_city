import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:math_city/domain/questions/diagram_spec.dart';
import 'package:math_city/presentation/theme/walkthrough_colors.dart';

/// Renders an [AreaGridSpec] as a rows×cols grid of square cells. Cells
/// in the top `shadedRows` rows are shaded in the row color; cells in the
/// left `shadedCols` columns are shaded in the column color; the top-
/// left `shadedRows × shadedCols` overlap is the deepest "product"
/// color. Used for fraction × fraction (`mult_fractions_proper`) where
/// kids see a/cols horizontally, b/rows vertically, and the product as
/// the overlap rectangle.
///
/// [AreaGridSpec.count] switches to the counting layout instead: exactly
/// `shadedCount` shapes, row-major, with a shorter final row. No empty
/// placeholder cells are drawn, so counting what's on screen always
/// yields the answer.
///
/// Walk-through highlight states (plan.md Phase 15), all off by default:
/// a bracket down the left for "how many rows?" and across the top for
/// "how many in one row?" (`?` while asked, the count once found),
/// outlined blocks of cells with a label at their center
/// ([AreaGridSpec.regions]), and one caption line under the grid. In the
/// counting layout, counted objects turn green and carry their counting
/// numbers; the ones being asked about are ringed orange.
class AreaGrid extends StatelessWidget {
  const AreaGrid({
    required this.spec,
    // Big enough to count at arm's length — 22px grids rendered ~100px
    // wide and read as texture, not objects.
    this.cellSize = 30,
    super.key,
  });

  /// The cell for a grid with [room] to fill: bigger than the plain 30 for
  /// a small grid, leaving space round it for a walk-through's labels.
  static double cellSizeFor(AreaGridSpec spec, Size? room) {
    const plain = 30.0;
    if (room == null || !room.isFinite) return plain;
    final byWidth = (room.width - 70) / spec.cols;
    final byHeight = (room.height - 90) / spec.rows;
    return math.min(byWidth, byHeight).clamp(plain, 52);
  }

  final AreaGridSpec spec;
  final double cellSize;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final overlapColor = theme.colorScheme.primary;
    final colShade = theme.colorScheme.primary.withValues(alpha: 0.4);
    final rowShade = theme.colorScheme.secondary.withValues(alpha: 0.4);
    final emptyColor = theme.colorScheme.surfaceContainerHighest;
    final borderColor = theme.colorScheme.outline;

    final count = spec.shadedCount;
    if (count != null) {
      return _CountGrid(
        count: count,
        cols: spec.cols,
        cellSize: cellSize,
        fill: overlapColor,
        borderColor: borderColor,
        counted: spec.countedObjects,
        asking: spec.askingObjects,
        ringRows: spec.separateRows,
      );
    }

    // With separateRows, each row gets a gap below it so it reads as
    // one distinct group rather than a slice of a fused block. Rows are
    // fixed-height so the gaps don't steal space from the last row.
    final rowGap = spec.separateRows ? 8.0 : 0.0;
    final gridWidth = cellSize * spec.cols;
    final gridHeight = cellSize * spec.rows + rowGap * (spec.rows - 1);
    final grid = SizedBox(
      width: cellSize * spec.cols,
      height: cellSize * spec.rows + rowGap * (spec.rows - 1),
      child: Column(
        children: List.generate(spec.rows, (r) {
          final inRow = r < spec.shadedRows;
          return Container(
            height: cellSize,
            margin: EdgeInsets.only(top: r == 0 ? 0 : rowGap),
            child: Row(
              children: List.generate(spec.cols, (c) {
                final inCol = c < spec.shadedCols;
                final color = inRow && inCol
                    ? overlapColor
                    : inRow
                    ? rowShade
                    : inCol
                    ? colShade
                    : emptyColor;
                return Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: color,
                      border: Border.all(color: borderColor, width: 1.2),
                    ),
                  ),
                );
              }),
            ),
          );
        }),
      ),
    );

    final hasBrackets =
        spec.rowsMark != DiagramMark.none || spec.colsMark != DiagramMark.none;
    final caption = spec.caption;
    if (!hasBrackets && spec.regions.isEmpty && caption == null) return grid;

    // Both gutters are kept from the first bracket on, so the grid does
    // not jump when the second one appears in a later step.
    final gutter = hasBrackets ? _kBracketGutter : 0.0;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: gutter + gridWidth + _kRegionPad * 2,
          height: gutter + gridHeight + _kRegionPad * 2,
          child: CustomPaint(
            foregroundPainter: _MarksPainter(
              spec: spec,
              labelStyle: DefaultTextStyle.of(context).style.copyWith(
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
              cellSize: cellSize,
              rowGap: rowGap,
              origin: Offset(gutter + _kRegionPad, gutter + _kRegionPad),
            ),
            child: Padding(
              padding: EdgeInsets.only(
                left: gutter + _kRegionPad,
                top: gutter + _kRegionPad,
                right: _kRegionPad,
                bottom: _kRegionPad,
              ),
              child: grid,
            ),
          ),
        ),
        if (caption != null)
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(
              caption,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: markInk(spec.captionMark),
              ),
            ),
          ),
      ],
    );
  }
}

/// Room left of and above the grid for the row and column brackets.
const double _kBracketGutter = 30;

/// Room around the grid so an outline of the whole grid sits outside it,
/// clear of the outline of a block inside it.
const double _kRegionPad = 5;

/// Draws the walk-through marks over a rows × cols grid whose top-left
/// corner is at [origin]: the two brackets and the outlined regions.
class _MarksPainter extends CustomPainter {
  _MarksPainter({
    required this.spec,
    required this.labelStyle,
    required this.cellSize,
    required this.rowGap,
    required this.origin,
  });

  final AreaGridSpec spec;

  /// The app's text style at label size; the mark's color is added to it.
  final TextStyle labelStyle;
  final double cellSize;
  final double rowGap;
  final Offset origin;

  double get _gridWidth => cellSize * spec.cols;
  double get _gridHeight => cellSize * spec.rows + rowGap * (spec.rows - 1);

  @override
  void paint(Canvas canvas, Size size) {
    for (final region in spec.regions) {
      _paintRegion(canvas, region);
    }
    // Labels last, so no outline ever crosses one.
    for (final region in spec.regions) {
      final label = region.label;
      if (label != null) {
        _paintBadge(canvas, _regionRect(region).center, label, region.mark);
      }
    }
    _paintBracket(canvas, spec.rowsMark, vertical: true);
    _paintBracket(canvas, spec.colsMark, vertical: false);
  }

  Rect _regionRect(AreaGridRegion r) => Rect.fromLTWH(
    origin.dx + r.col * cellSize,
    origin.dy + r.row * (cellSize + rowGap),
    r.cols * cellSize,
    r.rows * cellSize + (r.rows - 1) * rowGap,
  );

  void _paintRegion(Canvas canvas, AreaGridRegion r) {
    final color = markStroke(r.mark);
    if (color == null) return;
    final whole = r.rows == spec.rows && r.cols == spec.cols;
    // The whole grid is outlined just outside it, a block just inside, so
    // the two never share an edge.
    final rect = whole
        ? _regionRect(r).inflate(_kRegionPad - 2)
        : _regionRect(r).deflate(1.5);
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(3)),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4,
    );
  }

  void _paintBadge(Canvas canvas, Offset center, String text, DiagramMark m) {
    final stroke = markStroke(m);
    if (stroke == null) return;
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: labelStyle.copyWith(color: markInk(m)),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final box = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: center,
        width: (tp.width + 10).clamp(22, double.infinity),
        height: 22,
      ),
      const Radius.circular(6),
    );
    canvas
      ..drawRRect(
        box,
        Paint()
          ..color = m == DiagramMark.worked ? kStepWorkedSoft : kStepAskingSoft,
      )
      ..drawRRect(
        box,
        Paint()
          ..color = stroke
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );
    tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2));
  }

  /// A line along the grid's left side ([vertical]) or top, with a tick at
  /// each end and the count (or `?`) in the gutter beside its middle.
  void _paintBracket(Canvas canvas, DiagramMark m, {required bool vertical}) {
    final color = markStroke(m);
    if (color == null) return;
    final paint = Paint()
      ..color = color
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    const away = 6.0; // line's distance from the grid edge
    const tick = 4.0;
    final text = m == DiagramMark.worked
        ? '${vertical ? spec.rows : spec.cols}'
        : '?';
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: labelStyle.copyWith(fontSize: 18, color: markInk(m)),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    if (vertical) {
      final x = origin.dx - _kRegionPad - away;
      final top = origin.dy + 1;
      final bottom = origin.dy + _gridHeight - 1;
      canvas
        ..drawLine(Offset(x, top), Offset(x, bottom), paint)
        ..drawLine(Offset(x, top), Offset(x + tick, top), paint)
        ..drawLine(Offset(x, bottom), Offset(x + tick, bottom), paint);
      tp.paint(
        canvas,
        Offset(x - 4 - tp.width, (top + bottom) / 2 - tp.height / 2),
      );
    } else {
      final y = origin.dy - _kRegionPad - away;
      final left = origin.dx + 1;
      final right = origin.dx + _gridWidth - 1;
      canvas
        ..drawLine(Offset(left, y), Offset(right, y), paint)
        ..drawLine(Offset(left, y), Offset(left, y + tick), paint)
        ..drawLine(Offset(right, y), Offset(right, y + tick), paint);
      tp.paint(
        canvas,
        Offset((left + right) / 2 - tp.width / 2, y - 2 - tp.height),
      );
    }
  }

  @override
  bool shouldRepaint(_MarksPainter old) =>
      old.spec != spec ||
      old.labelStyle != labelStyle ||
      old.cellSize != cellSize ||
      old.rowGap != rowGap ||
      old.origin != origin;
}

/// The counting layout for [AreaGridSpec.count]: [count] shapes at [cols]
/// per row, left-aligned, with a shorter last row. Cells are fixed-size
/// (not `Expanded`) so a short final row keeps its objects the same size as
/// the rows above instead of stretching them across the full width.
class _CountGrid extends StatelessWidget {
  const _CountGrid({
    required this.count,
    required this.cols,
    required this.cellSize,
    required this.fill,
    required this.borderColor,
    this.counted = 0,
    this.asking = 0,
    this.ringRows = false,
  });

  final int count;
  final int cols;
  final double cellSize;
  final Color fill;
  final Color borderColor;

  /// The first [counted] objects are green with their counting numbers;
  /// the next [asking] are ringed orange.
  final int counted;
  final int asking;

  /// Ring each full row and leave a gap between rows, so that each reads as
  /// one group. A short last row gets no ring.
  final bool ringRows;

  @override
  Widget build(BuildContext context) {
    final rows = (count + cols - 1) ~/ cols;
    // Ten objects in a row are wider than a phone's picture area; shrink
    // to fit rather than overflow.
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: List.generate(rows, (r) {
          final inThisRow = (count - r * cols).clamp(0, cols);
          final row = Row(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(
              inThisRow,
              // Discrete circles with a gap between them — touching solid
              // squares with faint dividers were near-impossible for a K
              // kid to count.
              (c) {
                final index = r * cols + c;
                final isCounted = index < counted;
                final isAsking = !isCounted && index < counted + asking;
                return Container(
                  width: cellSize,
                  height: cellSize,
                  margin: const EdgeInsets.all(2),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: isCounted
                        ? kStepWorkedSoft
                        : isAsking
                        ? kStepAskingSoft
                        : fill,
                    shape: BoxShape.circle,
                    border: isCounted
                        ? Border.all(color: kStepWorked, width: 2.5)
                        : isAsking
                        ? Border.all(color: kStepAsking, width: 3.5)
                        : Border.all(color: borderColor, width: 1.2),
                  ),
                  child: isCounted
                      ? Text(
                          '${index + 1}',
                          style: const TextStyle(
                            fontSize: 16,
                            height: 1,
                            fontWeight: FontWeight.w800,
                            color: kStepWorkedDeep,
                          ),
                        )
                      : null,
                );
              },
            ),
          );
          if (!ringRows) return row;
          return Container(
            margin: EdgeInsets.only(top: r == 0 ? 0 : 6),
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(cellSize),
              border: Border.all(
                color: inThisRow == cols ? borderColor : Colors.transparent,
                width: 2,
              ),
            ),
            child: row,
          );
        }),
      ),
    );
  }
}
