import 'package:flutter_test/flutter_test.dart';
import 'package:jantaku_engine/jantaku_engine.dart';
import 'package:jantaku_mahjong/ui/table.dart';

List<Tile> parse(String kinds) => [
  for (final k in kinds.split(' ')) Tile(int.parse(k) * 4 + 1),
];

void main() {
  test('two-row hand splits at a suit change near the middle', () {
    // 1-6m, 1-4p, 1-3s: mid is 7, the change after 6m at 6 is one off.
    expect(handSplit(parse('0 1 2 3 4 5 9 10 11 12 18 19 20')), 6);
    // 1-4m, 1-9p: no change within one of the middle, so split evenly.
    expect(handSplit(parse('0 1 2 3 9 10 11 12 13 14 15 16 17')), 7);
    // 1-7m, 1-6p: the change lands exactly in the middle.
    expect(handSplit(parse('0 1 2 3 4 5 6 9 10 11 12 13 14')), 7);
    // One suit only: even split.
    expect(handSplit(parse('0 0 1 1 2 2 3 3 4 4 5 5 6')), 7);
    // Short hands after calls stay on one row.
    expect(handSplit(parse('0 1 2 3')), 4);
  });
}
