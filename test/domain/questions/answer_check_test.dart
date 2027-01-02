import 'package:flutter_test/flutter_test.dart';
import 'package:math_city/domain/questions/answer_check.dart';
import 'package:math_city/domain/questions/generated_question.dart';

GeneratedQuestion _q(
  String correct, {
  AnswerFormat fmt = AnswerFormat.integer,
  AnswerShape shape = AnswerShape.any,
}) => GeneratedQuestion(
  conceptId: 'test',
  prompt: 'test',
  correctAnswer: correct,
  distractors: const ['a', 'b', 'c'],
  explanation: const [],
  answerFormat: fmt,
  answerShape: shape,
);

void main() {
  group('integer format', () {
    test('exact match → canonical', () {
      expect(checkAnswer(_q('42'), '42'), AnswerOutcome.canonical);
    });

    test('mismatch → wrong', () {
      expect(checkAnswer(_q('42'), '43'), AnswerOutcome.wrong);
    });

    test('whitespace tolerated', () {
      expect(checkAnswer(_q('42'), '  42 '), AnswerOutcome.canonical);
    });

    test('typed 100000 accepted for canonical "100,000" (no comma key)', () {
      expect(
        checkAnswer(_q('100,000'), '100000'),
        AnswerOutcome.equivalentNonCanonical,
      );
      expect(checkAnswer(_q('100,000'), '10000'), AnswerOutcome.wrong);
    });

    test('typed 18 accepted for canonical +18 (signed-quantity prompts)', () {
      expect(
        checkAnswer(_q('+18'), '18'),
        AnswerOutcome.equivalentNonCanonical,
      );
    });

    test('typeset minus − matches ASCII -', () {
      expect(
        checkAnswer(_q('−18'), '-18'),
        AnswerOutcome.equivalentNonCanonical,
      );
      expect(
        checkAnswer(_q('-18'), '−18'),
        AnswerOutcome.equivalentNonCanonical,
      );
    });

    test('value mismatch still wrong with sign prefixes', () {
      expect(checkAnswer(_q('+18'), '-18'), AnswerOutcome.wrong);
      expect(checkAnswer(_q('−18'), '18'), AnswerOutcome.wrong);
    });

    test('exactString keeps integer grading strict', () {
      expect(
        checkAnswer(_q('+18', shape: AnswerShape.exactString), '18'),
        AnswerOutcome.wrong,
      );
    });
  });

  group('extra zeros never make an answer wrong', () {
    void accepts(
      String correct,
      String typed, {
      AnswerFormat fmt = AnswerFormat.integer,
      AnswerShape shape = AnswerShape.any,
    }) => expect(
      checkAnswer(_q(correct, fmt: fmt, shape: shape), typed),
      AnswerOutcome.equivalentNonCanonical,
      reason: '"$typed" for "$correct"',
    );

    test('integers', () {
      accepts('35', '0000035');
      accepts('-35', '-0035');
      accepts('0', '000');
      accepts('35', '35.0');
      accepts('100,000', '0100000');
    });

    test('decimals', () {
      accepts('0.1', '0.10', fmt: AnswerFormat.decimal);
      accepts('0.10', '0.1', fmt: AnswerFormat.decimal);
      accepts('0.1', '.1', fmt: AnswerFormat.decimal);
      accepts('0.1', '000.100', fmt: AnswerFormat.decimal);
      accepts('3', '3.00', fmt: AnswerFormat.decimal);
    });

    test('fractions, even where only one form is right', () {
      accepts('3/5', '03/05', fmt: AnswerFormat.fraction);
      accepts(
        '3/5',
        '03/05',
        fmt: AnswerFormat.fraction,
        shape: AnswerShape.exactString,
      );
      accepts('1 1/4', '01 1/4', fmt: AnswerFormat.mixedNumber);
    });

    test('zeros that do carry value still count', () {
      for (final (correct, typed) in [
        ('35', '350'),
        ('305', '35'),
        ('0.1', '0.01'),
        ('1.05', '1.5'),
        ('3/5', '30/5'),
      ]) {
        final fmt = correct.contains('/')
            ? AnswerFormat.fraction
            : AnswerFormat.decimal;
        expect(
          checkAnswer(_q(correct, fmt: fmt), typed),
          AnswerOutcome.wrong,
          reason: '"$typed" for "$correct"',
        );
      }
    });
  });

  group('fraction format', () {
    test('canonical match', () {
      expect(
        checkAnswer(_q('1/2', fmt: AnswerFormat.fraction), '1/2'),
        AnswerOutcome.canonical,
      );
    });

    test('equivalent non-canonical → accepted-with-nudge', () {
      expect(
        checkAnswer(_q('1/2', fmt: AnswerFormat.fraction), '2/4'),
        AnswerOutcome.equivalentNonCanonical,
      );
      expect(
        checkAnswer(_q('1/2', fmt: AnswerFormat.fraction), '4/8'),
        AnswerOutcome.equivalentNonCanonical,
      );
    });

    test('non-equivalent → wrong', () {
      expect(
        checkAnswer(_q('1/2', fmt: AnswerFormat.fraction), '1/3'),
        AnswerOutcome.wrong,
      );
    });

    test('garbage input → wrong', () {
      expect(
        checkAnswer(_q('1/2', fmt: AnswerFormat.fraction), 'banana'),
        AnswerOutcome.wrong,
      );
    });

    test('whole-as-int accepted as fraction', () {
      // Correct canonical "1"; player types "2/2".
      expect(
        checkAnswer(_q('1', fmt: AnswerFormat.fraction), '2/2'),
        AnswerOutcome.equivalentNonCanonical,
      );
    });

    test('typeset minus − in fraction input matches ASCII canonical', () {
      expect(
        checkAnswer(_q('-1/2', fmt: AnswerFormat.fraction), '−1/2'),
        AnswerOutcome.equivalentNonCanonical,
      );
      expect(
        checkAnswer(_q('−7/15', fmt: AnswerFormat.fraction), '-7/15'),
        AnswerOutcome.equivalentNonCanonical,
      );
    });

    test('un-reduced typed input accepted when canonical is reduced', () {
      // probability concepts: canonical "2/15", player computes "4/30".
      expect(
        checkAnswer(_q('2/15', fmt: AnswerFormat.fraction), '4/30'),
        AnswerOutcome.equivalentNonCanonical,
      );
      // simulate_compound inverse: canonical un-reduced "20/50".
      expect(
        checkAnswer(_q('20/50', fmt: AnswerFormat.fraction), '2/5'),
        AnswerOutcome.equivalentNonCanonical,
      );
    });

    test('AnswerShape.exactString rejects equivalents', () {
      expect(
        checkAnswer(
          _q(
            '1/2',
            fmt: AnswerFormat.fraction,
            shape: AnswerShape.exactString,
          ),
          '2/4',
        ),
        AnswerOutcome.wrong,
      );
      // Canonical still passes.
      expect(
        checkAnswer(
          _q(
            '1/2',
            fmt: AnswerFormat.fraction,
            shape: AnswerShape.exactString,
          ),
          '1/2',
        ),
        AnswerOutcome.canonical,
      );
    });
  });

  group('mixedNumber format', () {
    test('5/4 accepts "1 1/4"', () {
      expect(
        checkAnswer(
          _q('1 1/4', fmt: AnswerFormat.mixedNumber),
          '5/4',
        ),
        AnswerOutcome.equivalentNonCanonical,
      );
    });

    test('"1 1/4" canonical → canonical outcome', () {
      expect(
        checkAnswer(
          _q('1 1/4', fmt: AnswerFormat.mixedNumber),
          '1 1/4',
        ),
        AnswerOutcome.canonical,
      );
    });

    test('AnswerShape.mixedForm rejects improper-shape input', () {
      expect(
        checkAnswer(
          _q(
            '1 1/4',
            fmt: AnswerFormat.mixedNumber,
            shape: AnswerShape.mixedForm,
          ),
          '5/4',
        ),
        AnswerOutcome.wrong,
      );
    });

    test('AnswerShape.mixedForm accepts simplified mixed equivalent', () {
      // Canonical "3 2/4" — player types "3 1/2" (simplified mixed).
      expect(
        checkAnswer(
          _q(
            '3 2/4',
            fmt: AnswerFormat.mixedNumber,
            shape: AnswerShape.mixedForm,
          ),
          '3 1/2',
        ),
        AnswerOutcome.equivalentNonCanonical,
      );
    });

    test('AnswerShape.improperFraction accepts simplified improper', () {
      // Canonical "14/4" — player types "7/2" (simplified improper).
      expect(
        checkAnswer(
          _q(
            '14/4',
            fmt: AnswerFormat.fraction,
            shape: AnswerShape.improperFraction,
          ),
          '7/2',
        ),
        AnswerOutcome.equivalentNonCanonical,
      );
    });

    test('AnswerShape.improperFraction rejects mixed-shape input', () {
      expect(
        checkAnswer(
          _q(
            '14/4',
            fmt: AnswerFormat.fraction,
            shape: AnswerShape.improperFraction,
          ),
          '3 1/2',
        ),
        AnswerOutcome.wrong,
      );
    });
  });

  group('string format', () {
    test('exact match only', () {
      expect(
        checkAnswer(_q('3/4', fmt: AnswerFormat.string), '3/4'),
        AnswerOutcome.canonical,
      );
      expect(
        checkAnswer(_q('3/4', fmt: AnswerFormat.string), '6/8'),
        AnswerOutcome.wrong,
      );
    });
  });

  group('commaList format', () {
    GeneratedQuestion ql(String correct) =>
        _q(correct, fmt: AnswerFormat.commaList);

    test('exact canonical match', () {
      expect(
        checkAnswer(ql('-167, -2, 0, 2, 3'), '-167, -2, 0, 2, 3'),
        AnswerOutcome.canonical,
      );
    });

    test('whitespace variations tolerated', () {
      expect(
        checkAnswer(ql('-167, -2, 0, 2, 3'), '-167,-2,0,2,3'),
        AnswerOutcome.equivalentNonCanonical,
      );
      expect(
        checkAnswer(ql('-167, -2, 0, 2, 3'), '  -167 , -2 , 0 , 2 , 3  '),
        AnswerOutcome.equivalentNonCanonical,
      );
    });

    test('mixed forms equivalent (fraction vs decimal)', () {
      expect(
        checkAnswer(ql('-2, -0.5, 0, 1/2, 5'), '-2, -1/2, 0, 0.5, 5'),
        AnswerOutcome.equivalentNonCanonical,
      );
    });

    test('order matters — reversed list is wrong', () {
      expect(
        checkAnswer(ql('-2, 0, 3'), '3, 0, -2'),
        AnswerOutcome.wrong,
      );
    });

    test('different length is wrong', () {
      expect(
        checkAnswer(ql('1, 2, 3'), '1, 2, 3, 4'),
        AnswerOutcome.wrong,
      );
    });

    test('unparseable entry is wrong', () {
      expect(
        checkAnswer(ql('1, 2, 3'), '1, x, 3'),
        AnswerOutcome.wrong,
      );
    });

    test('any single value off is wrong', () {
      expect(
        checkAnswer(ql('-167, -2, 0, 2, 3'), '-167, -2, 0, 2, 4'),
        AnswerOutcome.wrong,
      );
    });
  });
}
