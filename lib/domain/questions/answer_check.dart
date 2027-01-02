import 'package:math_city/domain/questions/decimal.dart';
import 'package:math_city/domain/questions/fraction.dart';
import 'package:math_city/domain/questions/generated_question.dart';

/// Outcome of comparing a player's typed/tapped answer against the
/// canonical correct answer for a [GeneratedQuestion].
enum AnswerOutcome {
  /// Player's input matches the canonical answer string exactly.
  canonical,

  /// Player's input is mathematically equivalent but not in canonical form
  /// (e.g. they entered `2/4` for canonical `1/2`). Resolves [GitHub issue
  /// #2 option (c)] — accept, then nudge on the result screen.
  equivalentNonCanonical,

  /// Player's input does not match canonically nor by value, OR matches by
  /// value but in a disallowed surface form (e.g. typing the improper
  /// fraction when the lesson asked for a mixed number).
  wrong,
}

/// Compares [playerAnswer] against [question]'s correct answer, honouring
/// the question's [GeneratedQuestion.answerFormat] and
/// [GeneratedQuestion.answerShape] settings.
///
/// Returns one of three outcomes:
///
///   * [AnswerOutcome.canonical] — exact string match, always accepted.
///   * [AnswerOutcome.equivalentNonCanonical] — same mathematical value
///     under the question's answer format, AND the input's surface form
///     is allowed by the answer shape.
///   * [AnswerOutcome.wrong] — neither.
///
/// Whitespace at the ends of [playerAnswer] is trimmed before comparison
/// (the keypad widget pads loosely). Internal spacing in mixed-number
/// answers is preserved (the parser handles that).
AnswerOutcome checkAnswer(GeneratedQuestion question, String playerAnswer) {
  final input = playerAnswer.trim();
  if (input == question.correctAnswer) return AnswerOutcome.canonical;

  // Extra zeros never change a number, so they are never a wrong answer —
  // not even where the lesson demands one exact form (`03/05` is `3/5`).
  if (question.answerFormat != AnswerFormat.string &&
      withoutExtraZeros(input) == withoutExtraZeros(question.correctAnswer)) {
    return AnswerOutcome.equivalentNonCanonical;
  }

  // Shape check: reject inputs whose surface form is not allowed for this
  // question, even if their value matches.
  switch (question.answerShape) {
    case AnswerShape.exactString:
      // Only the canonical string (give or take extra zeros) matches; we
      // already failed that.
      return AnswerOutcome.wrong;
    case AnswerShape.any:
      break;
    case AnswerShape.mixedForm:
      if (!_isMixedForm(input)) return AnswerOutcome.wrong;
    case AnswerShape.improperFraction:
      if (!_isImproperFractionForm(input)) return AnswerOutcome.wrong;
  }

  switch (question.answerFormat) {
    case AnswerFormat.integer:
      final playerI = _tryParseInt(input);
      final correctI = _tryParseInt(question.correctAnswer);
      if (playerI == null || correctI == null) return AnswerOutcome.wrong;
      return playerI == correctI
          ? AnswerOutcome.equivalentNonCanonical
          : AnswerOutcome.wrong;
    case AnswerFormat.string:
      return AnswerOutcome.wrong;
    case AnswerFormat.fraction:
    case AnswerFormat.mixedNumber:
      final playerF = Fraction.tryParse(input);
      final correctF = Fraction.tryParse(question.correctAnswer);
      if (playerF == null || correctF == null) return AnswerOutcome.wrong;
      return playerF.equalsByValue(correctF)
          ? AnswerOutcome.equivalentNonCanonical
          : AnswerOutcome.wrong;
    case AnswerFormat.decimal:
      final playerD = Decimal.tryParse(input);
      final correctD = Decimal.tryParse(question.correctAnswer);
      if (playerD == null || correctD == null) return AnswerOutcome.wrong;
      return playerD.equalsByValue(correctD)
          ? AnswerOutcome.equivalentNonCanonical
          : AnswerOutcome.wrong;
    case AnswerFormat.commaList:
      return _checkCommaList(input, question.correctAnswer);
  }
}

/// [s] with the zeros that carry no value removed from every number in it:
/// `0000035` → `35`, `0.10` → `0.1`, `35.0` → `35`, `03/05` → `3/5`.
String withoutExtraZeros(String s) => s
    .replaceAll(_leadingZeros, '')
    .replaceAllMapped(_trailingZeros, (m) => m[1]!)
    .replaceAll(_danglingPoint, '');

final _leadingZeros = RegExp(r'(?<![\d.,])0+(?=\d)');
final _trailingZeros = RegExp(r'(\.\d*?)0+(?!\d)');
final _danglingPoint = RegExp(r'\.(?!\d)');

/// Compares two comma-list answers entry-wise. Each entry is parsed as a
/// `Fraction` (which already handles integers and mixed/improper forms);
/// `Decimal` entries are converted to `Fraction` for cross-type
/// equivalence (`0.5 == 1/2`). Lists must have the same length; order
/// matters.
AnswerOutcome _checkCommaList(String input, String correct) {
  final playerEntries = _splitCommaList(input);
  final correctEntries = _splitCommaList(correct);
  if (playerEntries.length != correctEntries.length) return AnswerOutcome.wrong;
  for (var i = 0; i < playerEntries.length; i++) {
    final p = _parseListEntry(playerEntries[i]);
    final c = _parseListEntry(correctEntries[i]);
    if (p == null || c == null) return AnswerOutcome.wrong;
    if (!p.equalsByValue(c)) return AnswerOutcome.wrong;
  }
  return AnswerOutcome.equivalentNonCanonical;
}

List<String> _splitCommaList(String s) =>
    s.split(',').map((e) => e.trim()).toList();

Fraction? _parseListEntry(String s) {
  if (s.isEmpty) return null;
  // Try decimal first — its parser is stricter (rejects "1/2") and lets
  // us convert into a Fraction for cross-type comparison.
  final d = Decimal.tryParse(s);
  if (d != null) {
    final pow10 = _pow10(d.scale);
    return Fraction(d.scaled, pow10);
  }
  return Fraction.tryParse(s);
}

int _pow10(int n) {
  var r = 1;
  for (var i = 0; i < n; i++) {
    r *= 10;
  }
  return r;
}

/// Parses an integer answer tolerating the surface forms the app itself
/// produces: the typeset minus U+2212 (`−18`) and an explicit plus sign
/// (`+18`, used by signed-quantity prompts). `+18` and `18` are the same
/// integer and must grade the same.
int? _tryParseInt(String s) {
  // Strip thousands separators: canonical answers like "100,000"
  // (round_multidigit_any_place) must match the "100000" a kid types —
  // the keypad has no comma key, so without this the question was
  // unanswerable in keypad mode.
  var t = s.replaceAll('−', '-').replaceAll(',', '');
  if (t.startsWith('+')) t = t.substring(1);
  return int.tryParse(t);
}

final _mixedFormPattern = RegExp(r'^-?\d+\s+\d+/\d+$');
final _improperFractionPattern = RegExp(r'^-?\d+/\d+$');

bool _isMixedForm(String s) => _mixedFormPattern.hasMatch(s);
bool _isImproperFractionForm(String s) => _improperFractionPattern.hasMatch(s);
