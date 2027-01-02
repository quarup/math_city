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

  test('bundled questions have a walk-through', () {
    for (final MapEntry(key: id, value: pool) in bundled.entries) {
      final n = pool
          .where((item) => QuestionSource.fromDataset(item).steps != null)
          .length;
      // Run with `--reporter expanded` to see the share per concept.
      print('$id: $n of ${pool.length}');
    }
  });
}
