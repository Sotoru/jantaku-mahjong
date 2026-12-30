import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jantaku_ai/jantaku_ai.dart';
import 'package:jantaku_engine/jantaku_engine.dart';
import 'package:material_ui/material_ui.dart';

import '../content/academy.dart';
import '../content/campaign.dart';
import '../content/glossary.dart';
import '../content/text.dart';
import '../game/controller.dart';
import '../l10n/app_localizations.dart';
import '../profile.dart';
import '../settings.dart';
import 'labels.dart';
import 'puzzle.dart';
import 'table.dart';
import 'tile.dart';

/// Tiles from compact notation, wrapped.
class TileRow extends StatelessWidget {
  const TileRow(this.notation, {super.key, this.width = 30});

  final String notation;
  final double width;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 1,
    runSpacing: 4,
    children: [for (final t in parseTiles(notation)) TileView(t, width: width)],
  );
}

// --- Academy ----------------------------------------------------------------

class AcademyScreen extends ConsumerWidget {
  const AcademyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final done = ref.watch(profileProvider.select((p) => p.lessons));
    return Scaffold(
      appBar: AppBar(title: Text(l.academy)),
      body: _narrow(
        ListView(
          children: [
            for (final (i, lesson) in academy.indexed)
              ListTile(
                leading: CircleAvatar(child: Text('${i + 1}')),
                title: Text(lesson.title.of(context)),
                trailing: done.contains(lesson.id)
                    ? const Icon(Icons.check_circle, color: Colors.green)
                    : null,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => LessonScreen(lesson: lesson),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class LessonScreen extends ConsumerStatefulWidget {
  const LessonScreen({super.key, required this.lesson});

  final Lesson lesson;

  @override
  ConsumerState<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends ConsumerState<LessonScreen> {
  int _page = 0;

  /// Practice puzzles solved in a row; three close the lesson.
  int _solved = 0;
  int _seed = 0;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lesson = widget.lesson;
    final sections = lesson.sections;
    final practice = lesson.practice;
    final onPractice = _page >= sections.length;
    return Scaffold(
      appBar: AppBar(title: Text(lesson.title.of(context))),
      body: _narrow(
        Padding(
          padding: const EdgeInsets.all(16),
          child: onPractice
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.practice(_solved, 3)),
                    Expanded(
                      child: PuzzleView(
                        key: ValueKey(_seed),
                        puzzle: Puzzle.generate(
                          practice!.$1,
                          practice.$2,
                          1000 + _seed,
                        ),
                        onAnswered: (ok) => setState(() {
                          if (ok) _solved++;
                        }),
                        onNext: () {
                          if (_solved >= 3) {
                            _finish();
                          } else {
                            setState(() => _seed++);
                          }
                        },
                      ),
                    ),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 16,
                  children: [
                    LinearProgressIndicator(
                      value: (_page + 1) / sections.length,
                    ),
                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 16,
                          children: [
                            Text(
                              sections[_page].text.of(context),
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            if (sections[_page].tiles case final t?)
                              TileRow(t, width: 34),
                          ],
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        if (_page > 0)
                          TextButton(
                            onPressed: () => setState(() => _page--),
                            child: Text(l.back),
                          ),
                        const Spacer(),
                        FilledButton(
                          autofocus: true,
                          onPressed: () {
                            if (_page < sections.length - 1 ||
                                practice != null) {
                              setState(() => _page++);
                            } else {
                              _finish();
                            }
                          },
                          child: Text(
                            _page < sections.length - 1
                                ? l.forward
                                : practice != null
                                ? l.practiceStart
                                : l.lessonDone,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  void _finish() {
    ref.read(profileProvider.notifier).lessonDone(widget.lesson.id);
    Navigator.of(context).pop();
  }
}

// --- Glossary ---------------------------------------------------------------

class GlossaryScreen extends ConsumerStatefulWidget {
  const GlossaryScreen({super.key});

  @override
  ConsumerState<GlossaryScreen> createState() => _GlossaryScreenState();
}

class _GlossaryScreenState extends ConsumerState<GlossaryScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final kanji = ref.watch(settingsProvider.select((s) => s.kanji));
    final q = _query.toLowerCase();
    final terms = [
      for (final t in glossary)
        if (q.isEmpty ||
            t.romaji.toLowerCase().contains(q) ||
            t.kanji.contains(q) ||
            t.meaning.of(context).toLowerCase().contains(q))
          t,
    ];
    return Scaffold(
      appBar: AppBar(title: Text(l.glossary)),
      body: _narrow(
        Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(8),
              child: TextField(
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search),
                  hintText: l.search,
                ),
                onChanged: (v) => setState(() => _query = v),
              ),
            ),
            Expanded(
              child: ListView.separated(
                itemCount: terms.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (context, i) {
                  final t = terms[i];
                  final y = t.yaku;
                  return ListTile(
                    title: Text(kanji ? '${t.romaji}  ${t.kanji}' : t.romaji),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 4,
                      children: [
                        Text(t.meaning.of(context)),
                        if (y != null) Text(_hanText(l, y)),
                        if (t.tiles case final n?) TileRow(n, width: 20),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _hanText(AppLocalizations l, Yaku y) {
    if (y.closedHan >= 13) return l.yakumanHan(y.closedHan ~/ 13);
    return y.openHan == 0
        ? l.hanClosedOnly(y.closedHan)
        : l.hanOpenClosed(y.closedHan, y.openHan);
  }
}

// --- Puzzles ----------------------------------------------------------------

class PuzzleMenuScreen extends ConsumerWidget {
  const PuzzleMenuScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final profile = ref.watch(profileProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l.puzzles)),
      body: _narrow(
        ListView(
          children: [
            for (final k in PuzzleKind.values) ...[
              ListTile(
                title: Text(
                  puzzleKindName(l, k),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              for (final lv in PuzzleLevel.values)
                ListTile(
                  contentPadding: const EdgeInsets.only(left: 32, right: 16),
                  title: Text(puzzleLevelName(l, lv)),
                  subtitle: Text(() {
                    final s = profile.puzzleStats(k, lv);
                    return l.puzzleStats(s.solved, s.tried);
                  }()),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => PuzzleScreen(kind: k, level: lv),
                    ),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class PuzzleScreen extends ConsumerWidget {
  const PuzzleScreen({super.key, required this.kind, required this.level});

  final PuzzleKind kind;
  final PuzzleLevel level;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final next = ref.watch(
      profileProvider.select((p) => p.puzzleStats(kind, level).next),
    );
    return Scaffold(
      appBar: AppBar(
        title: Text(
          '${puzzleKindName(l, kind)} · ${puzzleLevelName(l, level)}',
        ),
      ),
      body: _narrow(
        Padding(
          padding: const EdgeInsets.all(16),
          child: _PuzzleRun(kind: kind, level: level, seed: next),
        ),
      ),
    );
  }
}

/// Keeps showing the answered puzzle until "next", while the profile has
/// already moved its seed on.
class _PuzzleRun extends ConsumerStatefulWidget {
  const _PuzzleRun({
    required this.kind,
    required this.level,
    required this.seed,
  });

  final PuzzleKind kind;
  final PuzzleLevel level;
  final int seed;

  @override
  ConsumerState<_PuzzleRun> createState() => _PuzzleRunState();
}

class _PuzzleRunState extends ConsumerState<_PuzzleRun> {
  late int _seed = widget.seed;

  @override
  Widget build(BuildContext context) => PuzzleView(
    key: ValueKey(_seed),
    puzzle: Puzzle.generate(widget.kind, widget.level, _seed),
    onAnswered: (ok) => ref
        .read(profileProvider.notifier)
        .puzzleAnswered(widget.kind, widget.level, solved: ok),
    onNext: () => setState(() => _seed = widget.seed),
  );
}

// --- Campaign ---------------------------------------------------------------

class CampaignScreen extends ConsumerWidget {
  const CampaignScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final best = ref.watch(profileProvider.select((p) => p.campaign));
    bool passed(int i) => (best[i] ?? 5) <= campaign[i].needRank;
    return Scaffold(
      appBar: AppBar(title: Text(l.campaign)),
      body: _narrow(
        ListView(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(l.campaignIntro),
            ),
            for (final (i, st) in campaign.indexed)
              ListTile(
                enabled: i == 0 || passed(i - 1),
                leading: Icon(
                  passed(i)
                      ? Icons.military_tech
                      : i == 0 || passed(i - 1)
                      ? Icons.play_circle_outline
                      : Icons.lock_outline,
                  color: passed(i) ? Colors.amber.shade700 : null,
                ),
                title: Text(st.rank),
                subtitle: Text(
                  '${levelName(l, st.level)} · '
                  '${st.length == GameLength.tonpuusen ? l.tonpuusen : l.hanchan}'
                  ' · ${l.needRank(st.needRank)}'
                  '${best[i] == null ? '' : ' · ${l.bestRank(best[i]!)}'}',
                ),
                onTap: () {
                  ref.read(gameProvider.notifier).startSolo(stage: i);
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const TableScreen(),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}

/// Current campaign title: the highest stage passed.
String? campaignTitle(Map<int, int> best) {
  String? t;
  for (final (i, st) in campaign.indexed) {
    if ((best[i] ?? 5) <= st.needRank) t = st.rank;
  }
  return t;
}

String puzzleKindName(AppLocalizations l, PuzzleKind k) => switch (k) {
  PuzzleKind.waits => l.puzzleWaits,
  PuzzleKind.discard => l.puzzleDiscard,
  PuzzleKind.score => l.puzzleScore,
  PuzzleKind.defense => l.puzzleDefense,
};

String puzzleLevelName(AppLocalizations l, PuzzleLevel lv) => switch (lv) {
  PuzzleLevel.easy => l.puzzleEasy,
  PuzzleLevel.medium => l.puzzleMedium,
  PuzzleLevel.hard => l.puzzleHard,
};

Widget _narrow(Widget child) => Center(
  child: ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 720),
    child: child,
  ),
);
