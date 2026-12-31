import 'package:flutter/services.dart';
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
import 'menu.dart' show gold, feltDark;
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
    final next = academy.indexWhere((x) => !done.contains(x.id));
    final count = academy.where((x) => done.contains(x.id)).length;
    return Scaffold(
      appBar: AppBar(title: Text(l.academy)),
      body: _narrow(
        ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              l.lessonsProgress(count, academy.length),
              style: const TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: count / academy.length,
              borderRadius: BorderRadius.circular(4),
              minHeight: 6,
            ),
            const SizedBox(height: 16),
            for (final (i, lesson) in academy.indexed)
              _LessonCard(
                number: i + 1,
                lesson: lesson,
                done: done.contains(lesson.id),
                isNext: i == next,
                onTap: () => openLesson(context, i),
              ),
          ],
        ),
      ),
    );
  }
}

/// Replaces the current lesson with [i] when one is open, so Back always
/// returns to the list.
void openLesson(BuildContext context, int i, {bool replace = false}) {
  final route = MaterialPageRoute<void>(
    builder: (_) => LessonScreen(lesson: academy[i]),
  );
  final nav = Navigator.of(context);
  replace ? nav.pushReplacement(route) : nav.push(route);
}

class _LessonCard extends StatelessWidget {
  const _LessonCard({
    required this.number,
    required this.lesson,
    required this.done,
    required this.isNext,
    required this.onTap,
  });

  final int number;
  final Lesson lesson;
  final bool done, isNext;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final meta = [
      l.lessonPages(lesson.sections.length),
      if (lesson.practice != null) l.withPractice,
    ].join(' · ');
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: isNext
            ? const BorderSide(color: gold, width: 1.5)
            : BorderSide.none,
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: done ? gold : Colors.white12,
                foregroundColor: done ? feltDark : gold,
                child: done ? const Icon(Icons.check) : Text('$number'),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(lesson.title.of(context), style: t.titleMedium),
                    Text(
                      meta,
                      style: t.bodySmall?.copyWith(color: Colors.white60),
                    ),
                  ],
                ),
              ),
              if (isNext)
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: gold,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    child: Text(
                      l.startHere,
                      style: t.labelMedium?.copyWith(color: feltDark),
                    ),
                  ),
                )
              else
                const Icon(Icons.chevron_right),
            ],
          ),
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

  /// Reading pages, then one practice page when the lesson has one.
  int get _pages =>
      widget.lesson.sections.length + (widget.lesson.practice == null ? 0 : 1);
  bool get _onPractice => _page >= widget.lesson.sections.length;

  void _go(int p) {
    if (p < 0) return;
    if (p >= _pages) {
      ref.read(profileProvider.notifier).lessonDone(widget.lesson.id);
    }
    setState(() => _page = p.clamp(0, _pages));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lesson = widget.lesson;
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.arrowRight): () =>
            _onPractice ? null : _go(_page + 1),
        const SingleActivator(LogicalKeyboardKey.arrowLeft): () =>
            _go(_page - 1),
      },
      child: Focus(
        autofocus: true,
        child: Scaffold(
          appBar: AppBar(title: Text(lesson.title.of(context))),
          body: _narrow(
            Padding(
              padding: const EdgeInsets.all(16),
              child: _page >= _pages ? _done(l) : _body(l),
            ),
          ),
        ),
      ),
    );
  }

  Widget _body(AppLocalizations l) {
    final lesson = widget.lesson;
    final t = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        _Steps(count: _pages, current: _page, onTap: _go),
        Text(
          _onPractice
              ? l.practice(_solved, 3)
              : l.pageOf(_page + 1, lesson.sections.length),
          style: t.labelLarge?.copyWith(color: gold),
        ),
        Expanded(
          child: _onPractice
              ? PuzzleView(
                  key: ValueKey(_seed),
                  puzzle: Puzzle.generate(
                    lesson.practice!.$1,
                    lesson.practice!.$2,
                    1000 + _seed,
                  ),
                  onAnswered: (ok) => setState(() {
                    if (ok) _solved++;
                  }),
                  onNext: () =>
                      _solved >= 3 ? _go(_pages) : setState(() => _seed++),
                )
              : AnimatedSwitcher(
                  duration:
                      ref.watch(settingsProvider.select((s) => s.reduceMotion))
                      ? Duration.zero
                      : const Duration(milliseconds: 200),
                  layoutBuilder: (current, previous) => Stack(
                    alignment: Alignment.topCenter,
                    children: [...previous, ?current],
                  ),
                  child: Card(
                    key: ValueKey(_page),
                    margin: EdgeInsets.zero,
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 20,
                        children: [
                          Text(
                            lesson.sections[_page].text.of(context),
                            style: t.titleMedium?.copyWith(height: 1.5),
                          ),
                          if (lesson.sections[_page].tiles case final tiles?)
                            Center(child: TileRow(tiles, width: 40)),
                        ],
                      ),
                    ),
                  ),
                ),
        ),
        if (_onPractice)
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton.icon(
              onPressed: () => _go(_page - 1),
              icon: const Icon(Icons.chevron_left),
              label: Text(l.prevPage),
            ),
          )
        else
          Row(
            spacing: 12,
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                  ),
                  onPressed: _page == 0 ? null : () => _go(_page - 1),
                  icon: const Icon(Icons.chevron_left),
                  label: Text(l.prevPage),
                ),
              ),
              Expanded(
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                  ),
                  onPressed: () => _go(_page + 1),
                  iconAlignment: IconAlignment.end,
                  icon: Icon(
                    _page < lesson.sections.length - 1
                        ? Icons.chevron_right
                        : lesson.practice != null
                        ? Icons.extension
                        : Icons.check,
                  ),
                  label: Text(
                    _page < lesson.sections.length - 1
                        ? l.forward
                        : lesson.practice != null
                        ? l.practiceStart
                        : l.lessonDone,
                  ),
                ),
              ),
            ],
          ),
        Text(
          l.lessonNav,
          textAlign: TextAlign.center,
          style: t.bodySmall?.copyWith(color: Colors.white38),
        ),
      ],
    );
  }

  /// End screen: celebrate, then the next lesson or back to the list.
  Widget _done(AppLocalizations l) {
    final t = Theme.of(context).textTheme;
    final i = academy.indexWhere((x) => x.id == widget.lesson.id);
    final hasNext = i + 1 < academy.length;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 16,
        children: [
          const CircleAvatar(
            radius: 40,
            backgroundColor: gold,
            child: Icon(Icons.check, size: 44, color: feltDark),
          ),
          Text(l.lessonCompleted, style: t.headlineSmall),
          if (hasNext)
            FilledButton.icon(
              style: FilledButton.styleFrom(minimumSize: const Size(260, 48)),
              autofocus: true,
              onPressed: () => openLesson(context, i + 1, replace: true),
              iconAlignment: IconAlignment.end,
              icon: const Icon(Icons.chevron_right),
              label: Text(
                '${l.nextLesson}: ${academy[i + 1].title.of(context)}',
              ),
            ),
          OutlinedButton(
            style: OutlinedButton.styleFrom(minimumSize: const Size(260, 48)),
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l.backToLessons),
          ),
        ],
      ),
    );
  }
}

/// One segment per page; tapping a reading page jumps to it.
class _Steps extends StatelessWidget {
  const _Steps({
    required this.count,
    required this.current,
    required this.onTap,
  });

  final int count, current;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 4,
    children: [
      for (var i = 0; i < count; i++)
        Expanded(
          child: Semantics(
            button: true,
            label: '${i + 1}',
            child: InkWell(
              onTap: () => onTap(i),
              borderRadius: BorderRadius.circular(4),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  height: 6,
                  decoration: BoxDecoration(
                    color: i <= current ? gold : Colors.white24,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
            ),
          ),
        ),
    ],
  );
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
          padding: const EdgeInsets.all(16),
          children: [
            for (final k in PuzzleKind.values)
              Card(
                margin: const EdgeInsets.only(bottom: 12),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                      child: Text(
                        puzzleKindName(l, k),
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(color: gold),
                      ),
                    ),
                    for (final lv in PuzzleLevel.values)
                      Builder(
                        builder: (context) {
                          final st = profile.puzzleStats(k, lv);
                          return ListTile(
                            title: Text(puzzleLevelName(l, lv)),
                            subtitle: Text(l.puzzleStats(st.solved, st.tried)),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) =>
                                    PuzzleScreen(kind: k, level: lv),
                              ),
                            ),
                          );
                        },
                      ),
                  ],
                ),
              ),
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
          padding: const EdgeInsets.all(16),
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Text(
                l.campaignIntro,
                style: const TextStyle(color: Colors.white70),
              ),
            ),
            for (final (i, st) in campaign.indexed)
              Builder(
                builder: (context) {
                  final open = i == 0 || passed(i - 1);
                  return Opacity(
                    opacity: open ? 1 : 0.45,
                    child: _CardTile(
                      leading: CircleAvatar(
                        backgroundColor: passed(i) ? gold : Colors.white12,
                        foregroundColor: passed(i) ? feltDark : gold,
                        child: Icon(
                          passed(i)
                              ? Icons.military_tech
                              : open
                              ? Icons.play_arrow
                              : Icons.lock_outline,
                        ),
                      ),
                      title: st.rank,
                      subtitle:
                          '${levelName(l, st.level)} · '
                          '${st.length == GameLength.tonpuusen ? l.tonpuusen : l.hanchan}'
                          ' · ${l.needRank(st.needRank)}'
                          '${best[i] == null ? '' : ' · ${l.bestRank(best[i]!)}'}',
                      onTap: open
                          ? () {
                              ref
                                  .read(gameProvider.notifier)
                                  .startSolo(stage: i);
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => const TableScreen(),
                                ),
                              );
                            }
                          : null,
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

/// A list row on its own card, the building block of the sub-screens.
class _CardTile extends StatelessWidget {
  const _CardTile({
    required this.leading,
    required this.title,
    this.subtitle,
    this.onTap,
  });

  final Widget leading;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(bottom: 8),
    clipBehavior: Clip.antiAlias,
    child: ListTile(
      leading: leading,
      title: Text(title),
      subtitle: subtitle == null ? null : Text(subtitle!),
      trailing: onTap == null ? null : const Icon(Icons.chevron_right),
      onTap: onTap,
    ),
  );
}
