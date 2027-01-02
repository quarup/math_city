import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:math_city/data/database.dart';
import 'package:math_city/domain/proficiency/proficiency_band.dart';
import 'package:math_city/domain/questions/generated_question.dart';
import 'package:math_city/domain/questions/generator_registry.dart';
import 'package:math_city/domain/questions/question_source.dart';
import 'package:math_city/presentation/question/fraction_boxes.dart';
import 'package:math_city/presentation/question/number_pad_widget.dart';
import 'package:math_city/presentation/question/question_screen.dart';
import 'package:math_city/presentation/result/result_screen.dart';
import 'package:math_city/presentation/theme/app_theme.dart';
import 'package:math_city/presentation/widgets/keep_together.dart';
import 'package:math_city/state/player_provider.dart';

import '../../support/bundled_questions.dart';

/// The guided walk-through on the real question screen (plan.md Phase 15),
/// played by tapping, for every concept that has steps, in both input modes
/// and on every screen shape: no overflow at any step, the ghost appears on
/// a missed step, and the question comes back unassisted at the end.
const _sizes = <String, Size>{
  'small phone': Size(360, 616),
  'iPhone': Size(390, 763),
  'iPhone on its side': Size(844, 390),
  'iPad': Size(820, 1100),
  'iPad on its side': Size(1180, 740),
};

const _together = "Let's work it out together";
const _solo = 'Now you try. All by yourself.';
const _again = 'Not quite. Have another look.';

/// Pictures of walk-throughs without a device, for whoever is writing
/// steps. Off unless `WALK_SHOTS_OUT` names a folder:
///
/// ```sh
/// WALK_SHOTS_OUT=/tmp/shots WALK_SHOTS_CONCEPTS=slope_from_two_points,x \
///   flutter test test/presentation/question/walkthrough_flow_test.dart \
///   --plain-name 'walk-through pictures'
/// ```
///
/// `WALK_SHOTS_SIZE='small phone'` picks another of [_sizes].
///
/// Writes `<id>__question.png`, `__stepN.png`, `__ghost.png` and
/// `__redo.png` at iPhone size (`WALK_SHOTS_SEED` picks the question,
/// `WALK_SHOTS_KEYPAD=1` a typing block, `WALK_SHOTS_DATASET=1` the bundled
/// questions, where the seed is the item's place in its file). The pictures
/// use Roboto, not the device's font, so they show layout and content; the
/// simulator sweep stays the check of record.
final String? _shotsOut = Platform.environment['WALK_SHOTS_OUT'];
final GlobalKey _shotKey = GlobalKey();

Future<void> _loadFonts() async {
  final root = Platform.environment['FLUTTER_ROOT']!;
  final dir = '$root/bin/cache/artifacts/material_fonts';
  Future<ByteData> read(String name) async =>
      ByteData.sublistView(await File('$dir/$name').readAsBytes());
  final roboto = FontLoader('Roboto')
    ..addFont(read('Roboto-Regular.ttf'))
    ..addFont(read('Roboto-Medium.ttf'))
    ..addFont(read('Roboto-Bold.ttf'))
    ..addFont(read('Roboto-Black.ttf'));
  final icons = FontLoader('MaterialIcons')
    ..addFont(read('MaterialIcons-Regular.otf'));
  await roboto.load();
  await icons.load();
}

Future<void> _shot(WidgetTester tester, String name) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(_shotKey),
  );
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 1.5);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    File('$_shotsOut/$name.png')
      ..createSync(recursive: true)
      ..writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}

/// A prompt on screen, wherever its lines are kept from ending.
Finder _prompt(String prompt) {
  String plain(String s) => s.replaceAll('\u00A0', ' ');
  final wanted = plain(keepTogether(prompt));
  return find.byWidgetPredicate(
    (w) =>
        w is Text && plain(w.data ?? w.textSpan?.toPlainText() ?? '') == wanted,
    description: 'prompt "$prompt"',
  );
}

void main() {
  setUp(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);
  final registry = GeneratorRegistry.defaultRegistry();
  final bundled = loadBundledQuestions();

  /// Concepts whose generator gives steps, found by looking.
  final concepts = [
    for (final id in registry.implementedConceptIds)
      if (registry.generate(id, random: Random(1)).steps != null) id,
  ];

  // One database and container per test, not per question: a test plays
  // every concept, and hundreds left open until its end took gigabytes.
  ProviderContainer? shared;

  Future<ProviderContainer> openContainer() async {
    final db = AppDatabase(NativeDatabase.memory());
    await db.createPlayer(name: 'Sam', gradeLevel: 3, avatarConfigJson: '{}');
    final container = ProviderContainer(
      overrides: [appDatabaseProvider.overrideWithValue(db)],
    );
    addTearDown(() {
      container.dispose();
      shared = null;
    });
    return shared = container;
  }

  Future<void> pump(
    WidgetTester tester,
    Size size,
    GeneratedQuestion q, {
    required bool keypad,
    required DebugTrack track,
  }) async {
    tester.view.physicalSize = size * 2;
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final container = shared ?? await openContainer();
    await tester.pumpWidget(
      RepaintBoundary(
        key: _shotKey,
        child: UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            // A fresh navigator per question: the last one ended on its
            // result screen.
            key: UniqueKey(),
            theme: AppTheme.light,
            home: QuestionScreen(
              conceptId: q.conceptId,
              band: keypad
                  ? ProficiencyBand.comfortable
                  : ProficiencyBand.challenging,
              debugMode: true,
              question: q,
              seed: 7,
              debugTrack: track,
            ),
          ),
        ),
      ),
    );
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Finder key(String label) => find.descendant(
    of: find.byType(NumberPadWidget),
    matching: find.text(label),
  );
  final check = find.descendant(
    of: find.byType(NumberPadWidget),
    matching: find.byIcon(Icons.check_rounded),
  );

  Future<void> type(WidgetTester tester, String text) async {
    for (final c in text.split('')) {
      // `.last`: the pad's own answer field can show the same text as a
      // key (after typing one 6, "6" is there twice); the keys come last.
      final label = switch (c) {
        '-' => '−',
        ' ' => 'and',
        _ => c,
      };
      await tester.tap(key(label).last);
      await tester.pump();
    }
  }

  Future<void> tapChoice(WidgetTester tester, String label) async {
    final button = find.widgetWithText(
      OutlinedButton,
      keepTogether(label),
    );
    expect(button, findsOneWidget, reason: 'choice "$label"');
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pump();
  }

  /// Whether [q] shows a number pad in a [keypad] block (the screen's rule).
  bool usesPadFor(GeneratedQuestion q, {required bool keypad}) =>
      keypad && !q.multipleChoiceOnly && formatSupportsKeypad(q.answerFormat);

  /// Answers the step on screen, right or wrong, the way a kid would.
  Future<void> answerStep(
    WidgetTester tester,
    WalkthroughStep step, {
    required bool keypad,
    required bool right,
  }) async {
    final entry = step.resolvedEntry(questionUsesKeypad: keypad);
    if (entry == StepEntry.choices) {
      await tapChoice(tester, right ? step.answer : step.distractors.first);
      return;
    }
    final wrong =
        (step.answer.startsWith('1') ? '2' : '1') * step.answer.length;
    await type(tester, right ? step.answer : wrong);
    await tester.tap(check);
    await tester.pump();
  }

  /// Answers the question itself.
  Future<void> answerQuestion(
    WidgetTester tester,
    GeneratedQuestion q, {
    required bool keypad,
    required bool right,
  }) async {
    final answer = right ? q.correctAnswer : q.distractors.first;
    final usesPad =
        keypad && !q.multipleChoiceOnly && formatSupportsKeypad(q.answerFormat);
    // A scratch-pad question on a phone folds its keypad behind Answer.
    final open = find.text('Answer');
    if (usesPad && open.evaluate().isNotEmpty) {
      await tester.tap(open);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
    }
    if (!usesPad) {
      await tapChoice(tester, answer);
    } else if (q.usesFractionBoxes) {
      final [n, d] = answer.split('/');
      await type(tester, n);
      await tester.tap(check); // moves to the bottom box
      await tester.pump();
      await type(tester, d);
      await tester.tap(check);
    } else {
      // The pad has no comma key; "70,000" is typed as 70000.
      await type(tester, answer.replaceAll(',', ''));
      await tester.tap(check);
    }
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> walkAllSteps(
    WidgetTester tester,
    GeneratedQuestion q, {
    required bool keypad,
    bool missFirst = false,
    Future<void> Function(String name)? shot,
  }) async {
    final steps = q.steps!;
    final pad = usesPadFor(q, keypad: keypad);
    for (final (i, step) in steps.indexed) {
      expect(
        _prompt(step.prompt),
        findsOneWidget,
        reason: 'step ${i + 1}',
      );
      expect(
        tester.takeException(),
        isNull,
        reason: 'step ${i + 1} layout ${q.conceptId}',
      );
      await shot?.call('step${i + 1}');
      if (missFirst && i == 0) {
        await answerStep(tester, step, keypad: pad, right: false);
        expect(find.text('Try again'), findsOneWidget);
        expect(
          _prompt(step.prompt),
          findsOneWidget,
          reason: 'stays put',
        );
        expect(
          tester.takeException(),
          isNull,
          reason: 'ghost layout ${q.conceptId}',
        );
        await shot?.call('ghost');
        // Copying the ghost goes on without Check for typed steps.
        final entry = step.resolvedEntry(questionUsesKeypad: pad);
        if (entry == StepEntry.choices) {
          await tapChoice(tester, step.answer);
        } else {
          await type(tester, step.answer);
        }
      } else {
        await answerStep(tester, step, keypad: pad, right: true);
      }
    }
    expect(find.text(_solo), findsOneWidget);
    expect(
      tester.takeException(),
      isNull,
      reason: 'redo layout ${q.conceptId}',
    );
    await shot?.call('redo');
  }

  testWidgets('walk-through pictures', skip: _shotsOut == null, (tester) async {
    await tester.runAsync(_loadFonts);
    final env = Platform.environment;
    final wanted = env['WALK_SHOTS_CONCEPTS']?.split(',') ?? concepts;
    final seed = int.parse(env['WALK_SHOTS_SEED'] ?? '3');
    final keypad = env['WALK_SHOTS_KEYPAD'] == '1';
    final size = _sizes[env['WALK_SHOTS_SIZE'] ?? 'iPhone']!;
    final fromDataset = env['WALK_SHOTS_DATASET'] == '1';
    for (final id in wanted) {
      final q = fromDataset
          ? QuestionSource.fromDataset(bundled[id]![seed % bundled[id]!.length])
          : registry.generate(id, random: Random(seed));
      Future<void> shot(String name) => _shot(tester, '${id}__$name');
      // The question as it is first met, then the walk-through.
      await pump(
        tester,
        size,
        q,
        keypad: keypad,
        track: DebugTrack.newInMode,
      );
      await shot('question');
      if (q.steps == null) continue;
      await pump(
        tester,
        size,
        q,
        keypad: keypad,
        track: DebugTrack.intro,
      );
      await walkAllSteps(
        tester,
        q,
        keypad: keypad,
        missFirst: true,
        shot: shot,
      );
    }
  });

  for (final (i, MapEntry(key: name, value: size)) in _sizes.entries.indexed) {
    for (final keypad in [false, true]) {
      // Each run plays its own numbers, so the ten runs cover ten
      // questions per concept instead of one.
      final seed = 3 + i * 2 + (keypad ? 1 : 0);
      final mode = keypad ? 'keypad' : 'choices';
      testWidgets('$name, $mode: every walk-through plays without overflow', (
        tester,
      ) async {
        // Every concept is played before the test fails, so one run lists
        // all that is broken.
        final broken = <String>[];
        final questions = [
          for (final id in concepts)
            registry.generate(id, random: Random(seed)),
          // Three bundled questions of each concept that has them.
          for (final pool in bundled.values)
            for (var k = 0; k < 3; k++)
              QuestionSource.fromDataset(
                pool[(seed * 7 + k * 31) % pool.length],
              ),
        ];
        for (final q in questions) {
          if (q.steps == null) continue;
          try {
            await pump(
              tester,
              size,
              q,
              keypad: keypad,
              track: DebugTrack.intro,
            );
            expect(find.text(_together), findsOneWidget);
            await walkAllSteps(tester, q, keypad: keypad, missFirst: true);
            await answerQuestion(tester, q, keypad: keypad, right: true);
            expect(find.byType(ResultScreen), findsOneWidget);
            expect(find.text('Correct!'), findsOneWidget);
            expect(tester.takeException(), isNull);
          } on Object catch (e) {
            tester.takeException();
            broken.add('${q.conceptId} (seed $seed) "${q.prompt}": $e');
          }
        }
        expect(broken, isEmpty, reason: broken.join('\n'));
      });
    }
  }

  testWidgets('little track record: a miss starts the walk-through at once', (
    tester,
  ) async {
    final q = registry.generate('slope_from_two_points', random: Random(3));
    await pump(
      tester,
      _sizes['iPhone']!,
      q,
      keypad: false,
      track: DebugTrack.newInMode,
    );
    expect(find.text(_together), findsNothing);
    await answerQuestion(tester, q, keypad: false, right: false);
    expect(find.text(_together), findsOneWidget);
    expect(find.byType(ResultScreen), findsNothing);
    await walkAllSteps(tester, q, keypad: false);
    // Missing the unassisted redo shows the answer with its worked steps.
    await answerQuestion(tester, q, keypad: false, right: false);
    expect(find.byType(ResultScreen), findsOneWidget);
    expect(find.text('Not quite…'), findsOneWidget);
  });

  testWidgets('a good track record: one more try, then the walk-through', (
    tester,
  ) async {
    final q = registry.generate('slope_from_two_points', random: Random(3));
    await pump(
      tester,
      _sizes['iPhone']!,
      q,
      keypad: false,
      track: DebugTrack.steady,
    );
    await answerQuestion(tester, q, keypad: false, right: false);
    expect(find.text(_again), findsOneWidget);
    expect(find.text(_together), findsNothing);
    // The choice already tried is struck out.
    final tried = tester.widget<OutlinedButton>(
      find.widgetWithText(OutlinedButton, q.distractors.first),
    );
    expect(tried.onPressed, isNull);
    await tapChoice(tester, q.distractors[1]);
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text(_together), findsOneWidget);
  });

  testWidgets('without a track, debug mode keeps the plain red screen', (
    tester,
  ) async {
    final q = registry.generate('slope_from_two_points', random: Random(3));
    tester.view.physicalSize = _sizes['iPhone']! * 2;
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final db = AppDatabase(NativeDatabase.memory());
    await db.createPlayer(name: 'Sam', gradeLevel: 3, avatarConfigJson: '{}');
    final container = ProviderContainer(
      overrides: [appDatabaseProvider.overrideWithValue(db)],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppTheme.light,
          home: QuestionScreen(
            conceptId: q.conceptId,
            band: ProficiencyBand.challenging,
            debugMode: true,
            question: q,
          ),
        ),
      ),
    );
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await answerQuestion(tester, q, keypad: false, right: false);
    expect(find.byType(ResultScreen), findsOneWidget);
  });

  testWidgets('the fraction walk-through fills the bottom box, then the top', (
    tester,
  ) async {
    final q = registry.generate('fraction_a_over_b', random: Random(3));
    await pump(
      tester,
      _sizes['iPhone']!,
      q,
      keypad: true,
      track: DebugTrack.intro,
    );
    FractionBoxes boxes() => tester.widget(find.byType(FractionBoxes));
    expect(boxes().denominatorState, FractionBoxState.active);
    expect(boxes().numeratorState, FractionBoxState.locked);
    await answerStep(tester, q.steps![0], keypad: true, right: true);
    expect(boxes().denominatorState, FractionBoxState.kept);
    expect(boxes().denominator, q.steps![0].answer);
    expect(boxes().numeratorState, FractionBoxState.active);
    await answerStep(tester, q.steps![1], keypad: true, right: true);
    // Back to the question: both boxes empty and open.
    expect(find.text(_solo), findsOneWidget);
    expect(boxes().numerator, isEmpty);
    expect(boxes().denominator, isEmpty);
  });
}
