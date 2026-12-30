import 'dart:math';

import 'package:jantaku_engine/jantaku_engine.dart';

/// Tiles the viewer cannot see: opponents' hands and the walls.
List<Tile> unseenTiles(TableView v) {
  final seen = <int>{
    for (final t in v.hand) t.id,
    for (final d in v.discards)
      if (!d.calledAway) d.tile.id,
    for (final ms in v.melds)
      for (final m in ms)
        for (final t in m.tiles) t.id,
    for (final t in v.doraIndicators) t.id,
  };
  return [
    for (var i = 0; i < 136; i++)
      if (!seen.contains(i)) Tile(i),
  ];
}

/// Unseen copies of each kind that would lower the shanten of [c].
int ukeire(List<int> c, List<int> unseen, [int? s]) {
  s ??= shanten(c);
  var n = 0;
  for (var k = 0; k < 34; k++) {
    if (unseen[k] == 0 || c[k] == 4) continue;
    c[k]++;
    if (shanten(c) < s) n += unseen[k];
    c[k]--;
  }
  return n;
}

/// Two-step acceptance of [c] (3n+1 tiles): for each unseen draw that lowers
/// the shanten, the best [ukeire] left after the best discard, weighted by
/// the draw's copies. Ranks shapes by how fast they keep improving, not just
/// by how many tiles improve them once.
int ukeire2(List<int> c, List<int> unseen, [int? s]) {
  s ??= shanten(c);
  var total = 0;
  for (var k = 0; k < 34; k++) {
    if (unseen[k] == 0 || c[k] == 4) continue;
    c[k]++;
    if (shanten(c) < s) {
      unseen[k]--;
      var best = 0;
      for (var d = 0; d < 34; d++) {
        if (c[d] == 0) continue;
        c[d]--;
        final sd = shanten(c);
        if (sd < s) best = max(best, ukeire(c, unseen, sd));
        c[d]++;
      }
      unseen[k]++;
      total += (unseen[k]) * best;
    }
    c[k]--;
  }
  return total;
}

/// Kinds whose copies are dora for this table (indicators may repeat).
List<int> doraKinds(TableView v) => [
  for (final t in v.doraIndicators) doraKind(t.kind),
];

/// Dora, including red fives, among [tiles].
int doraCount(Iterable<Tile> tiles, List<int> dora) {
  var n = 0;
  for (final t in tiles) {
    if (t.isRed) n++;
    for (final d in dora) {
      if (t.kind == d) n++;
    }
  }
  return n;
}

bool isYakuhai(TableView v, int seat, int kind) =>
    kind >= 31 || kind == 27 + v.roundWind || kind == 27 + v.seatWind(seat);

/// Points [seat] gains from a win with [base] points, honba ignored.
int winPoints(TableView v, int seat, int base, {required bool tsumo}) =>
    payments(
      winner: seat,
      from: tsumo ? null : (seat + 1) % 4,
      dealer: v.dealer,
      basePoints: base,
      honba: 0,
    ).fold(0, (a, b) => a + b);

/// Score of [seat] winning on [winTile] with concealed [hand13] (3n+1 tiles).
Score scoreAs(
  TableView v,
  int seat,
  List<Tile> hand13,
  Tile winTile, {
  required bool riichi,
  required bool tsumo,
}) {
  final hand = [...hand13, winTile]..sort((a, b) => a.id - b.id);
  return scoreWin(
    WinInfo(
      seat: seat,
      tile: winTile,
      from: tsumo ? null : (seat + 1) % 4,
      hand: hand,
      melds: v.melds[seat],
      riichi: riichi,
      doubleRiichi: false,
      ippatsu: false,
      haitei: false,
      houtei: false,
      rinshan: false,
      chankan: false,
      tenhou: false,
      chiihou: false,
    ),
    ScoreContext(
      seatWind: v.seatWind(seat),
      roundWind: v.roundWind,
      doraIndicators: v.doraIndicators,
    ),
  );
}

/// Waits of a tenpai [hand13] with live copies, their ron value with or
/// without riichi, and whether any wait lacks a yaku.
class Tenpai {
  Tenpai(this.live, this.value, this.anyYaku);

  /// Unseen copies of the winning tiles.
  final int live;

  /// Mean ron points over the live waits; 0 with no yaku.
  final double value;
  final bool anyYaku;

  static Tenpai of(
    TableView v,
    List<Tile> hand13,
    List<Tile> unseen, {
    required bool riichi,
  }) {
    final c = kindCounts(hand13);
    final byKind = <int, List<Tile>>{};
    for (final t in unseen) {
      byKind.putIfAbsent(t.kind, () => []).add(t);
    }
    var live = 0;
    var total = 0.0;
    var anyYaku = false;
    for (final k in waitKinds(c)) {
      final copies = byKind[k] ?? const [];
      if (copies.isEmpty) continue;
      final s = scoreAs(
        v,
        v.seat,
        hand13,
        copies.first,
        riichi: riichi,
        tsumo: false,
      );
      live += copies.length;
      if (!s.hasYaku) continue;
      anyYaku = true;
      total += copies.length * winPoints(v, v.seat, s.basePoints, tsumo: false);
    }
    return Tenpai(live, live == 0 ? 0 : total / live, anyYaku);
  }
}

/// Chance to see one of [outs] tiles among [draws] tiles from [pool].
double hitChance(int outs, int pool, double draws) => pool <= 0 || outs <= 0
    ? 0
    : 1 - pow(1 - min(1.0, outs / pool), draws).toDouble();

/// Whether an open hand made of [tiles] (+ [extra] about to be melded) and
/// the seat's melds can still have a yaku: tanyao, yakuhai, honitsu/chinitsu
/// or toitoi.
bool openYakuPath(
  TableView v,
  List<Tile> tiles, {
  List<Tile> extra = const [],
}) {
  final melds = v.melds[v.seat];
  final all = [...tiles, ...extra, for (final m in melds) ...m.tiles];
  final kinds = all.map((t) => t.kind).toList();
  if (kinds.every((k) => !isTerminalOrHonor(k))) return true;
  final c = kindCounts(all);
  for (var k = 27; k < 34; k++) {
    if (isYakuhai(v, v.seat, k) && c[k] >= 2) return true;
  }
  final suits = {
    for (final k in kinds)
      if (k < 27) k ~/ 9,
  };
  if (suits.length <= 1) return true;
  final pairsOrBetter = c.where((n) => n >= 2).length;
  final noRuns = melds.every((m) => m.type != MeldType.chi);
  return noRuns && pairsOrBetter >= 4;
}
