import 'package:flutter/material.dart';
import 'package:math_city/domain/questions/diagram_spec.dart';
import 'package:math_city/presentation/theme/diagram_shading.dart';
import 'package:math_city/presentation/theme/walkthrough_colors.dart';

/// Renders a [PercentGridSpec] as a 10×10 grid of cells with the first
/// [PercentGridSpec.shadedCount] cells filled in row-major order.
/// Used for `percent_intro` to make the meaning "N out of 100" visually
/// concrete.
class PercentGrid extends StatelessWidget {
  const PercentGrid({required this.spec, this.cellSize = 18, super.key});

  static const _gridSide = 10;

  final PercentGridSpec spec;
  final double cellSize;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const shadedColor = kDiagramShadedFill;
    const emptyColor = kDiagramEmptyFill;
    final borderColor = theme.colorScheme.outline;

    final grid = SizedBox(
      width: cellSize * _gridSide,
      height: cellSize * _gridSide,
      child: Column(
        children: List.generate(_gridSide, (r) {
          return Expanded(
            child: Row(
              children: List.generate(_gridSide, (c) {
                final index = r * _gridSide + c;
                final shaded = index < spec.shadedCount;
                return Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: shaded ? shadedColor : emptyColor,
                      border: Border.all(color: borderColor, width: 0.6),
                    ),
                  ),
                );
              }),
            ),
          );
        }),
      ),
    );

    final fullRows = spec.shadedCount ~/ _gridSide;
    final rest = spec.shadedCount % _gridSide;
    final rowsColor = fullRows > 0 ? markStroke(spec.fullRowsMark) : null;
    final restColor = rest > 0 ? markStroke(spec.lastRowMark) : null;
    final totalColor = markStroke(spec.totalMark);
    if (rowsColor == null && restColor == null && totalColor == null) {
      return grid;
    }

    // Walk-through: outline the part a step is about and write its count
    // beside it (under the grid for the whole 100).
    const side = 34.0;
    final noteStyle = (theme.textTheme.titleSmall ?? const TextStyle())
        .copyWith(
          fontSize: 15,
          fontWeight: FontWeight.w800,
        );
    Widget outline(Rect r, Color color) => Positioned.fromRect(
      rect: r,
      child: IgnorePointer(
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border.all(color: color, width: 3),
          ),
        ),
      ),
    );
    Widget note(double centerY, String text, DiagramMark mark) => Positioned(
      left: side + cellSize * _gridSide + 5,
      top: centerY - 11,
      height: 22,
      child: Center(
        child: Text(text, style: noteStyle.copyWith(color: markInk(mark))),
      ),
    );
    String value(DiagramMark mark, int n) =>
        mark == DiagramMark.worked ? '$n' : '?';
    final gridSize = cellSize * _gridSide;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          // Equal margins keep the grid centered; the right one holds the
          // counts.
          width: gridSize + 2 * side,
          height: gridSize,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(left: side, top: 0, child: grid),
              if (totalColor != null)
                outline(Rect.fromLTWH(side, 0, gridSize, gridSize), totalColor),
              if (rowsColor != null) ...[
                outline(
                  Rect.fromLTWH(side, 0, gridSize, fullRows * cellSize),
                  rowsColor,
                ),
                note(
                  fullRows * cellSize / 2,
                  value(spec.fullRowsMark, fullRows * _gridSide),
                  spec.fullRowsMark,
                ),
              ],
              if (restColor != null) ...[
                outline(
                  Rect.fromLTWH(
                    side,
                    fullRows * cellSize,
                    rest * cellSize,
                    cellSize,
                  ),
                  restColor,
                ),
                note(
                  (fullRows + 0.5) * cellSize,
                  value(spec.lastRowMark, rest),
                  spec.lastRowMark,
                ),
              ],
            ],
          ),
        ),
        if (totalColor != null)
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(
              spec.totalMark == DiagramMark.worked
                  ? '100 squares'
                  : '? squares',
              style: noteStyle.copyWith(color: markInk(spec.totalMark)),
            ),
          ),
      ],
    );
  }
}
