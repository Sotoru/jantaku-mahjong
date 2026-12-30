import 'package:jantaku_engine/jantaku_engine.dart';
import 'package:test/test.dart';

List<int> c(String s) => kindCounts(parseTiles(s));
List<String> waits(String s) => [for (final k in waitKinds(c(s))) kindName(k)];

void main() {
  test('parseTiles: red fives and copies', () {
    final t = parseTiles('0555m');
    expect(t.where((x) => x.isRed).length, 1);
    expect(t.map((x) => x.id).toSet().length, 4);
    expect(() => parseTiles('55555m'), throwsFormatException);
    expect(() => parseTiles('0z'), throwsFormatException);
  });

  test('complete shapes', () {
    expect(isAgari(c('123m456p789s11122z')), isTrue);
    expect(isAgari(c('123z456m789p11s22z')), isFalse); // honors cannot run
    expect(isAgari(c('1122334455667m7m')), isTrue); // chiitoitsu
    expect(isAgari(c('19m19p19s12345677z')), isTrue); // kokushi
    expect(isAgari(c('123m456p789s1122z3z')), isFalse);
  });

  test(
    'chiitoitsu needs seven distinct pairs',
    () => expect(isChiitoitsu(c('11112233445566m')), isFalse),
  );

  test('waits', () {
    expect(waits('1112345678999m'), [
      for (var i = 1; i <= 9; i++) '${i}m',
    ]); // chuuren
    expect(waits('19m19p19s1234567z'), [
      '1m',
      '9m',
      '1p',
      '9p',
      '1s',
      '9s',
      '1z',
      '2z',
      '3z',
      '4z',
      '5z',
      '6z',
      '7z',
    ]);
    expect(waits('23m456p789s11122z'), ['1m', '4m']);
    // Holding all four 1m: the fifth does not exist, so 1m is never a wait.
    expect(waits('1111234m567p789s'), ['4m']);
  });
}
