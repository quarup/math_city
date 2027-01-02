import 'package:flutter/material.dart';
import 'package:math_city/domain/questions/diagram_spec.dart';

/// Colors of a guided walk-through (plan.md Phase 15), shared by the
/// question screen and every diagram's highlight state so they mean the
/// same thing everywhere: **orange is what the step is asking about, green
/// is what the kid has worked out.**

/// Outline or stroke of the part a step asks about.
const Color kStepAsking = Color(0xFFF2A33A);

/// Text on the asking color's soft wash (a `?`, the counting numbers).
const Color kStepAskingDeep = Color(0xFFA35E00);

/// Wash behind the part being asked about.
const Color kStepAskingSoft = Color(0xFFFFF1D6);

/// Stroke of something already worked out.
const Color kStepWorked = Color(0xFF3DA85F);

/// Text of something already worked out.
const Color kStepWorkedDeep = Color(0xFF2E7D32);

/// Fill behind something already worked out.
const Color kStepWorkedSoft = Color(0xFFE3F4E5);

/// The answer shown faintly after a missed step, for the kid to copy.
const Color kStepGhost = Color(0xFFB7C0C8);

/// Border of the box being typed into.
const Color kStepActive = Color(0xFF2EB5A0);

/// Glow around the box being typed into.
const Color kStepActiveGlow = Color(0xFFCFEEE8);

/// Stroke color for a [DiagramMark] (null for [DiagramMark.none]).
Color? markStroke(DiagramMark mark) => switch (mark) {
  DiagramMark.none => null,
  DiagramMark.asking => kStepAsking,
  DiagramMark.worked => kStepWorked,
};

/// Text color for a [DiagramMark] (null for [DiagramMark.none]).
Color? markInk(DiagramMark mark) => switch (mark) {
  DiagramMark.none => null,
  DiagramMark.asking => kStepAskingDeep,
  DiagramMark.worked => kStepWorkedDeep,
};

/// What the player has entered during a walk-through that a diagram may
/// draw, handed to the diagram widget by the question screen.
class DiagramStepInput {
  const DiagramStepInput({
    this.typed = '',
    this.ghost = '',
    this.missed = const [],
  });

  /// Characters typed so far, one per entry cell in order.
  final String typed;

  /// The answer to show faintly in the still-empty cells after a miss;
  /// empty when there is nothing to show.
  final String ghost;

  /// Wrong answers given to this question so far, oldest first. Only the
  /// pictures that can show one ([ScaleSceneSpec]) read it.
  final List<String> missed;
}
