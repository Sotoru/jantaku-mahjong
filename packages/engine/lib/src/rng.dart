/// xoshiro128** with explicit 32-bit masking, so the VM, the web and a future
/// Rust port produce the same sequence for the same seed. Do not change the
/// algorithm: saved replays depend on it.
class Rng {
  Rng(int seed) {
    var x = seed & _m;
    for (var i = 0; i < 4; i++) {
      x = (x + 0x9E3779B9) & _m;
      var z = x;
      z = _imul(z ^ (z >>> 16), 0x85EBCA6B);
      z = _imul(z ^ (z >>> 13), 0xC2B2AE35);
      _s[i] = z ^ (z >>> 16);
    }
  }

  static const _m = 0xFFFFFFFF;
  final _s = List<int>.filled(4, 0);

  /// 32-bit multiply that stays exact where ints are doubles (web).
  static int _imul(int a, int b) =>
      ((((a >>> 16) * b & 0xFFFF) << 16) + (a & 0xFFFF) * b) & _m;

  static int _rotl(int x, int k) => ((x << k) | (x >>> (32 - k))) & _m;

  int nextUint32() {
    final s = _s;
    final r = _imul(_rotl(_imul(s[1], 5), 7), 9);
    final t = (s[1] << 9) & _m;
    s[2] ^= s[0];
    s[3] ^= s[1];
    s[1] ^= s[2];
    s[0] ^= s[3];
    s[2] ^= t;
    s[3] = _rotl(s[3], 11);
    return r;
  }

  /// Unbiased integer in `[0, n)`.
  int nextInt(int n) {
    final limit = (0x100000000 ~/ n) * n;
    int r;
    do {
      r = nextUint32();
    } while (r >= limit);
    return r % n;
  }

  void shuffle<T>(List<T> list) {
    for (var i = list.length - 1; i > 0; i--) {
      final j = nextInt(i + 1);
      final tmp = list[i];
      list[i] = list[j];
      list[j] = tmp;
    }
  }
}
