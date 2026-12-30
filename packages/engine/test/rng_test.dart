import 'package:jantaku_engine/jantaku_engine.dart';
import 'package:test/test.dart';

void main() {
  test('golden sequence (must match on VM, web and any port)', () {
    final r = Rng(42);
    expect([for (var i = 0; i < 5; i++) r.nextUint32()], goldenSeed42);
  });

  test('shuffle is a permutation and seed-deterministic', () {
    final a = List.generate(136, (i) => i)..let(Rng(7).shuffle);
    final b = List.generate(136, (i) => i)..let(Rng(7).shuffle);
    expect(a, b);
    expect(a.toSet().length, 136);
    expect(a, isNot(List.generate(136, (i) => i)));
  });

  test('nextInt stays in range', () {
    final r = Rng(1);
    for (var i = 0; i < 10000; i++) {
      expect(r.nextInt(3), inInclusiveRange(0, 2));
    }
  });
}

/// Cross-checked against a Python reference; any change breaks saved replays.
const goldenSeed42 = [2837322924, 544945897, 479756282, 3500138142, 339756180];

extension<T> on T {
  void let(void Function(T) f) => f(this);
}
