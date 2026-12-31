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

class MenuScreen extends ConsumerWidget {
  const MenuScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final s = ref.watch(settingsProvider);
    final set = ref.read(settingsProvider.notifier).update;
    return Scaffold(
      appBar: AppBar(title: Text(l.appTitle)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              FutureBuilder(
                future: GameController.hasSaved(),
                builder: (context, saved) => saved.data ?? false
                    ? Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: FilledButton.icon(
                          icon: const Icon(Icons.restore),
                          label: Text(l.resumeGame),
                          onPressed: () async {
                            final nav = Navigator.of(context);
                            await ref.read(gameProvider.notifier).resumeSaved();
                            nav.push(
                              MaterialPageRoute<void>(
                                builder: (_) => const TableScreen(),
                              ),
                            );
                          },
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
              FilledButton.icon(
                icon: const Icon(Icons.play_arrow),
                label: Text(l.solo),
                onPressed: () {
                  ref.read(gameProvider.notifier).startSolo();
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const TableScreen(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 8),
              FilledButton.tonalIcon(
                icon: const Icon(Icons.school),
                label: Text(l.guidedGame),
                onPressed: () {
                  set((x) => x.copyWith(assist: Assist.guided));
                  ref.read(gameProvider.notifier).startSolo();
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const TableScreen(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 8),
              FilledButton.tonalIcon(
                icon: const Icon(Icons.military_tech),
                label: Text(switch (campaignTitle(
                  ref.watch(profileProvider).campaign,
                )) {
                  final t? => '${l.campaign} · $t',
                  null => l.campaign,
                }),
                onPressed: () => _push(context, const CampaignScreen()),
              ),
              const SizedBox(height: 16),
              Text(l.learn, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              Row(
                spacing: 8,
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.menu_book),
                      label: Text(l.academy),
                      onPressed: () => _push(context, const AcademyScreen()),
                    ),
                  ),
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.extension),
                      label: Text(l.puzzles),
                      onPressed: () => _push(context, const PuzzleMenuScreen()),
                    ),
                  ),
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.translate),
                      label: Text(l.glossary),
                      onPressed: () => _push(context, const GlossaryScreen()),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                icon: const Icon(Icons.query_stats),
                label: Text(l.data),
                onPressed: () => _push(context, const DataScreen()),
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                icon: const Icon(Icons.wifi_tethering),
                label: Text(l.hostGame),
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const HostScreen()),
                ),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                icon: const Icon(Icons.login),
                label: Text(l.joinGame),
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const JoinScreen()),
                ),
              ),
              const SizedBox(height: 24),
              Text(l.settings, style: Theme.of(context).textTheme.titleMedium),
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
              ListTile(
                leading: const Icon(Icons.info_outline),
                title: Text(l.about),
                onTap: () => showAboutDialog(
                  context: context,
                  applicationName: l.appTitle,
                  applicationVersion: appVersion,
                  applicationLegalese: l.legalese,
                  children: [const SizedBox(height: 12), Text(l.credits)],
                ),
              ),
              const SizedBox(height: 16),
              Text(
                l.keyboardHint,
                style: Theme.of(context).textTheme.bodySmall,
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

  void _push(BuildContext context, Widget screen) =>
      Navigator.of(context)
          .push(MaterialPageRoute<void>(builder: (_) => screen));

  Widget _choice<T>(
    String title,
    T value,
    List<T> values,
    String Function(T) label,
    ValueChanged<T> onChanged,
  ) => ListTile(
    title: Text(title),
    trailing: DropdownButton<T>(
      value: value,
      items: [
        for (final v in values)
          DropdownMenuItem(value: v, child: Text(label(v))),
      ],
      onChanged: (v) => v == null ? null : onChanged(v),
    ),
  );
}
