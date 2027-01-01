import 'package:flutter_test/flutter_test.dart';
import 'package:math_city/domain/speech/voice_picker.dart';

InstalledVoice _ios(String name, String quality, {String locale = 'en-US'}) {
  final tier = quality == 'default' ? 'compact' : quality;
  return InstalledVoice(
    name: name,
    locale: locale,
    quality: quality,
    identifier: 'com.apple.voice.$tier.$locale.$name',
  );
}

InstalledVoice _android(
  String name,
  String quality, {
  bool needsNetwork = false,
  bool installed = true,
}) => InstalledVoice(
  name: name,
  locale: 'en-US',
  quality: quality,
  needsNetwork: needsNetwork,
  installed: installed,
);

void main() {
  group('pickBestVoice on iOS', () {
    test('an untouched device keeps the system default', () {
      final voices = [
        _ios('Samantha', 'default'),
        _ios('Daniel', 'default', locale: 'en-GB'),
        const InstalledVoice(
          name: 'Eddy',
          locale: 'en-US',
          quality: 'default',
          identifier: 'com.apple.eloquence.en-US.Eddy',
        ),
      ];
      expect(pickBestVoice(voices), isNull);
    });

    test('a downloaded Enhanced voice beats compact', () {
      final voices = [
        _ios('Samantha', 'default'),
        _ios('Samantha', 'enhanced'),
      ];
      expect(
        pickBestVoice(voices)!.identifier,
        'com.apple.voice.enhanced.en-US.Samantha',
      );
    });

    test('Premium beats Enhanced, and ties go by name', () {
      final voices = [
        _ios('Samantha', 'default'),
        _ios('Evan', 'enhanced'),
        _ios('Zoe', 'premium'),
        _ios('Ava', 'premium'),
      ];
      expect(pickBestVoice(voices)!.name, 'Ava');
    });

    test('another region is ignored unless asked for', () {
      final voices = [
        _ios('Samantha', 'default'),
        _ios('Daniel', 'premium', locale: 'en-GB'),
      ];
      expect(pickBestVoice(voices), isNull);
      expect(pickBestVoice(voices, anyRegion: true)!.name, 'Daniel');
    });

    test('across regions the higher tier wins, then the home region', () {
      final voices = [
        _ios('Samantha', 'default'),
        _ios('Samantha', 'enhanced'),
        _ios('Jamie', 'premium', locale: 'en-GB'),
        _ios('Amelie', 'premium', locale: 'fr-CA'),
      ];
      expect(pickBestVoice(voices, anyRegion: true)!.name, 'Jamie');
      expect(
        pickBestVoice([
          ...voices,
          _ios('Zoe', 'premium'),
        ], anyRegion: true)!.name,
        'Zoe',
      );
    });

    test('novelty and personal voices are never chosen', () {
      final voices = [
        _ios('Samantha', 'default'),
        const InstalledVoice(
          name: 'Bells',
          locale: 'en-US',
          quality: 'enhanced',
          identifier: 'com.apple.speech.synthesis.voice.Bells',
        ),
        const InstalledVoice(
          name: 'Mine',
          locale: 'en-US',
          quality: 'premium',
          identifier: 'com.apple.speech.personalvoice.ABC',
        ),
      ];
      expect(pickBestVoice(voices), isNull);
    });

    test('no voices at all', () {
      expect(pickBestVoice(const []), isNull);
    });
  });

  group('pickBestVoice on Android', () {
    test('equal local voices leave the engine default alone', () {
      final voices = [
        _android('en-us-x-iob-local', 'high'),
        _android('en-us-x-tpf-local', 'high'),
        _android('en-US-language', 'high'),
      ];
      expect(pickBestVoice(voices), isNull);
    });

    test('network and not-yet-downloaded voices are skipped', () {
      final voices = [
        _android('en-us-x-sfg-network', 'very high', needsNetwork: true),
        _android('en-us-x-tpd-local', 'very high', installed: false),
        _android('en-us-x-iob-local', 'high'),
        _android('en-US-language', 'normal'),
      ];
      expect(pickBestVoice(voices)!.name, 'en-us-x-iob-local');
    });
  });

  test('fromPlatform reads both platforms and toPlatform round-trips', () {
    final ios = InstalledVoice.fromPlatform(const {
      'name': 'Ava',
      'locale': 'en-US',
      'quality': 'premium',
      'gender': 'female',
      'identifier': 'com.apple.voice.premium.en-US.Ava',
    });
    expect(ios.installed, isTrue);
    expect(ios.needsNetwork, isFalse);
    expect(ios.toPlatform(), {
      'name': 'Ava',
      'locale': 'en-US',
      'identifier': 'com.apple.voice.premium.en-US.Ava',
    });

    final android = InstalledVoice.fromPlatform(const {
      'name': 'en-us-x-sfg-network',
      'locale': 'en-US',
      'quality': 'very high',
      'latency': 'normal',
      'network_required': '1',
      'features': 'networkTimeoutMs\tnotInstalled',
    });
    expect(android.needsNetwork, isTrue);
    expect(android.installed, isFalse);
    expect(android.toPlatform(), {
      'name': 'en-us-x-sfg-network',
      'locale': 'en-US',
    });
  });

  group('pickAndroidEngine', () {
    test('switches to Google when another engine is the default', () {
      expect(
        pickAndroidEngine(
          defaultEngine: 'com.samsung.SMT',
          engines: ['com.samsung.SMT', googleTtsEngine],
        ),
        googleTtsEngine,
      );
    });

    test('stays put when Google is the default or is missing', () {
      expect(
        pickAndroidEngine(
          defaultEngine: googleTtsEngine,
          engines: [googleTtsEngine],
        ),
        isNull,
      );
      expect(
        pickAndroidEngine(
          defaultEngine: 'com.amazon.tts',
          engines: ['com.amazon.tts'],
        ),
        isNull,
      );
    });
  });
}
