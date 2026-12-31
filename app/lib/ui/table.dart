import 'dart:async';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jantaku_engine/jantaku_engine.dart';
import 'package:material_ui/material_ui.dart';

import '../game/controller.dart';
import '../l10n/app_localizations.dart';
import '../settings.dart';
import 'hand_end.dart';
import 'labels.dart';
import 'menu.dart' show SettingsScreen;
import 'theme.dart';
import 'tile.dart';
import 'tutor.dart';

class TableScreen extends ConsumerStatefulWidget {
  const TableScreen({super.key});

  @override
  ConsumerState<TableScreen> createState() => _TableScreenState();
}

class _TableScreenState extends ConsumerState<TableScreen> {
  /// Index into the hand of the tile picked with keyboard or first tap.
  int? _selected;

  /// Seat shown at the bottom, and player names from the lobby.
  int _me = 0;
  List<String> _names = const [];
  List<bool> _assisted = const [];

  /// Seat [offset] places to the right of [_me] (1 right, 2 across, 3 left).
  int _rel(int offset) => (_me + offset) % 4;
  bool _riichiMode = false;
  final _focus = FocusNode();

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final snap = ref.watch(gameProvider);
    final l = AppLocalizations.of(context);
    if (snap == null || snap.view == null) {
      return Scaffold(
        backgroundColor: Palette.feltEdge,
        body: Center(
          child: (snap?.client.disconnected ?? false) && !snap!.migrating
              ? Text(
                  l.disconnected,
                  style: const TextStyle(color: Palette.text),
                )
              : const CircularProgressIndicator(),
        ),
      );
    }
    final kanji = ref.watch(settingsProvider.select((s) => s.kanji));
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (!didPop && await _confirmQuit(context, l)) {
          ref.read(gameProvider.notifier).quit();
          if (context.mounted) Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        backgroundColor: Palette.feltEdge,
        body: SafeArea(
          child: KeyboardListener(
            focusNode: _focus,
            autofocus: true,
            onKeyEvent: (e) => _onKey(e, snap),
            child: Stack(
              children: [
                LayoutBuilder(
                  builder: (context, box) =>
                      _table(context, snap, box, l, kanji),
                ),
                if (snap.phase == Phase.handEnd || snap.phase == Phase.gameOver)
                  Positioned.fill(child: HandEndPanel(snap: snap)),
                if (snap.client.timer case final t?
                    when t.seat == snap.seat && snap.legal.isNotEmpty)
                  Positioned(
                    top: 4,
                    left: 0,
                    right: 0,
                    child: Center(child: _TurnClock(t.baseEnd, t.end)),
                  ),
                if (snap.client.disconnected || snap.migrating)
                  Positioned(
                    top: 40,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: Chip(
                        avatar: snap.migrating
                            ? const SizedBox.square(
                                dimension: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : null,
                        label: Text(
                          snap.migrating ? l.migrating : l.disconnected,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<bool> _confirmQuit(BuildContext context, AppLocalizations l) async =>
      await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          title: Text(l.quitGame),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: Text(l.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(c, true),
              child: Text(l.quit),
            ),
          ],
        ),
      ) ??
      false;

  Widget _table(
    BuildContext context,
    GameSnapshot snap,
    BoxConstraints box,
    AppLocalizations l,
    bool kanji,
  ) {
    final v = snap.view!;
    final me = snap.seat < 0 ? 0 : snap.seat;
    _me = me;
    _names = [for (final p in snap.players) p.name];
    _assisted = [for (final p in snap.players) p.assist];
    // Hand of 14 plus melds must fit the width; rivers scale with the rest.
    final scale = ref.watch(settingsProvider.select((s) => s.tileScale));
    final width =
        box.maxWidth -
        (ref.read(settingsProvider).assist != Assist.off &&
                snap.seat >= 0 &&
                box.maxWidth >= 1000
            ? 300
            : 0);
    // Portrait: badge and melds move above the hand, freeing its row.
    final portrait = box.maxWidth < box.maxHeight;
    final twoRows =
        portrait && ref.watch(settingsProvider.select((s) => s.twoRowHand));
    final wide = box.maxWidth > box.maxHeight * 1.6;
    final handW = min(
      width / (twoRows ? 9 : (portrait ? 15 : 19)) * scale,
      box.maxHeight / 7,
    ).clamp(18.0, 64.0);
    final riverW = (box.biggest.shortestSide / 22 * scale).clamp(12.0, 36.0);
    final opp = (riverW * 0.9).clamp(10.0, 24.0);
    final assist = ref.watch(settingsProvider.select((s) => s.assist));
    final tutor = assist != Assist.off && snap.seat >= 0;
    final side = tutor && box.maxWidth >= 1000;
    final upright =
        portrait && ref.watch(settingsProvider.select((s) => s.portraitTable));
    final table = Column(
      children: [
        _topBar(context, v, l, kanji),
        if (upright)
          Expanded(child: _uprightTable(v, me, width, l))
        else
          Expanded(
            child: Row(
              children: [
                _sideSeat(v, _rel(3), opp, quarter: 1),
                Expanded(
                  child: _center(
                    v,
                    me,
                    riverW,
                    l,
                    kanji,
                    wide: wide,
                    tall: portrait,
                  ),
                ),
                _sideSeat(v, _rel(1), opp, quarter: 3),
              ],
            ),
          ),
        if (tutor && !side) TutorStrip(snap: snap),
        _actions(snap, l),
        _hand(snap, handW, portrait: portrait, twoRows: twoRows),
      ],
    );
    if (!side) return table;
    return Row(
      children: [
        Expanded(child: table),
        Container(
          width: 300,
          color: Palette.well,
          child: TutorPanel(snap: snap),
        ),
      ],
    );
  }

  /// Portrait option: one upright panel per seat, in turn order after the
  /// player (right, across, left), then the player's own river beside the
  /// dora. Nothing is rotated, so every discard reads the same way. Each bot
  /// panel is flush right with its seat label on the edge; the river grows
  /// leftwards towards its calls.
  Widget _uprightTable(TableView v, int me, double width, AppLocalizations l) =>
      LayoutBuilder(
        builder: (context, box) {
          const label = 56.0, pad = 6.0, gap = 6.0;
          final riverH = 4 / 3 * 1.12 * 3.2;
          // Height, not width, is the limit on phones: four rivers stacked.
          final w = min(
            (box.maxHeight - 4 * (2 * pad + 2) - 3 * gap) / (4 * riverH),
            (width - 16 - label - 3 * pad - 24) / 7.4,
          ).clamp(8.0, 40.0);
          final kanji = ref.read(settingsProvider).kanji;
          Widget panel(int s, List<Widget> children) {
            final active = v.turn == s && !v.ended;
            final wind = v.seatWind(s);
            return Expanded(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.all(pad),
                decoration: BoxDecoration(
                  color: active ? Palette.wellStrong : Palette.well,
                  borderRadius: BorderRadius.circular(Radii.md),
                  border: Border.all(
                    color: active
                        ? Palette.focus
                        : (wind == 0
                              ? Palette.dealer.withValues(alpha: 0.5)
                              : Palette.outline),
                    width: active ? 2 : 1,
                  ),
                ),
                child: Row(spacing: pad, children: children),
              ),
            );
          }

          Widget seatLabel(int s) {
            final wind = v.seatWind(s);
            final name = _names.length == 4 && _names[s].isNotEmpty
                ? _names[s]
                : seatName(l, s);
            return SizedBox(
              width: label,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  spacing: Space.xxs,
                  children: [
                    CircleAvatar(
                      radius: 14,
                      backgroundColor: wind == 0
                          ? Palette.dealer
                          : Palette.feltDark,
                      child: Text(
                        kanji ? windKanji[wind] : windName(l, wind)[0],
                        style: const TextStyle(
                          color: Palette.text,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        name,
                        style: const TextStyle(
                          color: Palette.text,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Text(
                      v.scores.isEmpty ? '' : '${v.scores[s]}',
                      style: Theme.of(context).textTheme.labelMedium
                          ?.copyWith(color: Palette.score),
                    ),
                    if (v.isRiichi(s))
                      Container(
                        width: 28,
                        height: 5,
                        decoration: BoxDecoration(
                          color: Palette.ivory,
                          borderRadius: BorderRadius.circular(Radii.xs),
                        ),
                        alignment: Alignment.center,
                        child: Container(
                          width: 3,
                          height: 3,
                          decoration: const BoxDecoration(
                            color: Palette.dealer,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    if (_assisted.length == 4 && _assisted[s])
                      Tooltip(
                        message: l.usesAssist,
                        child: const Icon(
                          Icons.school,
                          size: 14,
                          color: Palette.assist,
                        ),
                      ),
                  ],
                ),
              ),
            );
          }

          Widget calls(int s) => Expanded(
            child: v.melds[s].isEmpty
                ? const SizedBox.shrink()
                : FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: _melds(v, s, w * 0.8),
                  ),
          );

          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: Space.sm),
            child: Column(
              spacing: gap,
              children: [
                for (final o in [1, 2, 3])
                  panel(_rel(o), [
                    calls(_rel(o)),
                    _river(v, _rel(o), w),
                    seatLabel(_rel(o)),
                  ]),
                panel(me, [
                  _river(v, me, w),
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: _dora(v, w, l),
                    ),
                  ),
                ]),
              ],
            ),
          );
        },
      );

  /// Guided mode: the move the tutor suggests, to mark on the table.
  Command? _suggested(GameSnapshot snap) =>
      ref.read(settingsProvider).assist == Assist.guided
      ? snap.advice?.best
      : null;

  Widget _topBar(
    BuildContext context,
    TableView v,
    AppLocalizations l,
    bool kanji,
  ) {
    final t = Theme.of(context).textTheme.labelLarge;
    final count = t?.copyWith(
      color: Palette.ivory,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    // Compact chips: a stick or tile glyph plus a number, with the full
    // wording in the tooltip and for screen readers.
    Widget chip(String full, Widget glyph, String n) => Tooltip(
      message: full,
      child: Semantics(
        label: full,
        excludeSemantics: true,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: Space.sm,
            vertical: Space.xs,
          ),
          decoration: BoxDecoration(
            color: Palette.well,
            borderRadius: BorderRadius.circular(Radii.pill),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: Space.sm,
            children: [
              glyph,
              Text(n, style: count),
            ],
          ),
        ),
      ),
    );
    // Point sticks as on a real table: honba has dots, riichi a red one.
    Widget stick({required bool riichi}) => Container(
      width: 18,
      height: 5,
      decoration: BoxDecoration(
        color: Palette.ivory,
        borderRadius: BorderRadius.circular(Radii.xs),
      ),
      alignment: Alignment.center,
      child: riichi
          ? Container(
              width: 3,
              height: 3,
              decoration: const BoxDecoration(
                color: Palette.dealer,
                shape: BoxShape.circle,
              ),
            )
          : Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: Space.xxs,
              children: [
                for (var i = 0; i < 4; i++)
                  Container(width: 1.5, height: 1.5, color: Palette.feltDark),
              ],
            ),
    );
    final wall = Container(
      width: 9,
      height: 12,
      decoration: BoxDecoration(
        color: Palette.ivory,
        borderRadius: BorderRadius.circular(Radii.xs),
        border: const Border(
          bottom: BorderSide(color: Palette.tileBack, width: 2),
        ),
      ),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: Space.xs,
        vertical: Space.xxs,
      ),
      child: Row(
        spacing: Space.sm,
        children: [
          IconButton(
            icon: const Icon(Icons.close, color: Palette.textMuted),
            tooltip: l.quit,
            onPressed: () => Navigator.of(context).maybePop(),
          ),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: Space.md,
              vertical: Space.xs,
            ),
            decoration: BoxDecoration(
              color: Palette.gold,
              borderRadius: BorderRadius.circular(Radii.pill),
            ),
            child: Text(
              l.round(windName(l, v.roundWind, kanji: kanji), v.dealer + 1),
              style: t?.copyWith(
                color: Palette.feltDark,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Row(
                spacing: Space.sm,
                children: [
                  chip(l.honba(v.honba), stick(riichi: false), '${v.honba}'),
                  chip(
                    l.sticks(v.riichiSticks),
                    stick(riichi: true),
                    '${v.riichiSticks}',
                  ),
                ],
              ),
            ),
          ),
          chip(l.tilesLeft(v.tilesLeft), wall, '${v.tilesLeft}'),
          IconButton(
            icon: const Icon(Icons.settings, color: Palette.textMuted),
            tooltip: l.settings,
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
            ),
          ),
        ],
      ),
    );
  }

  /// Seat label: wind, name, score, riichi stick.
  Widget _badge(TableView v, int s, {bool vertical = false}) {
    final l = AppLocalizations.of(context);
    final kanji = ref.read(settingsProvider).kanji;
    final wind = v.seatWind(s);
    final active = v.turn == s && !v.ended;
    final children = [
      Text(
        kanji ? windKanji[wind] : windName(l, wind)[0],
        style: TextStyle(
          color: wind == 0 ? Palette.dealer : Palette.text,
          fontWeight: FontWeight.bold,
        ),
      ),
      Text(
        _names.length == 4 && _names[s].isNotEmpty ? _names[s] : seatName(l, s),
        style: const TextStyle(color: Palette.text),
      ),
      Text(
        v.scores.isEmpty ? '' : '${v.scores[s]}',
        style: const TextStyle(color: Palette.score),
      ),
      if (_assisted.length == 4 && _assisted[s])
        Tooltip(
          message: l.usesAssist,
          child: const Icon(Icons.school, size: 14, color: Palette.assist),
        ),
      if (v.isRiichi(s))
        Container(
          width: 28,
          height: 5,
          margin: const EdgeInsets.all(Space.xxs),
          decoration: BoxDecoration(
            color: Palette.ivory,
            border: Border.all(color: Palette.dealer, width: 1),
          ),
        ),
    ];
    return Container(
      padding: const EdgeInsets.all(Space.xs),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Radii.sm),
        border: Border.all(
          color: active ? Palette.focus : Colors.transparent,
          width: 2,
        ),
      ),
      child: vertical
          ? Column(mainAxisSize: MainAxisSize.min, children: children)
          : Row(
              mainAxisSize: MainAxisSize.min,
              spacing: Space.sm,
              children: children,
            ),
    );
  }

  Widget _sideSeat(TableView v, int s, double w, {required int quarter}) =>
      SizedBox(
        width: w * 4.5,
        child: FittedBox(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _badge(v, s, vertical: true),
              RotatedBox(quarterTurns: quarter, child: _melds(v, s, w)),
            ],
          ),
        ),
      );

  Widget _center(
    TableView v,
    int me,
    double w,
    AppLocalizations l,
    bool kanji, {
    required bool wide,
    required bool tall,
  }) => Column(
    children: [
      FittedBox(
        child: Row(
          spacing: Space.sm,
          children: [_badge(v, _rel(2)), _melds(v, _rel(2), w)],
        ),
      ),
      Expanded(
        child: FittedBox(
          child: Padding(
            padding: const EdgeInsets.all(Space.xs),
            child: wide
                // Short landscape screens: side rivers flank the stack, so the
                // table is ~11 tiles tall instead of ~17 and tiles stay bigger.
                ? Row(
                    spacing: Space.sm,
                    children: [
                      RotatedBox(quarterTurns: 1, child: _river(v, _rel(3), w)),
                      Column(
                        spacing: Space.sm,
                        children: [
                          RotatedBox(
                            quarterTurns: 2,
                            child: _river(v, _rel(2), w),
                          ),
                          _dora(v, w, l),
                          _river(v, me, w),
                        ],
                      ),
                      RotatedBox(quarterTurns: 3, child: _river(v, _rel(1), w)),
                    ],
                  )
                : Column(
                    spacing: Space.sm,
                    children: [
                      RotatedBox(quarterTurns: 2, child: _river(v, _rel(2), w)),
                      Row(
                        spacing: Space.sm,
                        children: [
                          RotatedBox(
                            quarterTurns: 1,
                            child: _river(v, _rel(3), w),
                          ),
                          // Narrow portrait screens: dora gets its own row.
                          if (!tall) _dora(v, w, l),
                          RotatedBox(
                            quarterTurns: 3,
                            child: _river(v, _rel(1), w),
                          ),
                        ],
                      ),
                      if (tall) _dora(v, w, l, big: true),
                      _river(v, me, w),
                    ],
                  ),
          ),
        ),
      ),
    ],
  );

  /// Dora indicators; [big] on portrait, where the centre has room to spare
  /// and they matter all hand. Short landscape screens keep them river-sized.
  Widget _dora(TableView v, double w, AppLocalizations l, {bool big = false}) {
    final d = big ? w * 1.4 : w;
    return Container(
      padding: EdgeInsets.all(d * 0.25),
      decoration: BoxDecoration(
        color: Palette.well,
        borderRadius: BorderRadius.circular(d * 0.25),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: d * 0.15,
        children: [
          Text(
            l.dora,
            style: TextStyle(
              color: Palette.textMuted,
              fontSize: d * 0.55,
              fontWeight: FontWeight.w600,
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: d * 0.06,
            children: [
              for (var i = 0; i < 5; i++)
                TileView(
                  i < v.doraIndicators.length ? v.doraIndicators[i] : null,
                  width: d,
                  faceDown: i >= v.doraIndicators.length,
                ),
            ],
          ),
        ],
      ),
    );
  }

  /// Six discards per row; the riichi tile lies sideways, called ones fade.
  Widget _river(TableView v, int s, double w) {
    final tiles = v.river(s);
    final riichiTile = v.riichiAt[s] == null
        ? null
        : v.discards[v.riichiAt[s]!];
    final rows = <List<SeenDiscard>>[];
    for (var i = 0; i < tiles.length; i += 6) {
      rows.add(tiles.sublist(i, (i + 6).clamp(0, tiles.length)));
    }
    final lastDiscard = v.discards.isEmpty ? null : v.discards.last;
    return SizedBox(
      width: w * 7.4,
      height: w * 4 / 3 * 1.12 * 3.2,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final row in rows.take(4))
            Row(
              children: [
                for (final d in row)
                  TileView(
                    d.tile,
                    width: w,
                    sideways: identical(d, riichiTile),
                    dim: d.calledAway,
                    highlight: identical(d, lastDiscard) && !v.ended,
                  ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _melds(TableView v, int s, double w) => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: w * 0.3,
    children: [
      for (final m in v.melds[s])
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (i, t) in m.tiles.indexed)
              TileView(
                t,
                width: w,
                sideways: t == m.called,
                faceDown:
                    m.type == MeldType.ankan &&
                    (i == 0 || i == m.tiles.length - 1),
              ),
          ],
        ),
    ],
  );

  // --- the human's hand and actions ----------------------------------------

  List<Discard> _discardsFor(GameSnapshot snap, Tile t) => [
    for (final c in snap.legal)
      if (c is Discard && c.tile == t) c,
  ];

  void _tapTile(GameSnapshot snap, int i) {
    final hand = _handOrder(snap.view!);
    final t = hand[i];
    final options = _discardsFor(snap, t);
    final pick = options.where((d) => d.riichi == _riichiMode);
    if (pick.isEmpty) return;
    // Touch: first tap selects, second discards. Mouse users get the same.
    if (_selected != i) {
      setState(() => _selected = i);
      return;
    }
    setState(() {
      _selected = null;
      _riichiMode = false;
    });
    ref.read(gameProvider.notifier).act(pick.first);
  }

  /// Sorted hand with the drawn tile kept apart at the end.
  List<Tile> _handOrder(TableView v) {
    final draw = v.turn == v.seat ? v.lastDraw : null;
    final rest = [...v.hand];
    if (draw != null) rest.remove(draw);
    return [...rest, ?draw];
  }

  Widget _hand(
    GameSnapshot snap,
    double w, {
    required bool portrait,
    required bool twoRows,
  }) {
    final v = snap.view!;
    final hand = _handOrder(v);
    final drawn = v.turn == v.seat && v.lastDraw != null;
    final hint = _suggested(snap);
    // Mark one copy: the drawn tile if it is the one, else the first.
    final hintAt = hint is Discard
        ? (hand.last.kind == hint.tile.kind
              ? hand.length - 1
              : hand.indexWhere((t) => t.kind == hint.tile.kind))
        : -1;
    Widget tile(int i, Tile t) => GestureDetector(
      onTap: () => _tapTile(snap, i),
      child: TileView(
        t,
        width: w,
        raised: _selected == i,
        highlight: i == hintAt,
        dim:
            snap.legal.any((c) => c is Discard) &&
            _discardsFor(snap, t).where((d) => d.riichi == _riichiMode).isEmpty,
      ),
    );
    List<Widget> tiles(int from, int to) => [
      for (var i = from; i < to; i++) ...[
        if (drawn && i == hand.length - 1) SizedBox(width: w * 0.4),
        tile(i, hand[i]),
      ],
    ];
    final split = twoRows
        ? handSplit(drawn ? hand.sublist(0, hand.length - 1) : hand)
        : hand.length;
    final row = twoRows
        ? Column(
            spacing: Space.xs,
            children: [
              FittedBox(child: Row(children: tiles(0, split))),
              FittedBox(child: Row(children: tiles(split, hand.length))),
            ],
          )
        : FittedBox(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (!portrait) ...[
                  _badge(v, _me, vertical: true),
                  const SizedBox(width: Space.sm),
                ],
                ...tiles(0, hand.length),
                if (!portrait) ...[
                  SizedBox(width: w * 0.5),
                  _melds(v, _me, w * 0.8),
                ],
              ],
            ),
          );
    return Padding(
      padding: EdgeInsets.fromLTRB(Space.sm, w * 0.35, Space.sm, Space.xs),
      child: portrait
          ? Column(
              spacing: Space.xs,
              children: [
                FittedBox(
                  child: Row(
                    spacing: Space.sm,
                    children: [_badge(v, _me), _melds(v, _me, w * 0.8)],
                  ),
                ),
                row,
              ],
            )
          : row,
    );
  }

  Widget _actions(GameSnapshot snap, AppLocalizations l) {
    final buttons = <Widget>[];
    final hint = _suggested(snap);
    void add(String label, Command c, {bool primary = true}) => buttons.add(
      (primary ? FilledButton.new : OutlinedButton.new)(
        style: primary
            ? (c == hint
                  ? FilledButton.styleFrom(
                      side: const BorderSide(color: Palette.focus, width: 3),
                    )
                  : null)
            : OutlinedButton.styleFrom(
                foregroundColor: Palette.text,
                side: BorderSide(
                  color: c == hint ? Palette.focus : Palette.textMuted,
                  width: c == hint ? 3 : 1,
                ),
              ),
        onPressed: () {
          setState(() => _selected = null);
          ref.read(gameProvider.notifier).act(c);
        },
        child: Text(label),
      ),
    );
    for (final c in snap.legal) {
      switch (c) {
        case Tsumo():
          add(l.actTsumo, c);
        case Ron():
          add(l.actRon, c);
        case Pon(:final tiles):
          add('${l.actPon} ${tiles.first.name}', c);
        case Chi(:final tiles):
          add('${l.actChi} ${tiles.map((t) => t.name).join(' ')}', c);
        case Kan(:final kind):
          add('${l.actKan} ${kindName(kind)}', c);
        case Daiminkan():
          add(l.actKan, c);
        default:
      }
    }
    if (snap.legal.any((c) => c is Discard && c.riichi)) {
      buttons.add(
        FilledButton.tonal(
          style: hint is Discard && hint.riichi && !_riichiMode
              ? FilledButton.styleFrom(
                  side: const BorderSide(color: Palette.focus, width: 3),
                )
              : null,
          onPressed: () => setState(() {
            _riichiMode = !_riichiMode;
            _selected = null;
          }),
          child: Text(_riichiMode ? l.cancel : l.actRiichi),
        ),
      );
    }
    final pass = snap.legal.whereType<Pass>().firstOrNull;
    if (pass != null) add(l.actPass, pass, primary: false);
    // Several chi options can outgrow a phone: scroll instead of clipping.
    return SizedBox(
      height: 44,
      child: Center(
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: Space.sm),
          child: Row(
            spacing: Space.sm,
            children: [
              if (_riichiMode)
                Text(l.riichiPick, style: const TextStyle(color: Palette.text)),
              ...buttons,
            ],
          ),
        ),
      ),
    );
  }

  static const _handKeys = [
    LogicalKeyboardKey.digit1,
    LogicalKeyboardKey.digit2,
    LogicalKeyboardKey.digit3,
    LogicalKeyboardKey.digit4,
    LogicalKeyboardKey.digit5,
    LogicalKeyboardKey.digit6,
    LogicalKeyboardKey.digit7,
    LogicalKeyboardKey.digit8,
    LogicalKeyboardKey.digit9,
    LogicalKeyboardKey.digit0,
    LogicalKeyboardKey.minus,
    LogicalKeyboardKey.equal,
    LogicalKeyboardKey.bracketLeft,
    LogicalKeyboardKey.bracketRight,
  ];

  void _onKey(KeyEvent e, GameSnapshot snap) {
    if (e is! KeyDownEvent) return;
    final key = e.logicalKey;
    final game = ref.read(gameProvider.notifier);
    if (snap.phase != Phase.playing) {
      if (key == LogicalKeyboardKey.enter || key == LogicalKeyboardKey.space) {
        if (snap.phase == Phase.handEnd) game.next();
      }
      return;
    }
    final hand = _handOrder(snap.view!);
    final i = _handKeys.indexOf(key);
    if (i >= 0 && i < hand.length) {
      setState(() => _selected = i);
      return;
    }
    void first<T extends Command>() {
      final c = snap.legal.whereType<T>().firstOrNull;
      if (c != null) game.act(c);
    }

    switch (key) {
      case LogicalKeyboardKey.arrowLeft when _selected != null:
        setState(() => _selected = (_selected! - 1).clamp(0, hand.length - 1));
      case LogicalKeyboardKey.arrowRight:
        setState(
          () => _selected = ((_selected ?? -1) + 1).clamp(0, hand.length - 1),
        );
      case LogicalKeyboardKey.enter when _selected != null:
        _tapTile(snap, _selected!);
        if (_selected != null) _tapTile(snap, _selected!);
      case LogicalKeyboardKey.keyT:
        first<Tsumo>();
      case LogicalKeyboardKey.keyR:
        if (snap.legal.any((c) => c is Ron)) {
          first<Ron>();
        } else if (snap.legal.any((c) => c is Discard && c.riichi)) {
          setState(() => _riichiMode = !_riichiMode);
        }
      case LogicalKeyboardKey.keyP:
        first<Pon>();
      case LogicalKeyboardKey.keyC:
        first<Chi>();
      case LogicalKeyboardKey.keyK:
        first<Kan>();
        first<Daiminkan>();
      case LogicalKeyboardKey.space:
        first<Pass>();
      default:
    }
  }
}

/// Seconds left on this player's turn: base time, then the reserve in red.
class _TurnClock extends StatefulWidget {
  const _TurnClock(this.baseEnd, this.end);

  final DateTime baseEnd;
  final DateTime end;

  @override
  State<_TurnClock> createState() => _TurnClockState();
}

class _TurnClockState extends State<_TurnClock> {
  late final Timer _tick = Timer.periodic(
    const Duration(milliseconds: 250),
    (_) => setState(() {}),
  );

  @override
  void dispose() {
    _tick.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _tick;
    final now = DateTime.now();
    final inReserve = now.isAfter(widget.baseEnd);
    final left = (inReserve ? widget.end : widget.baseEnd).difference(now);
    final secs = (left.inMilliseconds / 1000).ceil().clamp(0, 999);
    return Chip(
      avatar: const Icon(Icons.timer, size: 18),
      backgroundColor: inReserve ? Palette.bad : null,
      label: Text(inReserve ? '+$secs' : '$secs'),
    );
  }
}

/// Where the first row of a two-row hand ends, given the sorted [hand]
/// without the drawn tile. Prefers a change of suit near the middle so runs
/// stay on one row; otherwise splits evenly. The drawn tile goes on the
/// second row, so the first row takes the extra tile.
int handSplit(List<Tile> hand) {
  final n = hand.length;
  final mid = (n + 1) ~/ 2;
  if (n < 6) return n;
  for (final d in [0, 1, -1]) {
    final k = mid + d;
    if (k > 0 && k < n && hand[k - 1].kind ~/ 9 != hand[k].kind ~/ 9) {
      return k;
    }
  }
  return mid;
}
