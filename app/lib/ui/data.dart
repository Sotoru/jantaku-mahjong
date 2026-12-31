import 'dart:async';
import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jantaku_ai/jantaku_ai.dart';
import 'package:jantaku_engine/jantaku_engine.dart';
import 'package:material_ui/material_ui.dart';

import '../data/record.dart';
import '../data/store.dart';
import '../data/sync.dart';
import '../l10n/app_localizations.dart';
import '../net/discovery.dart';
import '../net/sync_server.dart';
import '../net/ws_link.dart';
import '../profile.dart';
import '../settings.dart';
import 'labels.dart';
import 'tile.dart';
import 'tutor.dart';
import 'theme.dart';

/// Stats, game history with replays, backup and sync.
class DataScreen extends StatelessWidget {
  const DataScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l.data),
          bottom: TabBar(
            tabs: [
              Tab(text: l.stats),
              Tab(text: l.history),
              Tab(text: l.backupSync),
            ],
          ),
        ),
        body: const TabBarView(
          children: [_StatsTab(), _HistoryTab(), _BackupTab()],
        ),
      ),
    );
  }
}

Widget _narrow(Widget child) => Center(
  child: ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: Widths.wide),
    child: child,
  ),
);

String modeName(AppLocalizations l, String mode) => switch (mode) {
  'campaign' => l.campaign,
  'host' => l.modeHost,
  'guest' => l.modeGuest,
  _ => l.modeSolo,
};

String _pct(double x) => (x * 100).toStringAsFixed(1);

// --- stats -------------------------------------------------------------------

class _StatsTab extends ConsumerStatefulWidget {
  const _StatsTab();

  @override
  ConsumerState<_StatsTab> createState() => _StatsTabState();
}

class _StatsTabState extends ConsumerState<_StatsTab> {
  String? _mode;
  String? _owner;

  /// Everyone with games here: this player first, then synced players
  /// by the name they last played under.
  Future<(String, List<(String, String)>)> _owners() async {
    final store = ref.read(storeProvider);
    final me = await store.player();
    final names = <String, String>{};
    for (final g in await store.games()) {
      names.putIfAbsent(
        g.owner,
        () => (jsonDecode(g.names) as List)[g.seat] as String,
      );
    }
    names.remove(me);
    return (me, [for (final e in names.entries) (e.key, e.value)]);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final store = ref.watch(storeProvider);
    final kanji = ref.watch(settingsProvider.select((s) => s.kanji));
    return FutureBuilder(
      future: () async {
        final o = await _owners();
        return (o, await store.stats(owner: _owner ?? o.$1, mode: _mode));
      }(),
      builder: (context, snap) {
        final data = snap.data;
        if (data == null) {
          return const Center(child: CircularProgressIndicator());
        }
        final ((me, others), s) = data;
        final theme = Theme.of(context).textTheme;
        final yaku = s.yaku.entries.toList()..sort((a, b) => b.value - a.value);
        return _narrow(
          ListView(
            padding: const EdgeInsets.all(Space.lg),
            children: [
              Wrap(
                spacing: Space.lg,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (others.isNotEmpty)
                    DropdownButton<String>(
                      underline: const SizedBox.shrink(),
                      borderRadius: BorderRadius.circular(Radii.md),
                      value: _owner ?? me,
                      items: [
                        DropdownMenuItem(value: me, child: Text(l.you)),
                        for (final (id, name) in others)
                          DropdownMenuItem(value: id, child: Text(name)),
                      ],
                      onChanged: (v) => setState(() => _owner = v),
                    ),
                  DropdownButton<String?>(
                    underline: const SizedBox.shrink(),
                    borderRadius: BorderRadius.circular(Radii.md),
                    value: _mode,
                    items: [
                      DropdownMenuItem(value: null, child: Text(l.allModes)),
                      for (final m in ['solo', 'campaign', 'host', 'guest'])
                        DropdownMenuItem(value: m, child: Text(modeName(l, m))),
                    ],
                    onChanged: (v) => setState(() => _mode = v),
                  ),
                ],
              ),
              if (s.hands == 0)
                Padding(
                  padding: const EdgeInsets.all(Space.xl),
                  child: Text(l.noGames, textAlign: TextAlign.center),
                )
              else ...[
                Text(l.stats, style: theme.titleMedium),
                _row(l.gamesPlayed, '${s.games}'),
                if (s.games > 0) ...[
                  _row(l.avgRank, s.avgRank.toStringAsFixed(2)),
                  _row(l.rankSpread, s.ranks.join(' / ')),
                ],
                _row(l.handsPlayed, '${s.hands}'),
                _row(l.winRate, '${_pct(s.rate(s.wins))}%'),
                _row(l.tsumoShare, '${s.tsumo} / ${s.wins}'),
                _row(l.dealInRate, '${_pct(s.rate(s.dealIns))}%'),
                _row(l.riichiRate, '${_pct(s.rate(s.riichi))}%'),
                _row(l.openRate, '${_pct(s.rate(s.opened))}%'),
                _row(
                  l.drawTenpai,
                  s.draws == 0 ? '—' : '${s.drawTenpai} / ${s.draws}',
                ),
                _row(l.avgWin, '${s.avgWin}'),
                _row(l.avgDealIn, '${s.avgDealIn}'),
                if (s.grades.any((g) => g > 0))
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: Space.sm),
                    child: Text(
                      l.tutorSummary(
                        s.grades[0],
                        s.grades[1],
                        s.grades[2],
                        s.grades[3],
                      ),
                    ),
                  ),
                if (yaku.isNotEmpty) ...[
                  const SizedBox(height: Space.md),
                  Text(l.topYaku, style: theme.titleMedium),
                  for (final e in yaku.take(12))
                    _row(_yakuLabel(e.key, kanji), '${e.value}'),
                ],
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _row(String a, String b) => Padding(
    padding: const EdgeInsets.symmetric(vertical: Space.xxs),
    child: Row(
      children: [
        Expanded(child: Text(a)),
        Text(b, style: const TextStyle(fontWeight: FontWeight.bold)),
      ],
    ),
  );
}

String _yakuLabel(String name, bool kanji) => yakuName(
  YakuHan(name, 0, yaku: Yaku.values.asNameMap()[name]),
  kanji: kanji,
);

// --- history -----------------------------------------------------------------

class _HistoryTab extends ConsumerStatefulWidget {
  const _HistoryTab();

  @override
  ConsumerState<_HistoryTab> createState() => _HistoryTabState();
}

class _HistoryTabState extends ConsumerState<_HistoryTab> {
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final store = ref.watch(storeProvider);
    final loc = MaterialLocalizations.of(context);
    return FutureBuilder(
      future: store.games(),
      builder: (context, snap) {
        final games = snap.data;
        if (games == null) {
          return const Center(child: CircularProgressIndicator());
        }
        if (games.isEmpty) return Center(child: Text(l.noGames));
        return _narrow(
          ListView(
            children: [
              for (final g in games)
                ListTile(
                  leading: CircleAvatar(
                    child: Text(g.rank == null ? '…' : '${g.rank}'),
                  ),
                  title: Text(
                    '${modeName(l, g.mode)} · '
                    '${g.length == 'hanchan' ? l.hanchan : l.tonpuusen}',
                  ),
                  subtitle: Text(
                    '${loc.formatShortDate(g.started)} '
                    '${loc.formatTimeOfDay(TimeOfDay.fromDateTime(g.started))}'
                    '${g.rank == null ? ' · ${l.unfinished}' : ''}',
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    tooltip: l.deleteGame,
                    onPressed: () async {
                      if (await _confirm(context, l.deleteGame)) {
                        await store.deleteGame(g.uid);
                        setState(() {});
                      }
                    },
                  ),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => GameDetailScreen(game: g),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

Future<bool> _confirm(BuildContext context, String title) async =>
    await showDialog<bool>(
      context: context,
      builder: (c) {
        final l = AppLocalizations.of(c);
        return AlertDialog(
          title: Text(title),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: Text(l.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(c, true),
              child: Text(l.ok),
            ),
          ],
        );
      },
    ) ??
    false;

/// One game: final ranking and every hand, each opening its replay.
class GameDetailScreen extends ConsumerWidget {
  const GameDetailScreen({super.key, required this.game});

  final GameRow game;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final kanji = ref.watch(settingsProvider.select((s) => s.kanji));
    final names = (jsonDecode(game.names) as List).cast<String>();
    final scores = game.finalScores == null
        ? null
        : (jsonDecode(game.finalScores!) as List).cast<int>();
    return Scaffold(
      appBar: AppBar(title: Text(modeName(l, game.mode))),
      body: FutureBuilder(
        future: ref.read(storeProvider).handsOf(game.uid),
        builder: (context, snap) {
          final hands = snap.data;
          if (hands == null) {
            return const Center(child: CircularProgressIndicator());
          }
          return _narrow(
            ListView(
              children: [
                if (scores != null)
                  ListTile(
                    title: Text(l.finalRanking),
                    subtitle: Text(
                      [for (var s = 0; s < 4; s++) '${names[s]}: ${scores[s]}']
                          .join(' · '),
                    ),
                  ),
                for (final h in hands)
                  ListTile(
                    leading: Icon(switch (HandResult.values.byName(h.result)) {
                      HandResult.tsumo || HandResult.ron => Icons.emoji_events,
                      HandResult.dealIn => Icons.south_east,
                      HandResult.draw => Icons.drag_handle,
                      HandResult.otherWin => Icons.remove,
                    }),
                    title: Text(_handTitle(l, h, kanji)),
                    subtitle: Text(
                      '${_resultText(l, h)} · '
                      '${h.delta >= 0 ? '+' : ''}${h.delta}',
                    ),
                    trailing: const Icon(Icons.play_circle_outline),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => ReplayScreen(
                          hand: h,
                          seat: game.seat,
                          names: names,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

String _handTitle(AppLocalizations l, HandRow h, bool kanji) {
  final wind = h.idx ~/ 1000, dealer = h.idx ~/ 100 % 10, honba = h.idx % 100;
  return '${l.round(windName(l, wind, kanji: kanji), dealer + 1)}'
      '${honba > 0 ? ' · ${l.honba(honba)}' : ''}';
}

String _resultText(AppLocalizations l, HandRow h) =>
    switch (HandResult.values.byName(h.result)) {
      HandResult.tsumo => '${l.actTsumo} · ${l.hanFu(h.han!, h.fu!)}',
      HandResult.ron => '${l.actRon} · ${l.hanFu(h.han!, h.fu!)}',
      HandResult.dealIn => l.resultDealIn,
      HandResult.otherWin => l.resultOtherWin,
      HandResult.draw => h.tenpai ? '${l.draw} · ${l.tenpai}' : l.draw,
    };

// --- replay ------------------------------------------------------------------

/// Steps through a recorded hand. With the full log (solo, hosted games)
/// every hand can be shown; the player's decisions get the tutor's verdict.
class ReplayScreen extends ConsumerStatefulWidget {
  const ReplayScreen({
    super.key,
    required this.hand,
    required this.seat,
    required this.names,
  });

  final HandRow hand;
  final int seat;
  final List<String> names;

  @override
  ConsumerState<ReplayScreen> createState() => _ReplayScreenState();
}

class _ReplayScreenState extends ConsumerState<ReplayScreen> {
  late final List<Map<String, Object?>> _log =
      (jsonDecode(widget.hand.log) as List).cast<Map<String, Object?>>();

  /// The log has every seat's tiles: it was recorded where the room ran.
  late final bool _full = (_log.first['hands'] as List).every((h) => h != null);
  late final Map<int, Verdict> _verdicts = () {
    final v = review(widget.hand, widget.seat);
    final ds = (jsonDecode(widget.hand.decisions) as List)
        .cast<Map<String, Object?>>();
    return {for (final (i, d) in ds.indexed) d['at'] as int: v[i]};
  }();

  /// Events shown so far.
  int _step = 1;
  bool _open = false;
  final _focus = FocusNode();

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  void _go(int to) => setState(() => _step = to.clamp(1, _log.length));

  /// Next or previous step where the player decided.
  void _jump(int dir) {
    final at = _verdicts.keys.toList()..sort();
    final target = dir > 0
        ? at.where((a) => a > _step).firstOrNull
        : at.reversed.where((a) => a < _step).firstOrNull;
    if (target != null) _go(target);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final kanji = ref.watch(settingsProvider.select((s) => s.kanji));
    final me = widget.seat;
    final views = [
      for (var s = 0; s < 4; s++)
        viewAt(
          _full && (_open || s == me) ? _log : redact(_log, me),
          _full && (_open || s == me) ? s : me,
          _step,
        ),
    ];
    final v = views[me];
    final verdict = _verdicts[_step];
    return Scaffold(
      appBar: AppBar(
        title: Text(_handTitle(l, widget.hand, kanji)),
        actions: [
          if (_full)
            Row(
              children: [
                Text(l.showAllHands),
                Switch(
                  value: _open,
                  onChanged: (x) => setState(() => _open = x),
                ),
              ],
            ),
        ],
      ),
      body: KeyboardListener(
        focusNode: _focus,
        autofocus: true,
        onKeyEvent: (e) {
          if (e is! KeyDownEvent) return;
          switch (e.logicalKey) {
            case LogicalKeyboardKey.arrowRight:
              _go(_step + 1);
            case LogicalKeyboardKey.arrowLeft:
              _go(_step - 1);
            case LogicalKeyboardKey.arrowDown:
              _jump(1);
            case LogicalKeyboardKey.arrowUp:
              _jump(-1);
          }
        },
        child: Column(
          children: [
            Expanded(
              child: LayoutBuilder(
                builder: (context, box) {
                  final w = (box.maxWidth / 22).clamp(14.0, 32.0);
                  return ListView(
                    padding: const EdgeInsets.all(Space.sm),
                    children: [
                      Wrap(
                        spacing: Space.sm,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(l.dora),
                          for (final t in v.doraIndicators)
                            TileView(t, width: w),
                          Text(l.tilesLeft(v.tilesLeft)),
                        ],
                      ),
                      for (var i = 0; i < 4; i++)
                        _seat(context, views, (me + i) % 4, w, l, kanji),
                    ],
                  );
                },
              ),
            ),
            if (verdict != null)
              Container(
                width: double.infinity,
                color: gradeColor(verdict.grade),
                padding: const EdgeInsets.all(Space.sm),
                child: Text(
                  '${moveName(l, verdict.played)}: ${verdictText(l, verdict)}',
                  style: const TextStyle(color: Palette.feltDark),
                ),
              ),
            if (_step == _log.length)
              Padding(
                padding: const EdgeInsets.all(Space.sm),
                child: Text(_resultText(l, widget.hand)),
              ),
            Slider(
              value: _step.toDouble(),
              min: 1,
              max: _log.length.toDouble(),
              divisions: _log.length > 1 ? _log.length - 1 : null,
              onChanged: (x) => _go(x.round()),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  tooltip: l.prevDecision,
                  onPressed: () => _jump(-1),
                  icon: const Icon(Icons.skip_previous),
                ),
                IconButton(
                  tooltip: l.stepBack,
                  onPressed: () => _go(_step - 1),
                  icon: const Icon(Icons.chevron_left),
                ),
                Text('$_step / ${_log.length}'),
                IconButton(
                  tooltip: l.stepForward,
                  onPressed: () => _go(_step + 1),
                  icon: const Icon(Icons.chevron_right),
                ),
                IconButton(
                  tooltip: l.nextDecision,
                  onPressed: () => _jump(1),
                  icon: const Icon(Icons.skip_next),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _seat(
    BuildContext context,
    List<TableView> views,
    int s,
    double w,
    AppLocalizations l,
    bool kanji,
  ) {
    final v = views[s];
    final river = v.river(s);
    final riichiAt = v.riichiAt[s];
    final riichiTile = riichiAt == null ? null : v.discards[riichiAt];
    return Card(
      color: v.turn == s && !v.ended ? Palette.wellStrong : null,
      child: Padding(
        padding: const EdgeInsets.all(Space.sm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: Space.xs,
          children: [
            Text(
              '${windName(l, v.seatWind(s), kanji: kanji)} · '
              '${widget.names.length == 4 ? widget.names[s] : seatName(l, s)}'
              '${v.scores.isEmpty ? '' : ' · ${v.scores[s]}'}'
              '${v.isRiichi(s) ? ' · Riichi' : ''}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            if (v.seat == s)
              Wrap(
                spacing: Space.joint,
                children: [
                  for (final t in v.hand)
                    TileView(t, width: w, highlight: t == v.lastDraw),
                  for (final m in v.melds[s]) ...[
                    SizedBox(width: w * 0.4),
                    for (final t in m.tiles)
                      TileView(t, width: w * 0.85, sideways: t == m.called),
                  ],
                ],
              )
            else if (v.melds[s].isNotEmpty)
              Wrap(
                spacing: Space.joint,
                children: [
                  for (final m in v.melds[s]) ...[
                    for (final t in m.tiles)
                      TileView(t, width: w * 0.85, sideways: t == m.called),
                    SizedBox(width: w * 0.4),
                  ],
                ],
              ),
            Wrap(
              spacing: Space.joint,
              runSpacing: Space.xxs,
              children: [
                for (final d in river)
                  TileView(
                    d.tile,
                    width: w * 0.8,
                    dim: d.calledAway,
                    sideways: identical(d, riichiTile),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// --- backup and sync ---------------------------------------------------------

class _BackupTab extends ConsumerStatefulWidget {
  const _BackupTab();

  @override
  ConsumerState<_BackupTab> createState() => _BackupTabState();
}

class _BackupTabState extends ConsumerState<_BackupTab> {
  String? _message;
  bool _busy = false;

  /// The other device is this same player (their phone, a backup).
  bool _mine = true;

  SyncServer? _server;
  String? _code;
  final _address = TextEditingController();
  final _typed = TextEditingController();
  late final Stream<List<FoundRoom>> _found = discoverRooms(
    type: syncServiceType,
    path: '/sync',
  );

  @override
  void dispose() {
    _server?.stop();
    _address.dispose();
    _typed.dispose();
    super.dispose();
  }

  Future<void> _reloadAll() async {
    await ref.read(profileProvider.notifier).reload();
    await ref.read(settingsProvider.notifier).reload();
  }

  void _say(String m) => setState(() {
    _message = m;
    _busy = false;
  });

  Future<void> _export(AppLocalizations l) async {
    setState(() => _busy = true);
    final data = await ref.read(storeProvider).exportAll();
    final d = DateTime.now();
    final name =
        'jantaku-${d.year}${'${d.month}'.padLeft(2, '0')}'
        '${'${d.day}'.padLeft(2, '0')}.json';
    try {
      final uri = await FilePicker.saveFile(
        fileName: name,
        bytes: Uint8List.fromList(utf8.encode(jsonEncode(data))),
        mimeType: 'application/json',
      );
      _say(uri == null ? '' : l.exported);
    } on Object catch (e) {
      _say(l.fileError('$e'));
    }
  }

  Future<void> _import(AppLocalizations l) async {
    setState(() => _busy = true);
    try {
      final f = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: const ['json'],
      );
      if (f == null) return _say('');
      final j = jsonDecode(
        utf8.decode(await f.readAsBytes()),
      ) as Map<String, Object?>;
      final n = await ref
          .read(storeProvider)
          .importAll(j, samePlayer: _mine, settings: _mine);
      await _reloadAll();
      _say(l.imported(n));
    } on FormatException catch (e) {
      _say(l.fileError(e.message));
    } on Object catch (e) {
      _say(l.fileError('$e'));
    }
  }

  Future<void> _wait(AppLocalizations l) async {
    setState(() {
      _busy = true;
      _message = null;
    });
    final server = _server = await SyncServer.start();
    final code = syncCode();
    setState(() => _code = code);
    try {
      final link = await server.next;
      final n = await syncOver(
        link,
        ref.read(storeProvider),
        samePlayer: _mine,
        expect: code,
      );
      await _reloadAll();
      _say(l.syncDone(n));
    } on SyncError catch (e) {
      _say(_syncError(l, e));
    } on Object {
      if (mounted) _say('');
    } finally {
      await server.stop();
      _server = null;
      if (mounted) setState(() => _code = null);
    }
  }

  Future<void> _cancelWait() async {
    await _server?.stop();
  }

  Future<void> _connect(AppLocalizations l, Uri uri) async {
    final code = _typed.text.trim();
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      final link = await WsLink.connect(uri);
      final n = await syncOver(
        link,
        ref.read(storeProvider),
        samePlayer: _mine,
        code: code,
      );
      await _reloadAll();
      _say(l.syncDone(n));
    } on SyncError catch (e) {
      _say(_syncError(l, e));
    } on Object {
      _say(l.syncLost);
    }
  }

  Uri _uriFor(String input) {
    final raw = input.trim();
    final u = Uri.parse(raw.contains('://') ? raw : 'ws://$raw');
    return Uri(
      scheme: 'ws',
      host: u.host,
      port: u.hasPort ? u.port : syncPort,
      path: '/sync',
    );
  }

  String _syncError(AppLocalizations l, SyncError e) => switch (e.failure) {
    SyncFailure.wrongCode => l.syncWrongCode,
    SyncFailure.lost => l.syncLost,
    SyncFailure.badData => l.fileError(e.detail ?? ''),
  };

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context).textTheme;
    return _narrow(
      ListView(
        padding: const EdgeInsets.all(Space.lg),
        children: [
          SegmentedButton<bool>(
            segments: [
              ButtonSegment(value: true, label: Text(l.dataMine)),
              ButtonSegment(value: false, label: Text(l.dataTheirs)),
            ],
            selected: {_mine},
            onSelectionChanged: _busy
                ? null
                : (x) => setState(() => _mine = x.single),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: Space.sm),
            child: Text(_mine ? l.dataMineHint : l.dataTheirsHint),
          ),
          if (_message case final m? when m.isNotEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(Space.md),
                child: Text(m),
              ),
            ),
          if (_busy && _code == null) const LinearProgressIndicator(),
          const SizedBox(height: Space.sm),
          Text(l.backup, style: theme.titleMedium),
          Text(l.backupHint),
          const SizedBox(height: Space.sm),
          Row(
            spacing: Space.sm,
            children: [
              Expanded(
                child: FilledButton.tonalIcon(
                  icon: const Icon(Icons.upload_file),
                  label: Text(l.exportData),
                  onPressed: _busy ? null : () => _export(l),
                ),
              ),
              Expanded(
                child: FilledButton.tonalIcon(
                  icon: const Icon(Icons.download),
                  label: Text(l.importData),
                  onPressed: _busy ? null : () => _import(l),
                ),
              ),
            ],
          ),
          const SizedBox(height: Space.xl),
          Text(l.syncLan, style: theme.titleMedium),
          Text(l.syncHint),
          const SizedBox(height: Space.sm),
          if (_code case final code?) ...[
            Text(l.syncShowCode, textAlign: TextAlign.center),
            SelectableText(
              code,
              textAlign: TextAlign.center,
              style: theme.displaySmall,
            ),
            for (final a in _server?.addresses ?? const <String>[])
              SelectableText(
                '$a:${_server!.port}',
                textAlign: TextAlign.center,
              ),
            TextButton(onPressed: _cancelWait, child: Text(l.cancel)),
          ] else ...[
            if (SyncServer.supported)
              FilledButton.icon(
                icon: const Icon(Icons.wifi_tethering),
                label: Text(l.syncWait),
                onPressed: _busy ? null : () => _wait(l),
              )
            else
              Text(l.syncWebHint),
            const SizedBox(height: Space.lg),
            TextField(
              controller: _typed,
              keyboardType: TextInputType.number,
              maxLength: 6,
              decoration: InputDecoration(labelText: l.syncCodeLabel),
            ),
            StreamBuilder(
              stream: _found,
              builder: (context, snap) => Column(
                children: [
                  for (final r in snap.data ?? const <FoundRoom>[])
                    ListTile(
                      leading: const Icon(Icons.devices),
                      title: Text(r.name),
                      trailing: const Icon(Icons.sync),
                      onTap: _busy ? null : () => _connect(l, r.uri),
                    ),
                ],
              ),
            ),
            Row(
              spacing: Space.sm,
              children: [
                Expanded(
                  child: TextField(
                    controller: _address,
                    decoration: InputDecoration(labelText: l.syncAddress),
                  ),
                ),
                FilledButton(
                  onPressed: _busy
                      ? null
                      : () => _connect(l, _uriFor(_address.text)),
                  child: Text(l.syncConnect),
                ),
              ],
            ),
          ],
          if (kIsWeb) ...[
            const SizedBox(height: Space.xl),
            Text(l.webStorageHint, style: theme.bodySmall),
          ],
        ],
      ),
    );
  }
}
