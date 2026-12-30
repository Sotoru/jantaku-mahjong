/// Shanten: how many tile exchanges a hand is from tenpai.
/// -1 = complete, 0 = tenpai. Works on concealed counts only (3n+1 or 3n+2
/// tiles); called melds are implied by the smaller tile count.
///
/// The regular-hand search is a port of `mahjong` 2.3.0 (MIT,
/// MahjongRepository/mahjong) and is checked against it in CI.
library;

import 'dart:math';

int shanten(List<int> c) {
  final n = c.fold(0, (a, b) => a + b);
  var best = regularShanten(c);
  if (n >= 13) {
    best = min(best, min(chiitoitsuShanten(c), kokushiShanten(c)));
  }
  return best;
}

int chiitoitsuShanten(List<int> c) {
  final pairs = c.where((x) => x >= 2).length;
  if (pairs == 7) return -1;
  final kinds = c.where((x) => x >= 1).length;
  return 6 - pairs + (kinds < 7 ? 7 - kinds : 0);
}

const _orphans = [0, 8, 9, 17, 18, 26, 27, 28, 29, 30, 31, 32, 33];

int kokushiShanten(List<int> c) {
  var kinds = 0;
  var pair = false;
  for (final k in _orphans) {
    if (c[k] > 0) kinds++;
    if (c[k] >= 2) pair = true;
  }
  return 13 - kinds - (pair ? 1 : 0);
}

int regularShanten(List<int> c) => _Regular(c).calculate();

class _Regular {
  _Regular(List<int> c) : t = [...c];

  final List<int> t;
  int melds = 0, tatsu = 0, pairs = 0, jidahai = 0;
  int four = 0, isolated = 0;
  int best = 8;

  int calculate() {
    final n = t.fold(0, (a, b) => a + b);
    if (n > 14 || n % 3 == 0) {
      throw ArgumentError('shanten needs 3n+1 or 3n+2 tiles, got $n');
    }
    _honors(n);
    for (var i = 0; i < 27; i++) {
      if (t[i] == 4) four |= 1 << i;
    }
    melds += (14 - n) ~/ 3;
    _run(0);
    return best;
  }

  // Honors only form triplets or pairs, so they are counted up front.
  void _honors(int n) {
    var fourCopies = 0, iso = 0;
    for (var i = 27; i < 34; i++) {
      final bit = 1 << (i - 27);
      switch (t[i]) {
        case 4:
          melds++;
          jidahai++;
          fourCopies |= bit;
          iso |= bit;
        case 3:
          melds++;
        case 2:
          pairs++;
        case 1:
          iso |= bit;
      }
    }
    if (jidahai > 0 && n % 3 == 2) jidahai--;
    if (iso != 0) {
      isolated |= 1 << 27;
      if ((fourCopies | iso) == fourCopies) four |= 1 << 27;
    }
  }

  void _update() {
    var s = 8 - melds * 2 - tatsu - pairs;
    var candidates = melds + tatsu;
    if (pairs > 0) {
      candidates += pairs - 1;
    } else if (four != 0 && isolated != 0 && (four | isolated) == four) {
      // The only pair candidates are tiles we already hold all four of.
      s++;
    }
    if (candidates > 4) s += candidates - 4;
    if (s != -1 && s < jidahai) s = jidahai;
    if (s < best) best = s;
  }

  void _run(int d) {
    if (best == -1) return;
    while (d < 27 && t[d] == 0) {
      d++;
    }
    if (d >= 27) return _update();
    final i = d % 9;

    if (t[d] == 4) {
      _set(d, 1);
      if (i < 7 && t[d + 2] > 0) {
        if (t[d + 1] > 0) {
          _run3(d, 1);
          _run(d + 1);
          _run3(d, -1);
        }
        _tatsu2(d, 1);
        _run(d + 1);
        _tatsu2(d, -1);
      }
      if (i < 8 && t[d + 1] > 0) {
        _tatsu1(d, 1);
        _run(d + 1);
        _tatsu1(d, -1);
      }
      _isolated(d, 1);
      _run(d + 1);
      _isolated(d, -1);
      _set(d, -1);
      _pair(d, 1);
      if (i < 7 && t[d + 2] > 0) {
        if (t[d + 1] > 0) {
          _run3(d, 1);
          _run(d);
          _run3(d, -1);
        }
        _tatsu2(d, 1);
        _run(d + 1);
        _tatsu2(d, -1);
      }
      if (i < 8 && t[d + 1] > 0) {
        _tatsu1(d, 1);
        _run(d + 1);
        _tatsu1(d, -1);
      }
      _pair(d, -1);
    }

    if (t[d] == 3) {
      _set(d, 1);
      _run(d + 1);
      _set(d, -1);
      _pair(d, 1);
      if (i < 7 && t[d + 1] > 0 && t[d + 2] > 0) {
        _run3(d, 1);
        _run(d + 1);
        _run3(d, -1);
      } else {
        if (i < 7 && t[d + 2] > 0) {
          _tatsu2(d, 1);
          _run(d + 1);
          _tatsu2(d, -1);
        }
        if (i < 8 && t[d + 1] > 0) {
          _tatsu1(d, 1);
          _run(d + 1);
          _tatsu1(d, -1);
        }
      }
      _pair(d, -1);
      if (i < 7 && t[d + 2] >= 2 && t[d + 1] >= 2) {
        _run3(d, 1);
        _run3(d, 1);
        _run(d);
        _run3(d, -1);
        _run3(d, -1);
      }
    }

    if (t[d] == 2) {
      _pair(d, 1);
      _run(d + 1);
      _pair(d, -1);
      if (i < 7 && t[d + 2] > 0 && t[d + 1] > 0) {
        _run3(d, 1);
        _run(d);
        _run3(d, -1);
      }
    }

    if (t[d] == 1) {
      if (i < 6 && t[d + 1] == 1 && t[d + 2] > 0 && t[d + 3] != 4) {
        _run3(d, 1);
        _run(d + 2);
        _run3(d, -1);
      } else {
        _isolated(d, 1);
        _run(d + 1);
        _isolated(d, -1);
        if (i < 7 && t[d + 2] > 0) {
          if (t[d + 1] > 0) {
            _run3(d, 1);
            _run(d + 1);
            _run3(d, -1);
          }
          _tatsu2(d, 1);
          _run(d + 1);
          _tatsu2(d, -1);
        }
        if (i < 8 && t[d + 1] > 0) {
          _tatsu1(d, 1);
          _run(d + 1);
          _tatsu1(d, -1);
        }
      }
    }
  }

  void _set(int k, int s) {
    t[k] -= 3 * s;
    melds += s;
  }

  void _pair(int k, int s) {
    t[k] -= 2 * s;
    pairs += s;
  }

  void _run3(int k, int s) {
    t[k] -= s;
    t[k + 1] -= s;
    t[k + 2] -= s;
    melds += s;
  }

  void _tatsu1(int k, int s) {
    t[k] -= s;
    t[k + 1] -= s;
    tatsu += s;
  }

  void _tatsu2(int k, int s) {
    t[k] -= s;
    t[k + 2] -= s;
    tatsu += s;
  }

  void _isolated(int k, int s) {
    t[k] -= s;
    if (s > 0) {
      isolated |= 1 << k;
    } else {
      isolated &= ~(1 << k);
    }
  }
}
