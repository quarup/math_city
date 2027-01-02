import 'package:flutter_test/flutter_test.dart';
import 'package:math_city/presentation/widgets/keep_together.dart';

void main() {
  test('pairs and measures stay on one line', () {
    expect(keepTogether('Plot (6, −5).'), 'Plot (6,\u00A0−5).');
    expect(
      keepTogether('How much is 9 kg 786 g in g?'),
      'How much is 9\u00A0kg 786\u00A0g in\u00A0g?',
    );
  });

  test('ordinary words are left alone', () {
    for (final s in [
      '3 girls have 4 maps',
      'What is 3 + 4?',
      '(one, or two)',
    ]) {
      expect(keepTogether(s).length, s.length);
    }
    expect(keepTogether('3 girls have 4 maps'), '3 girls have 4 maps');
  });
}
