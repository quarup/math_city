import 'package:math_city/domain/questions/diagram_spec.dart';
import 'package:math_city/domain/questions/walkthrough.dart';

// A generator that writes steps needs these alongside the question.
export 'package:math_city/domain/questions/diagram_spec.dart'
    show DiagramMark, WorkBoardSpec, WorkLine;
export 'package:math_city/domain/questions/walkthrough.dart'
    show FractionSlot, StepEntry, WalkthroughStep;

/// Shape of the player's expected answer. Drives how the question screen
/// parses the input (keypad extra-chars) and how the answer-checker
/// compares it against [GeneratedQuestion.correctAnswer].
enum AnswerFormat {
  /// Plain integer answer (e.g. `42`, `-3`). Equality is exact-string.
  integer,

  /// Fraction shape `a/b` (proper or improper). Equality may be by value
  /// (e.g. `2/4` accepted for `1/2`) subject to
  /// [GeneratedQuestion.answerShape].
  fraction,

  /// Mixed-number shape `a b/c` (kept-improper `a/b` also parses).
  /// Equality is by value subject to [GeneratedQuestion.answerShape].
  mixedNumber,

  /// Decimal shape `N.D` (or whole `N`). Equality is by value, so
  /// `1.50` is accepted for canonical `1.5` and vice versa.
  decimal,

  /// Comma-separated ordered list of numeric values, e.g.
  /// `"-167, -2, 0, 2, 3"`. Entry-wise equality by value (each entry
  /// parsed as integer / Fraction / Decimal); order matters. Surface
  /// tolerance: arbitrary whitespace around commas. Used for
  /// `comparison.sort`-style "Sort these values" prompts.
  commaList,

  /// Any other text answer (e.g. time-of-day `3:30`, comparison operator
  /// `>`). Equality is exact-string.
  string,
}

/// Constrains *which forms* the answer-checker accepts as the player's
/// input. Layered on top of [AnswerFormat] — format says "what kind of
/// value", shape says "in which surface form".
enum AnswerShape {
  /// Any equivalent value is accepted (subject to format). Default. Used
  /// for ordinary arithmetic where simplifying or expanding the answer is
  /// fine.
  any,

  /// Only the exact canonical string matches, give or take extra zeros
  /// (`03/05` for `3/5`). Use when the lesson IS
  /// producing one specific form — `simplify_fraction` (lowest terms),
  /// `equivalent_fractions_compute` (specified denominator),
  /// `equivalent_fractions_visual` (specified multiplier),
  /// `fraction_a_over_b` (count what's depicted).
  exactString,

  /// Require mixed-number form `a b/c` (whole part present, space-
  /// separated). Within that constraint, accept any equivalent (e.g.
  /// player typing `3 1/2` is accepted when canonical is `3 2/4`). Use for
  /// `improper_to_mixed` — the lesson is producing the mixed form, not a
  /// specific un-reduced version of it.
  mixedForm,

  /// Require single-fraction form `a/b` (no whole part, no space). Within
  /// that constraint, accept any equivalent (e.g. `7/2` accepted when
  /// canonical is `14/4`). Use for `mixed_to_improper`.
  improperFraction,
}

/// A single question presented to the player.
///
/// All values are pure data (no Flutter imports). Answer values are stored
/// as their rendered string form — generators are responsible for
/// formatting (e.g. fractions as "1/2", times as "3:30").
class GeneratedQuestion {
  const GeneratedQuestion({
    required this.conceptId,
    required this.prompt,
    required this.correctAnswer,
    required this.distractors,
    required this.explanation,
    this.diagram,
    this.explanationDiagram,
    this.answerFormat = AnswerFormat.integer,
    this.answerShape = AnswerShape.any,
    this.multipleChoiceOnly = false,
    this.steps,
  });

  final String conceptId;

  /// Question text shown to the player. May contain literal numbers; the
  /// diagram (if any) carries the visual representation.
  final String prompt;

  /// Optional diagram rendered above/alongside the prompt.
  final DiagramSpec? diagram;

  /// Optional diagram rendered on the wrong-answer explanation screen
  /// in addition to the text steps in [explanation]. Used for
  /// regrouping visualisations (column arithmetic) and similar
  /// post-mortem illustrations. Independent of [diagram] — the
  /// question may have neither, either, or both.
  final DiagramSpec? explanationDiagram;

  /// Canonical (lowest-terms, kid-textbook) answer string. The
  /// answer-checker uses this as the reference; equivalent forms may also
  /// be accepted depending on [answerFormat] and [answerShape].
  final String correctAnswer;

  /// The wrong answers — usually three, but binary comparisons ("Which is
  /// bigger: A or B?") carry two, since every choice must come from the
  /// pair (plus "They are equal") to stop options being eliminated without
  /// comparing. None equals [correctAnswer] and (for fraction/mixed
  /// answers) none is mathematically equivalent to it.
  final List<String> distractors;

  /// 1–4 step-by-step lines shown on the result screen when the player
  /// answers incorrectly. Lines are rendered top-to-bottom.
  final List<String> explanation;

  /// Format of the expected answer — drives keypad extra-chars and the
  /// kind of value-parsing the checker uses.
  final AnswerFormat answerFormat;

  /// Surface-form constraint on accepted answers. See [AnswerShape].
  final AnswerShape answerShape;

  /// Forces multiple choice even at the comfortable band, regardless of
  /// [answerFormat].
  ///
  /// For "Which of these is a factor of 24?" the answer is a plain integer,
  /// so the format alone would allow the keypad — but the question *refers to
  /// the choices*, and 24 has eight factors. Typing any of the other seven is
  /// mathematically right and would be marked wrong. Set this whenever the
  /// prompt only makes sense against a list, or when many values would be
  /// correct and only the stored one is accepted.
  final bool multipleChoiceOnly;

  /// The guided walk-through (plan.md Phase 15): much smaller questions
  /// about this same problem with these same numbers, asked after a miss
  /// in place of the red screen. Null for a question without one, which
  /// keeps the red screen. Checked by `walkthroughDefects`.
  final List<WalkthroughStep>? steps;

  /// Whether the answer is typed into the two-box fraction (one box over
  /// the other) instead of as `a/b` on one line: when the walk-through
  /// fills those same two boxes, so the question looks like its steps.
  bool get usesFractionBoxes => steps?.any((s) => s.slot != null) ?? false;

  /// All four choices unsorted — callers should shuffle before displaying.
  List<String> get allChoices => [correctAnswer, ...distractors];
}

/// The shape for a step that asks for [answer] in lowest terms: that form
/// and no other. Over one whole the lesson isn't which way it is written
/// (5/4 or 1 1/4), so there any equal value will do.
AnswerShape lowestTermsShape(String answer) =>
    answer.contains(' ') ? AnswerShape.any : AnswerShape.exactString;
