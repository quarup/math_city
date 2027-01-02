import 'package:flutter/material.dart';
import 'package:math_city/domain/questions/diagram_spec.dart';
import 'package:math_city/presentation/theme/walkthrough_colors.dart';
import 'package:math_city/presentation/widgets/speech.dart';

/// Renders a [LengthBarsSpec] as a stack of horizontal bars whose widths
/// are proportional to each row's measured length, so a kid can compare
/// lengths visually instead of doing the comparison in their head from
/// numeric values in the prompt.
class LengthBars extends StatelessWidget {
  const LengthBars({
    required this.spec,
    this.maxBarWidth = 220,
    this.barHeight = 22,
    this.rowGap = 8,
    super.key,
  });

  final LengthBarsSpec spec;
  final double maxBarWidth;
  final double barHeight;
  final double rowGap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final labelStyle =
        theme.textTheme.bodyMedium ?? const TextStyle(fontSize: 14);
    final valueStyle =
        theme.textTheme.labelMedium ?? const TextStyle(fontSize: 12);
    final fill = theme.colorScheme.primary.withValues(alpha: 0.30);
    final edge = theme.colorScheme.onSurface;

    final maxLength = spec.bars.fold<int>(
      1,
      (m, b) => b.length > m ? b.length : m,
    );
    final maxLabelWidth = _maxLabelTextWidth(context, labelStyle);
    final maxValueWidth = _maxValueTextWidth(context, valueStyle);

    // Fit inside the parent: label + longest bar + value must never
    // exceed the available width (fixed widths overflowed narrow screens
    // and clipped the value text to "1…s").
    return LayoutBuilder(
      builder: (context, constraints) {
        var barMax = maxBarWidth;
        if (constraints.maxWidth.isFinite) {
          final avail =
              constraints.maxWidth - maxLabelWidth - 8 - 6 - maxValueWidth;
          if (avail > 40) barMax = avail.clamp(40.0, maxBarWidth);
        }
        final rows = <Widget>[];
        for (var i = 0; i < spec.bars.length; i++) {
          final bar = spec.bars[i];
          final width = (bar.length / maxLength) * barMax;
          rows.add(
            Padding(
              padding: EdgeInsets.only(top: i == 0 ? 0 : rowGap),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: maxLabelWidth + 8,
                    // The gap is on the bar's side: the name is set against
                    // its right edge.
                    child: Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: SpokenLabel(
                        bar.label,
                        style: labelStyle,
                        textAlign: TextAlign.right,
                      ),
                    ),
                  ),
                  Container(
                    width: width,
                    height: barHeight,
                    decoration: BoxDecoration(
                      color: switch (bar.mark) {
                        DiagramMark.none => fill,
                        DiagramMark.asking => kStepAskingSoft,
                        DiagramMark.worked => kStepWorkedSoft,
                      },
                      border: Border.all(
                        color: markStroke(bar.mark) ?? edge,
                        width: bar.mark == DiagramMark.none ? 1.2 : 3,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(left: 6),
                    child: SpokenLabel(
                      '${bar.length} ${spec.unit}',
                      style: _valueStyleFor(bar, valueStyle),
                    ),
                  ),
                ],
              ),
            ),
          );
        }
        // Long names and values can leave no room for even a short bar
        // (a small phone at a large text size): shrink the whole picture
        // then, rather than overflow.
        return FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: rows,
          ),
        );
      },
    );
  }

  /// A marked bar's value is written in its mark's color, bold.
  TextStyle _valueStyleFor(LengthBar bar, TextStyle base) {
    final ink = markInk(bar.mark);
    return ink == null
        ? base
        : base.copyWith(color: ink, fontWeight: FontWeight.bold);
  }

  double _maxValueTextWidth(BuildContext context, TextStyle style) {
    final dir = Directionality.maybeOf(context) ?? TextDirection.ltr;
    var maxWidth = 0.0;
    for (final b in spec.bars) {
      final tp = TextPainter(
        text: TextSpan(
          text: '${b.length} ${spec.unit}',
          style: _valueStyleFor(b, style),
        ),
        textDirection: dir,
        maxLines: 1,
      )..layout();
      if (tp.width > maxWidth) maxWidth = tp.width;
    }
    return maxWidth;
  }

  double _maxLabelTextWidth(BuildContext context, TextStyle style) {
    final dir = Directionality.maybeOf(context) ?? TextDirection.ltr;
    var maxWidth = 0.0;
    for (final b in spec.bars) {
      final tp = TextPainter(
        text: TextSpan(text: b.label, style: style),
        textDirection: dir,
        maxLines: 1,
      )..layout();
      if (tp.width > maxWidth) maxWidth = tp.width;
    }
    return maxWidth;
  }
}
