import 'dart:async';

import 'package:flutter/material.dart';
import 'package:math_city/domain/city/building_type.dart';
import 'package:math_city/domain/city/demolition.dart';
import 'package:math_city/domain/city/warning_fix.dart';
import 'package:math_city/presentation/city/letter_overlay.dart';
import 'package:math_city/presentation/theme/app_palette.dart';
import 'package:math_city/presentation/widgets/coin_icon.dart';

/// How long *Hold to take down* has to be held. Long enough that a kid
/// tapping through without reading never gets there.
const kHoldToDemolish = Duration(milliseconds: 1500);

/// Asks before taking [type] down. The big green button keeps the building;
/// taking it down needs a press and hold. Resolves to true only for that.
///
/// [lostService] is the gating service the town would run short of, if any
/// (`serviceLostWithout`).
Future<bool> showDemolishSheet(
  BuildContext context, {
  required BuildingType type,
  String? lostService,
}) async =>
    await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      // A finger sliding off the hold button must not fling the sheet away.
      enableDrag: false,
      constraints: const BoxConstraints(maxWidth: 440),
      builder: (_) => DemolishSheet(type: type, lostService: lostService),
    ) ??
    false;

class DemolishSheet extends StatelessWidget {
  const DemolishSheet({required this.type, this.lostService, super.key});

  final BuildingType type;
  final String? lostService;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = theme.extension<AppPalette>()!;
    final body = theme.textTheme.bodyLarge;
    const bold = TextStyle(fontWeight: FontWeight.bold);
    final homes = type.populationContribution;
    final service = lostService;
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                SizedBox(
                  width: 92,
                  height: 72,
                  child: TrimmedSprite(
                    asset: 'assets/buildings/${type.id}_v1.png',
                    fallback: Text(
                      type.emoji,
                      style: const TextStyle(fontSize: 44),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    'Take down this ${type.name.toLowerCase()}?',
                    style: theme.textTheme.titleLarge?.merge(bold),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            if (service != null)
              _Fact(
                icon: Icon(
                  Icons.warning_amber_rounded,
                  color: palette.errorRedDeep,
                ),
                text: TextSpan(
                  children: [
                    const TextSpan(text: 'The town '),
                    TextSpan(
                      text: 'needs its ${gatingServiceName(service)}',
                      style: bold,
                    ),
                    const TextSpan(
                      text: '. Without it, people will move away.',
                    ),
                  ],
                ),
                style: body,
              ),
            _Fact(
              icon: const CoinIcon(size: 22),
              text: TextSpan(
                children: [
                  const TextSpan(text: 'You get '),
                  TextSpan(text: '${demolitionRefund(type)}', style: bold),
                  const TextSpan(text: ' coins back (half of what it cost).'),
                ],
              ),
              style: body,
            ),
            if (homes > 0)
              _Fact(
                icon: const Icon(Icons.people_outline_rounded),
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: '$homes ${homes == 1 ? 'person' : 'people'}',
                      style: bold,
                    ),
                    TextSpan(
                      text: homes == 1
                          ? ' loses their home.'
                          : ' lose their home.',
                    ),
                  ],
                ),
                style: body,
              ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  flex: 4,
                  child: HoldToConfirmButton(
                    label: 'Hold to take down',
                    onConfirmed: () => Navigator.of(context).pop(true),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 5,
                  child: FilledButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    style: FilledButton.styleFrom(
                      backgroundColor: palette.successGreenDeep,
                      foregroundColor: Colors.white,
                      minimumSize: const Size.fromHeight(52),
                    ),
                    child: const Text('Keep it'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({required this.icon, required this.text, this.style});

  final Widget icon;
  final InlineSpan text;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Row(
      children: [
        SizedBox(width: 28, child: Center(child: icon)),
        const SizedBox(width: 12),
        Expanded(child: Text.rich(text, style: style)),
      ],
    ),
  );
}

/// A red button that fills while it is held and only acts once full. Let
/// go early and it empties; its label then says what it wants.
class HoldToConfirmButton extends StatefulWidget {
  const HoldToConfirmButton({
    required this.label,
    required this.onConfirmed,
    super.key,
  });

  final String label;
  final VoidCallback onConfirmed;

  @override
  State<HoldToConfirmButton> createState() => _HoldToConfirmButtonState();
}

class _HoldToConfirmButtonState extends State<HoldToConfirmButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _fill =
      AnimationController(vsync: this, duration: kHoldToDemolish)
        ..addStatusListener((s) {
          if (s != AnimationStatus.completed || _done) return;
          _done = true;
          widget.onConfirmed();
        });

  /// The finger holding the button, so a second one changes nothing.
  int? _pointer;
  bool _tried = false;
  bool _done = false;

  void _down(PointerDownEvent e) {
    if (_pointer != null || _done) return;
    setState(() => _pointer = e.pointer);
    unawaited(_fill.forward(from: 0));
  }

  void _up(PointerEvent e) {
    if (e.pointer != _pointer) return;
    setState(() {
      _pointer = null;
      _tried = true;
    });
    if (!_done) _fill.value = 0;
  }

  @override
  void dispose() {
    _fill.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = theme.extension<AppPalette>()!;
    final label = _pointer != null
        ? 'Keep holding…'
        : _tried
        ? 'Press and hold'
        : widget.label;
    // Raw pointer events, not a tap recogniser: a small finger wobbles over
    // a second and a half, and a recogniser would call that a drag.
    return Semantics(
      button: true,
      label: widget.label,
      excludeSemantics: true,
      // A screen reader's own long-press gesture stands in for the hold.
      onLongPress: widget.onConfirmed,
      child: Listener(
        behavior: HitTestBehavior.opaque,
        onPointerDown: _down,
        onPointerUp: _up,
        onPointerCancel: _up,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(26),
          child: Container(
            constraints: const BoxConstraints(minHeight: 52),
            color: palette.errorRedSoft,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned.fill(
                  child: AnimatedBuilder(
                    animation: _fill,
                    builder: (_, _) => FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor: _fill.value,
                      child: ColoredBox(
                        color: palette.errorRedDeep.withValues(alpha: 0.35),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: palette.errorRedDeep,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
