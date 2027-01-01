import 'dart:math';

import 'package:flutter/material.dart';
import 'package:math_city/presentation/theme/app_palette.dart';

const _words = [
  'zero',
  'one',
  'two',
  'three',
  'four',
  'five',
  'six',
  'seven',
  'eight',
  'nine',
];

/// Asks a grown-up to type three numbers that are written as words,
/// before anything that leaves the app (a website, the mail app). A math
/// problem would be no gate here: the players are learning to solve them.
/// Resolves true once the numbers are typed right, false on Cancel.
Future<bool> showGrownUpGate(
  BuildContext context, {
  required String title,
  Random? random,
}) async {
  final passed = await showDialog<bool>(
    context: context,
    builder: (_) => _GateDialog(title: title, random: random ?? Random()),
  );
  return passed ?? false;
}

class _GateDialog extends StatefulWidget {
  const _GateDialog({required this.title, required this.random});

  final String title;
  final Random random;

  @override
  State<_GateDialog> createState() => _GateDialogState();
}

class _GateDialogState extends State<_GateDialog> {
  static const _length = 3;

  late List<int> _wanted = _draw();
  final _typed = <int>[];
  bool _missed = false;

  List<int> _draw() => [
    for (var i = 0; i < _length; i++) 1 + widget.random.nextInt(9),
  ];

  void _press(int digit) {
    setState(() => _typed.add(digit));
    if (_typed.length < _length) return;
    var right = true;
    for (var i = 0; i < _length; i++) {
      right = right && _typed[i] == _wanted[i];
    }
    if (right) {
      Navigator.of(context).pop(true);
      return;
    }
    // Wrong: new numbers, so tapping around does not get through.
    setState(() {
      _typed.clear();
      _wanted = _draw();
      _missed = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = theme.extension<AppPalette>()!;
    return AlertDialog(
      title: Text(widget.title),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 320),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _missed
                    ? 'Not quite. Ask a grown-up to type these numbers.'
                    : 'Ask a grown-up. Type these numbers to continue.',
              ),
              const SizedBox(height: 12),
              Text(
                _wanted.map((d) => _words[d]).join(', '),
                key: const ValueKey('gate-words'),
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < _length; i++)
                    Container(
                      width: 40,
                      height: 46,
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: theme.colorScheme.outlineVariant,
                          width: 1.5,
                        ),
                      ),
                      child: Text(
                        i < _typed.length ? '${_typed[i]}' : '',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final d in const [1, 2, 3, 4, 5, 6, 7, 8, 9, 0])
                    SizedBox(
                      width: 48,
                      height: 44,
                      child: OutlinedButton(
                        onPressed: () => _press(d),
                        style: OutlinedButton.styleFrom(
                          padding: EdgeInsets.zero,
                          foregroundColor: palette.brandTealDeep,
                          textStyle: theme.textTheme.titleMedium,
                        ),
                        child: Text('$d'),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
      ],
    );
  }
}
