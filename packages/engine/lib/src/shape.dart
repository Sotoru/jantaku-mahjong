import 'tile.dart';

List<int> kindCounts(Iterable<Tile> tiles) {
  final c = List<int>.filled(34, 0);
  for (final t in tiles) {
    c[t.kind]++;
  }
  return c;
}

const _orphans = [0, 8, 9, 17, 18, 26, 27, 28, 29, 30, 31, 32, 33];

/// Whether the concealed counts (3n+2 tiles) form a complete hand shape.
bool isAgari(List<int> c) {
  if (isChiitoitsu(c) || isKokushi(c)) return true;
  final w = List.of(c);
  for (var p = 0; p < 34; p++) {
    if (w[p] < 2) continue;
    w[p] -= 2;
    final ok = _sets(w, 0);
    w[p] += 2;
    if (ok) return true;
  }
  return false;
}

bool _sets(List<int> c, int i) {
  while (i < 34 && c[i] == 0) {
    i++;
  }
  if (i == 34) return true;
  if (c[i] >= 3) {
    c[i] -= 3;
    final ok = _sets(c, i);
    c[i] += 3;
    if (ok) return true;
  }
  if (i < 27 && i % 9 <= 6 && c[i + 1] > 0 && c[i + 2] > 0) {
    c[i]--;
    c[i + 1]--;
    c[i + 2]--;
    final ok = _sets(c, i);
    c[i]++;
    c[i + 1]++;
    c[i + 2]++;
    if (ok) return true;
  }
  return false;
}

bool isChiitoitsu(List<int> c) =>
    c.where((n) => n == 2).length == 7 && c.every((n) => n == 0 || n == 2);

bool isKokushi(List<int> c) {
  var pair = false;
  var total = 0;
  for (final k in _orphans) {
    if (c[k] == 0 || c[k] > 2) return false;
    if (c[k] == 2) pair = true;
    total += c[k];
  }
  return pair && total == 14 && c.fold(0, (a, b) => a + b) == 14;
}

/// Kinds that complete the concealed counts (3n+1 tiles). A kind the hand
/// already holds all four of is not a wait.
List<int> waitKinds(List<int> c) {
  final out = <int>[];
  for (var k = 0; k < 34; k++) {
    if (c[k] == 4) continue;
    c[k]++;
    if (isAgari(c)) out.add(k);
    c[k]--;
  }
  return out;
}
