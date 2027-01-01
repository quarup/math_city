/// Just enough Markdown to show PRIVACY.md inside the app: headings,
/// paragraphs, one level of bullets, bold and italic. Links keep their
/// text and lose their address, since the page is read offline.
library;

enum MdKind { heading1, heading2, paragraph, bullet }

class MdSpan {
  const MdSpan(this.text, {this.bold = false, this.italic = false});

  final String text;
  final bool bold;
  final bool italic;
}

class MdBlock {
  const MdBlock(this.kind, this.spans);

  final MdKind kind;
  final List<MdSpan> spans;

  String get text => spans.map((s) => s.text).join();
}

List<MdBlock> parseSimpleMarkdown(String source) {
  final blocks = <MdBlock>[];
  MdKind? kind;
  final buffer = <String>[];

  void flush() {
    if (kind != null && buffer.isNotEmpty) {
      blocks.add(MdBlock(kind!, _spans(buffer.join(' '))));
    }
    kind = null;
    buffer.clear();
  }

  for (final raw in source.split('\n')) {
    final line = raw.trim();
    if (line.isEmpty || line == '---') {
      flush();
    } else if (line.startsWith('#')) {
      flush();
      final level = line.length - line.replaceFirst(RegExp('^#+'), '').length;
      kind = level == 1 ? MdKind.heading1 : MdKind.heading2;
      buffer.add(line.substring(level).trim());
      flush();
    } else if (line.startsWith('- ')) {
      flush();
      kind = MdKind.bullet;
      buffer.add(line.substring(2));
    } else {
      // A wrapped line continues the paragraph or bullet above it.
      kind ??= MdKind.paragraph;
      buffer.add(line);
    }
  }
  flush();
  return blocks;
}

final _link = RegExp(r'\[([^\]]+)\]\([^)]*\)');
final _emphasis = RegExp(r'\*\*(.+?)\*\*|\*(.+?)\*');

List<MdSpan> _spans(String text) {
  final plain = text.replaceAllMapped(_link, (m) => m[1]!).replaceAll('`', '');
  final spans = <MdSpan>[];
  var at = 0;
  for (final m in _emphasis.allMatches(plain)) {
    if (m.start > at) spans.add(MdSpan(plain.substring(at, m.start)));
    spans.add(
      m[1] != null ? MdSpan(m[1]!, bold: true) : MdSpan(m[2]!, italic: true),
    );
    at = m.end;
  }
  if (at < plain.length) spans.add(MdSpan(plain.substring(at)));
  return spans;
}
