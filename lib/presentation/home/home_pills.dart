import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:math_city/presentation/about/about_screen.dart';
import 'package:math_city/presentation/about/voice_help.dart';
import 'package:math_city/presentation/theme/app_palette.dart';
import 'package:math_city/services/tts_service.dart';
import 'package:math_city/state/tts_provider.dart';

/// The two quiet buttons on the home screen: *Get a better voice*, only
/// while the device reads with its basic voice (iPhone and iPad), and
/// *About*. Also says so, once, when the app comes back from Settings
/// and finds a better voice installed.
class HomePills extends ConsumerStatefulWidget {
  const HomePills({this.alignment = WrapAlignment.center, super.key});

  final WrapAlignment alignment;

  @override
  ConsumerState<HomePills> createState() => _HomePillsState();
}

class _HomePillsState extends ConsumerState<HomePills> {
  // Read once: `ref` is off limits in dispose.
  late final TtsService _tts = ref.read(ttsServiceProvider);

  @override
  void initState() {
    super.initState();
    _tts.newVoiceArrived.addListener(_announceNewVoice);
    unawaited(_tts.checkVoice());
  }

  @override
  void dispose() {
    _tts.newVoiceArrived.removeListener(_announceNewVoice);
    super.dispose();
  }

  void _announceNewVoice() {
    if (!_tts.newVoiceArrived.value || !mounted) return;
    _tts.newVoiceArrived.value = false;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 8),
        showCloseIcon: true,
        content: const Text('New voice is on'),
        action: SnackBarAction(
          label: 'Hear it',
          onPressed: () => _tts.speak(kVoiceSampleText),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = theme.extension<AppPalette>()!;
    return ValueListenableBuilder<VoiceStatus>(
      valueListenable: _tts.voiceStatus,
      builder: (context, status, _) => Wrap(
        alignment: widget.alignment,
        spacing: 8,
        runSpacing: 8,
        children: [
          if (status == VoiceStatus.basic)
            _Pill(
              icon: Icons.volume_up_rounded,
              label: 'Get a better voice',
              color: palette.brandTealDeep,
              strong: true,
              onTap: () => showVoiceHelpSheet(context),
            ),
          _Pill(
            icon: Icons.info_rounded,
            label: 'About',
            color: theme.colorScheme.onSurfaceVariant,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const AboutScreen()),
            ),
          ),
        ],
      ),
    );
  }
}

/// A small white pill: solid, because the sky and the painted city sit
/// behind it.
class _Pill extends StatelessWidget {
  const _Pill({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
    this.strong = false,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: const StadiumBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 18, color: color),
              const SizedBox(width: 6),
              Text(
                label,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: color,
                  fontWeight: strong ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
