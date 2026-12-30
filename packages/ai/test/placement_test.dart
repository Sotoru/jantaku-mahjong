import 'package:jantaku_ai/src/placement.dart';
import 'package:test/test.dart';

void main() {
  test('expected rank', () {
    expect(
      expectedRank([25000, 25000, 25000, 25000], 0, 8),
      closeTo(2.5, 0.01),
    );
    expect(expectedRank([40000, 20000, 20000, 20000], 0, 0), closeTo(1, 0.01));
    expect(expectedRank([10000, 30000, 30000, 30000], 0, 0), closeTo(4, 0.01));
    final early = expectedRank([30000, 23000, 23000, 24000], 0, 7);
    final late = expectedRank([30000, 23000, 23000, 24000], 0, 0);
    expect(late, lessThan(early));
  });
}
