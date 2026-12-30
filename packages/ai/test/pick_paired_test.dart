import 'package:jantaku_ai/src/rollout.dart';
import 'package:test/test.dart';

void main() {
  test('keeps the incumbent unless another is clearly better', () {
    final noisy = [
      for (var i = 0; i < 20; i++) [0.0, i.isEven ? 1.0 : -0.8],
    ];
    expect(pickPaired(noisy, 0), 0);
    final clear = [
      for (var i = 0; i < 20; i++) [0.0, 1.0 + (i.isEven ? 0.1 : -0.1)],
    ];
    expect(pickPaired(clear, 0), 1);
  });
}
