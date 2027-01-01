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
    // drawing follows the menu's name on this version of iOS.
    final steps = <(List<String>, Widget)>[
      (
        ['Open the ', 'Settings', ' app.'],
        const _SettingsRows([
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
        _SettingsRows([
          const _SettingsRow(
            'Accessibility',
            icon: Icons.accessibility_new_rounded,
            iconColor: Color(0xFF0A7AFF),
          ),
          _SettingsRow(speech),
          const _SettingsRow('Voices'),
        ]),
      ),
      (
        ['Tap ', 'English', ', then ', 'Voice', '.'],
        const _SettingsRows([_SettingsRow('English'), _SettingsRow('Voice')]),
      ),
      (
        ['Type ', 'Ava', ' in the search bar at the top.'],
        const _SearchBar('Ava'),
      ),
      (
        ['Tap the download button for ', 'Ava (Premium)', '.'],
        const _SettingsRows([
          _SettingsRow('Ava', download: true, chevron: false),
          _SettingsRow('Ava (Enhanced)', download: true, chevron: false),
          _SettingsRow(
            'Ava (Premium)',
            download: true,
            chevron: false,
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
                        'Use Wi-Fi for the download. After that it works '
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

/// A drawing of a few rows of the Settings app: white, rounded, a
/// hairline between rows.
class _SettingsRows extends StatelessWidget {
  const _SettingsRows(this.rows);

  final List<_SettingsRow> rows;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 300),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFD9DBE0)),
      ),
      child: Column(
        children: [
          for (final (i, row) in rows.indexed) ...[
            if (i > 0)
              const Divider(height: 1, indent: 12, color: Color(0xFFE3E4E8)),
            row,
          ],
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
    this.chevron = true,
    this.download = false,
    this.marked = false,
  });

  final String label;
  final IconData? icon;
  final Color? iconColor;
  final bool chevron;

  /// Ends in the cloud-with-arrow download button.
  final bool download;

  /// The row to tap: ringed, and its download button filled in.
  final bool marked;

  @override
  Widget build(BuildContext context) {
    const systemBlue = Color(0xFF0A7AFF);
    const ink = Color(0xFF1C1C1E);
    return Container(
      height: 36,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: marked
          ? BoxDecoration(
              borderRadius: BorderRadius.circular(11),
              border: Border.all(
                color: Theme.of(context).extension<AppPalette>()!.streakOrange,
                width: 2.5,
              ),
            )
          : null,
      child: Row(
        children: [
          if (icon != null) ...[
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: iconColor,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Icon(icon, size: 16, color: Colors.white),
            ),
            const SizedBox(width: 10),
          ],
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 14,
                color: ink,
                fontWeight: marked ? FontWeight.w700 : FontWeight.w400,
              ),
            ),
          ),
          if (download)
            const Icon(
              Icons.cloud_download_outlined,
              size: 20,
              color: systemBlue,
            ),
          if (chevron)
            const Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: Color(0xFFB4B6BD),
            ),
        ],
      ),
    );
  }
}

/// A drawing of the search bar with [typed] in it.
class _SearchBar extends StatelessWidget {
  const _SearchBar(this.typed);

  final String typed;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 34,
      constraints: const BoxConstraints(maxWidth: 300),
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFE3E4E8),
        borderRadius: BorderRadius.circular(17),
      ),
      child: Row(
        children: [
          const Icon(Icons.search_rounded, size: 18, color: Color(0xFF6E7076)),
          const SizedBox(width: 6),
          Text(
            typed,
            style: const TextStyle(fontSize: 14, color: Color(0xFF1C1C1E)),
          ),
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
