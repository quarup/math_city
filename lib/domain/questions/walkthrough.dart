import 'package:math_city/domain/concepts/concept_registry.dart';
import 'package:math_city/domain/questions/answer_check.dart';
import 'package:math_city/domain/questions/diagram_spec.dart';
import 'package:math_city/domain/questions/generated_question.dart';

/// How a walk-through step is answered.
enum StepEntry {
  /// Follows the question: the number pad when the question itself is being
  /// typed and the step's answer can be typed, otherwise choices. Needs
  /// [WalkthroughStep.distractors].
  auto,

  /// Always choices. For answers that are words or expressions
  /// (`7(7 + 8)`, `y = 9x`, "the tens").
  choices,

  /// Always typed on the number pad, whatever the question's mode. For a
  /// number a kid can count or read off (how many parts, the ones digit),
  /// where picking it from four would give it away.
  keypad,

  /// Typed straight onto the working: into the boxes the step's diagram
  /// declares (`ColumnArithmeticSpec.entryCells`), or into one box of the
  /// two-box fraction ([WalkthroughStep.slot]). No separate answer field.
  inPlace,
}

/// Which box of the two-box fraction an in-place step fills.
enum FractionSlot { numerator, denominator }

/// One small question inside a guided walk-through (plan.md Phase 15): a
/// piece of the same problem with the same numbers. The generator writes
/// the steps next to the explanation, with its parameters in scope.
///
/// A step is a short prompt and an input. What the kid has worked out in
/// earlier steps stays on the [diagram] (the carry, the points'
/// coordinates), not in a list of sentences.
class WalkthroughStep {
  const WalkthroughStep({
    required this.prompt,
    required this.answer,
    this.distractors = const [],
    this.entry = StepEntry.auto,
    this.answerFormat = AnswerFormat.integer,
    this.answerShape = AnswerShape.any,
    this.diagram,
    this.slot,
    this.practices,
  });

  /// A few words. The kid has just missed the question; nobody reads a
  /// paragraph here.
  final String prompt;

  /// The right answer, as a string (same conventions as
  /// [GeneratedQuestion.correctAnswer]). For an in-place step on column
  /// cells, one character per cell in typing order.
  final String answer;

  /// Wrong choices, for when the step is shown as choices. May be empty
  /// for [StepEntry.keypad] and [StepEntry.inPlace].
  final List<String> distractors;

  final StepEntry entry;

  /// How a typed answer is compared (`1.50` for `1.5`).
  final AnswerFormat answerFormat;

  /// Which forms of the right value count. [AnswerShape.exactString] on a
  /// step that asks for lowest terms: the fraction it starts from has the
  /// same value and would be taken otherwise.
  final AnswerShape answerShape;

  /// The picture while this step is on screen: the question's diagram with
  /// this step's highlight and everything earlier steps worked out. Null
  /// keeps the question's own diagram (or none).
  final DiagramSpec? diagram;

  /// Set on an in-place step that fills one box of the two-box fraction.
  final FractionSlot? slot;

  /// The earlier concept this step practices, when one fits. A miss on the
  /// step counts against that concept.
  final String? practices;

  /// Whether the step can be typed on the number pad at all.
  bool get typeable => switch (answerFormat) {
    AnswerFormat.integer ||
    AnswerFormat.fraction ||
    AnswerFormat.mixedNumber ||
    AnswerFormat.decimal => true,
    AnswerFormat.string || AnswerFormat.commaList => false,
  };

  /// How the step is actually answered when the question around it is in
  /// keypad mode ([questionUsesKeypad]) or multiple choice.
  StepEntry resolvedEntry({required bool questionUsesKeypad}) {
    if (entry != StepEntry.auto) return entry;
    return questionUsesKeypad && typeable
        ? StepEntry.keypad
        : StepEntry.choices;
  }

  /// All choices, unshuffled.
  List<String> get allChoices => [answer, ...distractors];

  /// The step as a question, so it is checked by the same rules as one.
  GeneratedQuestion get _asQuestion => GeneratedQuestion(
    conceptId: practices ?? '',
    prompt: prompt,
    correctAnswer: answer,
    distractors: distractors,
    explanation: const [],
    answerFormat: answerFormat,
    answerShape: answerShape,
  );

  /// Whether [input] answers this step.
  bool accepts(String input) => switch (entry) {
    // A box of the two-box fraction is a number (`03` is 3); cells on a sum
    // take exactly their digits.
    StepEntry.inPlace =>
      input.trim() == answer ||
          (slot != null && withoutExtraZeros(input.trim()) == answer),
    _ => checkAnswer(_asQuestion, input) != AnswerOutcome.wrong,
  };
}

/// Longest walk-through a question may carry. Five was the slope pilot;
/// past six the unassisted redo is too far from the first step.
const int kMaxWalkthroughSteps = 6;

/// Longest step prompt, in characters. A step is a few words.
const int kMaxStepPromptLength = 110;

/// Everything wrong with [q]'s walk-through, as sentences; empty when it is
/// sound (or when there is none). Run over many seeds by
/// `test/domain/questions/walkthrough_consistency_test.dart`, and by the
/// debug harness on the question it opens.
///
/// The rule that ties steps to the answer: **the last step answers the
/// question.** Either its answer is the question's answer, or the
/// walk-through is written in place and the written pieces (the fraction's
/// two boxes, the result row of the column) assemble into it.
List<String> walkthroughDefects(GeneratedQuestion q) {
  final steps = q.steps;
  if (steps == null) return const [];
  final out = <String>[];
  if (steps.isEmpty) return ['steps is empty (use null for no walk-through)'];
  if (steps.length > kMaxWalkthroughSteps) {
    out.add('${steps.length} steps (max $kMaxWalkthroughSteps)');
  }
  for (final (i, s) in steps.indexed) {
    final at = 'step ${i + 1}';
    if (s.prompt.trim().isEmpty) out.add('$at: empty prompt');
    if (s.prompt.length > kMaxStepPromptLength) {
      out.add('$at: prompt is ${s.prompt.length} chars: "${s.prompt}"');
    }
    if (s.answer.trim().isEmpty) out.add('$at: empty answer');
    final practices = s.practices;
    if (practices != null && findConceptById(practices) == null) {
      out.add('$at: practices "$practices", which is not a concept');
    }
    final board = s.diagram;
    if (board is WorkBoardSpec) {
      // Showing the same sum twice makes the kid look back and forth: the
      // board carries the maths, the prompt the words.
      if (board.lines.any((l) => l.text.trim() == s.prompt.trim())) {
        out.add('$at: the prompt repeats a line of the board: "${s.prompt}"');
      }
      final story = board.story;
      for (final piece in board.storyHighlights) {
        if (story == null || !story.contains(piece)) {
          out.add('$at: story highlight "$piece" is not in the story');
        }
      }
      if (board.lines.where((l) => l.mark == DiagramMark.asking).length > 1) {
        out.add('$at: more than one asking line on the board');
      }
    }
    if (s.distractors.toSet().length != s.distractors.length) {
      out.add('$at: duplicate distractors ${s.distractors}');
    }
    for (final d in s.distractors) {
      if (s.accepts(d) && s.entry != StepEntry.inPlace) {
        out.add('$at: distractor "$d" is also right (answer "${s.answer}")');
      }
    }
    switch (s.entry) {
      case StepEntry.auto || StepEntry.choices:
        if (s.distractors.isEmpty) out.add('$at: shown as choices, none given');
        if (s.distractors.length > 3) out.add('$at: more than 3 distractors');
      case StepEntry.keypad:
        if (!s.typeable) out.add('$at: keypad step with a text answer');
        if (!_typeableChars.hasMatch(s.answer)) {
          out.add('$at: "${s.answer}" cannot be typed on the pad');
        }
      case StepEntry.inPlace:
        if (!RegExp(r'^\d+$').hasMatch(s.answer)) {
          out.add('$at: in-place answer "${s.answer}" is not digits');
        }
        final d = s.diagram;
        if (s.slot == null) {
          if (d is! ColumnArithmeticSpec || d.entryCells.isEmpty) {
            out.add('$at: in-place step needs a slot or diagram entry cells');
          } else if (d.entryCells.length != s.answer.length) {
            out.add(
              '$at: ${d.entryCells.length} cells for answer "${s.answer}"',
            );
          }
        }
    }
    if (s.entry == StepEntry.auto &&
        s.typeable &&
        !_typeableChars.hasMatch(s.answer)) {
      out.add('$at: "${s.answer}" cannot be typed on the pad (use choices)');
    }
    if (s.slot != null && s.entry != StepEntry.inPlace) {
      out.add('$at: a fraction slot needs StepEntry.inPlace');
    }
  }

  // The last step answers the question.
  final written = _writtenAnswer(steps);
  final last = steps.last;
  final lastGivesAnswer =
      last.entry != StepEntry.inPlace &&
      checkAnswer(q, last.answer) != AnswerOutcome.wrong;
  final writtenGivesAnswer =
      written != null && checkAnswer(q, written) != AnswerOutcome.wrong;
  if (!lastGivesAnswer && !writtenGivesAnswer) {
    out.add(
      'the steps do not end at the answer "${q.correctAnswer}" '
      '(last step: "${last.answer}"'
      '${written == null ? '' : ', written in place: "$written"'})',
    );
  }
  return out;
}

final _typeableChars = RegExp(r'^[0-9−\-+./ :R]+$');

/// What the in-place steps write, read back as an answer: `n/d` from the
/// fraction's two boxes, or the digits of the column's result row.
String? _writtenAnswer(List<WalkthroughStep> steps) {
  String? num;
  String? den;
  final resultDigits = <int, String>{};
  for (final s in steps) {
    if (s.entry != StepEntry.inPlace) continue;
    if (s.slot == FractionSlot.numerator) num = s.answer;
    if (s.slot == FractionSlot.denominator) den = s.answer;
    final d = s.diagram;
    if (s.slot == null && d is ColumnArithmeticSpec) {
      for (final (i, cell) in d.entryCells.indexed) {
        if (cell.row == ColumnRow.result && i < s.answer.length) {
          resultDigits[cell.place] = s.answer[i];
        }
      }
    }
  }
  if (num != null && den != null) return '$num/$den';
  if (resultDigits.isEmpty) return null;
  final top = resultDigits.keys.reduce((a, b) => a > b ? a : b);
  final digits = [
    for (var p = top; p >= 0; p--) resultDigits[p] ?? '0',
  ].join();
  // "07" reads as 7.
  final trimmed = digits.replaceFirst(RegExp(r'^0+(?=\d)'), '');
  return trimmed;
}
