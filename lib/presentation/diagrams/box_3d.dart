import 'package:flutter/material.dart';
import 'package:math_city/domain/questions/diagram_spec.dart';
import 'package:math_city/presentation/theme/walkthrough_colors.dart';

/// Renders a [Box3DSpec] as an isometric outline of a rectangular
/// prism. Three faces are visible (front, top, right). With
/// [Box3DSpec.showUnitGrid] true, each face is divided into a grid of
/// unit cells so the kid sees unit cubes. With
/// [Box3DSpec.showDimensionLabels] true, three edges are labelled
/// with their integer values.
///
/// In a walk-through step the spec's marks color an edge and its number,
/// the top layer of cubes or the diagonal through the box (orange while
/// asked about, green once worked out), and [Box3DSpec.caption] adds a
/// line of working under the box.
class Box3D extends StatelessWidget {
  const Box3D({required this.spec, this.size = 200, super.key});

  final Box3DSpec spec;
  final double size;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: size,
      height: size + (spec.caption.isEmpty ? 0 : _captionHeight),
      child: CustomPaint(
        painter: _Box3DPainter(
          spec: spec,
          edge: theme.colorScheme.onSurface,
          fill: theme.colorScheme.primary.withValues(alpha: 0.12),
          gridColor: theme.colorScheme.outline.withValues(alpha: 0.6),
          labelStyle:
              (theme.textTheme.bodyMedium ?? const TextStyle(fontSize: 14))
                  .copyWith(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}

/// Room under the box for [Box3DSpec.caption].
const double _captionHeight = 40;

class _Box3DPainter extends CustomPainter {
  _Box3DPainter({
    required this.spec,
    required this.edge,
    required this.fill,
    required this.gridColor,
    required this.labelStyle,
  });

  final Box3DSpec spec;
  final Color edge;
  final Color fill;
  final Color gridColor;
  final TextStyle labelStyle;

  @override
  void paint(Canvas canvas, Size fullSize) {
    // The box keeps its square; a caption sits in the strip under it.
    final size = spec.caption.isEmpty
        ? fullSize
        : Size(fullSize.width, fullSize.height - _captionHeight);
    // Scale unit-cell size so the box fits in the canvas with a small
    // margin. The visible footprint (after isometric projection) is
    // (length + depthOffsetX) wide and (height + depthOffsetY) tall.
    const isoDepth = 0.45;
    final maxW = spec.length + spec.width * isoDepth;
    final maxH = spec.height + spec.width * isoDepth;
    final cell =
        (0.85 *
                (size.width / maxW < size.height / maxH
                    ? size.width / maxW
                    : size.height / maxH))
            .clamp(8.0, 64.0);
    final boxW = cell * spec.length;
    final boxH = cell * spec.height;
    final depthDx = cell * spec.width * isoDepth;
    final depthDy = -cell * spec.width * isoDepth;
    final originX = (size.width - (boxW + depthDx)) / 2;
    // The box's visual height is boxH + |depthDy| and its TOP is the back
    // face, |depthDy| above the front-top edge — so the front-bottom
    // origin sits a full |depthDy| below the centred slot's top + boxH.
    // (Without the -depthDy term the back-top corner pokes off-canvas.)
    final originY = (size.height - (boxH - depthDy)) / 2 + boxH - depthDy;

    // Front-face corners (anchored at origin, going up and right).
    final fbl = Offset(originX, originY);
    final fbr = Offset(originX + boxW, originY);
    final ftl = Offset(originX, originY - boxH);
    final ftr = Offset(originX + boxW, originY - boxH);
    // Back face = front + depth offset.
    final back = Offset(depthDx, depthDy);
    final bbr = fbr + back;
    final btl = ftl + back;
    final btr = ftr + back;

    final stroke = Paint()
      ..color = edge
      ..strokeWidth = 1.6
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round;
    final fillPaint = Paint()..color = fill;
    final grid = Paint()
      ..color = gridColor
      ..strokeWidth = 0.8;

    // Front face fill + outline.
    final front = Path()
      ..moveTo(fbl.dx, fbl.dy)
      ..lineTo(fbr.dx, fbr.dy)
      ..lineTo(ftr.dx, ftr.dy)
      ..lineTo(ftl.dx, ftl.dy)
      ..close();
    canvas
      ..drawPath(front, fillPaint)
      ..drawPath(front, stroke);

    // Top face.
    final top = Path()
      ..moveTo(ftl.dx, ftl.dy)
      ..lineTo(ftr.dx, ftr.dy)
      ..lineTo(btr.dx, btr.dy)
      ..lineTo(btl.dx, btl.dy)
      ..close();
    canvas
      ..drawPath(top, fillPaint)
      ..drawPath(top, stroke);

    // Right face.
    final right = Path()
      ..moveTo(fbr.dx, fbr.dy)
      ..lineTo(ftr.dx, ftr.dy)
      ..lineTo(btr.dx, btr.dy)
      ..lineTo(bbr.dx, bbr.dy)
      ..close();
    canvas
      ..drawPath(right, fillPaint)
      ..drawPath(right, stroke);

    // Walk-through: wash the top layer of cubes (under the gridlines).
    final layerColor = markStroke(spec.topLayerMark);
    if (layerColor != null) {
      final wash = Paint()
        ..color = spec.topLayerMark == DiagramMark.asking
            ? kStepAskingSoft
            : kStepWorkedSoft;
      canvas
        ..drawPath(top, wash)
        ..drawPath(
          Path()
            ..moveTo(ftl.dx, ftl.dy)
            ..lineTo(ftr.dx, ftr.dy)
            ..lineTo(ftr.dx, ftr.dy + cell)
            ..lineTo(ftl.dx, ftl.dy + cell)
            ..close(),
          wash,
        )
        ..drawPath(
          Path()
            ..moveTo(ftr.dx, ftr.dy)
            ..lineTo(btr.dx, btr.dy)
            ..lineTo(btr.dx, btr.dy + cell)
            ..lineTo(ftr.dx, ftr.dy + cell)
            ..close(),
          wash,
        )
        ..drawPath(front, stroke)
        ..drawPath(top, stroke)
        ..drawPath(right, stroke);
    }

    if (spec.showUnitGrid) {
      // Front face gridlines.
      for (var i = 1; i < spec.length; i++) {
        final x = originX + i * cell;
        canvas.drawLine(Offset(x, fbl.dy), Offset(x, ftl.dy), grid);
      }
      for (var j = 1; j < spec.height; j++) {
        final y = originY - j * cell;
        canvas.drawLine(Offset(fbl.dx, y), Offset(fbr.dx, y), grid);
      }
      // Top face gridlines (along length and depth).
      for (var i = 1; i < spec.length; i++) {
        final p1 = ftl + Offset(i * cell, 0);
        final p2 = p1 + back;
        canvas.drawLine(p1, p2, grid);
      }
      for (var j = 1; j < spec.width; j++) {
        final t = j / spec.width;
        final p1 = Offset(ftl.dx + t * depthDx, ftl.dy + t * depthDy);
        final p2 = Offset(ftr.dx + t * depthDx, ftr.dy + t * depthDy);
        canvas.drawLine(p1, p2, grid);
      }
      // Right face gridlines.
      for (var j = 1; j < spec.height; j++) {
        final y = j * cell;
        final p1 = Offset(fbr.dx, fbr.dy - y);
        final p2 = p1 + back;
        canvas.drawLine(p1, p2, grid);
      }
      for (var j = 1; j < spec.width; j++) {
        final t = j / spec.width;
        final p1 = Offset(fbr.dx + t * depthDx, fbr.dy + t * depthDy);
        final p2 = Offset(ftr.dx + t * depthDx, ftr.dy + t * depthDy);
        canvas.drawLine(p1, p2, grid);
      }
    }

    // Walk-through: outline of the top layer (over the gridlines), and
    // its cube count on the top face once worked out.
    if (layerColor != null) {
      canvas.drawPath(
        Path()
          ..moveTo(ftl.dx, ftl.dy + cell)
          ..lineTo(ftr.dx, ftr.dy + cell)
          ..lineTo(btr.dx, btr.dy + cell)
          ..lineTo(btr.dx, btr.dy)
          ..lineTo(btl.dx, btl.dy)
          ..lineTo(ftl.dx, ftl.dy)
          ..close()
          ..moveTo(ftl.dx, ftl.dy)
          ..lineTo(ftr.dx, ftr.dy)
          ..lineTo(btr.dx, btr.dy)
          ..moveTo(ftr.dx, ftr.dy)
          ..lineTo(ftr.dx, ftr.dy + cell),
        Paint()
          ..color = layerColor
          ..strokeWidth = 3
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round,
      );
      final label = spec.topLayerLabel;
      if (label != null) {
        _drawPill(
          canvas,
          label,
          Offset((ftl.dx + btr.dx) / 2, (ftl.dy + btr.dy) / 2),
          spec.topLayerMark,
        );
      }
    }

    // Walk-through: a marked edge is redrawn thick in its mark's color.
    void markEdge(DiagramMark mark, Offset a, Offset b) {
      final color = markStroke(mark);
      if (color == null) return;
      canvas.drawLine(
        a,
        b,
        Paint()
          ..color = color
          ..strokeWidth = 4
          ..strokeCap = StrokeCap.round,
      );
    }

    markEdge(spec.lengthMark, fbl, fbr);
    markEdge(spec.heightMark, fbr, ftr);
    markEdge(spec.widthMark, ftr, btr);

    // Walk-through: the diagonal through the inside of the box, dashed
    // because it is hidden behind the faces.
    final diagonalColor = markStroke(spec.diagonalMark);
    if (diagonalColor != null) {
      final paint = Paint()
        ..color = diagonalColor
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round;
      final span = btr - fbl;
      final dashes = (span.distance / 11).floor().clamp(3, 40);
      for (var i = 0; i < dashes; i++) {
        canvas.drawLine(
          fbl + span * (i / dashes),
          fbl + span * ((i + 0.55) / dashes),
          paint,
        );
      }
      final dot = Paint()..color = diagonalColor;
      canvas
        ..drawCircle(fbl, 4, dot)
        ..drawCircle(btr, 4, dot);
      final label = spec.diagonalLabel;
      if (label != null) {
        // On a narrow box the middle of the diagonal is where the height
        // is written; the label then moves down the line, clear of it.
        final middle = fbl + span * 0.5;
        final nearHeight =
            spec.showDimensionLabels && (middle.dx - (fbr.dx + 18)).abs() < 26;
        _drawPill(
          canvas,
          label,
          nearHeight ? fbl + span * 0.3 : middle,
          spec.diagonalMark,
        );
      }
    }

    if (spec.showDimensionLabels) {
      // A marked number sits a little further out, on a patch of its
      // mark's color, clear of the thick edge and the gridlines.
      // Bottom-front edge label = length. (+8 keeps the glyph inside the
      // canvas now that the box bottom sits at the slot's lower edge.)
      final lengthAt = Offset((fbl.dx + fbr.dx) / 2, fbl.dy + 8);
      if (spec.lengthMark == DiagramMark.none) {
        _drawText(canvas, '${spec.length}', lengthAt);
      } else {
        _drawPill(
          canvas,
          '${spec.length}',
          lengthAt + const Offset(0, 6),
          spec.lengthMark,
        );
      }
      // Front-right vertical edge = height.
      final heightAt = Offset(fbr.dx + 10, (fbr.dy + ftr.dy) / 2);
      if (spec.heightMark == DiagramMark.none) {
        _drawText(canvas, '${spec.height}', heightAt, alignLeft: true);
      } else {
        _drawPill(
          canvas,
          '${spec.height}',
          heightAt + const Offset(8, 0),
          spec.heightMark,
        );
      }
      // Top-back depth label = width.
      final widthAt = Offset(
        (ftr.dx + btr.dx) / 2 + 6,
        (ftr.dy + btr.dy) / 2 - 4,
      );
      if (spec.widthMark == DiagramMark.none) {
        _drawText(canvas, '${spec.width}', widthAt, alignLeft: true);
      } else {
        _drawPill(
          canvas,
          '${spec.width}',
          widthAt + const Offset(10, 8),
          spec.widthMark,
        );
      }
    }

    if (spec.caption.isNotEmpty) {
      final style = labelStyle.copyWith(fontSize: 18);
      final tp = TextPainter(
        text: TextSpan(
          children: [
            for (final piece in spec.caption)
              TextSpan(
                text: piece.text,
                style: style.copyWith(color: markInk(piece.mark) ?? edge),
              ),
          ],
        ),
        textDirection: TextDirection.ltr,
        maxLines: 1,
      )..layout();
      // A long line of working shrinks to the width of the picture.
      final scale = tp.width > fullSize.width ? fullSize.width / tp.width : 1.0;
      canvas
        ..save()
        ..translate(
          (fullSize.width - tp.width * scale) / 2,
          size.height + 10 + (_captionHeight - 10 - tp.height * scale) / 2,
        )
        ..scale(scale);
      tp.paint(canvas, Offset.zero);
      canvas.restore();
    }
  }

  void _drawText(
    Canvas canvas,
    String text,
    Offset pos, {
    bool alignLeft = false,
  }) {
    final tp = TextPainter(
      text: TextSpan(text: text, style: labelStyle),
      textDirection: TextDirection.ltr,
    )..layout();
    final dx = alignLeft ? pos.dx : pos.dx - tp.width / 2;
    tp.paint(canvas, Offset(dx, pos.dy - tp.height / 2));
  }

  /// A walk-through value written over the drawing, on a soft patch of
  /// its mark's color so the lines under it do not cross the digits.
  void _drawPill(Canvas canvas, String text, Offset center, DiagramMark mark) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: labelStyle.copyWith(color: markInk(mark), fontSize: 15),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final patch = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: center,
        width: tp.width + 10,
        height: tp.height + 2,
      ),
      const Radius.circular(6),
    );
    canvas
      ..drawRRect(
        patch,
        Paint()
          ..color = mark == DiagramMark.asking
              ? kStepAskingSoft
              : kStepWorkedSoft,
      )
      ..drawRRect(
        patch,
        Paint()
          ..color = markStroke(mark) ?? edge
          ..style = PaintingStyle.stroke,
      );
    tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2));
  }

  @override
  bool shouldRepaint(_Box3DPainter old) =>
      old.spec != spec ||
      old.edge != edge ||
      old.fill != fill ||
      old.gridColor != gridColor;
}
