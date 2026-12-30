import 'package:jantaku_engine/jantaku_engine.dart';
import 'package:test/test.dart';

int sh(String s) => shanten(kindCounts(parseTiles(s)));

void main() {
  test('known shanten values (checked against mahjong 2.3.0)', () {
    expect(sh('123m456p789s11223z'), 0);
    expect(sh('123m456p789s12345z'), 2);
    expect(sh('1111234m'), 0);
    expect(sh('1111222233334m'), 0);
    expect(sh('1111222233334z'), 3);
    expect(sh('11112222333344m'), -1);
    expect(sh('19m19p19s1234567z'), 0); // kokushi 13-sided
    expect(sh('1122334455667m'), 0); // chiitoitsu or regular
    expect(sh('1m'), 0);
  });

  test('agreement with isAgari and waitKinds', () {
    final r = Rng(9);
    for (var i = 0; i < 2000; i++) {
      final ids = List.generate(136, (i) => i);
      r.shuffle(ids);
      final c = kindCounts(ids.take(13).map(Tile.new));
      expect(shanten(c) == 0, waitKinds(c).isNotEmpty);
    }
  });
}
