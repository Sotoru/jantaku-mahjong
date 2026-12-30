import 'package:jantaku_engine/jantaku_engine.dart';
import 'package:test/test.dart';

import 'helpers.dart';

/// Seats 1-3 built from 6-9 and 5z/6z/7z, so seat-0 hands below stay free.
const filler = ['6677m6677p6677s5z', '8899m8899p8899s5z', '6789m6789p6789s6z'];

void main() {
  test('deal: 13 tiles each, dealer draws a 14th', () {
    final k = Kyoku(const KyokuSetup(seed: 1));
    expect([for (final h in k.hands) h.length], [14, 13, 13, 13]);
    expect(k.tilesLeft, 69);
    expect(k.turn, 0);
    expect(k.doraIndicators, hasLength(1));
  });

  test('same seed, same events', () {
    final a = Kyoku(const KyokuSetup(seed: 99));
    final b = Kyoku(const KyokuSetup(seed: 99));
    expect(a.events.map((e) => e.toJson()), b.events.map((e) => e.toJson()));
  });

  test('tsumo win on the first draw is tenhou', () {
    final k = stacked(['123m345p234s1122z', ...filler], '2z');
    expect(k.legal(0), contains(const Tsumo(0)));
    k.apply(const Tsumo(0));
    final win = (k.events.last as HandWon).wins.single;
    expect(win.tsumo && win.tenhou, isTrue);
    expect(k.ended, isTrue);
  });

  test('ron is offered and wins off the discarder', () {
    final k = stacked([
      '1234m1234p1234s3z',
      '123m345p234s1122z',
      ...filler.skip(1),
    ], '1z');
    k.apply(Discard(0, tile(k, 0, '1z')));
    expect(k.legal(1), containsAll([const Ron(1), const Pass(1)]));
    k.apply(const Ron(1));
    final win = (k.events.last as HandWon).wins.single;
    expect((win.seat, win.from), (1, 0));
  });

  test('own discard of a wait makes ron illegal (furiten)', () {
    final k = stacked([
      '1234m1234p1234s3z',
      '123m345p234s1122z',
      ...filler.skip(1),
    ], '9p1z2z');
    k.apply(Discard(0, tile(k, 0, '9p')));
    passAll(k);
    expect(k.legal(1), contains(const Tsumo(1)));
    k.apply(Discard(1, tile(k, 1, '1z'))); // throws the win away
    passAll(k);
    k.apply(Discard(2, tile(k, 2, '2z')));
    expect(k.legal(1), isNot(contains(const Ron(1))));
  });

  test('pon beats chi; kuikae after the call', () {
    final k = stacked([
      '3m1234p1234s1234z',
      '12m45m1234p1234s5z',
      '33m6677p6677s556z',
      '8899m8899p8899s6z',
    ], '7z');
    k.apply(Discard(0, tile(k, 0, '3m')));
    expect(k.legal(1).whereType<Chi>(), isNotEmpty);
    expect(k.legal(2).whereType<Chi>(), isEmpty);
    k.apply(k.legal(1).whereType<Chi>().first);
    k.apply(k.legal(2).whereType<Pon>().first);
    expect(k.melds[2].single.type, MeldType.pon);
    expect(k.melds[1], isEmpty);
    expect(k.turn, 2);
    expect(
      k.legal(2).whereType<Discard>().any((d) => d.tile.kind == 2),
      isFalse,
    );
  });

  test('riichi: offered when tenpai, stick paid once accepted', () {
    final k = stacked(['123m345p234s1122z', ...filler], '3z');
    final riichi = k.legal(0).whereType<Discard>().where((d) => d.riichi);
    expect(riichi.map((d) => d.tile.name).toSet(), {'3z'});
    k.apply(riichi.firstWhere((d) => d.tile.name == '3z'));
    passAll(k);
    expect(k.isRiichi(0), isTrue);
    expect(k.scores[0], 24000);
    expect(k.riichiSticks, 1);
    expect(k.legal(1).whereType<Discard>(), isNotEmpty);
  });

  test('ankan reveals a dora and draws from the dead wall', () {
    final k = stacked(['1111m345p234s123z', ...filler], '7z', dead: '9s');
    expect(k.legal(0), contains(const Kan(0, 0)));
    k.apply(const Kan(0, 0));
    expect(k.doraIndicators, hasLength(2));
    expect(k.melds[0].single.type, MeldType.ankan);
    expect(
      k.events.last,
      isA<Drew>().having((d) => d.rinshan, 'rinshan', isTrue),
    );
    expect(k.events.last, isA<Drew>().having((d) => d.tile.name, 'tile', '9s'));
  });

  test('chankan: ron on a shouminkan', () {
    final k = stacked([
      '55m111z222z333z44z',
      '5m789m234s567s899s',
      '46m123p456p789p11s',
      '111m222m333m77m88m',
    ], '5z6z6z6z7z5m');
    void tsumogiri(int s) {
      k.apply(Discard(s, (k.events.last as Drew).tile));
      passAll(k);
    }

    tsumogiri(0);
    k.apply(Discard(1, tile(k, 1, '5m')));
    expect(k.legal(2), contains(const Ron(2)));
    k.apply(const Pass(2));
    k.apply(k.legal(0).whereType<Pon>().single);
    k.apply(Discard(0, tile(k, 0, '4z')));
    passAll(k);
    tsumogiri(1);
    tsumogiri(2); // clears seat 2's temporary furiten
    tsumogiri(3);
    expect(k.legal(0), contains(const Kan(0, 4)));
    k.apply(const Kan(0, 4));
    k.apply(const Ron(2));
    final win = (k.events.last as HandWon).wins.single;
    expect((win.seat, win.from, win.chankan), (2, 0, true));
  });

  for (final (rule, winners) in [
    (MultiRon.atamahane, [1]),
    (MultiRon.multiple, [1, 2]),
  ]) {
    test('double ron with ${rule.name}', () {
      final k = stacked(
        [
          '123s456s789s44z55z',
          '123m456m789m111z3z',
          '123p456p789p222z3z',
          '222m333m444m55m66m',
        ],
        '3z',
        rules: Rules(multiRon: rule),
      );
      k.apply(Discard(0, tile(k, 0, '3z')));
      for (final s in [1, 2]) {
        if (!k.ended) k.apply(Ron(s));
      }
      expect([
        for (final w in (k.events.last as HandWon).wins) w.seat,
      ], winners);
    });
  }

  test('event JSON hides other hands and the wall', () {
    final k = Kyoku(const KyokuSetup(seed: 5));
    final start = k.events.first.toJson(viewer: 1);
    final hands = start['hands'] as List;
    expect(hands[0], isNull);
    expect(hands[1], hasLength(13));
    expect((start['setup'] as Map).containsKey('seed'), isFalse);
    expect(k.events[1].toJson(viewer: 1).containsKey('tile'), isFalse);
    expect(k.events[1].toJson(viewer: 0).containsKey('tile'), isTrue);
    expect(k.events[1].toJson().containsKey('tile'), isTrue);
  });

  test('commands round-trip through JSON', () {
    final cmds = <Command>[
      Discard(0, const Tile(5), riichi: true),
      const Tsumo(1),
      const Kan(2, 33),
      const Ron(3),
      Pon(0, const [Tile(1), Tile(0)]),
      Chi(1, const [Tile(9), Tile(4)]),
      const Daiminkan(2),
      const Pass(3),
    ];
    for (final c in cmds) {
      expect(Command.fromJson(c.toJson()), c);
    }
  });
}
