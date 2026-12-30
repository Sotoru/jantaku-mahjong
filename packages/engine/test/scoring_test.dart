import 'package:jantaku_engine/jantaku_engine.dart';
import 'package:test/test.dart';

import 'helpers.dart';

WinInfo win(
  String hand,
  String winTile, {
  bool tsumo = false,
  bool riichi = false,
  List<Meld> melds = const [],
}) {
  final used = <int>{};
  final tiles = parseTiles(hand, used);
  final w = tiles.firstWhere((t) => t.name == winTile);
  return WinInfo(
    seat: 0,
    tile: w,
    from: tsumo ? null : 1,
    hand: tiles,
    melds: melds,
    riichi: riichi,
    doubleRiichi: false,
    ippatsu: false,
    haitei: false,
    houtei: false,
    rinshan: false,
    chankan: false,
    tenhou: false,
    chiihou: false,
  );
}

const east = ScoreContext(
  seatWind: 1,
  roundWind: 0,
  doraIndicators: [Tile(135)],
); // indicator 7z: dora 5z

Score score(WinInfo w) => scoreWin(w, east);

void main() {
  test('pinfu tsumo is 20 fu', () {
    final s = score(win('234m789m12345666p', '6p', tsumo: true, riichi: true));
    expect((s.han, s.fu), (3, 20));
  });

  test('closed ron tanyao 40 fu = 1300 (non-dealer)', () {
    final s = score(win('22444m333567p444s', '4s'));
    expect((s.han, s.fu), (1, 40));
    expect(
      payments(
        winner: 0,
        from: 1,
        dealer: 3,
        basePoints: s.basePoints,
        honba: 0,
      )[1],
      1300,
    );
  });

  test('no yaku: open hand without yaku is not a win', () {
    final s = score(
      win(
        '234m567p11s',
        '1s',
        melds: [
          Meld(
            MeldType.chi,
            parseTiles('789s'),
            called: parseTiles('9s').first,
            from: 3,
          ),
          Meld(
            MeldType.pon,
            parseTiles('999m'),
            called: parseTiles('9m').first,
            from: 2,
          ),
        ],
      ),
    );
    expect(s.hasYaku, isFalse);
  });

  test('chiitoitsu is 25 fu', () {
    final s = score(win('1133m4466p2288s77z', '7z'));
    expect((s.han, s.fu), (2, 25));
  });

  test('yakuman: kokushi 13-wait is double', () {
    final s = score(win('19m19p19s12345677z', '7z'));
    expect(s.yakumanLevel, 2);
  });

  test('mangan and above', () {
    expect(basePoints(4, 40), (2000, 'mangan'));
    expect(basePoints(3, 70), (2000, 'mangan'));
    expect(basePoints(4, 30), (1920, ''));
    expect(basePoints(7, 30), (3000, 'haneman'));
    expect(basePoints(13, 30), (8000, 'kazoe yakuman'));
  });

  test('dealer tsumo pays 2x from everyone, honba 100 each', () {
    expect(
      payments(winner: 0, from: null, dealer: 0, basePoints: 2000, honba: 2),
      [0, 4200, 4200, 4200],
    );
    expect(
      payments(winner: 1, from: null, dealer: 0, basePoints: 2000, honba: 0),
      [4000, 0, 2000, 2000],
    );
  });

  group('settlement in a hand', () {
    test('ron takes points, honba and sticks', () {
      final k = Kyoku(
        KyokuSetup(
          seed: 0,
          honba: 1,
          riichiSticks: 2,
          wall: stackedWall([
            '1234m1234p1234s3z',
            '123m345p234s1122z',
            '6677m6677p6677s5z',
            '8899m8899p8899s5z',
          ], '1z'),
        ),
      );
      k.apply(Discard(0, tile(k, 0, '1z')));
      k.apply(const Ron(1));
      final won = k.events.last as HandWon;
      // Seat 1 (south): east triplet is not their yakuhai... round wind east is.
      expect(won.scores.single.hasYaku, isTrue);
      expect(won.deltas.fold(0, (a, b) => a + b), 2000);
      expect(won.deltas[1], -won.deltas[0] + 2000);
      expect(k.result!.riichiSticks, 0);
    });

    test('exhaustive draw: noten pays tenpai 3000 split', () {
      final k = Kyoku(const KyokuSetup(seed: 3));
      while (!k.ended) {
        final s = k.pendingSeats.first;
        final opts = k.legal(s);
        k.apply(
          opts.firstWhere(
            (c) => c is Pass,
            orElse: () => opts.whereType<Discard>().firstWhere(
              (d) => !d.riichi,
              orElse: () => opts.first as Discard,
            ),
          ),
        );
      }
      final end = k.events.last;
      if (end is ExhaustiveDraw && end.nagashi.isEmpty) {
        final n = end.tenpaiHands.length;
        for (var s = 0; s < 4; s++) {
          final expected = n == 0 || n == 4
              ? 0
              : (end.tenpaiHands.containsKey(s) ? 3000 ~/ n : -3000 ~/ (4 - n));
          expect(end.deltas[s], expected);
        }
      }
    });
  });
}
