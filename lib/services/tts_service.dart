import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:math_city/domain/questions/spoken_text.dart';
import 'package:math_city/domain/speech/voice_picker.dart';

/// One thing to say, named so the screen can show which of its parts is
/// being spoken (the prompt, the second answer, a diagram label).
class SpeechItem {
  /// Question text: prepared for the voice by [spokenFormOf].
  SpeechItem(this.id, String display) : text = spokenFormOf(display);

  /// Prose (a story beat, a letter) said exactly as written.
  SpeechItem.plain(this.id, String text)
    : text = SpokenText(text, text, [
        SpokenToken(
          display: text,
          displayStart: 0,
          spoken: text,
          spokenStart: 0,
        ),
      ]);

  final String id;

  /// The spoken form, with the map back to the screen text.
  final SpokenText text;
}

/// What the engine is saying right now.
@immutable
class SpeechProgress {
  const SpeechProgress({
    required this.owner,
    required this.item,
    this.wordStart,
    this.wordEnd,
  });

  final Object owner;
  final SpeechItem item;

  /// Offsets into [SpeechItem.text]'s spoken string of the word being
  /// spoken, once the engine reports progress; null until it does.
  final int? wordStart;
  final int? wordEnd;

  /// The screen token being spoken, if the engine has said where it is.
  SpokenToken? get token =>
      wordStart == null ? null : item.text.tokenAt(wordStart!);
}

/// How the voice in use compares with what the device could have.
enum VoiceStatus {
  /// Not looked at yet, or a platform with nothing to download.
  unknown,

  /// The small voice the device ships with; a better one can be had.
  basic,

  /// A downloaded Enhanced or Premium voice is in use.
  better,
}

/// Thin wrapper around `flutter_tts` for reading question prompts and
/// story beats aloud. Uses the OS-native engine on each platform
/// (AVSpeechSynthesizer on iOS, TextToSpeech on Android) so we ship no
/// voice data, and asks it for the best voice the device has installed
/// (see [pickBestVoice]).
///
/// The service is a Riverpod singleton (see `tts_provider.dart`). The
/// caller decides *when* to speak; the enabled/disabled toggle is
/// enforced upstream by checking `ttsEnabledProvider` before invoking
/// [speak]. This keeps the service stateless w.r.t. the player
/// preference.
class TtsService {
  TtsService();

  final FlutterTts _tts = FlutterTts();
  bool _initialised = false;

  /// Who is speaking and which word they are on; null while silent.
  /// Widgets listen to this to ring the part being read and light up the
  /// word, and to turn a speaker button into a stop button.
  final ValueNotifier<SpeechProgress?> progress = ValueNotifier(null);

  /// Who started the current utterance, if they said. A screen that is
  /// replaced by the next one is disposed only after the route transition
  /// finishes — by which time the new screen is already speaking — so a
  /// screen's "stop on dispose" must not silence someone else's speech.
  Object? _owner;

  /// The rest of the current sequence, spoken one after another as the
  /// engine reports each utterance complete.
  List<SpeechItem> _queue = const [];

  /// Bumped on every speak/stop so a late completion callback from an
  /// earlier utterance can't advance a newer queue.
  int _generation = 0;

  Future<void> _ensureInitialised() async {
    if (!_initialised) {
      _initialised = true;
      // No cancel handler: the only cancels are our own stop() calls, which
      // clear the state themselves — and the engine reports the cancel of
      // the old utterance *after* the next one has started, so acting on it
      // would silence the wrong one.
      _tts
        ..setProgressHandler(_onProgress)
        ..setCompletionHandler(_onComplete)
        ..setErrorHandler((_) => _onSilent());
      // A parent can download a better voice in the system settings while
      // the app waits in the background, so look again after every return.
      AppLifecycleListener(
        onResume: () {
          _voiceSetUp = null;
          unawaited(checkVoice());
        },
      );
    }
    await (_voiceSetUp ??= _setUpVoice());
  }

  /// The voice set-up in flight or done; null when it must run (again).
  Future<void>? _voiceSetUp;
  bool _engineChosen = false;

  Future<void> _setUpVoice() async {
    // The engine comes first: switching it starts a fresh engine that has
    // forgotten the language, rate and voice.
    if (defaultTargetPlatform == TargetPlatform.android && !_engineChosen) {
      _engineChosen = true;
      try {
        final engines = await _tts.getEngines;
        final engine = pickAndroidEngine(
          defaultEngine: (await _tts.getDefaultEngine)?.toString(),
          engines: [
            if (engines is List)
              for (final e in engines) e.toString(),
          ],
        );
        if (engine != null) await _tts.setEngine(engine);
      } on Exception {
        // Stay on the device's default engine.
      }
    }
    await _tts.setLanguage('en-US');
    // Slightly slower than the platform default — kid voices land better
    // around ~0.45 on iOS / ~0.5 on Android. flutter_tts normalises to a
    // 0..1 range so the same number works cross-platform.
    await _tts.setSpeechRate(0.45);
    await _tts.setPitch(1);
    try {
      final voices = await _tts.getVoices;
      if (voices is! List) return;
      // Android stays in its own region: its engines grade regions
      // differently, and a US child would get a British voice for it.
      final ios = defaultTargetPlatform == TargetPlatform.iOS;
      final best = pickBestVoice(
        voices.whereType<Map<Object?, Object?>>().map(
          InstalledVoice.fromPlatform,
        ),
        anyRegion: ios,
      );
      if (best != null) await _tts.setVoice(best.toPlatform());
      // Only iOS has a better voice a parent can go and download.
      if (ios) {
        voiceInUse.value = best;
        final next = best == null ? VoiceStatus.basic : VoiceStatus.better;
        if (voiceStatus.value == VoiceStatus.basic &&
            next == VoiceStatus.better) {
          newVoiceArrived.value = true;
        }
        voiceStatus.value = next;
      }
    } on Exception {
      // Keep the engine's default voice for the language.
    }
  }

  /// Whether the device could do better than the voice in use. Stays
  /// [VoiceStatus.unknown] until [checkVoice] or the first utterance, and
  /// for good on Android.
  final ValueNotifier<VoiceStatus> voiceStatus = ValueNotifier(
    VoiceStatus.unknown,
  );

  /// The downloaded voice chosen over the system default, for the About
  /// page to name; null while the default voice is reading.
  final ValueNotifier<InstalledVoice?> voiceInUse = ValueNotifier(null);

  /// Turns true when a better voice shows up while the app is running: a
  /// parent downloaded one in Settings and came back. Whoever announces
  /// it sets this back to false.
  final ValueNotifier<bool> newVoiceArrived = ValueNotifier(false);

  /// Sets the voice up without speaking, so [voiceStatus] is known before
  /// anything is read aloud. Never throws.
  Future<void> checkVoice() async {
    try {
      await _ensureInitialised();
    } on Exception {
      // No speech engine: the status stays unknown.
    }
  }

  /// Speaks [text], interrupting anything currently in flight. No-op for
  /// empty input. Failures (e.g. missing TTS engine on Android emulators
  /// without Google TTS installed) are swallowed — TTS is an accessibility
  /// affordance, not a correctness boundary, so we'd rather degrade
  /// silently than crash the question flow.
  ///
  /// Pass [owner] (typically the calling `State`) to let that owner later
  /// stop only its own utterance — see [stop].
  Future<void> speak(String text, {Object? owner}) =>
      speakAll([SpeechItem.plain('text', text)], owner: owner);

  /// Speaks [items] one after another (a prompt, then each answer),
  /// interrupting anything in flight. [progress] names the item under way.
  Future<void> speakAll(List<SpeechItem> items, {Object? owner}) async {
    final generation = ++_generation;
    _owner = owner;
    _queue = items.where((i) => i.text.text.trim().isNotEmpty).toList();
    progress.value = null;
    if (_queue.isEmpty) return;
    try {
      await _ensureInitialised();
      await _tts.stop();
      if (generation != _generation) return;
      await _speakNext();
    } on Exception {
      // Intentional swallow — see doc above.
      _onSilent();
    }
  }

  Future<void> _speakNext() async {
    if (_queue.isEmpty) {
      progress.value = null;
      return;
    }
    final item = _queue.first;
    _queue = _queue.sublist(1);
    progress.value = SpeechProgress(owner: _owner ?? this, item: item);
    await _tts.speak(item.text.text);
  }

  void _onProgress(String text, int start, int end, String word) {
    final current = progress.value;
    // A late word from the utterance just interrupted is not ours.
    if (current == null || text != current.item.text.text) return;
    progress.value = SpeechProgress(
      owner: current.owner,
      item: current.item,
      wordStart: start,
      wordEnd: end,
    );
  }

  void _onComplete() {
    final generation = _generation;
    // The engine's completion lands on the platform thread's schedule; a
    // stop() in between must win.
    unawaited(
      Future<void>.microtask(() async {
        if (generation != _generation) return;
        try {
          await _speakNext();
        } on Exception {
          _onSilent();
        }
      }),
    );
  }

  void _onSilent() {
    _queue = const [];
    progress.value = null;
  }

  /// Whether [owner]'s item [itemId] is the one being spoken right now.
  bool isSpeaking(Object owner, String itemId) {
    final p = progress.value;
    return p != null && identical(p.owner, owner) && p.item.id == itemId;
  }

  /// Stops any in-flight utterance. Safe to call before initialisation.
  /// With [owner], stops only if [owner] started the current utterance.
  Future<void> stop({Object? owner}) async {
    if (owner != null && !identical(owner, _owner)) return;
    _generation++;
    _onSilent();
    if (!_initialised) return;
    try {
      await _tts.stop();
    } on Exception {
      // ignore
    }
  }
}
