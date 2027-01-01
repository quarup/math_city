import 'package:flutter/material.dart';
import 'package:math_city/domain/questions/diagram_spec.dart';
import 'package:math_city/presentation/theme/walkthrough_colors.dart';
import 'package:math_city/presentation/widgets/speech.dart';

/// Renders a [PictureGraphSpec]: title on top, one row per category
/// (row label on the left + icons stacked horizontally), and a "key"
/// line below the graph when [PictureGraphSpec.scale] > 1.
///
/// Walk-through states (plan.md Phase 15): a marked row is boxed (orange
/// = being counted, green = counted) with its note at the end of the row,
/// the key can be boxed the same way, and one line of working
/// ([PictureGraphSpec.footer]) sits under the graph.
class PictureGraph extends StatelessWidget {
  const PictureGraph({required this.spec, super.key});

  final PictureGraphSpec spec;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final titleStyle =
        (theme.textTheme.titleSmall ?? const TextStyle(fontSize: 13)).copyWith(
          fontWeight: FontWeight.bold,
        );
    final labelStyle =
        theme.textTheme.labelMedium ?? const TextStyle(fontSize: 12);
    // letterSpacing keeps a visible gap between icons — some emoji
    // advance widths are tighter than the glyph, so repeated icons
    // (rain clouds, dog ears) touched and became uncountable.
    const iconStyle = TextStyle(fontSize: 20, letterSpacing: 6);

    DiagramMark rowMark(int i) =>
        i < spec.rowMarks.length ? spec.rowMarks[i] : DiagramMark.none;
    String rowNote(int i) => i < spec.rowNotes.length ? spec.rowNotes[i] : '';
    final walking = spec.rowMarks.isNotEmpty || spec.rowNotes.isNotEmpty;
    final hasNotes = spec.rowNotes.any((n) => n.isNotEmpty);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          SpokenLabel(spec.title, style: titleStyle),
          const SizedBox(height: 8),
          Table(
            defaultVerticalAlignment: TableCellVerticalAlignment.middle,
            columnWidths: {
              0: const IntrinsicColumnWidth(),
              1: const FlexColumnWidth(),
              if (hasNotes) 2: const IntrinsicColumnWidth(),
            },
            children: List.generate(spec.rowLabels.length, (i) {
              final iconCount = spec.values[i] ~/ spec.scale;
              final mark = rowMark(i);
              return TableRow(
                decoration: _markBox(mark),
                children: [
                  Padding(
                    // Inside a walk-through every row is inset the same,
                    // so the labels stay lined up and clear of the box.
                    padding: EdgeInsets.fromLTRB(walking ? 8 : 0, 4, 12, 4),
                    child: SpokenLabel(spec.rowLabels[i], style: labelStyle),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Text(spec.icons[i] * iconCount, style: iconStyle),
                  ),
                  if (hasNotes)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(4, 0, 10, 0),
                      child: Text(
                        rowNote(i),
                        textAlign: TextAlign.end,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: markInk(mark),
                        ),
                      ),
                    ),
                ],
              );
            }),
          ),
          if (spec.scale > 1) ...[
            const SizedBox(height: 6),
            DecoratedBox(
              decoration: _markBox(spec.keyMark) ?? const BoxDecoration(),
              child: Padding(
                padding: spec.keyMark == DiagramMark.none
                    ? EdgeInsets.zero
                    : const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: SpokenLabel(
                  'Each picture = ${spec.scale}',
                  style: labelStyle.copyWith(
                    fontStyle: FontStyle.italic,
                    color: markInk(spec.keyMark),
                    fontWeight: spec.keyMark == DiagramMark.none
                        ? null
                        : FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
          if (spec.footer.isNotEmpty) ...[
            const SizedBox(height: 8),
            DecoratedBox(
              decoration: _markBox(spec.footerMark) ?? const BoxDecoration(),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                child: Text(
                  spec.footer,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: markInk(spec.footerMark),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// The box around a marked part: soft wash, 2 dp outline. Null for
/// [DiagramMark.none].
BoxDecoration? _markBox(DiagramMark mark) {
  final stroke = markStroke(mark);
  if (stroke == null) return null;
  return BoxDecoration(
    color: mark == DiagramMark.asking ? kStepAskingSoft : kStepWorkedSoft,
    border: Border.all(color: stroke, width: 2),
    borderRadius: BorderRadius.circular(8),
  );
}
