import 'package:flutter/material.dart';
import 'package:math_city/domain/questions/walkthrough.dart';
import 'package:math_city/presentation/theme/walkthrough_colors.dart';

/// How one box of [FractionBoxes] is drawn.
enum FractionBoxState {
  /// Can be tapped and typed into.
  open,

  /// Being typed into: teal border and glow.
  active,

  /// Not this step's box and still empty: gray, untappable.
  locked,

  /// Filled by an earlier walk-through step: green, untappable.
  kept,
}

/// The two-box fraction: one box over the other with a bar between, typed
/// into from the number pad. The answer field of a question whose
/// walk-through fills the same two boxes one at a time (plan.md Phase 15),
/// so the question looks like its steps.
class FractionBoxes extends StatelessWidget {
  const FractionBoxes({
    required this.numerator,
    required this.denominator,
    required this.numeratorState,
    required this.denominatorState,
    this.ghostNumerator = '',
    this.ghostDenominator = '',
    this.onTap,
    super.key,
  });

  final String numerator;
  final String denominator;
  final FractionBoxState numeratorState;
  final FractionBoxState denominatorState;

  /// Shown faintly in an empty box after a missed step.
  final String ghostNumerator;
  final String ghostDenominator;

  /// Tapping an open box makes it the one typed into.
  final ValueChanged<FractionSlot>? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    Widget box(
      FractionSlot slot,
      String text,
      String ghost,
      FractionBoxState state,
    ) {
      final (fill, border, ink) = switch (state) {
        FractionBoxState.open => (
          theme.colorScheme.surfaceContainerLowest,
          theme.colorScheme.outlineVariant,
          theme.colorScheme.onSurface,
        ),
        FractionBoxState.active => (
          theme.colorScheme.surfaceContainerLowest,
          kStepActive,
          theme.colorScheme.onSurface,
        ),
        FractionBoxState.locked => (
          theme.colorScheme.surfaceContainerHighest,
          theme.colorScheme.outlineVariant,
          theme.colorScheme.onSurfaceVariant,
        ),
        FractionBoxState.kept => (
          kStepWorkedSoft,
          kStepWorked,
          kStepWorkedDeep,
        ),
      };
      final tappable =
          onTap != null &&
          (state == FractionBoxState.open || state == FractionBoxState.active);
      return Semantics(
        label: slot == FractionSlot.numerator ? 'Top number' : 'Bottom number',
        child: GestureDetector(
          onTap: tappable ? () => onTap!(slot) : null,
          child: Container(
            width: 80,
            height: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: fill,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: border, width: 3),
              boxShadow: state == FractionBoxState.active
                  ? const [BoxShadow(color: kStepActiveGlow, spreadRadius: 4)]
                  : null,
            ),
            child: Text(
              text.isEmpty ? ghost : text,
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: text.isEmpty ? kStepGhost : ink,
              ),
            ),
          ),
        ),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        box(FractionSlot.numerator, numerator, ghostNumerator, numeratorState),
        Container(
          margin: const EdgeInsets.symmetric(vertical: 5),
          width: 100,
          height: 4,
          decoration: BoxDecoration(
            color: theme.colorScheme.onSurface,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        box(
          FractionSlot.denominator,
          denominator,
          ghostDenominator,
          denominatorState,
        ),
      ],
    );
  }
}
