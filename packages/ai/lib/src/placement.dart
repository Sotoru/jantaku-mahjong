import 'dart:math';

import 'package:jantaku_engine/jantaku_engine.dart';

/// Expected final rank (1..4) of [seat] with [scores], when [handsLeft]
/// hands remain. Each rival's final gap is modelled as normal around today's
/// gap with a spread that grows with the hands still to play.
double expectedRank(List<int> scores, int seat, double handsLeft) {
  final sigma = 1500 + 5500 * sqrt(max(0.0, handsLeft));
  var rank = 1.0;
  for (var o = 0; o < 4; o++) {
    if (o == seat) continue;
    // Ties go to the seat closer to the first dealer (seat 0).
    final gap = scores[seat] - scores[o] + (seat < o ? 1 : -1);
    rank += 1 - _phi(gap / sigma);
  }
  return rank;
}

double _phi(double x) => 0.5 * (1 + _erf(x / sqrt2));

double _erf(double x) {
  // Abramowitz-Stegun 7.1.26, |error| < 1.5e-7.
  final t = 1 / (1 + 0.3275911 * x.abs());
  final y =
      1 -
      (((((1.061405429 * t - 1.453152027) * t) + 1.421413741) * t -
                      0.284496736) *
                  t +
              0.254829592) *
          t *
          exp(-x * x);
  return x >= 0 ? y : -y;
}

/// Hands left in the game, counting the current one (renchan ignored).
double handsLeft(TableView v, GameLength length) =>
    max(1, length.rounds * 4 - (v.roundWind * 4 + v.dealer)).toDouble();

/// How much winning and dealing in matter for placement right now, relative
/// to the start of a game. Multiplies the point values of the EV bot:
/// [gain] for our wins (paid by everyone else), [loss] for our deal-ins
/// (paid to the likeliest winner).
class PlacementScale {
  PlacementScale(TableView v, GameLength length, {int swing = 6000}) {
    final s = v.scores;
    final left = handsLeft(v, length);
    final now = expectedRank(s, v.seat, left - 1);
    final won = [
      for (var o = 0; o < 4; o++)
        o == v.seat ? s[o] + swing : s[o] - swing ~/ 3,
    ];
    final ref = _reference(length, swing);
    gain = (now - expectedRank(won, v.seat, left - 1)) / ref;
    // Deal-in to each rival in turn, weighted equally.
    var l = 0.0;
    for (var o = 0; o < 4; o++) {
      if (o == v.seat) continue;
      final lost = [...s];
      lost[v.seat] -= swing;
      lost[o] += swing;
      l += expectedRank(lost, v.seat, left - 1) - now;
    }
    loss = l / 3 / ref;
  }

  late final double gain, loss;

  static double _reference(GameLength length, int swing) {
    const even = [25000, 25000, 25000, 25000];
    final left = length.rounds * 4.0;
    final won = [
      25000 + swing,
      25000 - swing ~/ 3,
      25000 - swing ~/ 3,
      25000 - swing ~/ 3,
    ];
    return expectedRank(even, 0, left - 1) - expectedRank(won, 0, left - 1);
  }
}
