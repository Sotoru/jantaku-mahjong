import 'package:jantaku_engine/jantaku_engine.dart';
import 'package:test/test.dart';

/// Plays a hand where every seat picks a random legal command, checking that
/// tiles are conserved after every step.
Kyoku randomHand(int seed, {Rules rules = const Rules()}) {
  final k = Kyoku(KyokuSetup(seed: seed, rules: rules));
  final pick = Rng(seed ^ 0x5EED);
  var steps = 0;
  while (!k.ended) {
    final seats = k.pendingSeats;
    expect(seats, isNotEmpty, reason: 'stuck, seed $seed');
    final seat = seats[pick.nextInt(seats.length)];
    final opts = k.legal(seat);
    // Take wins and calls often so every path gets exercised; otherwise discard.
    final r = pick.nextInt(10);
    final win = opts.where((c) => c is Ron || c is Tsumo);
    final call = opts.where(
      (c) => c is Pon || c is Chi || c is Kan || c is Daiminkan,
    );
    final riichi = opts.whereType<Discard>().where((d) => d.riichi);
    final Command cmd;
    if (win.isNotEmpty && r < 7) {
      cmd = win.first;
    } else if (call.isNotEmpty && r < 4) {
      cmd = call.elementAt(pick.nextInt(call.length));
    } else if (riichi.isNotEmpty && r < 8) {
      cmd = riichi.elementAt(pick.nextInt(riichi.length));
    } else {
      final plain = opts
          .where((c) => c is Pass || (c is Discard && !c.riichi))
          .toList();
      cmd = plain.isEmpty ? opts.first : plain[pick.nextInt(plain.length)];
    }
    k.apply(cmd);
    _checkTiles(k, seed);
    expect(++steps, lessThan(1000), reason: 'no end, seed $seed');
  }
  return k;
}

void _checkTiles(Kyoku k, int seed) {
  final seen = <int>[
    for (final h in k.hands) ...h.map((t) => t.id),
    for (final m in k.melds)
      for (final x in m) ...x.tiles.map((t) => t.id),
    for (final r in k.rivers)
      for (final x in r)
        if (!x.calledAway) x.tile.id,
  ];
  expect(
    seen.toSet().length,
    seen.length,
    reason: 'duplicate tile, seed $seed',
  );
  for (var s = 0; s < 4; s++) {
    final n = k.hands[s].length + 3 * k.melds[s].length;
    expect(n, anyOf(13, 14), reason: 'seat $s holds $n, seed $seed');
  }
}

void main() {
  test('2000 random hands end cleanly and conserve tiles', () {
    final outcomes = <String, int>{};
    for (var seed = 0; seed < 2000; seed++) {
      final k = randomHand(
        seed,
        rules: Rules(
          multiRon: seed.isEven ? MultiRon.atamahane : MultiRon.multiple,
        ),
      );
      final end = k.events.last;
      outcomes.update(end.type, (n) => n + 1, ifAbsent: () => 1);
      void count(String key) =>
          outcomes.update(key, (n) => n + 1, ifAbsent: () => 1);
      for (final e in k.events) {
        switch (e) {
          case Called(:final meld):
            count(meld.type.name);
          case RiichiAccepted():
            count('riichi');
          case HandWon(:final wins):
            if (wins.length > 1) count('multiRon');
            if (wins.any((w) => w.rinshan)) count('rinshan');
          default:
        }
      }
      expect(end, anyOf(isA<HandWon>(), isA<ExhaustiveDraw>()));
      final r = k.result!;
      expect(
        r.scores.fold(0, (a, b) => a + b) + 1000 * r.riichiSticks,
        100000 + 1000 * k.setup.riichiSticks,
        reason: 'points not conserved, seed $seed',
      );
      // Replay from setup + commands gives the same events.
      final replay = Kyoku(k.setup);
      for (final c in k.commands) {
        replay.apply(Command.fromJson(c.toJson()));
      }
      expect(
        [for (final e in replay.events) e.toJson()],
        [for (final e in k.events) e.toJson()],
      );
    }
    print(outcomes);
    expect(
      outcomes.keys,
      containsAll([
        'handWon',
        'exhaustiveDraw',
        'chi',
        'pon',
        'ankan',
        'daiminkan',
        'shouminkan',
        'riichi',
      ]),
    );
  });
}
