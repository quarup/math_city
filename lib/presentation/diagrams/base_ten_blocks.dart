import 'package:flutter/material.dart';
import 'package:math_city/domain/questions/diagram_spec.dart';
import 'package:math_city/presentation/theme/walkthrough_colors.dart';

/// Renders a [BaseTenBlocksSpec] as a row of Diene's-style base-ten
/// blocks: hundreds-flats on the left, tens-rods in the middle,
/// ones-cubes on the right. Each block is drawn outline-only with a
/// light fill and an internal grid so the kid sees 1/10/100 scale.
///
/// In a walk-through step each kind of block takes its mark's color
/// (orange while asked about, green once counted) and its label is
/// written under the group.
class BaseTenBlocks extends StatelessWidget {
  const BaseTenBlocks({required this.spec, this.cellSize = 13, super.key});

  final BaseTenBlocksSpec spec;
  final double cellSize;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final edge = theme.colorScheme.onSurface;
    final fill = theme.colorScheme.primary.withValues(alpha: 0.45);
    final inWalkthrough =
        spec.hundredsMark != DiagramMark.none ||
        spec.tensMark != DiagramMark.none ||
        spec.onesMark != DiagramMark.none;
    if (inWalkthrough) {
      // One group per kind of block, each with a label row under it (kept
      // even when blank, so the groups stay lined up).
      Widget group(
        int count,
        DiagramMark mark,
        String? label,
        Widget Function(Color edge, Color fill) block, {
        int crossed = 0,
      }) {
        final groupEdge = markStroke(mark) ?? edge;
        final groupFill = switch (mark) {
          DiagramMark.none => fill,
          DiagramMark.asking => kStepAskingSoft,
          DiagramMark.worked => kStepWorkedSoft,
        };
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.end,
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var i = 0; i < count; i++)
                  if (i < count - crossed)
                    block(groupEdge, groupFill)
                  else
                    CustomPaint(
                      foregroundPainter: _CrossPainter(edge),
                      child: Opacity(opacity: 0.35, child: block(edge, fill)),
                    ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              label ?? '',
              style: theme.textTheme.titleMedium?.copyWith(
                color: markInk(mark),
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        );
      }

      final thick = cellSize >= 10 ? 2.0 : 1.0;
      return Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.end,
        spacing: 16,
        runSpacing: 8,
        children: [
          if (spec.hundreds > 0)
            group(
              spec.hundreds,
              spec.hundredsMark,
              spec.hundredsLabel,
              (e, f) => _Flat(
                cellSize: cellSize,
                edge: e,
                fill: f,
                strokeWidth: spec.hundredsMark == DiagramMark.none ? 1 : thick,
              ),
            ),
          if (spec.tens > 0)
            group(
              spec.tens,
              spec.tensMark,
              spec.tensLabel,
              (e, f) => _Rod(
                cellSize: cellSize,
                edge: e,
                fill: f,
                strokeWidth: spec.tensMark == DiagramMark.none ? 1 : thick,
              ),
              crossed: spec.tensCrossed,
            ),
          if (spec.ones > 0)
            group(
              spec.ones,
              spec.onesMark,
              spec.onesLabel,
              (e, f) => _Unit(
                cellSize: cellSize,
                edge: e,
                fill: f,
                strokeWidth: spec.onesMark == DiagramMark.none ? 1 : thick,
              ),
            ),
        ],
      );
    }
    final children = <Widget>[
      for (var i = 0; i < spec.hundreds; i++)
        _Flat(cellSize: cellSize, edge: edge, fill: fill),
      for (var i = 0; i < spec.tens; i++)
        _Rod(cellSize: cellSize, edge: edge, fill: fill),
      for (var i = 0; i < spec.ones; i++)
        _Unit(cellSize: cellSize, edge: edge, fill: fill),
    ];
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.end,
      spacing: 8,
      runSpacing: 8,
      children: children,
    );
  }
}

/// An X over a block that was taken away.
class _CrossPainter extends CustomPainter {
  const _CrossPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    // Square arms at the middle: corner to corner of a tall thin rod reads
    // as one line.
    final arm = size.shortestSide;
    final c = size.center(Offset.zero);
    canvas
      ..drawLine(c + Offset(-arm, -arm), c + Offset(arm, arm), paint)
      ..drawLine(c + Offset(-arm, arm), c + Offset(arm, -arm), paint);
  }

  @override
  bool shouldRepaint(_CrossPainter old) => old.color != color;
}

class _Flat extends StatelessWidget {
  const _Flat({
    required this.cellSize,
    required this.edge,
    required this.fill,
    this.strokeWidth = 1,
  });

  final double cellSize;
  final Color edge;
  final Color fill;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: cellSize * 10,
      height: cellSize * 10,
      child: CustomPaint(
        painter: _GridPainter(
          cols: 10,
          rows: 10,
          cellSize: cellSize,
          edge: edge,
          fill: fill,
          strokeWidth: strokeWidth,
        ),
      ),
    );
  }
}

class _Rod extends StatelessWidget {
  const _Rod({
    required this.cellSize,
    required this.edge,
    required this.fill,
    this.strokeWidth = 1,
  });

  final double cellSize;
  final Color edge;
  final Color fill;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: cellSize,
      height: cellSize * 10,
      child: CustomPaint(
        painter: _GridPainter(
          cols: 1,
          rows: 10,
          cellSize: cellSize,
          edge: edge,
          fill: fill,
          strokeWidth: strokeWidth,
        ),
      ),
    );
  }
}

class _Unit extends StatelessWidget {
  const _Unit({
    required this.cellSize,
    required this.edge,
    required this.fill,
    this.strokeWidth = 1,
  });

  final double cellSize;
  final Color edge;
  final Color fill;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: cellSize,
      height: cellSize,
      child: CustomPaint(
        painter: _GridPainter(
          cols: 1,
          rows: 1,
          cellSize: cellSize,
          edge: edge,
          fill: fill,
          strokeWidth: strokeWidth,
        ),
      ),
    );
  }
}

class _GridPainter extends CustomPainter {
  _GridPainter({
    required this.cols,
    required this.rows,
    required this.cellSize,
    required this.edge,
    required this.fill,
    this.strokeWidth = 1,
  });

  final int cols;
  final int rows;
  final double cellSize;
  final Color edge;
  final Color fill;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final fillPaint = Paint()..color = fill;
    final strokePaint = Paint()
      ..color = edge
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;
    final rect = Rect.fromLTWH(0, 0, size.width, size.height);
    canvas
      ..drawRect(rect, fillPaint)
      ..drawRect(rect, strokePaint);

    // Interior gridlines — only if the block has more than one cell.
    if (cols > 1 || rows > 1) {
      for (var c = 1; c < cols; c++) {
        final x = c * cellSize;
        canvas.drawLine(Offset(x, 0), Offset(x, size.height), strokePaint);
      }
      for (var r = 1; r < rows; r++) {
        final y = r * cellSize;
        canvas.drawLine(Offset(0, y), Offset(size.width, y), strokePaint);
      }
    }
  }

  @override
  bool shouldRepaint(_GridPainter old) =>
      old.cols != cols ||
      old.rows != rows ||
      old.cellSize != cellSize ||
      old.edge != edge ||
      old.fill != fill ||
      old.strokeWidth != strokeWidth;
}
