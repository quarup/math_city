/// Chooses the read-aloud voice from the ones the device has installed.
///
/// The platform engines hand out their smallest voice unless asked for a
/// better one: on iOS the "compact" tier, even when a parent has
/// downloaded an Enhanced or Premium voice in Settings. This looks at the
/// installed list and names the best, or nothing when there is no better
/// voice to be had, so the engine's own default (and whatever the family
/// chose in the system settings) stays in charge.
library;

/// One installed voice, as the platform describes it.
class InstalledVoice {
  const InstalledVoice({
    required this.name,
    required this.locale,
    required this.quality,
    this.identifier = '',
    this.needsNetwork = false,
    this.installed = true,
  });

  /// Reads one entry of flutter_tts's `getVoices` list. iOS sends
  /// `identifier` and a quality of default / enhanced / premium; Android
  /// sends `network_required`, a tab-separated `features` list and a
  /// quality from "very low" to "very high".
  factory InstalledVoice.fromPlatform(Map<Object?, Object?> map) {
    String field(String key) => map[key]?.toString() ?? '';
    return InstalledVoice(
      name: field('name'),
      locale: field('locale'),
      quality: field('quality'),
      identifier: field('identifier'),
      needsNetwork: field('network_required') == '1',
      installed: !field('features').split('\t').contains('notInstalled'),
    );
  }

  final String name;
  final String locale;
  final String quality;

  /// iOS only: the voice's unique id (`com.apple.voice.premium.en-US.Ava`).
  final String identifier;

  /// Android only: the voice is synthesized on a server.
  final bool needsNetwork;

  /// Android only: false while the voice's data is not on the device.
  final bool installed;

  /// What flutter_tts's `setVoice` takes.
  Map<String, String> toPlatform() => {
    'name': name,
    'locale': locale,
    if (identifier.isNotEmpty) 'identifier': identifier,
  };
}

/// Higher is better. The iOS and Android scales are never compared with
/// each other, so they can share one table.
const _rank = <String, int>{
  'premium': 3,
  'enhanced': 2,
  'default': 1,
  'very high': 5,
  'high': 4,
  'normal': 3,
  'low': 2,
  'very low': 1,
};

/// Voices that are installed everywhere but are jokes or deliberately
/// robotic (Bells, Bad News, the Eloquence family), and a person's own
/// cloned voice. None of them should read a math question.
bool _isNovelty(InstalledVoice v) {
  final id = v.identifier.toLowerCase();
  return id.contains('eloquence') ||
      id.contains('speech.synthesis.voice') ||
      id.contains('personalvoice');
}

/// The best usable voice in [voices] for [languageTag], or null when
/// none is better than the rest, which is the case on a device where
/// nobody has downloaded anything. Usable means on the device and working
/// offline.
///
/// With [anyRegion] (iOS), every region of the language competes and the
/// higher tier wins: a Premium British voice beats an Enhanced American
/// one, and a parent who downloads the voice at the top of the list (UK)
/// still gets it. Within a tier the [languageTag] region comes first,
/// then the name, so the choice is stable from one launch to the next.
InstalledVoice? pickBestVoice(
  Iterable<InstalledVoice> voices, {
  String languageTag = 'en-US',
  bool anyRegion = false,
}) {
  String tag(String locale) => locale.toLowerCase().replaceAll('_', '-');
  final wanted = tag(languageTag);
  final language = wanted.split('-').first;
  bool speaks(InstalledVoice v) {
    final locale = tag(v.locale);
    if (locale == wanted) return true;
    return anyRegion && locale.split('-').first == language;
  }

  final usable = [
    for (final v in voices)
      if (speaks(v) && v.installed && !v.needsNetwork && !_isNovelty(v)) v,
  ];
  if (usable.isEmpty) return null;
  int rank(InstalledVoice v) => _rank[v.quality.toLowerCase()] ?? 0;
  int home(InstalledVoice v) => tag(v.locale) == wanted ? 0 : 1;
  usable.sort((a, b) {
    final byRank = rank(b).compareTo(rank(a));
    if (byRank != 0) return byRank;
    final byHome = home(a).compareTo(home(b));
    return byHome != 0 ? byHome : a.name.compareTo(b.name);
  });
  if (rank(usable.first) == rank(usable.last)) return null;
  return usable.first;
}

/// Google's speech engine, whose voices update through the Play Store.
const googleTtsEngine = 'com.google.android.tts';

/// The engine to switch to on Android, or null to stay on the device's
/// default: Google's, when it is installed and is not already the default
/// (Samsung devices default to Samsung's own engine).
String? pickAndroidEngine({
  required String? defaultEngine,
  required Iterable<String> engines,
}) {
  if (defaultEngine == googleTtsEngine) return null;
  return engines.contains(googleTtsEngine) ? googleTtsEngine : null;
}
