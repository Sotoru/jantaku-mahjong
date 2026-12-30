import 'package:jantaku_engine/jantaku_engine.dart';

import 'analysis.dart';

/// Defensive reads on opponents, from the public table only.
///
/// ponytail: hand-tuned heuristics (genbutsu, suji, kabe, visible honors) on
/// rough deal-in rates; a fitted model from logged games can replace them.
class Danger {
  Danger(this.v, this.unseen);

  final TableView v;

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
