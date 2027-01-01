import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:math_city/domain/speech/voice_picker.dart';
import 'package:math_city/domain/text/simple_markdown.dart';
import 'package:math_city/presentation/about/grown_up_gate.dart';
import 'package:math_city/presentation/about/voice_help.dart';
import 'package:math_city/presentation/theme/app_palette.dart';
import 'package:math_city/services/tts_service.dart';
import 'package:math_city/state/tts_provider.dart';
import 'package:url_launcher/url_launcher.dart';

/// "Ava · Premium", or "Jamie · Premium · en-GB" outside the US.
String describeVoice(InstalledVoice? voice) {
  if (voice == null) return 'A downloaded voice';
  final tier = voice.quality.isEmpty
      ? ''
      : ' · ${voice.quality[0].toUpperCase()}${voice.quality.substring(1)}';
  final region = voice.locale == 'en-US' ? '' : ' · ${voice.locale}';
  return '${voice.name}$tier$region';
}

/// Opens [uri] outside the app; false when nothing on the device can.
typedef LinkOpener = Future<bool> Function(Uri uri);

Future<bool> _openOutside(Uri uri) =>
    launchUrl(uri, mode: LaunchMode.externalApplication);

/// Everything for grown-ups that is not the game: what Math City is, who
/// made it, how to reach them, the privacy policy and the credits. Open
/// to anyone; each row that leaves the app carries a padlock and asks
/// for the grown-up gate first. The policy and the licenses ship inside
/// the app, so they read offline.
class AboutScreen extends ConsumerWidget {
  const AboutScreen({this.openLink = _openOutside, super.key});

  final LinkOpener openLink;

  Future<void> _leave(BuildContext context, String address) async {
    final mail = address.contains('@');
    final messenger = ScaffoldMessenger.of(context);
    final passed = await showGrownUpGate(
      context,
      title: mail ? 'This opens your mail app' : 'This opens a website',
    );
    if (!passed) return;
    final uri = Uri.parse(mail ? 'mailto:$address' : 'https://$address');
    var opened = false;
    try {
      opened = await openLink(uri);
    } on PlatformException {
      // Nothing to open it with; say the address instead.
    }
    if (!opened) {
      messenger.showSnackBar(
        SnackBar(content: Text('Could not open it. The address is $address')),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final tts = ref.watch(ttsServiceProvider);
    _Row link(String title, String address) => _Row(
      title: title,
      subtitle: address,
      leavesApp: true,
      onTap: () => _leave(context, address),
    );

    final about = ListenableBuilder(
      listenable: Listenable.merge([tts.voiceStatus, tts.voiceInUse]),
      builder: (context, _) => _Section(
        title: 'About Math City',
        children: [
          const _Blurb(
            'A free math game with no ads and no tracking. It works '
            'without the internet.',
          ),
          link('Website', 'quarup.github.io/math_city'),
          link('Write to us', 'quarup.mc@gmail.com'),
          link('Source code', 'github.com/quarup/math_city'),
          // iPhone and iPad only: which voice reads, and the way to a
          // better one while it is the basic voice.
          if (tts.voiceStatus.value == VoiceStatus.basic)
            _Row(
              title: 'Reading voice',
              subtitle: 'The basic one. Tap to get a better voice.',
              onTap: () => showVoiceHelpSheet(context),
            ),
          if (tts.voiceStatus.value == VoiceStatus.better)
            _Row(
              title: 'Reading voice',
              subtitle: describeVoice(tts.voiceInUse.value),
            ),
          _Row(
            title: 'Privacy policy',
            subtitle: 'Read here, offline',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const _DocumentScreen(
                  title: 'Privacy policy',
                  asset: 'PRIVACY.md',
                ),
              ),
            ),
          ),
        ],
      ),
    );
    final author = _Section(
      title: 'Made by',
      children: [
        const _Blurb('Quarup Barreirinhas', strong: true),
        link('Home page', 'quarup.github.io'),
        link('LinkedIn', 'www.linkedin.com/in/quarup'),
      ],
    );
    final credits = _Section(
      title: 'Credits and licenses',
      children: [
        const _Row(
          title: 'Math City',
          subtitle: 'Code: Apache 2.0 · Art: CC BY 4.0',
        ),
        const _Row(
          title: 'Avatar faces',
          subtitle: 'DiceBear "Adventurer" by Lisa Wischofsky · CC BY 4.0',
        ),
        const _Row(
          title: 'Some questions',
          subtitle:
              'DeepMind mathematics_dataset (Apache 2.0) · '
              'GSM8K by OpenAI (MIT)',
        ),
        _Row(
          title: 'Open-source licenses',
          subtitle: 'Every library in the app',
          onTap: () => showLicensePage(
            context: context,
            applicationName: 'Math City',
          ),
        ),
      ],
    );

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(title: const Text('About')),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, c) {
            const gap = SizedBox(height: 16, width: 16);
            final wide = c.maxWidth >= 720;
            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: wide ? 840 : 520),
                  child: wide
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: about),
                            gap,
                            Expanded(
                              child: Column(children: [author, gap, credits]),
                            ),
                          ],
                        )
                      : Column(children: [about, gap, author, gap, credits]),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = theme.extension<AppPalette>()!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 6),
          child: Text(
            title.toUpperCase(),
            style: theme.textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w800,
              letterSpacing: 0.8,
              color: palette.brandTealDeep,
            ),
          ),
        ),
        Material(
          color: Colors.white,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: theme.colorScheme.outlineVariant),
          ),
          child: Column(
            children: [
              for (final (i, child) in children.indexed) ...[
                if (i > 0)
                  Divider(height: 1, color: theme.colorScheme.outlineVariant),
                child,
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _Blurb extends StatelessWidget {
  const _Blurb(this.text, {this.strong = false});

  final String text;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Text(
        text,
        style: strong
            ? theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)
            : theme.textTheme.bodyMedium,
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.title,
    required this.subtitle,
    this.onTap,
    this.leavesApp = false,
  });

  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  /// Opens a browser or the mail app: shown with a padlock, and the tap
  /// goes through the grown-up gate.
  final bool leavesApp;

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return ListTile(
      title: Text(title),
      subtitle: Text(subtitle),
      onTap: onTap,
      trailing: onTap == null
          ? null
          : leavesApp
          ? Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.lock_rounded,
                  size: 16,
                  color: muted,
                  semanticLabel: 'Needs a grown-up',
                ),
                const SizedBox(width: 4),
                Icon(Icons.open_in_new_rounded, size: 18, color: muted),
              ],
            )
          : Icon(Icons.chevron_right_rounded, color: muted),
    );
  }
}

/// A bundled Markdown file shown as a page (the privacy policy).
class _DocumentScreen extends StatefulWidget {
  const _DocumentScreen({required this.title, required this.asset});

  final String title;
  final String asset;

  @override
  State<_DocumentScreen> createState() => _DocumentScreenState();
}

class _DocumentScreenState extends State<_DocumentScreen> {
  late final Future<List<MdBlock>> _blocks = rootBundle
      .loadString(widget.asset)
      .then(parseSimpleMarkdown);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(title: Text(widget.title)),
      body: SafeArea(
        child: FutureBuilder<List<MdBlock>>(
          future: _blocks,
          builder: (context, snapshot) {
            final blocks = snapshot.data;
            if (blocks == null) {
              return const Center(child: CircularProgressIndicator());
            }
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 640),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [for (final b in blocks) _block(theme, b)],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _block(ThemeData theme, MdBlock block) {
    final text = Text.rich(
      TextSpan(
        children: [
          for (final s in block.spans)
            TextSpan(
              text: s.text,
              style: TextStyle(
                fontWeight: s.bold ? FontWeight.w700 : null,
                fontStyle: s.italic ? FontStyle.italic : null,
              ),
            ),
        ],
      ),
      style: switch (block.kind) {
        MdKind.heading1 => theme.textTheme.headlineSmall?.copyWith(
          fontWeight: FontWeight.w800,
        ),
        MdKind.heading2 => theme.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w800,
        ),
        MdKind.paragraph || MdKind.bullet => theme.textTheme.bodyMedium,
      },
    );
    return Padding(
      padding: EdgeInsets.only(
        top: block.kind == MdKind.heading2 ? 12 : 0,
        bottom: 10,
      ),
      child: block.kind == MdKind.bullet
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(left: 4, right: 10),
                  child: Text('•'),
                ),
                Expanded(child: text),
              ],
            )
          : text,
    );
  }
}
