import 'package:flutter/material.dart';
import 'package:math_city/domain/questions/diagram_spec.dart';
import 'package:math_city/presentation/theme/walkthrough_colors.dart';
import 'package:math_city/presentation/widgets/keep_together.dart';
import 'package:math_city/presentation/widgets/math_text.dart';

/// Renders a [WorkBoardSpec]: the story (if any) in a quiet card, then the
/// lines of working, each on its own row. Orange is the line being asked
/// about, green a line already worked out, as everywhere in a walk-through.
class WorkBoard extends StatelessWidget {
  const WorkBoard({required this.spec, this.maxHeight, super.key});

  final WorkBoardSpec spec;

  /// The height to fit the board in, if known: the story is set as large
  /// as it allows.
  final double? maxHeight;

  /// Story text sizes, best first.
  static const _storySizes = [22.0, 20.0, 18.0, 16.0];

  /// Height of one line of working, its margin included.
  static const _lineHeight = 44.0;

  /// Width the board is laid out to when its parent gives it no bound.
  static const double _naturalWidth = 340;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final given = spec.story;
    final story = given == null ? null : _held(given);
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
                    style: _storyStyle(context, story, width),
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

  /// The largest story text that leaves room for the lines of working.
  TextStyle? _storyStyle(BuildContext context, String story, double width) {
    final base = Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.3);
    final height = maxHeight;
    if (height == null) return base;
    final room = height - spec.lines.length * _lineHeight - 24;
    for (final size in _storySizes) {
      final style = base?.copyWith(fontSize: size);
      final text = TextPainter(
        // Measured with the highlights, which are bold and so wider.
        text: TextSpan(style: style, children: _storySpans(story)),
        textDirection: TextDirection.ltr,
        textScaler: MediaQuery.textScalerOf(context),
      )..layout(maxWidth: width - 24);
      final fits = text.height <= room;
      text.dispose();
      if (fits) return style;
    }
    return base;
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
        child: _lineText(
          line.text,
          theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
            color: markInk(line.mark) ?? theme.colorScheme.onSurface,
          ),
        ),
      ),
    );
  }

  /// A line with a root in it is drawn with the bar over the number, as in
  /// the question.
  Widget _lineText(String text, TextStyle? style) =>
      text.contains('√') || text.contains('∛')
      ? MathText(text, style: style)
      : Text(text, maxLines: 1, style: style);

  /// Sized for the largest story type on the narrowest phone.
  static String _held(String text) =>
      keepEquationsTogether(text, fits: (s) => s.length <= 18);

  /// The story cut at its highlighted pieces.
  List<TextSpan> _storySpans(String story) {
    final cuts = <(int, int)>[];
    for (final piece in spec.storyHighlights) {
      // Found in the text as given; holding equations together moves no
      // character.
      final at = _wholeWordIndex(spec.story!, piece);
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
