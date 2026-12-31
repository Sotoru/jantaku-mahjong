import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jantaku_ai/jantaku_ai.dart';
import 'package:jantaku_engine/jantaku_engine.dart';
import 'package:material_ui/material_ui.dart';

import '../game/controller.dart';
import '../version.dart';
import '../l10n/app_localizations.dart';
import '../settings.dart';
import '../profile.dart';
import 'data.dart';
import 'labels.dart';
import 'learn.dart';
import 'lan.dart';
import 'table.dart';
import 'theme.dart';
import 'tile.dart';

export 'theme.dart';

/// Chun, Haku, Hatsu, red five pin, Ton.
const _fan = [33, 31, 32, 13, 27];

class MenuScreen extends ConsumerWidget {
  const MenuScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final s = ref.watch(settingsProvider);
    final set = ref.read(settingsProvider.notifier).update;
    void play() => _push(context, const TableScreen());
    final rank = campaignTitle(ref.watch(profileProvider).campaign);
    return Scaffold(
      // No SafeArea: the list scrolls under the notch and home indicator
      // instead of being clipped at their edge; the padding keeps it clear.
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: Widths.page),
          child: ListView(
            padding:
                const EdgeInsets.fromLTRB(
                  Space.xl,
                  Space.sm,
                  Space.xl,
                  Space.xxl,
                ) +
                MediaQuery.paddingOf(context),
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: IconButton(
                  color: Palette.gold,
                  tooltip: l.settings,
                  onPressed: () => _push(context, const SettingsScreen()),
                  icon: const Icon(Icons.settings),
                ),
              ),
              Center(child: _tileFan(58)),
              const SizedBox(height: Space.lg),
              Text(
                'JANTAKU',
                textAlign: TextAlign.center,
                style: t.displayMedium?.copyWith(
                  color: Palette.gold,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 8,
                ),
              ),
              Text(
                '雀卓 · ${l.tagline}',
                textAlign: TextAlign.center,
                style: t.titleMedium?.copyWith(color: Palette.textMuted),
              ),
              const SizedBox(height: Space.xxl),
              FutureBuilder(
                future: GameController.hasSaved(),
                builder: (context, saved) => _HeroCard(
                  title: l.solo,
                  subtitle:
                      '${levelName(l, s.level)} · '
                      '${s.length == GameLength.tonpuusen ? l.tonpuusen : l.hanchan}',
                  onTap: () {
                    ref.read(gameProvider.notifier).startSolo();
                    play();
                  },
                  resumeLabel: saved.data ?? false ? l.resumeGame : null,
                  onResume: () async {
                    await ref.read(gameProvider.notifier).resumeSaved();
                    play();
                  },
                ),
              ),
              const SizedBox(height: Space.md),
              ModeGrid([
                ModeTile(
                  icon: Icons.school,
                  title: l.guidedGame,
                  subtitle: l.guidedHint,
                  onTap: () {
                    set((x) => x.copyWith(assist: Assist.guided));
                    ref.read(gameProvider.notifier).startSolo();
                    play();
                  },
                ),
                ModeTile(
                  icon: Icons.menu_book,
                  title: l.learn,
                  subtitle: l.learnHint,
                  onTap: () => _push(context, const LearnHubScreen()),
                ),
                ModeTile(
                  icon: Icons.military_tech,
                  title: l.campaign,
                  subtitle: rank ?? l.campaignHint,
                  onTap: () => _push(context, const CampaignScreen()),
                ),
                ModeTile(
                  icon: Icons.groups,
                  title: l.multiplayer,
                  subtitle: l.multiplayerHint,
                  onTap: () => _push(context, const MultiplayerScreen()),
                ),
              ]),
              const SizedBox(height: Space.md),
              Card(
                margin: EdgeInsets.zero,
                clipBehavior: Clip.antiAlias,
                child: ListTile(
                  leading: const Icon(Icons.query_stats, color: Palette.gold),
                  title: Text(l.data),
                  subtitle: Text(l.profileHint),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _push(context, const DataScreen()),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tileFan(double w) => ExcludeSemantics(
    child: SizedBox(
      height: w * 1.9,
      width: w * 4.6,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          for (final (i, k) in _fan.indexed)
            Transform.rotate(
              angle: (i - 2) * 0.16,
              alignment: const Alignment(0, 3),
              child: TileView(Tile(k * 4 + (k == 13 ? 0 : 1)), width: w),
            ),
        ],
      ),
    ),
  );
}

/// A sub-menu: a few big tiles on the felt.
class HubScreen extends StatelessWidget {
  const HubScreen({super.key, required this.title, required this.tiles});

  final String title;
  final List<ModeTile> tiles;

  @override
  // The body starts below the app bar, so cards never scroll under the
  // title; the bottom still runs under the home indicator.
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(title)),
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: Widths.page),
        child: ListView(
          padding:
              const EdgeInsets.all(Space.xl) + MediaQuery.paddingOf(context),
          children: [
            for (final t in tiles)
              Padding(
                padding: const EdgeInsets.only(bottom: Space.md),
                child: t,
              ),
          ],
        ),
      ),
    ),
  );
}

class LearnHubScreen extends StatelessWidget {
  const LearnHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return HubScreen(
      title: l.learn,
      tiles: [
        ModeTile(
          icon: Icons.menu_book,
          title: l.academy,
          subtitle: l.lessonsHint,
          onTap: () => _push(context, const AcademyScreen()),
        ),
        ModeTile(
          icon: Icons.extension,
          title: l.puzzles,
          subtitle: l.puzzlesHint,
          onTap: () => _push(context, const PuzzleMenuScreen()),
        ),
        ModeTile(
          icon: Icons.translate,
          title: l.glossary,
          subtitle: l.glossaryHint,
          onTap: () => _push(context, const GlossaryScreen()),
        ),
      ],
    );
  }
}

class MultiplayerScreen extends StatelessWidget {
  const MultiplayerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return HubScreen(
      title: l.multiplayer,
      tiles: [
        ModeTile(
          icon: Icons.wifi_tethering,
          title: l.hostGame,
          subtitle: l.hostDesc,
          onTap: () => _push(context, const HostScreen()),
        ),
        ModeTile(
          icon: Icons.login,
          title: l.joinGame,
          subtitle: l.joinDesc,
          onTap: () => _push(context, const JoinScreen()),
        ),
      ],
    );
  }
}

/// Two tiles per row, equal heights within a row.
class ModeGrid extends StatelessWidget {
  const ModeGrid(this.tiles, {super.key});

  final List<Widget> tiles;

  @override
  Widget build(BuildContext context) => Column(
    spacing: Space.md,
    children: [
      for (var i = 0; i < tiles.length; i += 2)
        IntrinsicHeight(
          child: Row(
            spacing: Space.md,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: tiles[i]),
              Expanded(
                child: i + 1 < tiles.length
                    ? tiles[i + 1]
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
    ],
  );
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.resumeLabel,
    required this.onResume,
  });

  final String title, subtitle;
  final VoidCallback onTap, onResume;

  /// Shown, as a second action, only when a saved game exists.
  final String? resumeLabel;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Card(
      color: Palette.gold,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(Space.xl),
          child: Row(
            children: [
              const CircleAvatar(
                radius: 28,
                backgroundColor: Palette.feltDark,
                child: Icon(Icons.play_arrow, color: Palette.gold, size: 34),
              ),
              const SizedBox(width: Space.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: t.titleLarge?.copyWith(
                        color: Palette.feltDark,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: t.bodyMedium?.copyWith(
                        color: Palette.feltDark.withValues(alpha: 0.75),
                      ),
                    ),
                    if (resumeLabel != null)
                      Padding(
                        padding: const EdgeInsets.only(top: Space.sm),
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Palette.feltDark,
                            side: const BorderSide(color: Palette.feltDark),
                            visualDensity: VisualDensity.compact,
                          ),
                          icon: const Icon(Icons.restore, size: 18),
                          label: Text(resumeLabel!),
                          onPressed: onResume,
                        ),
                      ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: Palette.feltDark),
            ],
          ),
        ),
      ),
    );
  }
}

class ModeTile extends StatelessWidget {
  const ModeTile({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(Space.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: Palette.gold),
              const SizedBox(height: Space.md),
              Text(title, style: t.titleMedium),
              if (subtitle != null)
                Text(
                  subtitle!,
                  style: t.bodySmall?.copyWith(color: Palette.textMuted),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final s = ref.watch(settingsProvider);
    final set = ref.read(settingsProvider.notifier).update;
    return Scaffold(
      appBar: AppBar(title: Text(l.settings)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: Widths.page),
          child: ListView(
            padding: const EdgeInsets.all(Space.lg),
            children: [
              SectionCard(
                title: l.settingsGame,
                children: [
                  _choice<BotLevel>(
                    l.botLevel,
                    s.level,
                    BotLevel.values,
                    (b) => levelName(l, b),
                    (v) => set((x) => x.copyWith(level: v)),
                  ),
                  _choice<Assist>(
                    l.assist,
                    s.assist,
                    Assist.values,
                    (a) => switch (a) {
                      Assist.off => l.assistOff,
                      Assist.coach => l.assistCoach,
                      Assist.guided => l.assistGuided,
                    },
                    (v) => set((x) => x.copyWith(assist: v)),
                  ),
                  _choice<GameLength>(
                    l.gameLength,
                    s.length,
                    GameLength.values,
                    (g) => g == GameLength.tonpuusen ? l.tonpuusen : l.hanchan,
                    (v) => set((x) => x.copyWith(length: v)),
                  ),
                  _choice<BotSpeed>(
                    l.botSpeed,
                    s.speed,
                    BotSpeed.values,
                    (b) => switch (b) {
                      BotSpeed.fast => l.speedFast,
                      BotSpeed.normal => l.speedNormal,
                      BotSpeed.slow => l.speedSlow,
                    },
                    (v) => set((x) => x.copyWith(speed: v)),
                  ),
                ],
              ),
              SectionCard(
                title: l.settingsLook,
                children: [
                  _choice<Lang>(
                    l.language,
                    s.lang,
                    Lang.values,
                    (g) => switch (g) {
                      Lang.system => l.langSystem,
                      Lang.it => 'Italiano',
                      Lang.en => 'English',
                    },
                    (v) => set((x) => x.copyWith(lang: v)),
                  ),
                  SwitchListTile(
                    title: Text(l.showKanji),
                    value: s.kanji,
                    onChanged: (v) => set((x) => x.copyWith(kanji: v)),
                  ),
                  SwitchListTile(
                    title: Text(l.reduceMotion),
                    value: s.reduceMotion,
                    onChanged: (v) => set((x) => x.copyWith(reduceMotion: v)),
                  ),
                  ListTile(
                    title: Text(l.tileSize),
                    subtitle: Slider(
                      value: s.tileScale,
                      min: 0.8,
                      max: 1.4,
                      divisions: 6,
                      label: '${(s.tileScale * 100).round()}%',
                      onChanged: (v) => set((x) => x.copyWith(tileScale: v)),
                    ),
                  ),
                  SwitchListTile(
                    title: Text(l.twoRowHand),
                    value: s.twoRowHand,
                    onChanged: (v) => set((x) => x.copyWith(twoRowHand: v)),
                  ),
                  SwitchListTile(
                    title: Text(l.portraitTable),
                    subtitle: Text(l.portraitTableHint),
                    value: s.portraitTable,
                    onChanged: (v) => set((x) => x.copyWith(portraitTable: v)),
                  ),
                  SwitchListTile(
                    title: Text(l.tileLabels),
                    value: s.tileLabels,
                    onChanged: (v) => set((x) => x.copyWith(tileLabels: v)),
                  ),
                ],
              ),
              SectionCard(
                title: l.settingsAudio,
                children: [
                  _volume(
                    l.sfxVolume,
                    s.sfx,
                    (v) => set((x) => x.copyWith(sfx: v)),
                  ),
                  _volume(
                    l.musicVolume,
                    s.music,
                    (v) => set((x) => x.copyWith(music: v)),
                  ),
                  SwitchListTile(
                    title: Text(l.voices),
                    subtitle: Text(l.voicesCredit),
                    value: s.voices,
                    onChanged: (v) => set((x) => x.copyWith(voices: v)),
                  ),
                  if (!kIsWeb)
                    SwitchListTile(
                      title: Text(l.haptics),
                      value: s.haptics,
                      onChanged: (v) => set((x) => x.copyWith(haptics: v)),
                    ),
                ],
              ),
              ListTile(
                leading: const Icon(Icons.info_outline),
                title: Text(l.about),
                onTap: () => showAboutDialog(
                  context: context,
                  applicationName: l.appTitle,
                  applicationVersion: appVersion,
                  applicationLegalese: l.legalese,
                  children: [
                    const SizedBox(height: Space.md),
                    Text(l.credits),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(Space.lg),
                child: Text(
                  l.keyboardHint,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _volume(String title, double value, ValueChanged<double> onChanged) =>
      ListTile(
        title: Text(title),
        subtitle: Slider(
          value: value,
          divisions: 10,
          label: '${(value * 100).round()}%',
          onChanged: onChanged,
        ),
      );

  Widget _choice<T>(
    String title,
    T value,
    List<T> values,
    String Function(T) label,
    ValueChanged<T> onChanged,
  ) => ListTile(
    title: Text(title),
    trailing: DropdownButton<T>(
      underline: const SizedBox.shrink(),
      borderRadius: BorderRadius.circular(Radii.md),
      value: value,
      items: [
        for (final v in values)
          DropdownMenuItem(value: v, child: Text(label(v))),
      ],
      onChanged: (v) => v == null ? null : onChanged(v),
    ),
  );
}

void _push(BuildContext context, Widget screen) =>
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
