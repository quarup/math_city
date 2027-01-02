import 'package:flutter/material.dart';
import 'package:math_city/domain/questions/diagram_spec.dart';
import 'package:math_city/presentation/theme/diagram_shading.dart';
import 'package:math_city/presentation/theme/walkthrough_colors.dart';

/// Renders a [FractionBarSpec]: a horizontal bar with `denominator` equal
/// segments, the first `numerator` of which are shaded.
///
/// With [FractionBarSpec.subdivideShaded] set, each shaded segment is
/// split into that many sub-pieces with the first highlighted — the
/// "split 1/n into m parts" picture for fraction ÷ whole. With
/// [FractionBarSpec.bars] > 1 the bar repeats vertically — the "m wholes
/// cut into n pieces each" picture for whole ÷ unit-fraction.
///
/// With [FractionBarSpec.count] set (a walk-through step), the parts being
/// counted are outlined in the asking color and numbered underneath, and
/// the rest are dimmed. On a bar cut into smaller pieces the number under a
/// part is how many pieces it holds. [FractionBarSpec.found] writes what an
/// earlier step worked out on the bar in green, and
/// [FractionBarSpec.sliver] outlines the one small piece of
/// [FractionBarSpec.subdivideShaded]. [FractionBarSpec.working] puts the sum
/// being asked about under the bar instead of the counting numbers, and
/// [FractionBarSpec.against] draws a second bar underneath to compare with.
class FractionBar extends StatelessWidget {
  const FractionBar({
    required this.spec,
    this.height = 56,
    this.numbered = true,
    super.key,
  });

  final FractionBarSpec spec;
  final double height;

  /// Whether the parts being counted carry numbers underneath.
  final bool numbered;

  /// Two bars of the same length, each with its label at the left.
  Widget _pair(BuildContext context, FractionBarSpec a, FractionBarSpec b) {
    final style = Theme.of(
      context,
    ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700);
    Widget row(FractionBarSpec s) => Row(
      // A found value sits above its bar; the label stays beside the bar.
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        SizedBox(
          width: 56,
          height: 44,
          child: Center(child: Text(s.label ?? '', style: style)),
        ),
        Expanded(
          child: FractionBar(
            spec: FractionBarSpec(
              numerator: s.numerator,
              denominator: s.denominator,
              count: s.count,
              found: s.found,
            ),
            height: 44,
            numbered: false,
          ),
        ),
      ],
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [row(a), const SizedBox(height: 12), row(b)],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final shadeColor = spec.readShading
        ? kDiagramShadedFill
        : theme.colorScheme.primary;
    final highlightColor = theme.colorScheme.tertiary;
    final emptyColor = spec.readShading
        ? kDiagramEmptyFill
        : theme.colorScheme.surfaceContainerHighest;
    final borderColor = theme.colorScheme.outline;

    final against = spec.against;
    if (against != null) return _pair(context, spec, against);

    // Stacked bars stay compact so several wholes fit on screen.
    final barHeight = spec.bars > 1 ? 36.0 : height;

    final sliverStroke = markStroke(spec.sliver);

    Widget cell(int i, {required bool shaded}) {
      final sub = spec.subdivideShaded;
      final subAll = spec.subdivideAll;
      Widget? child;
      if (shaded && sub != null) {
        child = Row(
          children: List.generate(sub, (j) {
            return Expanded(
              child: Container(
                decoration: BoxDecoration(
                  // First sub-piece pops: it is the answer 1/(n·m).
                  // Asked about in a step, it takes the asking wash: an
                  // orange outline alone is lost on the yellow fill.
                  color: j == 0
                      ? (spec.sliver == DiagramMark.asking
                            ? kStepAskingSoft
                            : highlightColor)
                      : shadeColor.withValues(alpha: 0.35),
                  border: Border.all(
                    color: j == 0 && sliverStroke != null
                        ? sliverStroke
                        : borderColor.withValues(alpha: 0.7),
                    width: j == 0 && sliverStroke != null ? 3 : 0.8,
                  ),
                ),
              ),
            );
          }),
        );
      } else if (subAll != null) {
        // Equivalence picture: every segment carries the same lighter
        // sub-partition, so the one bar reads as both n/d (heavy lines)
        // and (n·m)/(d·m) (light lines).
        child = Row(
          children: List.generate(subAll, (j) {
            return Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: shaded ? shadeColor : emptyColor,
                  border: Border.all(
                    color: borderColor.withValues(alpha: 0.5),
                    width: 0.8,
                  ),
                ),
              ),
            );
          }),
        );
      }
      final counted =
          spec.count == FractionBarCount.all ||
          (spec.count == FractionBarCount.shaded && shaded);
      final dimmed = spec.count != null && !counted;
      return Expanded(
        child: Container(
          margin: EdgeInsets.only(left: i == 0 ? 0 : 1),
          foregroundDecoration: dimmed
              ? BoxDecoration(
                  color: theme.colorScheme.surface.withValues(alpha: 0.6),
                )
              : null,
          decoration: BoxDecoration(
            color: child != null ? null : (shaded ? shadeColor : emptyColor),
            border: Border.all(
              color: counted ? kStepAsking : borderColor,
              width: counted ? 3 : 1.5,
            ),
            borderRadius: BorderRadius.horizontal(
              left: i == 0 ? const Radius.circular(8) : Radius.zero,
              right: i == spec.denominator - 1
                  ? const Radius.circular(8)
                  : Radius.zero,
            ),
          ),
          child: child,
        ),
      );
    }

    Widget strip() => SizedBox(
      height: barHeight,
      child: Row(
        children: [
          for (var i = 0; i < spec.denominator; i++)
            cell(i, shaded: i < spec.numerator),
        ],
      ),
    );
    // What goes under part [i]: its position, or on a bar cut into smaller
    // pieces how many pieces it holds.
    String numberUnder(int i) {
      final shaded = i < spec.numerator;
      if (spec.count == FractionBarCount.shaded && !shaded) return '';
      final pieces = shaded && spec.subdivideShaded != null
          ? spec.subdivideShaded
          : spec.subdivideAll;
      return '${pieces ?? i + 1}';
    }

    // The sum being asked about, as an orange line of a work board.
    Widget workingLine(String working) => Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 3),
      decoration: BoxDecoration(
        color: kStepAskingSoft,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: kStepAsking, width: 2),
      ),
      child: Text(
        working,
        style: theme.textTheme.headlineSmall?.copyWith(
          color: kStepAskingDeep,
          fontWeight: FontWeight.w700,
        ),
      ),
    );

    // The counting numbers under the parts being counted.
    Widget numbers() => Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        children: [
          for (var i = 0; i < spec.denominator; i++)
            Expanded(
              child: Text(
                numberUnder(i),
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: kStepAskingDeep,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
        ],
      ),
    );
    final found = spec.found;
    final foundStyle = theme.textTheme.titleMedium?.copyWith(
      color: kStepWorkedDeep,
      fontWeight: FontWeight.bold,
    );
    final working = spec.working;
    Widget bar() => !numbered || (spec.count == null && working == null)
        ? strip()
        : Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              strip(),
              if (working == null) numbers() else workingLine(working),
            ],
          );

    if (spec.bars == 1) {
      if (found == null) return bar();
      // The found value sits on a bracket spanning the whole bar.
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(found, style: foundStyle),
          Container(
            height: 7,
            margin: const EdgeInsets.only(top: 2, bottom: 4),
            decoration: const BoxDecoration(
              border: Border(
                top: BorderSide(color: kStepWorked, width: 2.5),
                left: BorderSide(color: kStepWorked, width: 2.5),
                right: BorderSide(color: kStepWorked, width: 2.5),
              ),
            ),
          ),
          bar(),
        ],
      );
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var b = 0; b < spec.bars; b++)
          Padding(
            padding: EdgeInsets.only(top: b == 0 ? 0 : 6),
            child: found == null
                ? bar()
                : Row(
                    children: [
                      Expanded(child: bar()),
                      SizedBox(
                        width: 36,
                        // Large: a tall stack is scaled down to fit.
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            found,
                            style: foundStyle?.copyWith(fontSize: 24),
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
      ],
    );
  }
}
