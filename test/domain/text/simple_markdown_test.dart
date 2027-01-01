import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:math_city/domain/text/simple_markdown.dart';

void main() {
  test('headings, wrapped paragraphs and bullets', () {
    final blocks = parseSimpleMarkdown('''
# Title

*Effective today*

First line
second line.

## Part

- **Bold start.** Then plain
  wrapped.
- see the [issues page](https://example.com/x).
''');
    expect(blocks.map((b) => b.kind), [
      MdKind.heading1,
      MdKind.paragraph,
      MdKind.paragraph,
      MdKind.heading2,
      MdKind.bullet,
      MdKind.bullet,
    ]);
    expect(blocks[1].spans.single.italic, isTrue);
    expect(blocks[2].text, 'First line second line.');
    expect(blocks[4].spans.first.bold, isTrue);
    expect(blocks[4].text, 'Bold start. Then plain wrapped.');
    expect(blocks[5].text, 'see the issues page.');
  });

  test('the real privacy policy parses with no markup left over', () {
    final blocks = parseSimpleMarkdown(File('PRIVACY.md').readAsStringSync());
    expect(blocks.first.kind, MdKind.heading1);
    expect(blocks.first.text, 'Math City Privacy Policy');
    expect(blocks.where((b) => b.kind == MdKind.heading2).length, 7);
    for (final b in blocks) {
      expect(b.text, isNot(contains('**')), reason: b.text);
      expect(b.text, isNot(contains('](')), reason: b.text);
      expect(b.text.trim(), isNotEmpty);
    }
  });
}
