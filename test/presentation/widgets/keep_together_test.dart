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

  test('a hyphen for minus becomes the minus sign, other hyphens stay', () {
    expect(keepTogether('14 − -3'), '14 − −3');
    expect(
      keepTogether('twenty-one, 3-digit, 2020-21'),
      'twenty-one, 3-digit, 2020-21',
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

  // "_" stands for the no-break space, to be readable here.
  String held(String text, [int room = 16]) => keepEquationsTogether(
    text,
    fits: (s) => s.length <= room,
  ).replaceAll('\u00A0', '_');

  test('an equation stays on one line, the words around it do not', () {
    expect(
      held('What is x / 4 when x = 2. Is 7x + 1 = 15?'),
      'What is x / 4 when x_=_2. Is 7x_+_1_=_15?',
    );
    expect(held('Work out 1 1/2 + 2 1/4.'), 'Work out 1_1/2_+_2_1/4.');
    expect(held('Prism: 2 × 4 × 3 units'), 'Prism: 2_×_4_×_3 units');
    expect(held('f(4) = ? and y = 5x + 2,'), 'f(4)_=_? and y_=_5x_+_2,');
    expect(held('a box 8 m × 3 m wide'), 'a box 8_m_×_3_m wide');
  });

  test('an equation too wide for the line is held in pieces', () {
    expect(held('Solve 4(x + 3) + 7x = 89.'), 'Solve 4(x_+_3)_+_7x =_89.');
    expect(held('(4x + 3) + (7x + 9) = ?'), '(4x_+_3) +_(7x_+_9) =_?');
    // Nothing is held that would be cut mid-number.
    expect(held('123456 + 654321', 5), '123456 + 654321');
  });

  test('holding equations together moves no character', () {
    for (final s in [
      'a = b.\n3 + 4 = ?',
      '−3k² − 17k − 30. Calculate s(−4).',
    ]) {
      expect(held(s).length, s.length);
    }
    expect(held('See 4. − 3 and 5 is 5'), 'See 4. − 3 and 5 is 5');
  });
}
