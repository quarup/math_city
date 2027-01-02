import 'package:flutter_test/flutter_test.dart';
import 'package:math_city/domain/questions/question_source.dart';
import 'package:math_city/domain/questions/walkthrough.dart';

import '../../support/bundled_questions.dart';

/// Every bundled question is checked, not a sample: there are a few
/// thousand and the list never changes at runtime.
void main() {
  final bundled = loadBundledQuestions();

  test('steps of bundled questions lead to their answer', () {
    final bad = <String>[
      for (final pool in bundled.values)
        for (final item in pool)
          for (final d in walkthroughDefects(QuestionSource.fromDataset(item)))
            '${item.conceptId} "${item.prompt}": $d',
    ];
    expect(bad, isEmpty, reason: bad.take(20).join('\n'));
  });

  test('a rounding miss is told the reason, not the answer again', () {
    for (final id in const [
      'round_to_10',
      'round_to_100',
      'round_multidigit_any_place',
    ]) {
      for (final item in bundled[id]!) {
        final lines = QuestionSource.fromDataset(item).explanation;
        expect(
          lines.last,
          matches('closer to|halfway|already'),
          reason: '${item.prompt} $lines',
        );
      }
    }
    final item = bundled['round_to_100']!.firstWhere(
      (q) => q.prompt.contains('9187'),
    );
    expect(QuestionSource.fromDataset(item).explanation, [
      contains('it is 8, so round up'),
      '9187 is closer to 9200 than to 9100.',
    ]);
  });

  test('an answer the number pad cannot take is offered as choices', () {
    for (final item in [
      ...bundled['elapsed_time']!, // "2:23 PM"
      ...bundled['round_multidigit_any_place']!.where(
        (q) => q.correctAnswer.replaceAll(',', '').length > 8,
      ),
    ]) {
      final q = QuestionSource.fromDataset(item);
      expect(q.multipleChoiceOnly, isTrue, reason: item.correctAnswer);
    }
    final sum = QuestionSource.fromDataset(bundled['add_within_100']!.first);
    expect(sum.multipleChoiceOnly, isFalse);
  });

  test('bundled questions have a walk-through, but for some stories', () {
    // The least each of these may have; every other concept has them all.
    // The stories without steps are too long, or their worked lines don't
    // turn into questions; the sorts have orders too long for a phone.
    const atLeast = {
      'add_sub_2step_word_problems': 141,
      'mult_compare_word': 128,
      'mult_div_word_2step': 72,
      'fraction_word_problems': 51,
      'sort_rationals': 150,
    };
    for (final MapEntry(key: id, value: pool) in bundled.entries) {
      final n = pool
          .where((item) => QuestionSource.fromDataset(item).steps != null)
          .length;
      expect(n, greaterThanOrEqualTo(atLeast[id] ?? pool.length), reason: id);
    }
  });
}
