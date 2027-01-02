import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:math_city/data/database.dart';
import 'package:math_city/domain/proficiency/proficiency_band.dart';
import 'package:math_city/domain/questions/question_source.dart';
import 'package:math_city/presentation/question/number_pad_widget.dart';
import 'package:math_city/presentation/question/question_screen.dart';
import 'package:math_city/presentation/theme/app_theme.dart';
import 'package:math_city/state/player_provider.dart';

import '../../support/bundled_questions.dart';

/// The longest bundled stories must never be drawn over the answers. That
/// raises no overflow error, so it is measured: where the card, or the
/// scrolling window it sits in, ends and where the answers start.
void main() {
  setUp(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);
  final bundled = loadBundledQuestions();

  for (final size in const [Size(360, 616), Size(390, 763), Size(820, 1100)]) {
    for (final keypad in [false, true]) {
      testWidgets(
        'the longest stories stay clear of the answers, '
        '${size.width.toInt()} wide, ${keypad ? 'keypad' : 'choices'}',
        (tester) async {
          tester.view.physicalSize = size * 2;
          tester.view.devicePixelRatio = 2;
          addTearDown(tester.view.reset);
          final scope = ProviderContainer(
            overrides: [
              appDatabaseProvider.overrideWithValue(
                AppDatabase(NativeDatabase.memory()),
              ),
            ],
          );
          addTearDown(scope.dispose);
          for (final id in const [
            'add_sub_2step_word_problems',
            'mult_compare_word',
            'mult_div_word_2step',
          ]) {
            final longest = bundled[id]!.reduce(
              (a, b) => a.prompt.length >= b.prompt.length ? a : b,
            );
            final q = QuestionSource.fromDataset(longest);
            await tester.pumpWidget(
              UncontrolledProviderScope(
                container: scope,
                child: MaterialApp(
                  key: UniqueKey(),
                  theme: AppTheme.light,
                  home: QuestionScreen(
                    conceptId: q.conceptId,
                    band: keypad
                        ? ProficiencyBand.comfortable
                        : ProficiencyBand.challenging,
                    debugMode: true,
                    question: q,
                  ),
                ),
              ),
            );
            for (var i = 0; i < 6; i++) {
              await tester.pump(const Duration(milliseconds: 100));
            }
            expect(tester.takeException(), isNull);
            final pad = find.byType(NumberPadWidget);
            final answers = tester.getTopLeft(
              pad.evaluate().isNotEmpty
                  ? pad
                  : find.byType(OutlinedButton).first,
            );
            final window = find.ancestor(
              of: find.byType(Card).first,
              matching: find.byType(SingleChildScrollView),
            );
            final scroll = tester.widget<SingleChildScrollView>(window.first);
            final clipped = scroll.clipBehavior != Clip.none;
            final bottom = clipped
                ? tester.getBottomLeft(window.first).dy
                : tester.getBottomLeft(find.byType(Card).first).dy;
            expect(bottom, lessThanOrEqualTo(answers.dy), reason: id);
          }
        },
      );
    }
  }
}
