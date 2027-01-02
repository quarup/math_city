import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:math_city/domain/questions/answer_check.dart';
import 'package:math_city/domain/questions/generated_question.dart';
import 'package:math_city/presentation/question/number_pad_widget.dart';

void main() {
  Future<String?> type(WidgetTester tester, String keys) async {
    String? submitted;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: NumberPadWidget(
            key: UniqueKey(),
            onSubmit: (v) => submitted = v,
            extraChars: const ['.', '/'],
          ),
        ),
      ),
    );
    for (final key in keys.split('')) {
      await tester.tap(
        find.ancestor(
          of: find.text(key),
          matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
        ),
      );
      await tester.pump();
    }
    await tester.tap(find.byIcon(Icons.check_rounded));
    return submitted;
  }

  testWidgets('leading zeros never push out the real digits', (tester) async {
    const question = GeneratedQuestion(
      conceptId: 'skip_count_5',
      prompt: '25, 30, ___, 40',
      correctAnswer: '35',
      distractors: ['30', '40', '31'],
      explanation: [],
    );
    for (final keys in ['35', '0000035', '000000000035']) {
      final typed = await type(tester, keys);
      expect(checkAnswer(question, typed!), isNot(AnswerOutcome.wrong));
    }
  });

  testWidgets('zeros that matter stay', (tester) async {
    expect(await type(tester, '0'), '0');
    expect(await type(tester, '0.05'), '0.05');
    expect(await type(tester, '0.10'), '0.10');
    expect(await type(tester, '100'), '100');
    expect(await type(tester, '3/10'), '3/10');
    expect(await type(tester, '12345678'), '12345678');
  });
}
