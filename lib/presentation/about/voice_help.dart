import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:math_city/presentation/theme/app_palette.dart';
import 'package:math_city/services/tts_service.dart';
import 'package:math_city/state/tts_provider.dart';

/// What the sample button says, and the "new voice" message after it.
const kVoiceSampleText = 'Hello! I read the questions in Math City.';

/// "iPad" on a tablet, "iPhone" on a phone: the sheet only shows on iOS.
String _deviceName(BuildContext context) =>
    MediaQuery.sizeOf(context).shortestSide >= 600 ? 'iPad' : 'iPhone';

/// What Settings calls the menu that holds the voices: *Read & Speak*
/// from iOS 26, *Spoken Content* before it. [osVersion] is
/// `Platform.operatingSystemVersion`, such as "Version 27.0.1 (Build
/// 24A446)"; the newer name is the fallback when it cannot be read.
String speechSettingsName(String osVersion) {
  final major = int.tryParse(
    RegExp(r'\d+').firstMatch(osVersion)?.group(0) ?? '',
  );
  return major != null && major < 26 ? 'Spoken Content' : 'Read & Speak';
}

/// The steps for downloading a better system voice. It only explains:
/// an app cannot start the download or open that page of Settings, and
/// nothing here leaves the app, so it needs no grown-up gate. Once the
/// voice is on the device the speech service finds it by itself.
Future<void> showVoiceHelpSheet(BuildContext context) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      // The sheet is tall now that each step has a drawing: keep it out
      // from under the status bar.
      useSafeArea: true,
      showDragHandle: true,
      constraints: const BoxConstraints(maxWidth: 520),
      builder: (_) => const _VoiceHelpSheet(),
    );

class _VoiceHelpSheet extends ConsumerStatefulWidget {
  const _VoiceHelpSheet();

  @override
  ConsumerState<_VoiceHelpSheet> createState() => _VoiceHelpSheetState();
}

class _VoiceHelpSheetState extends ConsumerState<_VoiceHelpSheet> {
  // Read once: `ref` is off limits in dispose.
  late final TtsService _tts = ref.read(ttsServiceProvider);

  @override
  void dispose() {
    unawaited(_tts.stop(owner: this));
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = theme.extension<AppPalette>()!;
    final device = _deviceName(context);
    final speech = speechSettingsName(Platform.operatingSystemVersion);
    // Each step: the sentence (odd parts are the words to look for on
    // screen) and a drawing of what that part of Settings looks like.
    // Drawn here, not screenshots: Apple's screens are Apple's, and a
    // drawing follows the menu's name on this version of iOS and the
    // device's light or dark look. Each tap lands on a new screen, so
    // each tapped row is its own card with an arrow to the next.
    final steps = <(List<String>, Widget)>[
      (
        ['Open the ', 'Settings', ' app.'],
        const _Screens([
          _SettingsRow(
            'Settings',
            icon: Icons.settings,
            iconColor: Color(0xFF8E8E93),
            chevron: false,
          ),
        ]),
      ),
      (
        ['Tap ', 'Accessibility', ', then ', speech, ', then ', 'Voices', '.'],
        _Screens([
          const _SettingsRow(
            'Accessibility',
            icon: Icons.accessibility_new_rounded,
            iconColor: Color(0xFF0A7AFF),
          ),
          _SettingsRow(
            speech,
            icon: Icons.speaker_notes_rounded,
            iconColor: const Color(0xFF3A3A3C),
          ),
          const _SettingsRow('Voices'),
        ]),
      ),
      (
        ['Tap ', 'English', ', then ', 'Voice', '.'],
        const _Screens([_SettingsRow('English'), _SettingsRow('Voice')]),
      ),
      (
        ['Type ', 'Ava', ' in the ', 'Search', ' box at the top.'],
        const _SearchBar('Ava'),
      ),
      (
        ['Tap the download button next to ', 'Ava (Premium)', '.'],
        const _VoiceList('English (United States)', [
          _SettingsRow('Ava', size: '10.4 MB', voice: true),
          _SettingsRow('Ava (Enhanced)', size: '240.7 MB', voice: true),
          _SettingsRow(
            'Ava (Premium)',
            size: '280.2 MB',
            voice: true,
            marked: true,
          ),
        ]),
      ),
    ];
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Get a better voice',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "Math City reads aloud with your $device's own voice. The "
              'one it comes with is basic. Apple has better ones.',
            ),
            const SizedBox(height: 12),
            ValueListenableBuilder<SpeechProgress?>(
              valueListenable: _tts.progress,
              builder: (context, progress, _) {
                final playing = progress?.owner == this;
                return FilledButton.tonalIcon(
                  onPressed: () => playing
                      ? _tts.stop(owner: this)
                      : _tts.speak(kVoiceSampleText, owner: this),
                  icon: Icon(
                    playing ? Icons.stop_rounded : Icons.play_arrow_rounded,
                  ),
                  label: const Text('Hear the voice you have now'),
                );
              },
            ),
            const SizedBox(height: 14),
            for (final (i, (parts, picture)) in steps.indexed)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 24,
                      height: 24,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primaryContainer,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '${i + 1}',
                        style: theme.textTheme.labelMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: palette.brandTealDeep,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text.rich(
                            TextSpan(
                              children: [
                                for (final (j, part) in parts.indexed)
                                  TextSpan(
                                    text: part,
                                    style: j.isOdd
                                        ? const TextStyle(
                                            fontWeight: FontWeight.w700,
                                          )
                                        : null,
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 6),
                          ExcludeSemantics(child: picture),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 4),
            Text.rich(
              const TextSpan(
                children: [
                  TextSpan(
                    text: 'Free, from Apple. ',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  TextSpan(
                    text:
                        'About 280 MB, so use Wi-Fi. After that it works '
                        'offline. Any Enhanced or Premium English voice '
                        'works: Math City uses the best one by itself.',
                  ),
                ],
              ),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Got it'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The Settings app's colors, light or dark to match the device, so
/// the drawings look like what the parent will see.
enum _SettingsLook {
  light(
    card: Colors.white,
    line: Color(0xFFD9DBE0),
    ink: Color(0xFF1C1C1E),
    muted: Color(0xFF8A8A8E),
    field: Color(0xFFE3E4E8),
  ),
  dark(
    card: Color(0xFF2C2C2E),
    line: Color(0xFF48484A),
    ink: Colors.white,
    muted: Color(0xFFAEAEB2),
    field: Color(0xFF3A3A3C),
  )
  ;

  const _SettingsLook({
    required this.card,
    required this.line,
    required this.ink,
    required this.muted,
    required this.field,
  });

  factory _SettingsLook.of(BuildContext context) =>
      MediaQuery.platformBrightnessOf(context) == Brightness.dark
      ? dark
      : light;

  static const blue = Color(0xFF0A84FF);

  final Color card;
  final Color line;
  final Color ink;
  final Color muted;
  final Color field;

  BoxDecoration get box => BoxDecoration(
    color: card,
    borderRadius: BorderRadius.circular(12),
    border: Border.all(color: line),
  );
}

const _pictureWidth = BoxConstraints(maxWidth: 300);

/// One row from each of several Settings screens, in the order they are
/// tapped: each is its own card, with an arrow down to the next, because
/// each tap opens a new screen.
class _Screens extends StatelessWidget {
  const _Screens(this.rows);

  final List<_SettingsRow> rows;

  @override
  Widget build(BuildContext context) {
    final look = _SettingsLook.of(context);
    return ConstrainedBox(
      constraints: _pictureWidth,
      child: Column(
        children: [
          for (final (i, row) in rows.indexed) ...[
            if (i > 0)
              Icon(
                Icons.arrow_downward_rounded,
                size: 18,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            DecoratedBox(decoration: look.box, child: row),
          ],
        ],
      ),
    );
  }
}

/// One screen's list of voices under its region heading.
class _VoiceList extends StatelessWidget {
  const _VoiceList(this.heading, this.rows);

  final String heading;
  final List<_SettingsRow> rows;

  @override
  Widget build(BuildContext context) {
    final look = _SettingsLook.of(context);
    return ConstrainedBox(
      constraints: _pictureWidth,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 12, bottom: 4),
            child: Text(
              heading,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          DecoratedBox(
            decoration: look.box,
            child: Column(
              children: [
                for (final (i, row) in rows.indexed) ...[
                  if (i > 0) Divider(height: 1, indent: 44, color: look.line),
                  row,
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsRow extends StatelessWidget {
  const _SettingsRow(
    this.label, {
    this.icon,
    this.iconColor,
    this.size,
    this.chevron = true,
    this.voice = false,
    this.marked = false,
  });

  final String label;
  final IconData? icon;
  final Color? iconColor;

  /// A voice's download size, shown small under its name.
  final String? size;
  final bool chevron;

  /// A row of the voice list: a round play button in front, the
  /// cloud-with-arrow download button at the end, no chevron.
  final bool voice;

  /// The voice to get: its row tinted, its download button ringed in
  /// orange with an arrow pointing at it.
  final bool marked;

  @override
  Widget build(BuildContext context) {
    final look = _SettingsLook.of(context);
    final orange = Theme.of(context).extension<AppPalette>()!.streakOrange;
    const download = Icon(
      Icons.cloud_download_outlined,
      size: 21,
      color: _SettingsLook.blue,
    );
    return Container(
      height: voice ? 46 : 38,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      // The row to look for is tinted; the ring goes on its download
      // button, which is the thing to tap.
      decoration: marked
          ? BoxDecoration(
              color: orange.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(11),
            )
          : null,
      child: Row(
        children: [
          if (voice) ...[
            const Icon(
              Icons.play_circle_outline_rounded,
              size: 22,
              color: _SettingsLook.blue,
            ),
            const SizedBox(width: 10),
          ],
          if (icon != null) ...[
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: iconColor,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Icon(icon, size: 17, color: Colors.white),
            ),
            const SizedBox(width: 10),
          ],
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.15,
                    color: look.ink,
                    fontWeight: marked ? FontWeight.w700 : FontWeight.w400,
                  ),
                ),
                if (size != null)
                  Text(
                    size!,
                    style: TextStyle(
                      fontSize: 11,
                      height: 1.15,
                      color: look.muted,
                    ),
                  ),
              ],
            ),
          ),
          if (voice && marked)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.arrow_forward_rounded, size: 18, color: orange),
                const SizedBox(width: 4),
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: look.card,
                    border: Border.all(color: orange, width: 3),
                  ),
                  child: download,
                ),
              ],
            )
          else if (voice)
            // Lined up with the ringed button below it.
            const SizedBox(width: 36, child: download)
          else if (chevron)
            Icon(Icons.chevron_right_rounded, size: 20, color: look.muted),
        ],
      ),
    );
  }
}

/// A drawing of the Search box with [typed] in it.
class _SearchBar extends StatelessWidget {
  const _SearchBar(this.typed);

  final String typed;

  @override
  Widget build(BuildContext context) {
    final look = _SettingsLook.of(context);
    return Container(
      height: 36,
      constraints: _pictureWidth,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: look.field,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Icon(Icons.search_rounded, size: 19, color: look.muted),
          const SizedBox(width: 6),
          Expanded(
            child: Text(typed, style: TextStyle(fontSize: 14, color: look.ink)),
          ),
          Icon(Icons.cancel_rounded, size: 17, color: look.muted),
        ],
      ),
    );
  }
}

/// The nudge on the name screen, shown after the voice is first heard
/// there: one line for the grown-up, a way into the steps, and a close.
class BetterVoiceCard extends StatelessWidget {
  const BetterVoiceCard({
    required this.onShow,
    required this.onClose,
    super.key,
  });

  final VoidCallback onShow;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = theme.extension<AppPalette>()!;
    return Container(
      padding: const EdgeInsets.only(left: 12),
      decoration: BoxDecoration(
        color: palette.speechHighlight,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              'Grown-ups: want a better voice?',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: palette.tileInk,
                height: 1.15,
              ),
            ),
          ),
          const SizedBox(width: 6),
          FilledButton(
            onPressed: onShow,
            style: FilledButton.styleFrom(
              backgroundColor: palette.brandTealDeep,
              foregroundColor: Colors.white,
              visualDensity: VisualDensity.compact,
              padding: const EdgeInsets.symmetric(horizontal: 12),
            ),
            child: const Text('Show me how'),
          ),
          IconButton(
            onPressed: onClose,
            tooltip: 'Close',
            visualDensity: VisualDensity.compact,
            color: palette.tileInk,
            icon: const Icon(Icons.close_rounded, size: 20),
          ),
        ],
      ),
    );
  }
}
