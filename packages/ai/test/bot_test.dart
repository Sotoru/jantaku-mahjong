import 'package:jantaku_ai/isolate.dart';
import 'package:jantaku_ai/jantaku_ai.dart';
import 'package:jantaku_engine/jantaku_engine.dart';
import 'package:test/test.dart';

late List<int> _lastWall;

/// A view of seat 0 after the deal, from a stacked wall.
TableView dealtView(String hand0, String draw) {
  final used = <int>{};
  final h0 = parseTiles(hand0, used);
  final d = parseTiles(draw, used);
  if (h0.length != 13 || d.length != 1) throw ArgumentError('13 + 1 tiles');
  final rest = [
    for (var i = 0; i < 136; i++)
      if (!used.contains(i)) i,
  ];
  final wall = [
    ...h0.map((t) => t.id),
    ...rest.take(39),
    ...d.map((t) => t.id),
    ...rest.skip(39),
  ];
  _lastWall = wall;
  final k = Kyoku(KyokuSetup(seed: 0, wall: wall));
  final v = TableView(0);
  for (final e in k.events) {
    v.apply(e.toJson(viewer: 0));
  }
  return v;
}

List<Command> discards(TableView v, {bool riichi = false}) => [
  for (final t in v.hand) Discard(0, t),
  if (riichi)
    for (final t in v.hand) Discard(0, t, riichi: true),
];

void main() {
  test('every level plays whole games with legal commands only', () {
    // Kyoku.apply throws on an illegal command.
    for (final level in BotLevel.values) {
      final bots = [
        for (var s = 0; s < 4; s++) HeuristicBot(level, seed: s, playouts: 8),
      ];
      final r = playGame(7, bots);
      expect(r.scores.fold(0, (a, b) => a + b), lessThanOrEqualTo(100000));
      expect(r.hands, greaterThanOrEqualTo(4));
    }
  });

  test('efficient discard: the isolated guest wind goes', () {
    // 1 shanten with an isolated North (not the seat or round wind).
    final v = dealtView('23m456p678s1199s4z', '5m');
    for (final level in [BotLevel.intermediate, BotLevel.advanced]) {
      final d = HeuristicBot(level).decide(v, discards(v)) as Discard;
      expect(d.tile.name, '4z', reason: level.name);
    }
  });

  test('tenpai with a good wait declares riichi', () {
    // 2-sided 1m-4m wait after cutting North.
    final v = dealtView('23m456p678s11s789p', '4z');
    final d = HeuristicBot(
      BotLevel.advanced,
    ).decide(v, discards(v, riichi: true)) as Discard;
    expect(d.tile.name, '4z');
    expect(d.riichi, isTrue);
  });

  test('wins are always taken', () {
    final v = dealtView('123m456p789s1199s', '1s');
    for (final level in BotLevel.values) {
      final legal = [...discards(v), Tsumo(0)];
      expect(HeuristicBot(level).decide(v, legal), Tsumo(0));
    }
  });

  test('expert respects its time budget', () {
    final v = dealtView('23m456p678s11s789p', '4z');
    final bot = HeuristicBot(
      BotLevel.expert,
      playouts: 1 << 20,
      budget: const Duration(milliseconds: 100),
    );
    final sw = Stopwatch()..start();
    bot.decide(v, discards(v, riichi: true));
    expect(sw.elapsedMilliseconds, lessThan(1000));
  });

  test('decideInBackground matches a direct decision', () async {
    final v = dealtView('23m456p678s1199s4z', '5m');
    final legal = discards(v);
    final events = [
      for (final e in Kyoku(KyokuSetup(seed: 0, wall: _lastWall)).events)
        e.toJson(viewer: 0),
    ];
    final direct = HeuristicBot(BotLevel.advanced, seed: 3).decide(v, legal);
    final bg = await decideInBackground(BotLevel.advanced, 0, 3, events, [
      for (final c in legal) c.toJson(),
    ]);
    expect(bg, direct);
  });

  group('danger', () {
    test('genbutsu and post-riichi discards are safe', () {
      final v = TableView(0)
        ..scores = const [25000, 25000, 25000, 25000]
        ..tilesLeft = 50;
      v.apply({'t': 'discarded', 'seat': 1, 'tile': Tile(4 * 4).id});
      v.apply({'t': 'discarded', 'seat': 1, 'tile': 0, 'riichi': true});
      v.apply({'t': 'discarded', 'seat': 2, 'tile': 9 * 4});
      final d = Danger(v, kindCounts(unseenTiles(v)));
      expect(d.threat(1), 1);
      expect(d.dealIn(1, 4), 0); // own discard
      expect(d.dealIn(1, 9), 0); // discarded after the riichi
      expect(d.dealIn(1, 13), greaterThan(0));
      // Suji of the 5m they discarded makes 2m and 8m safer than 3m.
      expect(d.dealIn(1, 1), lessThan(d.dealIn(1, 2)));
    });
  });
}
