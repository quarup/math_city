import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:math_city/domain/speech/voice_picker.dart';
import 'package:math_city/presentation/about/about_screen.dart';
import 'package:math_city/presentation/about/grown_up_gate.dart';
import 'package:math_city/presentation/theme/app_theme.dart';
import 'package:math_city/services/tts_service.dart';
import 'package:math_city/state/tts_provider.dart';

const _digit = {
  'one': 1,
  'two': 2,
  'three': 3,
  'four': 4,
  'five': 5,
  'six': 6,
  'seven': 7,
  'eight': 8,
  'nine': 9,
};

/// The digits the gate is asking for, read off its words.
List<int> wanted(WidgetTester tester) => tester
    .widget<Text>(find.byKey(const ValueKey('gate-words')))
    .data!
    .split(', ')
    .map((w) => _digit[w]!)
    .toList();

Future<void> typeDigits(WidgetTester tester, List<int> digits) async {
  for (final d in digits) {
    await tester.tap(find.widgetWithText(OutlinedButton, '$d'));
    await tester.pump();
  }
  await tester.pumpAndSettle();
}

void main() {
  Future<void> pump(WidgetTester tester, Widget home, {Size? size}) async {
    tester.view.physicalSize = (size ?? const Size(390, 844)) * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(theme: AppTheme.light, home: home),
      ),
    );
    await tester.pumpAndSettle();
  }

  group('grown-up gate', () {
    Future<bool?> open(WidgetTester tester) async {
      bool? result;
      await pump(
        tester,
        Builder(
          builder: (context) => TextButton(
            onPressed: () async => result = await showGrownUpGate(
              context,
              title: 'This opens a website',
              random: Random(7),
            ),
            child: const Text('go'),
          ),
        ),
      );
      await tester.tap(find.text('go'));
      await tester.pumpAndSettle();
      return result;
    }

    testWidgets('the right numbers pass', (tester) async {
      bool? result;
      await pump(
        tester,
        Builder(
          builder: (context) => TextButton(
            onPressed: () async => result = await showGrownUpGate(
              context,
              title: 'This opens a website',
              random: Random(7),
            ),
            child: const Text('go'),
          ),
        ),
      );
      await tester.tap(find.text('go'));
      await tester.pumpAndSettle();
      await typeDigits(tester, wanted(tester));
      expect(result, isTrue);
      expect(find.byKey(const ValueKey('gate-words')), findsNothing);
    });

    testWidgets('wrong numbers draw new ones and stay shut', (tester) async {
      await open(tester);
      final first = wanted(tester);
      await typeDigits(tester, [for (final d in first) d % 9 + 1]);
      expect(find.byKey(const ValueKey('gate-words')), findsOneWidget);
      expect(find.textContaining('Not quite'), findsOneWidget);
      expect(wanted(tester), isNot(first));
    });

    testWidgets('Cancel fails the gate', (tester) async {
      bool? result;
      await pump(
        tester,
        Builder(
          builder: (context) => TextButton(
            onPressed: () async => result = await showGrownUpGate(
              context,
              title: 'This opens a website',
            ),
            child: const Text('go'),
          ),
        ),
      );
      await tester.tap(find.text('go'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(result, isFalse);
    });
  });

  group('About', () {
    testWidgets('a link opens only after the gate', (tester) async {
      final opened = <Uri>[];
      await pump(
        tester,
        AboutScreen(
          openLink: (uri) async {
            opened.add(uri);
            return true;
          },
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.text('Quarup Barreirinhas'), findsOneWidget);

      await tester.tap(find.text('LinkedIn'));
      await tester.pumpAndSettle();
      expect(find.text('This opens a website'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(opened, isEmpty);

      await tester.tap(find.text('LinkedIn'));
      await tester.pumpAndSettle();
      await typeDigits(tester, wanted(tester));
      expect(opened, [Uri.parse('https://www.linkedin.com/in/quarup')]);
    });

    testWidgets('email goes to the mail app, and says the address when '
        'nothing can open it', (tester) async {
      final opened = <Uri>[];
      await pump(
        tester,
        AboutScreen(
          openLink: (uri) async {
            opened.add(uri);
            return false;
          },
        ),
      );
      await tester.tap(find.text('Write to us'));
      await tester.pumpAndSettle();
      expect(find.text('This opens your mail app'), findsOneWidget);
      await typeDigits(tester, wanted(tester));
      expect(opened, [Uri.parse('mailto:quarup.mc@gmail.com')]);
      expect(find.textContaining('Could not open it'), findsOneWidget);
    });

    testWidgets('the privacy policy reads inside the app, no gate', (
      tester,
    ) async {
      await pump(tester, const AboutScreen());
      await tester.tap(find.text('Privacy policy'));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('gate-words')), findsNothing);
      expect(find.text('Math City Privacy Policy'), findsOneWidget);
      expect(find.text('The short version'), findsOneWidget);
    });

    testWidgets('names the reading voice on iPhone and iPad', (tester) async {
      final tts = TtsService();
      tester.view.physicalSize = const Size(390, 844) * 3;
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [ttsServiceProvider.overrideWithValue(tts)],
          child: MaterialApp(theme: AppTheme.light, home: const AboutScreen()),
        ),
      );
      // Android, or not looked at yet: no row.
      expect(find.text('Reading voice'), findsNothing);

      tts.voiceStatus.value = VoiceStatus.basic;
      await tester.pumpAndSettle();
      expect(find.textContaining('The basic one'), findsOneWidget);

      tts
        ..voiceInUse.value = const InstalledVoice(
          name: 'Jamie',
          locale: 'en-GB',
          quality: 'premium',
        )
        ..voiceStatus.value = VoiceStatus.better;
      await tester.pumpAndSettle();
      expect(find.text('Jamie · Premium · en-GB'), findsOneWidget);
      expect(
        describeVoice(
          const InstalledVoice(
            name: 'Ava',
            locale: 'en-US',
            quality: 'premium',
          ),
        ),
        'Ava · Premium',
      );
    });

    testWidgets('fits a tablet on its side in two columns', (tester) async {
      await pump(tester, const AboutScreen(), size: const Size(1366, 1024));
      expect(tester.takeException(), isNull);
      final about = tester.getTopLeft(find.text('ABOUT MATH CITY'));
      final madeBy = tester.getTopLeft(find.text('MADE BY'));
      expect(madeBy.dx, greaterThan(about.dx + 200));
    });
  });
}
