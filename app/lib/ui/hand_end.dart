import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jantaku_ai/jantaku_ai.dart';
import 'package:jantaku_engine/jantaku_engine.dart';
import 'package:material_ui/material_ui.dart';

import '../game/controller.dart';
import '../l10n/app_localizations.dart';
import '../settings.dart';
import 'labels.dart';
import 'tile.dart';
import 'tutor.dart';
import 'theme.dart';

/// Hand result over the table: every yaku, dora, fu item and payment, then
/// the final ranking when the game is over.
class HandEndPanel extends ConsumerStatefulWidget {
  const HandEndPanel({super.key, required this.snap});

  final GameSnapshot snap;

  @override
  ConsumerState<HandEndPanel> createState() => _HandEndPanelState();
}

class _HandEndPanelState extends ConsumerState<HandEndPanel> {
  /// Pressed "next": waiting for the other players.
  bool _waiting = false;

  GameSnapshot get snap => widget.snap;

  @override
  void didUpdateWidget(HandEndPanel old) {
    super.didUpdateWidget(old);
    if (old.snap.view != widget.snap.view) _waiting = false;
  }

  String _name(AppLocalizations l, int s) {
    final p = snap.players;
    return p.length == 4 && p[s].name.isNotEmpty ? p[s].name : seatName(l, s);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final kanji = ref.watch(settingsProvider.select((s) => s.kanji));
    final game = ref.read(gameProvider.notifier);
    final over = snap.phase == Phase.gameOver;
    return ColoredBox(
      color: Palette.scrim,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: Widths.wide),
          child: Card(
            color: Palette.feltDeep,
            margin: const EdgeInsets.all(Space.lg),
            child: Padding(
              padding: const EdgeInsets.all(Space.lg),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: Space.md,
                  children: [
                    if (over)
                      ..._ranking(context, l)
                    else
                      ..._result(context, l, kanji),
                    Align(
                      alignment: Alignment.centerRight,
                      child: FilledButton(
                        autofocus: true,
                        onPressed: over
                            ? () {
                                game.quit();
                                Navigator.of(context).pop();
                              }
                            : _waiting
                            ? null
                            : () {
                                setState(() => _waiting = true);
                                game.next();
                              },
                        child: Text(
                          over
                              ? l.backToMenu
                              : _waiting
                              ? l.waitingOthers
                              : l.next,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _result(BuildContext context, AppLocalizations l, bool kanji) {
    final theme = Theme.of(context).textTheme;
    final end = snap.end;
    final out = <Widget>[];
    switch (end) {
      case HandWon(:final wins, :final scores, :final uraIndicators):
        for (final (i, w) in wins.indexed) {
          final s = scores[i];
          out.addAll([
            Text(
              '${l.handWon(_name(l, w.seat))} '
              '${w.from == null ? l.byTsumo : l.byRon(_name(l, w.from!))}',
              style: theme.titleLarge,
            ),
            _tiles([...w.hand]..remove(w.tile), w.tile, w.melds),
            for (final y in s.yaku)
              _line(yakuName(y, kanji: kanji), '${y.han} han'),
            const Divider(),
            _line(
              s.yakumanLevel > 0
                  ? limitName(s.limit, kanji: kanji)
                  : l.hanFu(s.han, s.fu),
              limitName(s.limit, kanji: kanji),
              bold: true,
            ),
            if (s.yakumanLevel == 0 && s.fuItems.isNotEmpty)
              ExpansionTile(
                title: Text(l.fuBreakdown),
                tilePadding: EdgeInsets.zero,
                children: [
                  for (final f in s.fuItems) _line(f.reason, '${f.fu} fu'),
                  _line(l.basePoints(s.basePoints), ''),
                ],
              ),
          ]);
        }
        if (uraIndicators.isNotEmpty) {
          out.add(
            Row(
              spacing: Space.sm,
              children: [
                Text(l.ura),
                for (final t in uraIndicators) TileView(t, width: 22),
              ],
            ),
          );
        }
      case ExhaustiveDraw(:final tenpaiHands, :final nagashi):
        out.add(Text(l.draw, style: theme.titleLarge));
        for (var s = 0; s < 4; s++) {
          final hand = tenpaiHands[s];
          out.add(
            Row(
              spacing: Space.sm,
              children: [
                SizedBox(width: 72, child: Text(_name(l, s))),
                Text(
                  nagashi.contains(s)
                      ? l.nagashi
                      : hand != null
                      ? l.tenpai
                      : l.noten,
                ),
                if (hand != null) Flexible(child: _tiles(hand, null, const [])),
              ],
            ),
          );
        }
      default:
    }
    out.add(_deltas(l));
    final vs = snap.verdicts;
    if (vs.isNotEmpty) {
      int n(Grade g) => vs.where((v) => v.grade == g).length;
      out.add(
        Text(
          l.tutorSummary(
            n(Grade.best),
            n(Grade.good),
            n(Grade.inaccuracy),
            n(Grade.mistake),
          ),
        ),
      );
      for (final v in vs.where((v) => v.grade == Grade.mistake)) {
        out.add(
          Text(
            '• ${moveName(l, v.played)}: ${verdictText(l, v)}',
            style: TextStyle(color: Palette.bad),
          ),
        );
      }
    }
    return out;
  }

  Widget _deltas(AppLocalizations l) {
    final v = snap.view!;
    final d = v.deltas ?? const [0, 0, 0, 0];
    return Wrap(
      spacing: Space.lg,
      children: [
        for (var s = 0; s < 4; s++)
          Text(
            '${_name(l, s)}: ${v.scores[s]} '
            '(${d[s] >= 0 ? '+' : ''}${d[s]})',
            style: TextStyle(
              color: d[s] > 0
                  ? Palette.good
                  : d[s] < 0
                  ? Palette.bad
                  : null,
            ),
          ),
      ],
    );
  }

  List<Widget> _ranking(BuildContext context, AppLocalizations l) {
    final scores = snap.finalScores!;
    final order = [0, 1, 2, 3]
      ..sort((a, b) {
        final d = scores[b] - scores[a];
        return d != 0 ? d : a - b;
      });
    return [
      Text(l.gameOver, style: Theme.of(context).textTheme.headlineSmall),
      Text(l.finalRanking),
      for (final (i, s) in order.indexed)
        _line('${i + 1}. ${_name(l, s)}', '${scores[s]}', bold: s == snap.seat),
    ];
  }

  Widget _tiles(List<Tile> hand, Tile? win, List<Meld> melds) => Wrap(
    crossAxisAlignment: WrapCrossAlignment.end,
    children: [
      for (final t in hand..sort((a, b) => a.id - b.id)) TileView(t, width: 26),
      if (win != null) ...[
        const SizedBox(width: Space.sm),
        TileView(win, width: 26, highlight: true),
      ],
      for (final m in melds) ...[
        const SizedBox(width: Space.sm),
        for (final t in m.tiles)
          TileView(t, width: 22, sideways: t == m.called),
      ],
    ],
  );

  Widget _line(String a, String b, {bool bold = false}) {
    final style = bold ? const TextStyle(fontWeight: FontWeight.bold) : null;
    return Row(
      children: [
        Expanded(child: Text(a, style: style)),
        Text(b, style: style),
      ],
    );
  }
}
