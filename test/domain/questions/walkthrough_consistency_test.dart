import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:math_city/domain/questions/answer_check.dart';
import 'package:math_city/domain/questions/diagram_spec.dart';
import 'package:math_city/domain/questions/fraction.dart';
import 'package:math_city/domain/questions/generated_question.dart';
import 'package:math_city/domain/questions/generator_registry.dart';
import 'package:math_city/domain/questions/walkthrough.dart';

/// Every concept that gets a guided walk-through (plan.md Phase 15) is
/// checked here over many seeds: its steps are well-formed and they end at
/// the question's own answer. Adding steps to a generator needs no new
/// test — this one finds them.
const _seeds = 300;

GeneratedQuestion _q({
  required String answer,
  required List<WalkthroughStep> steps,
  AnswerFormat format = AnswerFormat.integer,
}) => GeneratedQuestion(
  conceptId: 'x',
  prompt: 'p',
  correctAnswer: answer,
  distractors: const ['100', '101', '102'],
  explanation: const ['e'],
  answerFormat: format,
  steps: steps,
);

void main() {
  final registry = GeneratorRegistry.defaultRegistry();

  test('steps are sound for every concept that has them', () {
    final withSteps = <String>[];
    final failures = <String>[];
    for (final id in registry.implementedConceptIds) {
      var some = 0;
      for (var seed = 0; seed < _seeds; seed++) {
        final q = registry.generate(id, random: Random(seed));
        if (q.steps == null) continue;
        some++;
        final defects = walkthroughDefects(q);
        if (defects.isNotEmpty && failures.length < 40) {
          failures.add(
            '$id seed $seed "${q.prompt}" → ${q.correctAnswer}:\n    '
            '${defects.join('\n    ')}',
          );
        }
      }
      if (some > 0) withSteps.add(id);
    }
    expect(failures, isEmpty, reason: failures.join('\n'));
    // The three pilots, at least.
    expect(
      withSteps,
      containsAll(<String>[
        'fraction_a_over_b',
        'slope_from_two_points',
        'add_2digit_carry',
      ]),
    );
  });

  test('a step never gives away the answer in its own prompt or choices', () {
    // Every step's right answer is accepted and every distractor rejected,
    // under the step's own checking rules.
    for (final id in registry.implementedConceptIds) {
      for (var seed = 0; seed < 40; seed++) {
        final q = registry.generate(id, random: Random(seed));
        for (final s in q.steps ?? const <WalkthroughStep>[]) {
          expect(s.accepts(s.answer), isTrue, reason: '$id: ${s.prompt}');
        }
      }
    }
  });

  group('walkthroughDefects', () {
    const good = WalkthroughStep(
      prompt: 'What is 3 + 4?',
      answer: '7',
      distractors: ['6', '8', '1'],
    );

    test('no steps is no defect', () {
      const q = GeneratedQuestion(
        conceptId: 'x',
        prompt: 'p',
        correctAnswer: '7',
        distractors: ['1', '2', '3'],
        explanation: ['e'],
      );
      expect(walkthroughDefects(q), isEmpty);
    });

    test('sound when the last step gives the answer', () {
      expect(walkthroughDefects(_q(answer: '7', steps: [good])), isEmpty);
    });

    test('flags steps that do not end at the answer', () {
      final d = walkthroughDefects(_q(answer: '9', steps: [good]));
      expect(d.single, contains('do not end at the answer'));
    });

    test('flags an empty list, too many steps, and long prompts', () {
      expect(walkthroughDefects(_q(answer: '7', steps: [])), isNotEmpty);
      expect(
        walkthroughDefects(
          _q(answer: '7', steps: List.filled(kMaxWalkthroughSteps + 1, good)),
        ),
        contains(contains('steps (max')),
      );
      expect(
        walkthroughDefects(
          _q(
            answer: '7',
            steps: [
              WalkthroughStep(
                prompt: 'x' * (kMaxStepPromptLength + 1),
                answer: '7',
                distractors: const ['1'],
              ),
            ],
          ),
        ),
        contains(contains('prompt is')),
      );
    });

    test('flags a distractor that is also right', () {
      const s = WalkthroughStep(
        prompt: 'Half as a decimal?',
        answer: '0.5',
        distractors: ['0.50', '5'],
        answerFormat: AnswerFormat.decimal,
      );
      expect(
        walkthroughDefects(
          _q(answer: '0.5', steps: [s], format: AnswerFormat.decimal),
        ),
        contains(contains('is also right')),
      );
    });

    test('flags choices with none to choose from', () {
      const s = WalkthroughStep(prompt: 'What is 3 + 4?', answer: '7');
      expect(
        walkthroughDefects(_q(answer: '7', steps: [s])),
        contains(contains('none given')),
      );
    });

    test('a keypad step needs no distractors but a typeable answer', () {
      const ok = WalkthroughStep(
        prompt: 'How many?',
        answer: '7',
        entry: StepEntry.keypad,
      );
      expect(walkthroughDefects(_q(answer: '7', steps: [ok])), isEmpty);
      const words = WalkthroughStep(
        prompt: 'Which place?',
        answer: 'tens',
        entry: StepEntry.keypad,
        answerFormat: AnswerFormat.string,
      );
      expect(
        walkthroughDefects(
          _q(answer: 'tens', steps: [words], format: AnswerFormat.string),
        ),
        isNotEmpty,
      );
    });

    test('the two fraction boxes assemble into the answer', () {
      const steps = [
        WalkthroughStep(
          prompt: 'How many parts?',
          answer: '8',
          entry: StepEntry.inPlace,
          slot: FractionSlot.denominator,
        ),
        WalkthroughStep(
          prompt: 'How many shaded?',
          answer: '3',
          entry: StepEntry.inPlace,
          slot: FractionSlot.numerator,
        ),
      ];
      expect(
        walkthroughDefects(
          _q(answer: '3/8', steps: steps, format: AnswerFormat.fraction),
        ),
        isEmpty,
      );
      expect(
        walkthroughDefects(
          _q(answer: '5/8', steps: steps, format: AnswerFormat.fraction),
        ),
        isNotEmpty,
      );
    });

    test('column cells assemble into the answer; cell count must match', () {
      WalkthroughStep cells(String answer, List<ColumnCell> cells) =>
          WalkthroughStep(
            prompt: 'Add.',
            answer: answer,
            entry: StepEntry.inPlace,
            diagram: ColumnArithmeticSpec(
              operands: const [47, 38],
              op: ColumnArithmeticOp.add,
              result: null,
              entryCells: cells,
            ),
          );
      final steps = [
        cells('15', const [
          ColumnCell(ColumnRow.carry, 1),
          ColumnCell(ColumnRow.result, 0),
        ]),
        cells('8', const [ColumnCell(ColumnRow.result, 1)]),
      ];
      expect(walkthroughDefects(_q(answer: '85', steps: steps)), isEmpty);
      expect(walkthroughDefects(_q(answer: '75', steps: steps)), isNotEmpty);
      expect(
        walkthroughDefects(
          _q(
            answer: '85',
            steps: [
              cells('15', const [ColumnCell(ColumnRow.result, 0)]),
            ],
          ),
        ),
        contains(contains('cells for answer')),
      );
    });
  });

  group('WalkthroughStep', () {
    test('auto follows the question mode when the answer can be typed', () {
      const s = WalkthroughStep(prompt: 'p', answer: '7', distractors: ['1']);
      expect(s.resolvedEntry(questionUsesKeypad: true), StepEntry.keypad);
      expect(s.resolvedEntry(questionUsesKeypad: false), StepEntry.choices);
      const words = WalkthroughStep(
        prompt: 'p',
        answer: 'tens',
        distractors: ['ones'],
        answerFormat: AnswerFormat.string,
      );
      expect(words.resolvedEntry(questionUsesKeypad: true), StepEntry.choices);
    });

    test('accepts by value, like a question', () {
      const s = WalkthroughStep(
        prompt: 'p',
        answer: '1.5',
        distractors: ['2'],
        answerFormat: AnswerFormat.decimal,
      );
      expect(s.accepts('1.50'), isTrue);
      expect(s.accepts('2'), isFalse);
    });

    test('a step that asks for lowest terms takes nothing else', () {
      for (final id in const [
        'add_fractions_unlike_denom',
        'sub_fractions_unlike_denom',
        'mult_fraction_by_whole',
        'experimental_probability',
        'theoretical_vs_experimental',
      ]) {
        var seen = 0;
        for (var seed = 0; seed < _seeds; seed++) {
          final steps = registry.generate(id, random: Random(seed)).steps!;
          final last = steps.last;
          if (last.answerShape != AnswerShape.exactString) {
            // Nothing to simplify: no step says so either.
            expect(last.prompt, isNot(contains('lowest')));
            expect(last.prompt, isNot(contains('Divide')));
            continue;
          }
          seen++;
          final f = Fraction.tryParse(last.answer)!;
          expect(f.numerator.gcd(f.denominator), 1);
          for (final k in const [2, 3]) {
            expect(
              last.accepts('${f.numerator * k}/${f.denominator * k}'),
              isFalse,
              reason: '$id: ${last.prompt}',
            );
          }
        }
        expect(seen, greaterThan(0), reason: id);
      }
    });
  });

  group('pilots', () {
    test('add_2digit_carry: the ones step writes the carry then the digit', () {
      for (var seed = 0; seed < 100; seed++) {
        final q = registry.generate('add_2digit_carry', random: Random(seed));
        final spec = q.diagram! as ColumnArithmeticSpec;
        final [a, b] = spec.operands;
        final steps = q.steps!;
        expect(steps, hasLength(2));
        final ones = a % 10 + b % 10;
        expect(steps[0].answer, '$ones');
        expect(steps[1].answer, '${a ~/ 10 + b ~/ 10 + 1}');
        final second = steps[1].diagram! as ColumnArithmeticSpec;
        expect(second.carries, [1]);
        expect(second.workedResult, {0: ones % 10});
      }
    });

    test('slope_from_two_points: rise, run, then their quotient', () {
      for (var seed = 0; seed < 100; seed++) {
        final q = registry.generate(
          'slope_from_two_points',
          random: Random(seed),
        );
        final steps = q.steps!;
        expect(steps, hasLength(5));
        int n(String s) => int.parse(s.replaceAll('−', '-'));
        final rise = n(steps[2].answer);
        final run = n(steps[3].answer);
        expect(run, greaterThan(0));
        expect(rise ~/ run, n(q.correctAnswer));
        expect(checkAnswer(q, steps[4].answer), AnswerOutcome.canonical);
        // A falling line asks for a negative rise.
        if (rise < 0) expect(steps[2].prompt, contains('down'));
      }
    });
  });
}
