import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:math_city/domain/questions/decimal.dart';
import 'package:math_city/domain/questions/diagram_spec.dart';
import 'package:math_city/domain/questions/generated_question.dart';
import 'package:math_city/domain/questions/generator_registry.dart';

const _iterations = 300;

GeneratedQuestion _gen(GeneratorRegistry r, String id, [int seed = 13]) =>
    r.generate(id, random: Random(seed));

void _expectThreeDistinctDistractors(GeneratedQuestion q) {
  expect(q.distractors, hasLength(3));
  expect(q.distractors.toSet(), hasLength(3));
  expect(q.distractors, isNot(contains(q.correctAnswer)));
}

void main() {
  late GeneratorRegistry registry;
  setUp(() => registry = GeneratorRegistry.defaultRegistry());

  group('area_rectangle_formula', () {
    test('area = length × width', () {
      final re = RegExp(
        r'^A rectangle has length (\d+) and width (\d+)\. What is its area\?$',
      );
      for (var i = 0; i < _iterations; i++) {
        final q = _gen(registry, 'area_rectangle_formula', i);
        final m = re.firstMatch(q.prompt);
        expect(m, isNotNull, reason: q.prompt);
        final l = int.parse(m!.group(1)!);
        final w = int.parse(m.group(2)!);
        expect(q.correctAnswer, '${l * w}');
        _expectThreeDistinctDistractors(q);
      }
    });
  });

  group('perimeter_polygon', () {
    test('square: 4s; rectangle: 2(l+w)', () {
      final sq = RegExp(
        r'^A square has side length (\d+)\. What is its perimeter\?$',
      );
      final rect = RegExp(
        r'^A rectangle has length (\d+) and width (\d+)\. What is its perimeter\?$',
      );
      for (var i = 0; i < _iterations; i++) {
        final q = _gen(registry, 'perimeter_polygon', i);
        final sm = sq.firstMatch(q.prompt);
        final rm = rect.firstMatch(q.prompt);
        if (sm != null) {
          final s = int.parse(sm.group(1)!);
          expect(q.correctAnswer, '${4 * s}');
        } else if (rm != null) {
          final l = int.parse(rm.group(1)!);
          final w = int.parse(rm.group(2)!);
          expect(q.correctAnswer, '${2 * (l + w)}');
        } else {
          fail('unrecognised prompt shape: ${q.prompt}');
        }
        _expectThreeDistinctDistractors(q);
      }
    });
  });

  group('area_parallelogram', () {
    test('area = base × height', () {
      final re = RegExp(
        r'^A parallelogram has base (\d+) and height (\d+)\. What is its area\?$',
      );
      for (var i = 0; i < _iterations; i++) {
        final q = _gen(registry, 'area_parallelogram', i);
        final m = re.firstMatch(q.prompt);
        expect(m, isNotNull, reason: q.prompt);
        final base = int.parse(m!.group(1)!);
        final height = int.parse(m.group(2)!);
        expect(q.correctAnswer, '${base * height}');
        _expectThreeDistinctDistractors(q);
      }
    });
  });

  group('area_trapezoid', () {
    test('area = (b1 + b2) × h ÷ 2 (always integer)', () {
      final re = RegExp(
        r'^A trapezoid has parallel sides of length (\d+) and (\d+), and '
        r'height (\d+)\. What is its area\?$',
      );
      for (var i = 0; i < _iterations; i++) {
        final q = _gen(registry, 'area_trapezoid', i);
        final m = re.firstMatch(q.prompt);
        expect(m, isNotNull, reason: q.prompt);
        final b1 = int.parse(m!.group(1)!);
        final b2 = int.parse(m.group(2)!);
        final h = int.parse(m.group(3)!);
        expect(
          ((b1 + b2) * h).isEven,
          isTrue,
          reason: '(b1+b2)·h must be even: ${q.prompt}',
        );
        expect(q.correctAnswer, '${(b1 + b2) * h ~/ 2}');
        _expectThreeDistinctDistractors(q);
      }
    });
  });

  group('perimeter_unknown_side', () {
    test('answer = P÷2 − l (valid rectangle)', () {
      final re = RegExp(
        r'^A rectangle has perimeter (\d+) and length (\d+)\. What is its width\?$',
      );
      for (var i = 0; i < _iterations; i++) {
        final q = _gen(registry, 'perimeter_unknown_side', i);
        final m = re.firstMatch(q.prompt);
        expect(m, isNotNull, reason: q.prompt);
        final p = int.parse(m!.group(1)!);
        final l = int.parse(m.group(2)!);
        final w = int.parse(q.correctAnswer);
        expect(2 * (l + w), p);
        _expectThreeDistinctDistractors(q);
      }
    });
  });

  group('area_triangle', () {
    test('area = base × height ÷ 2 (always integer)', () {
      final re = RegExp(
        r'^A triangle has base (\d+) and height (\d+)\. What is its area\?$',
      );
      for (var i = 0; i < _iterations; i++) {
        final q = _gen(registry, 'area_triangle', i);
        final m = re.firstMatch(q.prompt);
        expect(m, isNotNull, reason: q.prompt);
        final b = int.parse(m!.group(1)!);
        final h = int.parse(m.group(2)!);
        expect((b * h).isEven, isTrue, reason: 'base×height must be even');
        expect(q.correctAnswer, '${b * h ~/ 2}');
        _expectThreeDistinctDistractors(q);
      }
    });
  });

  group('supplementary_angles', () {
    test('answer = 180 − a; a never equals 90', () {
      final re = RegExp(
        r'^Two angles are supplementary\. One is (\d+)°\. '
        r'What is the other\?$',
      );
      for (var i = 0; i < _iterations; i++) {
        final q = _gen(registry, 'supplementary_angles', i);
        final m = re.firstMatch(q.prompt);
        expect(m, isNotNull, reason: q.prompt);
        final a = int.parse(m!.group(1)!);
        expect(a, isNot(90), reason: 'a == 90 would yield duplicate answer');
        expect(q.correctAnswer, '${180 - a}');
        _expectThreeDistinctDistractors(q);
      }
    });
  });

  group('complementary_angles', () {
    test('answer = 90 − a; a never equals 45', () {
      final re = RegExp(
        r'^Two angles are complementary\. One is (\d+)°\. '
        r'What is the other\?$',
      );
      for (var i = 0; i < _iterations; i++) {
        final q = _gen(registry, 'complementary_angles', i);
        final m = re.firstMatch(q.prompt);
        expect(m, isNotNull, reason: q.prompt);
        final a = int.parse(m!.group(1)!);
        expect(a, isNot(45), reason: 'a == 45 would yield duplicate answer');
        expect(q.correctAnswer, '${90 - a}');
        _expectThreeDistinctDistractors(q);
      }
    });
  });

  group('vertical_angles', () {
    test('vertical = a; adjacent = 180 − a; both modes covered', () {
      final re = RegExp(
        r'^One angle is (\d+)°\. '
        r'What is the angle (vertical to|adjacent to) it\?$',
      );
      final modesSeen = <String>{};
      for (var i = 0; i < _iterations; i++) {
        final q = _gen(registry, 'vertical_angles', i);
        final m = re.firstMatch(q.prompt);
        expect(m, isNotNull, reason: q.prompt);
        final a = int.parse(m!.group(1)!);
        final relation = m.group(2)!;
        modesSeen.add(relation);
        final expected = relation == 'vertical to' ? a : 180 - a;
        expect(q.correctAnswer, '$expected');
        _expectThreeDistinctDistractors(q);
      }
      expect(modesSeen, containsAll(<String>['vertical to', 'adjacent to']));
    });
  });

  group('triangle_angle_sum', () {
    test('answer = 180 − a − b; all three angles positive', () {
      final re = RegExp(
        r'^A triangle has angles (\d+)° and (\d+)°\. '
        r'What is the third angle\?$',
      );
      for (var i = 0; i < _iterations; i++) {
        final q = _gen(registry, 'triangle_angle_sum', i);
        final m = re.firstMatch(q.prompt);
        expect(m, isNotNull, reason: q.prompt);
        final a = int.parse(m!.group(1)!);
        final b = int.parse(m.group(2)!);
        final c = 180 - a - b;
        // Thinner corners have no room for their number.
        expect(c, greaterThanOrEqualTo(20));
        expect(a, greaterThanOrEqualTo(20));
        expect(b, greaterThanOrEqualTo(20));
        expect(q.correctAnswer, '$c');
        _expectThreeDistinctDistractors(q);
      }
    });
  });

  group('parallel_lines_transversal', () {
    test('the step picture draws both angles at their true size', () {
      for (var i = 0; i < _iterations; i++) {
        final q = _gen(registry, 'parallel_lines_transversal', i);
        for (final step in q.steps!) {
          final [known, asked] = (step.diagram! as SketchSpec).angles;
          expect('${known.sweepDeg}°', known.label);
          expect('${asked.sweepDeg}', q.correctAnswer);
          expect(asked.label, '?');
        }
      }
    });

    test(
      'equal-angle relations return a; co-interior returns 180 − a',
      () {
        final re = RegExp(
          r'^Two parallel lines are cut by a transversal\. '
          r'One angle is (\d+)°\. '
          'What is the (corresponding|alternate interior|'
          r'alternate exterior|co-interior) angle\?$',
        );
        final relationsSeen = <String>{};
        for (var i = 0; i < _iterations; i++) {
          final q = _gen(registry, 'parallel_lines_transversal', i);
          final m = re.firstMatch(q.prompt);
          expect(m, isNotNull, reason: q.prompt);
          final a = int.parse(m!.group(1)!);
          final relation = m.group(2)!;
          relationsSeen.add(relation);
          final expected = relation == 'co-interior' ? 180 - a : a;
          expect(q.correctAnswer, '$expected');
          _expectThreeDistinctDistractors(q);
        }
        expect(
          relationsSeen,
          containsAll(<String>[
            'corresponding',
            'alternate interior',
            'alternate exterior',
            'co-interior',
          ]),
        );
      },
    );
  });

  // ─────────────────────────────────────────────────────────────────────
  // π-bearing generators — π = 3.14 throughout, decimal canonical answers
  // ─────────────────────────────────────────────────────────────────────

  group('circle_circumference', () {
    test('answer = 2 × 3.14 × r as a canonical decimal', () {
      for (var i = 0; i < _iterations; i++) {
        final q = _gen(registry, 'circle_circumference', i);
        final spec = q.diagram! as CircleSpec;
        final r = spec.radius;
        final expected = Decimal(2 * 314 * r, 2).toCanonical();
        expect(q.correctAnswer, expected);
        expect(q.answerFormat, AnswerFormat.decimal);
        _expectThreeDistinctDistractors(q);
      }
    });
  });

  group('area_circle', () {
    test('answer = 3.14 × r² as a canonical decimal', () {
      for (var i = 0; i < _iterations; i++) {
        final q = _gen(registry, 'area_circle', i);
        final spec = q.diagram! as CircleSpec;
        final r = spec.radius;
        final expected = Decimal(314 * r * r, 2).toCanonical();
        expect(q.correctAnswer, expected);
        expect(q.answerFormat, AnswerFormat.decimal);
        _expectThreeDistinctDistractors(q);
      }
    });
  });

  group('volume_cylinder', () {
    test('answer = 3.14 × r² × h', () {
      final re = RegExp(
        r'^A cylinder has radius (\d+) and height (\d+)\. '
        r'What is its volume\? Use π ≈ 3\.14\.$',
      );
      for (var i = 0; i < _iterations; i++) {
        final q = _gen(registry, 'volume_cylinder', i);
        final m = re.firstMatch(q.prompt);
        expect(m, isNotNull, reason: q.prompt);
        final r = int.parse(m!.group(1)!);
        final h = int.parse(m.group(2)!);
        final expected = Decimal(314 * r * r * h, 2).toCanonical();
        expect(q.correctAnswer, expected);
        expect(q.answerFormat, AnswerFormat.decimal);
        _expectThreeDistinctDistractors(q);
      }
    });
  });

  group('volume_cone', () {
    test('answer = (3.14 × r² × h) / 3; numerator always divisible by 3', () {
      final re = RegExp(
        r'^A cone has radius (\d+) and height (\d+)\. '
        r'What is its volume\? Use π ≈ 3\.14\.$',
      );
      for (var i = 0; i < _iterations; i++) {
        final q = _gen(registry, 'volume_cone', i);
        final m = re.firstMatch(q.prompt);
        expect(m, isNotNull, reason: q.prompt);
        final r = int.parse(m!.group(1)!);
        final h = int.parse(m.group(2)!);
        expect(
          (r * r * h) % 3,
          0,
          reason: 'r²·h must be divisible by 3 for exact answer',
        );
        final expected = Decimal(314 * r * r * h ~/ 3, 2).toCanonical();
        expect(q.correctAnswer, expected);
        expect(q.answerFormat, AnswerFormat.decimal);
        _expectThreeDistinctDistractors(q);
      }
    });
  });

  group('volume_sphere', () {
    test('answer = (4 × 3.14 × r³) / 3; r ∈ {3, 6, 9}', () {
      final re = RegExp(
        r'^A sphere has radius (\d+)\. What is its volume\? '
        r'Use π ≈ 3\.14\.$',
      );
      for (var i = 0; i < _iterations; i++) {
        final q = _gen(registry, 'volume_sphere', i);
        final m = re.firstMatch(q.prompt);
        expect(m, isNotNull, reason: q.prompt);
        final r = int.parse(m!.group(1)!);
        expect(r % 3, 0, reason: 'r must be divisible by 3');
        expect(r, anyOf(3, 6, 9));
        final expected = Decimal(4 * 314 * r * r * r ~/ 3, 2).toCanonical();
        expect(q.correctAnswer, expected);
        expect(q.answerFormat, AnswerFormat.decimal);
        _expectThreeDistinctDistractors(q);
      }
    });
  });
}
