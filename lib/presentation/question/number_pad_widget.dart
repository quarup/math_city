import 'dart:math';

import 'package:flutter/material.dart';

/// On-screen number pad for numeric answer entry.
///
/// Displays the current input and a submit button. The caller receives the
/// submitted string via [onSubmit]; empty input is ignored.
///
/// [extraChars]: optional non-digit characters the answer may contain
/// (e.g. `/` for fractions, `:` for time). Each is rendered as a button
/// above the digit grid. Pass an empty list (the default) to keep the pad
/// digits-only — important so younger players doing pure arithmetic don't
/// see symbols that don't belong to their question type.
///
/// [fill] is the pad for a phone on its side: it takes the height it is
/// given instead of its natural 4 × 60 dp, and the extra characters stand
/// in a column beside the digits rather than in a row above them, so a
/// 340 dp pane holds the whole pad with keys a thumb can hit. Given more
/// room than that (a tablet on its side), it stops growing at
/// [kMaxFillKeyWidth] × [kMaxFillKeyHeight] per key and sits centred in
/// the pane instead, with digits that grow with the key.
class NumberPadWidget extends StatefulWidget {
  const NumberPadWidget({
    required this.onSubmit,
    this.extraChars = const [],
    this.fill = false,
    this.onKey,
    super.key,
  });

  /// Keys only, no answer field: each press is handed to [onKey] and the
  /// pad keeps no input of its own. For a walk-through step, where what is
  /// typed lands somewhere else (boxes on the sum, the two-box fraction)
  /// and the screen decides when it is complete.
  const NumberPadWidget.keys({
    required void Function(String key) this.onKey,
    this.extraChars = const [],
    this.fill = false,
    super.key,
  }) : onSubmit = _ignore;

  static void _ignore(String _) {}

  /// The key that deletes, as [onKey] reports it.
  static const String backKey = 'back';

  /// The check key, as [onKey] reports it.
  static const String submitKey = 'submit';

  final void Function(String value) onSubmit;

  /// When set the pad is keys only: a digit or extra character as itself,
  /// [backKey], or [submitKey].
  final void Function(String key)? onKey;
  final List<String> extraChars;
  final bool fill;

  @override
  State<NumberPadWidget> createState() => _NumberPadWidgetState();
}

/// [input] with [key] typed after it, as a calculator shows it: a digit
/// after a lone `0` replaces it. A run of leading zeros therefore never
/// uses up the length limit and cuts off the digits that matter
/// (`000000035` is `35`, not `00000003`). `0.05` and `3:05` keep theirs.
String appendNumberKey(String input, String key) {
  final replacesZero =
      _loneZero.hasMatch(input) &&
      key.length == 1 &&
      '0123456789'.contains(key);
  return replacesZero
      ? input.substring(0, input.length - 1) + key
      : input + key;
}

final _loneZero = RegExp(r'(?<![\d.,:])0$');

class _NumberPadWidgetState extends State<NumberPadWidget> {
  String _input = '';

  // 8 covers the worst case in v1: a mixed-number answer with a 2-digit
  // whole part and a 2-digit denominator, e.g. `12 3/12`. (3-digit/3-digit
  // fractions like `100/123` and `12:55` times fit in 7.)
  static const _maxLength = 8;

  bool get _keysOnly => widget.onKey != null;

  void _append(String c) {
    if (_keysOnly) return widget.onKey!(c);
    // Mixed-number separator: only one space allowed, and only after a digit.
    // Stops the silent double-press footgun and the "leading space" mistake.
    if (c == ' ' && (_input.isEmpty || _input.endsWith(' '))) return;
    final next = appendNumberKey(_input, c);
    if (next.length > _maxLength) return;
    setState(() => _input = next);
  }

  void _backspace() {
    if (_keysOnly) return widget.onKey!(NumberPadWidget.backKey);
    if (_input.isEmpty) return;
    setState(() => _input = _input.substring(0, _input.length - 1));
  }

  void _submit() {
    if (_keysOnly) return widget.onKey!(NumberPadWidget.submitKey);
    if (_input.isEmpty) return;
    widget.onSubmit(_input);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (widget.fill) return _fillLayout(theme);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (!_keysOnly) ...[
          _InputDisplay(input: _input, theme: theme),
          const SizedBox(height: 12),
        ],
        if (widget.extraChars.isNotEmpty) ...[
          _ExtraCharsRow(chars: widget.extraChars, onTap: _append),
          const SizedBox(height: 4),
        ],
        _PadGrid(onDigit: _append, onBackspace: _backspace, onSubmit: _submit),
      ],
    );
  }

  /// The side layout: the display on top, then four rows that share the
  /// rest of the height — digits in three columns, the extra characters
  /// in one more column (two when there are more than four).
  ///
  /// The pad takes the whole pane up to [kMaxFillKeyWidth] ×
  /// [kMaxFillKeyHeight] per key, then holds that size and centres itself:
  /// a phone's 320 dp sheet is under the cap, so it is laid out exactly
  /// as if there were none, while a tablet's ~500 × 700 dp pane no longer
  /// stretches each key into a 160 dp ring around a 24 sp digit. The
  /// display shares the pad's width, so it is capped with it.
  Widget _fillLayout(ThemeData theme) {
    final extras = widget.extraChars;
    final symbolColumns = extras.isEmpty ? 0 : (extras.length > 4 ? 2 : 1);
    final columns = 3 + symbolColumns;

    return LayoutBuilder(
      builder: (context, constraints) {
        final padWidth = min(
          constraints.maxWidth,
          columns * (kMaxFillKeyWidth + 2 * _fillKeyPadding),
        );
        final displayHeight = _keysOnly
            ? 0.0
            : _fillDisplayHeight + _fillDisplayGap;
        final padHeight = min(
          constraints.maxHeight,
          displayHeight + _fillRows * (kMaxFillKeyHeight + 2 * _fillKeyPadding),
        );
        final keyHeight =
            (padHeight - displayHeight) / _fillRows - 2 * _fillKeyPadding;
        // A phone's keys are 54 dp tall under a 24 sp digit; bigger keys
        // get a bigger digit in that proportion, never a smaller one.
        final scale = max<double>(1, keyHeight / _phoneFillKeyHeight);
        final digitStyle = _scaled(theme.textTheme.headlineSmall, scale);
        final symbolStyle = _scaled(
          theme.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
          scale,
        );
        final iconSize = scale == 1.0 ? null : _phoneFillIconSize * scale;

        Widget cell(Widget child) => Expanded(
          child: Padding(
            padding: const EdgeInsets.all(_fillKeyPadding),
            child: child,
          ),
        );
        Widget symbol(int i) {
          if (i >= extras.length) return const SizedBox.shrink();
          final c = extras[i];
          return _DigitButton(
            label: c == ' ' ? 'and' : c,
            onTap: () => _append(c),
            textStyle: symbolStyle,
            expand: true,
          );
        }

        Widget row(List<Widget> keys, int r) => Expanded(
          child: Row(
            children: [
              for (final k in keys) cell(k),
              for (var c = 0; c < symbolColumns; c++) cell(symbol(r + 4 * c)),
            ],
          ),
        );

        const rows = [
          ['7', '8', '9'],
          ['4', '5', '6'],
          ['1', '2', '3'],
        ];
        return Center(
          child: SizedBox(
            width: padWidth,
            height: padHeight,
            child: Column(
              children: [
                if (!_keysOnly) ...[
                  _InputDisplay(
                    input: _input,
                    theme: theme,
                    height: _fillDisplayHeight,
                  ),
                  const SizedBox(height: _fillDisplayGap),
                ],
                for (final (r, digits) in rows.indexed)
                  row([
                    for (final d in digits)
                      _DigitButton(
                        label: d,
                        onTap: () => _append(d),
                        textStyle: digitStyle,
                        expand: true,
                      ),
                  ], r),
                row([
                  _ActionButton(
                    icon: Icons.backspace_outlined,
                    color: theme.colorScheme.errorContainer,
                    iconColor: theme.colorScheme.onErrorContainer,
                    iconSize: iconSize,
                    onTap: _backspace,
                    expand: true,
                  ),
                  _DigitButton(
                    label: '0',
                    onTap: () => _append('0'),
                    textStyle: digitStyle,
                    expand: true,
                  ),
                  _ActionButton(
                    icon: Icons.check_rounded,
                    color: theme.colorScheme.primaryContainer,
                    iconColor: theme.colorScheme.onPrimaryContainer,
                    iconSize: iconSize,
                    onTap: _submit,
                    expand: true,
                  ),
                ], 3),
              ],
            ),
          ),
        );
      },
    );
  }

  static TextStyle? _scaled(TextStyle? style, double scale) {
    final size = style?.fontSize;
    if (scale == 1.0 || size == null) return style;
    return style!.copyWith(fontSize: size * scale);
  }
}

/// The largest a key gets in the [NumberPadWidget.fill] layout, so a
/// tablet's pane holds a pad of pills like a phone's rather than a grid
/// of rings. Width × height, before the 4 dp of padding on every side.
const double kMaxFillKeyWidth = 104;
const double kMaxFillKeyHeight = 72;

const double _fillKeyPadding = 4;
const double _fillDisplayHeight = 52;
const double _fillDisplayGap = 4;
const int _fillRows = 4;

/// What a Pixel 7's 320 dp keypad sheet gives each key: the reference
/// height for the digit's 24 sp, which grows with the key above this.
const double _phoneFillKeyHeight = 54;
const double _phoneFillIconSize = 24;

// ---------------------------------------------------------------------------
// Extra-chars row (only shown when needed)
// ---------------------------------------------------------------------------

class _ExtraCharsRow extends StatelessWidget {
  const _ExtraCharsRow({required this.chars, required this.onTap});

  final List<String> chars;
  final void Function(String) onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (final c in chars)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: SizedBox(
              width: 80,
              child: _DigitButton(
                // Space is invisible on a button; show "and" so the mixed-
                // number separator key reads clearly to a kid.
                label: c == ' ' ? 'and' : c,
                onTap: () => onTap(c),
                // Symbol glyphs (especially '.') are much smaller than
                // digits at the default size — bump them so the decimal
                // point key doesn't read as an empty pill.
                textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

// ---------------------------------------------------------------------------
// Input display
// ---------------------------------------------------------------------------

class _InputDisplay extends StatelessWidget {
  const _InputDisplay({
    required this.input,
    required this.theme,
    this.height = 64,
  });

  final String input;
  final ThemeData theme;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      alignment: Alignment.center,
      child: Text(
        // The mixed-number separator is stored as ' ' so the parser handles
        // it, but rendered as " and " so the player visually matches the
        // prompt's phrasing ("Write 1 and 3/4 as ...").
        input.isEmpty ? '?' : input.replaceAll(' ', ' and '),
        style: theme.textTheme.displaySmall?.copyWith(
          fontWeight: FontWeight.bold,
          color: input.isEmpty
              ? theme.colorScheme.onSurfaceVariant
              : theme.colorScheme.onSurface,
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Pad grid  (3 × 4 calculator layout)
// ---------------------------------------------------------------------------
//   7  8  9
//   4  5  6
//   1  2  3
//   ⌫  0  ✓

class _PadGrid extends StatelessWidget {
  const _PadGrid({
    required this.onDigit,
    required this.onBackspace,
    required this.onSubmit,
  });

  final void Function(String) onDigit;
  final VoidCallback onBackspace;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    const rows = [
      ['7', '8', '9'],
      ['4', '5', '6'],
      ['1', '2', '3'],
    ];
    return Column(
      children: [
        for (final row in rows) _buildRow(context, row),
        _buildBottomRow(context),
      ],
    );
  }

  Widget _buildRow(BuildContext context, List<String> digits) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      children: digits
          .map(
            (d) => Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: _DigitButton(label: d, onTap: () => onDigit(d)),
              ),
            ),
          )
          .toList(),
    ),
  );

  Widget _buildBottomRow(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: _ActionButton(
                icon: Icons.backspace_outlined,
                color: theme.colorScheme.errorContainer,
                iconColor: theme.colorScheme.onErrorContainer,
                onTap: onBackspace,
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: _DigitButton(label: '0', onTap: () => onDigit('0')),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: _ActionButton(
                icon: Icons.check_rounded,
                color: theme.colorScheme.primaryContainer,
                iconColor: theme.colorScheme.onPrimaryContainer,
                onTap: onSubmit,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DigitButton extends StatelessWidget {
  const _DigitButton({
    required this.label,
    required this.onTap,
    this.textStyle,
    this.expand = false,
  });

  final String label;
  final VoidCallback onTap;
  final TextStyle? textStyle;

  /// Fill the cell the pad gives it instead of the standard 60 dp.
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      height: expand ? double.infinity : 60,
      width: expand ? double.infinity : null,
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          textStyle: textStyle ?? theme.textTheme.headlineSmall,
          padding: EdgeInsets.zero,
        ),
        child: Text(label),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.color,
    required this.iconColor,
    required this.onTap,
    this.iconSize,
    this.expand = false,
  });

  final IconData icon;
  final Color color;
  final Color iconColor;
  final VoidCallback onTap;

  /// Null keeps the icon theme's size.
  final double? iconSize;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: expand ? double.infinity : 60,
      width: expand ? double.infinity : null,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          padding: EdgeInsets.zero,
        ),
        child: Icon(icon, color: iconColor, size: iconSize),
      ),
    );
  }
}
