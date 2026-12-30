import 'package:jantaku_engine/jantaku_engine.dart';

import 'analysis.dart';

/// Defensive reads on opponents, from the public table only.
///
/// ponytail: hand-tuned heuristics (genbutsu, suji, kabe, visible honors) on
/// rough deal-in rates; a fitted model from logged games can replace them.
class Danger {
  Danger(this.v, this.unseen, {this.rng, this.samples = 0});

  final TableView v;

  /// With [samples] > 0, opponents who are likely tenpai get their deal-in
  /// odds from sampled hands ([sampledWaits]) instead of the suji/kabe table.
  final Rng? rng;
  final int samples;
  final _sampled = <int, List<double>?>{};

  /// Unseen copies per kind, from the viewer's side.
  final List<int> unseen;

  /// How likely [opp] is tenpai, 0..1.
  double threat(int opp) {
    if (opp == v.seat) return 0;
    if (v.isRiichi(opp)) return 1;
    final open = v.melds[opp].where((m) => m.isOpen).length;
    final late = v.tilesLeft < 24 ? 0.15 : 0.0;
    return switch (open) {
      >= 3 => 0.7,
      2 => 0.35 + late,
      1 => 0.15 + late,
      _ => 0.05 + late,
    };
  }

  /// Rough points [opp] wins when they ron us.
  double value(int opp) {
    final dora = doraKinds(v);
    final shown = [for (final m in v.melds[opp]) ...m.tiles];
    final open = v.melds[opp].any((m) => m.isOpen);
    var points = v.isRiichi(opp) ? 5200.0 : (open ? 2000.0 : 3900.0);
    points += 1500.0 * doraCount(shown, dora);
    if (opp == v.dealer) points *= 1.5;
    return points.clamp(1000, 24000);
  }

  /// Kinds no tenpai hand of [opp] can ron: their own discards, and while
  /// they are in riichi, anything discarded after their riichi tile.
  Set<int> safeAgainst(int opp) {
    final safe = {for (final d in v.river(opp)) d.tile.kind};
    final at = v.riichiAt[opp];
    if (at != null) {
      for (var i = at + 1; i < v.discards.length; i++) {
        safe.add(v.discards[i].tile.kind);
      }
    }
    return safe;
  }

  /// Rough chance that discarding [kind] deals into [opp] if they are tenpai.
  double dealIn(int opp, int kind) {
    final safe = safeAgainst(opp);
    if (safe.contains(kind)) return 0;
    if (samples > 0 && threat(opp) >= 0.35) {
      final w = _sampled.putIfAbsent(opp, () => sampledWaits(opp, safe));
      if (w != null) return w[kind];
    }
    if (kind >= 27) {
      return switch (unseen[kind]) {
        0 => 0,
        1 => 0.02,
        2 => 0.05,
        _ => 0.08,
      };
    }
    final pos = kind % 9;
    var p = switch (pos) {
      0 || 8 => 0.06,
      1 || 7 => 0.09,
      _ => 0.13,
    };
    // Suji: a two-sided wait on this tile needs the tile three away, which
    // they discarded themselves.
    final low = pos >= 3 && safe.contains(kind - 3);
    final high = pos <= 5 && safe.contains(kind + 3);
    if (pos <= 2 && high || pos >= 6 && low) p *= 0.35;
    if (pos >= 3 && pos <= 5) {
      if (low && high) {
        p *= 0.4;
      } else if (low || high) {
        p *= 0.7;
      }
    }
    // Kabe: every copy of a neighbour is visible, so no two-sided wait
    // through it.
    final blockedBelow = pos == 0 || unseen[kind - 1] == 0;
    final blockedAbove = pos == 8 || unseen[kind + 1] == 0;
    if (blockedBelow && blockedAbove) p *= 0.4;
    if (doraKinds(v).contains(kind)) p *= 1.2;
    return p;
  }

  /// Share of sampled tenpai hands of [opp] that wait on each kind, or null
  /// when too few samples survive.
  ///
  /// A hand is a random complete hand (sets and a pair) built from the
  /// unseen tiles, minus one random tile; it is kept only if none of its
  /// waits is in [safe] (furiten for them). That conditioning alone produces
  /// suji, kabe and the late-tile reads the table above approximates.
  List<double>? sampledWaits(int opp, Set<int> safe) {
    final r = rng!;
    final n = 13 - 3 * v.melds[opp].length;
    final hits = List<double>.filled(34, 0);
    var kept = 0;
    for (var i = 0; i < samples; i++) {
      final c = _completeHand(n + 1, r);
      if (c == null) continue;
      // Remove one tile, weighted by count: that is their winning tile.
      var pick = r.nextInt(n + 1);
      for (var k = 0; k < 34; k++) {
        if (pick < c[k]) {
          c[k]--;
          break;
        }
        pick -= c[k];
      }
      final waits = waitKinds(c);
      if (waits.isEmpty || waits.any(safe.contains)) continue;
      kept++;
      for (final k in waits) {
        hits[k]++;
      }
    }
    if (kept < samples ~/ 10) return null;
    // A wait is hit only by tiles still unseen; scale by availability.
    return [for (var k = 0; k < 34; k++) hits[k] / kept];
  }

  /// Random counts of [size] tiles (3k+2) forming k sets and a pair, drawn
  /// from the unseen tiles; null if the attempt runs out of tiles.
  List<int>? _completeHand(int size, Rng r) {
    final left = [...unseen];
    final c = List<int>.filled(34, 0);
    int? randomKind(bool Function(int) ok) {
      for (var t = 0; t < 40; t++) {
        final k = r.nextInt(34);
        if (ok(k)) return k;
      }
      return null;
    }

    final pair = randomKind((k) => left[k] >= 2);
    if (pair == null) return null;
    left[pair] -= 2;
    c[pair] += 2;
    for (var s = 0; s < (size - 2) ~/ 3; s++) {
      // Runs are about three times as common as triplets in real hands.
      if (r.nextInt(4) > 0) {
        final k = randomKind(
          (k) =>
              k < 27 &&
              k % 9 <= 6 &&
              left[k] > 0 &&
              left[k + 1] > 0 &&
              left[k + 2] > 0,
        );
        if (k != null) {
          for (var d = 0; d < 3; d++) {
            left[k + d]--;
            c[k + d]++;
          }
          continue;
        }
      }
      final k = randomKind((k) => left[k] >= 3);
      if (k == null) return null;
      left[k] -= 3;
      c[k] += 3;
    }
    return c;
  }

  /// Expected points lost by discarding [kind], over every opponent.
  double risk(int kind) {
    var r = 0.0;
    for (var o = 0; o < 4; o++) {
      if (o == v.seat) continue;
      r += threat(o) * dealIn(o, kind) * value(o);
    }
    return r;
  }

  double get totalThreat {
    var t = 0.0;
    for (var o = 0; o < 4; o++) {
      t += threat(o);
    }
    return t;
  }
}
