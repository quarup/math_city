import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:math_city/domain/avatar/adventurer_config.dart';
import 'package:math_city/presentation/about/about_screen.dart';
import 'package:math_city/presentation/about/voice_help.dart';
import 'package:math_city/presentation/home/home_pills.dart';
import 'package:math_city/presentation/player/name_step.dart';
import 'package:math_city/presentation/theme/app_theme.dart';
import 'package:math_city/services/tts_service.dart';
import 'package:math_city/state/tts_provider.dart';

/// A speech service with no engine behind it: the test sets the voice
/// status by hand and reads back what was spoken.
class FakeTts extends TtsService {
  final spoken = <String>[];

  @override
  Future<void> checkVoice() async {}

  @override
  Future<void> speak(String text, {Object? owner}) async => spoken.add(text);

  @override
  Future<void> stop({Object? owner}) async {}
}

void main() {
  Future<FakeTts> pump(
    WidgetTester tester,
    Widget home, {
    VoiceStatus status = VoiceStatus.basic,
    Size size = const Size(390, 844),
  }) async {
    tester.view.physicalSize = size * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final tts = FakeTts()..voiceStatus.value = status;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [ttsServiceProvider.overrideWithValue(tts)],
        child: MaterialApp(theme: AppTheme.light, home: home),
      ),
    );
    await tester.pumpAndSettle();
    return tts;
  }

  const pills = Scaffold(body: Center(child: HomePills()));

  test('the steps name the Settings menu the OS version has', () {
    expect(
      speechSettingsName('Version 27.0.1 (Build 24A446)'),
      'Read & Speak',
    );
    expect(speechSettingsName('Version 26.0 (Build 23A341)'), 'Read & Speak');
    expect(
      speechSettingsName('Version 18.6 (Build 22G86)'),
      'Spoken Content',
    );
    expect(speechSettingsName('Version 15.8'), 'Spoken Content');
    expect(speechSettingsName('unknown'), 'Read & Speak');
  });

  group('home pills', () {
    testWidgets('the voice pill shows only while the voice is basic', (
      tester,
    ) async {
      final tts = await pump(tester, pills);
      expect(find.text('Get a better voice'), findsOneWidget);
      expect(find.text('About'), findsOneWidget);

      tts.voiceStatus.value = VoiceStatus.better;
      await tester.pumpAndSettle();
      expect(find.text('Get a better voice'), findsNothing);
      expect(find.text('About'), findsOneWidget);

      tts.voiceStatus.value = VoiceStatus.unknown;
      await tester.pumpAndSettle();
      expect(find.text('Get a better voice'), findsNothing);
    });

    testWidgets('the voice pill opens the steps, whose sample speaks', (
      tester,
    ) async {
      final tts = await pump(tester, pills);
      await tester.tap(find.text('Get a better voice'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.textContaining('box at the top'), findsOneWidget);
      expect(find.textContaining("iPhone's own voice"), findsOneWidget);
      await tester.tap(find.text('Hear the voice you have now'));
      expect(tts.spoken, hasLength(1));
      await tester.ensureVisible(find.text('Got it'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Got it'));
      await tester.pumpAndSettle();
      expect(find.textContaining('box at the top'), findsNothing);
    });

    testWidgets('the steps sheet fits a phone on its side', (tester) async {
      await pump(tester, pills, size: const Size(844, 390));
      await tester.tap(find.text('Get a better voice'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('About opens the About page', (tester) async {
      await pump(tester, pills);
      await tester.tap(find.text('About'));
      await tester.pumpAndSettle();
      expect(find.byType(AboutScreen), findsOneWidget);
    });

    testWidgets('a voice that arrives is announced once', (tester) async {
      final tts = await pump(tester, pills);
      tts
        ..voiceStatus.value = VoiceStatus.better
        ..newVoiceArrived.value = true;
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('New voice is on'), findsOneWidget);
      expect(tts.newVoiceArrived.value, isFalse);
      await tester.tap(find.text('Hear it'));
      expect(tts.spoken, hasLength(1));
    });
  });

  group('name screen card', () {
    Widget step() => NameStep(avatar: const AdventurerConfig(), onNext: (_) {});
    final card = find.text('Grown-ups: want a better voice?');

    testWidgets('appears after the first listen and closes', (tester) async {
      await pump(tester, step());
      expect(card, findsNothing);
      await tester.tap(find.byIcon(Icons.volume_up_rounded).first);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(card, findsOneWidget);

      await tester.tap(find.text('Show me how'));
      await tester.pumpAndSettle();
      expect(find.textContaining('box at the top'), findsOneWidget);
      await tester.ensureVisible(find.text('Got it'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Got it'));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      expect(card, findsNothing);
      // Listening again does not bring it back.
      await tester.tap(find.byIcon(Icons.volume_up_rounded).first);
      await tester.pumpAndSettle();
      expect(card, findsNothing);
    });

    testWidgets('never shows when the voice is already better', (
      tester,
    ) async {
      await pump(tester, step(), status: VoiceStatus.better);
      await tester.tap(find.byIcon(Icons.volume_up_rounded).first);
      await tester.pumpAndSettle();
      expect(card, findsNothing);
    });

    for (final size in const [
      Size(844, 390),
      Size(1366, 1024),
      Size(320, 568),
    ]) {
      testWidgets('no overflow after a listen at $size', (tester) async {
        await pump(tester, step(), size: size);
        await tester.tap(find.byIcon(Icons.volume_up_rounded).first);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }
  });
}
