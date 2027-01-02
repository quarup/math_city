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
