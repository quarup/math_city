/// Puts no-break spaces where a line must not end: inside a coordinate
/// pair ("(6, 5)"), between a number and its unit ("9 kg"), and before a
/// unit that closes a question ("in kg?"). One character replaces one, so
/// offsets into the text (the word being read aloud) still hold.
///
/// A hyphen standing for minus ("-3") also becomes the true minus sign:
/// the bundled questions, and wrong choices worked out from a negative
/// number, have the short one.
String keepTogether(String text) => text
    .replaceAll(_shortMinus, '−')
    .replaceAllMapped(_pair, (m) => '(${m[1]},\u00A0${m[2]})')
    .replaceAllMapped(_measure, (m) => '${m[1]}\u00A0')
    .replaceAllMapped(_askedUnit, (m) => 'in\u00A0${m[1]}');

const _units = 'kg|g|L|mL|km|cm|mm|m|h|min';
final _shortMinus = RegExp(r'(?<![\w)²³-])-(?=\d)');
final _pair = RegExp(r'\((−?[\w./]+), (−?[\w./?]+)\)');
final _measure = RegExp('(\\d) (?=(?:$_units)(?![\\w²³]))');
final _askedUnit = RegExp('\\bin ($_units)(?=\\?)');

/// [keepTogether], and each sum, equation or expression on one line too:
/// "3x + 4 = 2x" with "+ 8" under it reads as a different equation.
///
/// A line that can't be broken is cut mid-number when it is too wide, so
/// only what [fits] is held. An equation that doesn't is held in pieces:
/// its two sides, or else each bracket and each sign with the number after
/// it, so the next line starts with a sign and not in the middle of a term.
String keepEquationsTogether(
  String text, {
  required bool Function(String) fits,
}) => keepTogether(text)
    .split('\n')
    .map((line) => _holdEquations(line.split(' '), fits).join(' '))
    .join('\n');

List<String> _holdEquations(List<String> words, bool Function(String) fits) {
  final out = <String>[];
  var i = 0;
  while (i < words.length) {
    var end = _termEnd(words, i);
    final start = i;
    var signs = 0;
    while (end > i && end < words.length && _isSign(words[end])) {
      if (_endsSentence.hasMatch(words[end - 1])) break;
      final next = _termEnd(words, end + 1);
      if (next == end + 1) break;
      end = next;
      signs++;
    }
    if (signs == 0) {
      out.add(words[i]);
      i++;
    } else {
      out.addAll(_hold(words.sublist(start, end), fits));
      i = end;
    }
  }
  return out;
}

List<String> _hold(List<String> equation, bool Function(String) fits) {
  final whole = equation.join('\u00A0');
  if (fits(whole)) return [whole];
  for (final cuts in ['=<>≤≥≈', '=<>≤≥≈+−×÷']) {
    final pieces = <String>[];
    var depth = 0;
    for (final word in equation) {
      final cut = depth == 0 && _isSign(word) && cuts.contains(word);
      if (cut || pieces.isEmpty) {
        pieces.add(word);
      } else {
        pieces.last = '${pieces.last}\u00A0$word';
      }
      depth += '('.allMatches(word).length - ')'.allMatches(word).length;
    }
    if (pieces.every(fits)) return pieces;
  }
  return equation;
}

bool _isSign(String word) => word.length == 1 && '+−×÷=<>≤≥≈'.contains(word);

/// Where the number, letter or bracket starting at [i] ends, or [i] if an
/// ordinary word stands there. "2 3/4" is one number of two words.
int _termEnd(List<String> words, int i) {
  if (i >= words.length || !_isTerm(words[i])) return i;
  final mixed =
      i + 1 < words.length &&
      _whole.hasMatch(words[i]) &&
      _fraction.hasMatch(words[i + 1]);
  return mixed ? i + 2 : i + 1;
}

bool _isTerm(String word) {
  final bare = word.replaceAll(_heldUnit, '');
  if (bare.contains(RegExp('[0-9]'))) return !bare.contains(_threeLetters);
  return bare.contains(RegExp('[a-zA-Z?_]')) && !bare.contains(_twoLetters);
}

final _heldUnit = RegExp('\u00A0(?:$_units)(?![a-zA-Z])');
final _twoLetters = RegExp('[a-zA-Z]{2}');
final _threeLetters = RegExp('[a-zA-Z]{3}');
final _whole = RegExp(r'^[(−]*\d+$');
final _fraction = RegExp(r'^\d+/\d+');
final _endsSentence = RegExp(r'[.,;:!]$');
