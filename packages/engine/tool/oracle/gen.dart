// Generates random winning hands and our score for each, as JSONL, for
// comparison with the Python `mahjong` library (tool/oracle/check.py).
//
//   dart run tool/oracle/gen.dart <count> <seed> > hands.jsonl
import 'dart:convert';
import 'dart:io';

import 'package:jantaku_engine/jantaku_engine.dart';

void main(List<String> args) {
  final count = int.parse(args[0]);
  final rng = Rng(int.parse(args[1]));
  var made = 0;
  while (made < count) {
    final h = _randomWin(rng);
    if (h == null) continue;
    final (win, ctx, dealer) = h;
    final honba = rng.nextInt(4);
    final score = scoreWin(win, ctx);
    final pay = score.hasYaku
        ? payments(
            winner: win.seat,
            from: win.from,
            dealer: dealer,
            basePoints: score.basePoints,
            honba: honba,
          )
        : null;
    stdout.writeln(
      jsonEncode({
        'win': win.toJson(),
        'seatWind': ctx.seatWind,
        'roundWind': ctx.roundWind,
        'dora': [for (final t in ctx.doraIndicators) t.id],
        'ura': [for (final t in ctx.uraIndicators) t.id],
        'dealer': dealer == win.seat,
        'honba': honba,
        'ours': {
          'han': score.hasYaku ? score.han : 0,
          'fu': score.hasYaku && score.yakumanLevel == 0 ? score.fu : 0,
          'yakuman': score.yakumanLevel,
          'yaku': [
            for (final y in score.yaku)
              if (y.yaku != null) y.yaku!.name,
          ],
          'total': pay?.fold<int>(0, (a, b) => a + b) ?? 0,
        },
      }),
    );
    made++;
  }
}

/// Biased toward interesting shapes: pick a "theme" that restricts kinds.
(WinInfo, ScoreContext, int)? _randomWin(Rng r) {
  final pool = List.generate(136, (i) => i);
  r.shuffle(pool);
  final used = <int>{};
  Tile take(int kind) {
    for (final id in pool) {
      if (id ~/ 4 == kind && used.add(id)) return Tile(id);
    }
    throw StateError('none');
  }

  int count(int kind) => used.where((id) => id ~/ 4 == kind).length;

  final theme = r.nextInt(10);
  List<int> kinds() => switch (theme) {
    0 => [for (var k = 0; k < 9; k++) k], // one suit
    1 => [
      for (var k = 9; k < 18; k++) k,
      27,
      28,
      29,
      30,
      31,
      32,
      33,
    ], // one suit + honors
    2 => [
      0,
      8,
      9,
      17,
      18,
      26,
      27,
      28,
      29,
      30,
      31,
      32,
      33,
    ], // terminals and honors
    3 => [
      for (var k = 0; k < 27; k++)
        if (k % 9 != 0 && k % 9 != 8) k,
    ], // simples
    4 => [19, 20, 21, 23, 25, 32], // greens
    5 => [
      0,
      1,
      2,
      6,
      7,
      8,
      9,
      10,
      11,
      15,
      16,
      17,
      18,
      19,
      20,
      24,
      25,
      26,
    ], // terminal runs (junchan)
    6 => [
      0,
      1,
      2,
      6,
      7,
      8,
      9,
      10,
      11,
      15,
      16,
      17,
      27,
      28,
      29,
      30,
      31,
      32,
      33,
    ], // chanta
    _ => [for (var k = 0; k < 34; k++) k],
  };
  final allowed = kinds();

  final hand = <Tile>[];
  final melds = <Meld>[];
  final special = r.nextInt(20);
  if (special == 0 && allowed.length >= 7) {
    // chiitoitsu
    final picks = <int>{};
    while (picks.length < 7) {
      picks.add(allowed[r.nextInt(allowed.length)]);
    }
    for (final k in picks) {
      if (count(k) > 2) return null;
      hand
        ..add(take(k))
        ..add(take(k));
    }
  } else if (special == 2) {
    // chuuren: 1112345678999 + one more of the suit
    final base = 9 * r.nextInt(3);
    for (final n in [0, 0, 0, 1, 2, 3, 4, 5, 6, 7, 8, 8, 8, r.nextInt(9)]) {
      hand.add(take(base + n));
    }
  } else if (special == 1) {
    // kokushi
    const orphans = [0, 8, 9, 17, 18, 26, 27, 28, 29, 30, 31, 32, 33];
    for (final k in orphans) {
      hand.add(take(k));
    }
    hand.add(take(orphans[r.nextInt(13)]));
  } else {
    final openChance = r.nextInt(3);
    for (var i = 0; i < 4; i++) {
      final kind = allowed[r.nextInt(allowed.length)];
      final run =
          kind < 27 &&
          kind % 9 <= 6 &&
          r.nextInt(3) > 0 &&
          allowed.contains(kind + 1) &&
          allowed.contains(kind + 2);
      final kan = !run && r.nextInt(5) == 0;
      final need = run
          ? [kind, kind + 1, kind + 2]
          : List.filled(kan ? 4 : 3, kind);
      for (final k in {...need}) {
        if (count(k) + need.where((x) => x == k).length > 4) return null;
      }
      final tiles = [for (final k in need) take(k)];
      final open = openChance == 0 && r.nextInt(2) == 0;
      if (kan && (open || r.nextInt(2) == 0)) {
        melds.add(
          Meld(
            open ? MeldType.daiminkan : MeldType.ankan,
            tiles,
            called: open ? tiles.first : null,
            from: open ? 1 : null,
          ),
        );
      } else if (open) {
        melds.add(
          Meld(
            run ? MeldType.chi : MeldType.pon,
            tiles,
            called: tiles.first,
            from: 3,
          ),
        );
      } else {
        hand.addAll(tiles);
      }
    }
    final pair = allowed[r.nextInt(allowed.length)];
    if (count(pair) > 2) return null;
    hand
      ..add(take(pair))
      ..add(take(pair));
  }
  if (!isAgari(kindCounts(hand))) return null;
  hand.sort((a, b) => a.id - b.id);
  final winTile = hand[r.nextInt(hand.length)];
  final closed = melds.every((m) => !m.isOpen);
  final tsumo = r.nextInt(2) == 0;
  // Rinshan needs a kan; chankan needs a run/pair wait in practice but the
  // calculators only add the yaku, so any ron works.
  final riichi = closed && r.nextInt(3) == 0;
  final double = riichi && r.nextInt(5) == 0;
  final rinshan = tsumo && melds.any((m) => m.isKan) && r.nextInt(3) == 0;
  final chankan = !tsumo && r.nextInt(25) == 0;
  final dealerSeat = r.nextInt(4);
  final seat = r.nextInt(4);
  // Indicators are any tiles not in the hand (copies may repeat across hands).
  final free = [
    for (final id in pool)
      if (!used.contains(id)) id,
  ];
  final kans = melds.where((m) => m.isKan).length;
  // Point most indicators at tiles in the hand so dora counting gets tested.
  Tile indicator(int i) {
    if (r.nextInt(2) == 0) return Tile(free[i]);
    final k = hand[r.nextInt(hand.length)].kind;
    final ind = k < 27
        ? k ~/ 9 * 9 + (k % 9 + 8) % 9
        : (k < 31 ? 27 + (k - 27 + 3) % 4 : 31 + (k - 31 + 2) % 3);
    return Tile(free.firstWhere((id) => id ~/ 4 == ind, orElse: () => free[i]));
  }

  final dora = [for (var i = 0; i <= kans; i++) indicator(i)];
  final ura = riichi
      ? [for (var i = 0; i <= kans; i++) indicator(i + 5)]
      : <Tile>[];
  final win = WinInfo(
    seat: seat,
    tile: winTile,
    from: tsumo ? null : (seat + 1 + r.nextInt(3)) % 4,
    hand: hand,
    melds: melds,
    riichi: riichi && !double,
    doubleRiichi: double,
    ippatsu: riichi && !rinshan && r.nextInt(4) == 0,
    haitei: tsumo && !rinshan && r.nextInt(20) == 0,
    houtei: !tsumo && !chankan && r.nextInt(20) == 0,
    rinshan: rinshan,
    chankan: chankan,
    tenhou: false,
    chiihou: false,
  );
  final ctx = ScoreContext(
    seatWind: (seat - dealerSeat) % 4,
    roundWind: r.nextInt(2),
    doraIndicators: dora,
    uraIndicators: ura,
  );
  return (win, ctx, dealerSeat);
}
