import 'package:flutter/material.dart';
import 'package:math_city/domain/questions/diagram_spec.dart';
import 'package:math_city/presentation/theme/walkthrough_colors.dart';

/// Renders a [WorkBoardSpec]: the story (if any) in a quiet card, then the
/// lines of working, each on its own row. Orange is the line being asked
/// about, green a line already worked out, as everywhere in a walk-through.
class WorkBoard extends StatelessWidget {
  const WorkBoard({required this.spec, super.key});

  final WorkBoardSpec spec;

  /// Width the board is laid out to when its parent gives it no bound.
  static const double _naturalWidth = 340;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final story = spec.story;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth.isFinite
            ? constraints.maxWidth.clamp(0.0, 460.0)
            : _naturalWidth;
        return SizedBox(
          width: width,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (story != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text.rich(
                    TextSpan(children: _storySpans(story)),
                    style: theme.textTheme.bodyLarge?.copyWith(height: 1.3),
                  ),
                ),
              if (story != null && spec.lines.isNotEmpty)
                const SizedBox(height: 8),
              for (final line in spec.lines) _line(theme, line),
            ],
          ),
        );
      },
    );
  }

  Widget _line(ThemeData theme, WorkLine line) {
    final asking = line.mark == DiagramMark.asking;
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 2),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: asking ? kStepAskingSoft : null,
        borderRadius: BorderRadius.circular(10),
        border: asking ? Border.all(color: kStepAsking, width: 2) : null,
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          line.text,
          maxLines: 1,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
            color: markInk(line.mark) ?? theme.colorScheme.onSurface,
          ),
        ),
      ),
    );
  }

  /// The story cut at its highlighted pieces.
  List<TextSpan> _storySpans(String story) {
    final cuts = <(int, int)>[];
    for (final piece in spec.storyHighlights) {
      final at = _wholeWordIndex(story, piece);
      if (at < 0) continue;
      final end = at + piece.length;
      if (cuts.any((c) => at < c.$2 && c.$1 < end)) continue;
      cuts.add((at, end));
    }
    cuts.sort((a, b) => a.$1.compareTo(b.$1));
    final spans = <TextSpan>[];
    var from = 0;
    for (final (start, end) in cuts) {
      if (start > from) spans.add(TextSpan(text: story.substring(from, start)));
      spans.add(
        TextSpan(
          text: story.substring(start, end),
          style: const TextStyle(
            fontWeight: FontWeight.w800,
            color: kStepAskingDeep,
            backgroundColor: kStepAskingSoft,
          ),
        ),
      );
      from = end;
    }
    if (from < story.length) spans.add(TextSpan(text: story.substring(from)));
    return spans;
  }

  /// First place [piece] stands in [story] not glued to a digit or letter
  /// ("7" must not light up inside "17"); -1 if nowhere.
  static int _wholeWordIndex(String story, String piece) {
    bool glued(int i) =>
        i >= 0 && i < story.length && RegExp('[0-9A-Za-z]').hasMatch(story[i]);
    var at = story.indexOf(piece);
    while (at >= 0) {
      if (!glued(at - 1) && !glued(at + piece.length)) return at;
      at = story.indexOf(piece, at + 1);
    }
    return -1;
  }
}
