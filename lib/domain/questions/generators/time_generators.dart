import 'dart:math';

import 'package:math_city/domain/questions/diagram_spec.dart';
import 'package:math_city/domain/questions/distractors.dart';
import 'package:math_city/domain/questions/generated_question.dart';

String _formatTime(int hour, int minute) {
  final mm = minute.toString().padLeft(2, '0');
  return '$hour:$mm';
}

/// Walk-through for reading a clock whose minute hand sits on a numeral
/// (`minute` a multiple of 5): the hour, the minutes, then the time.
List<WalkthroughStep> _readClockSteps(int hour, int minute) {
  final correct = _formatTime(hour, minute);
  final next = (hour % 12) + 1;
  final prev = hour == 1 ? 12 : hour - 1;
  // The numeral the minute hand points at.
  final numeral = minute == 0 ? 12 : minute ~/ 5;
  const asking = DiagramMark.asking;
  const worked = DiagramMark.worked;

  // Slips when writing the time: the numeral as the minutes (1:06), the
  // hands swapped (6:05), the next hour.
  final slips = <String>[];
  for (final t in [
    _formatTime(hour, numeral),
    _formatTime(numeral, (hour * 5) % 60),
    _formatTime(next, minute),
    _formatTime(prev, minute),
  ]) {
    if (t != correct && !slips.contains(t) && slips.length < 3) slips.add(t);
  }

  return [
    WalkthroughStep(
      prompt: minute == 0
          ? 'Which number does the short hour hand point at?'
          : 'Which number did the short hour hand pass last?',
      answer: '$hour',
      distractors: stepDistractors([next, numeral, prev], answer: hour),
      diagram: ClockSpec(
        hour: hour,
        minute: minute,
        hourHandMark: asking,
        notes: const [ClockNote('hour ?', mark: asking)],
      ),
    ),
    WalkthroughStep(
      // Two lines at most: above the number pad a third line is cut off.
      prompt: minute == 0
          ? 'The minute hand is at 12. How many minutes have passed?'
          : minute == 30
          ? 'The minute hand is halfway around. How many minutes?'
          : 'Count by 5s from 12 to the $numeral. How many minutes?',
      answer: '$minute',
      distractors: stepDistractors(
        minute == 0 ? [12, 30, 5] : [numeral, minute + 5, minute - 5],
        answer: minute,
      ),
      diagram: ClockSpec(
        hour: hour,
        minute: minute,
        hourHandMark: worked,
        minuteHandMark: asking,
        arcs: [ClockArc(fromMinute: 0, toMinute: minute)],
        notes: [
          ClockNote('hour $hour'),
          const ClockNote('minutes ?', mark: asking),
        ],
      ),
    ),
    WalkthroughStep(
      prompt: 'Write the hour, then the minutes. What time is it?',
      answer: correct,
      distractors: slips,
      diagram: ClockSpec(
        hour: hour,
        minute: minute,
        hourHandMark: worked,
        minuteHandMark: worked,
        arcs: [ClockArc(fromMinute: 0, toMinute: minute, mark: worked)],
        notes: [
          ClockNote('hour $hour'),
          ClockNote('minutes ${minute.toString().padLeft(2, '0')}'),
        ],
      ),
    ),
  ];
}

/// Tell time on the hour or half-hour. Diagram = analog clock.
GeneratedQuestion timeToHourHalf(Random rand) {
  final hour = rand.nextInt(12) + 1; // 1..12
  final minute = rand.nextBool() ? 0 : 30;
  final correct = _formatTime(hour, minute);
  // Pool of plausible alt-times for distractors.
  final pool = <String>[
    _formatTime((hour % 12) + 1, minute), // hour off by 1
    _formatTime(hour == 1 ? 12 : hour - 1, minute), // other hour off
    _formatTime(hour, minute == 0 ? 30 : 0), // swapped half/whole
    _formatTime((hour % 12) + 1, minute == 0 ? 30 : 0),
  ];
  return GeneratedQuestion(
    conceptId: 'time_to_hour_half',
    prompt: 'What time is it?',
    diagram: ClockSpec(hour: hour, minute: minute),
    correctAnswer: correct,
    distractors: stringDistractorsFromPool(correct, pool, rand),
    explanation: [
      if (minute == 0)
        "The minute hand points at 12 — that means o'clock."
      else
        'The minute hand points at 6 — that means half past.',
      if (minute == 0)
        'The hour hand points at $hour, so the time is $correct.'
      else
        'The hour hand sits between $hour and ${(hour % 12) + 1}: $correct.',
    ],
    steps: _readClockSteps(hour, minute),
  );
}

/// Tell time to 5-minute increments.
GeneratedQuestion timeTo5Min(Random rand) {
  final hour = rand.nextInt(12) + 1; // 1..12
  final minute = rand.nextInt(12) * 5; // 0, 5, 10, ..., 55
  final correct = _formatTime(hour, minute);
  final altMinutes = <int>{
    (minute + 5) % 60,
    (minute + 55) % 60,
    (minute + 30) % 60,
    (minute + 10) % 60,
  }..remove(minute);
  final pool = <String>[
    for (final m in altMinutes) _formatTime(hour, m),
    _formatTime((hour % 12) + 1, minute),
    _formatTime(hour == 1 ? 12 : hour - 1, minute),
  ];
  return GeneratedQuestion(
    conceptId: 'time_to_5_min',
    prompt: 'What time is it?',
    diagram: ClockSpec(hour: hour, minute: minute),
    correctAnswer: correct,
    distractors: stringDistractorsFromPool(correct, pool, rand),
    explanation: [
      'Count by 5s around the clock to find the minutes.',
      if (minute == 0)
        'The minute hand is at 12 (0 minutes).'
      else
        'The minute hand is at ${minute ~/ 5} ($minute minutes).',
      if (minute == 0)
        'The hour hand points at $hour, so the time is $correct.'
      else
        'The hour hand is past $hour, so the time is $correct.',
    ],
    steps: _readClockSteps(hour, minute),
  );
}
