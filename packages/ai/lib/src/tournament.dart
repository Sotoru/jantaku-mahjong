import 'dart:math';

import 'arena.dart';
import 'bot.dart';

class MatchUp {
  MatchUp(this.a, this.b);

  final BotLevel a, b;
  int games = 0;
  double rankA = 0, rankB = 0;
  double pointsA = 0, pointsB = 0;
  final statsA = SeatStats(), statsB = SeatStats();

  @override
  String toString() =>
      '${a.name} vs ${b.name}, $games games: '
      'mean rank ${(rankA / games / 2).toStringAsFixed(2)} vs '
      '${(rankB / games / 2).toStringAsFixed(2)}, '
      'mean points ${(pointsA / games / 2).round()} vs '
      '${(pointsB / games / 2).round()}\n'
      '  rank diff ${(meanRankA - meanRankB).toStringAsFixed(3)} '
      '± ${stdErr.toStringAsFixed(3)} (1 s.e.)\n'
      '  ${a.name}: $statsA\n'
      '  ${b.name}: $statsB';

  void add(MatchUp o) {
    games += o.games;
    rankA += o.rankA;
    rankB += o.rankB;
    pointsA += o.pointsA;
    pointsB += o.pointsB;
    statsA.add(o.statsA);
    statsB.add(o.statsB);
    pairDiffs.addAll(o.pairDiffs);
  }

  /// Per pair of games: mean rank of A minus mean rank of B.
  final pairDiffs = <double>[];

  /// Standard error of the mean rank difference, from the pairs.
  double get stdErr {
    final n = pairDiffs.length;
    if (n < 2) return double.nan;
    final mean = pairDiffs.reduce((x, y) => x + y) / n;
    final varr =
        pairDiffs.map((d) => (d - mean) * (d - mean)).reduce((x, y) => x + y) /
        (n - 1);
    return sqrt(varr / n);
  }

  double get meanRankA => rankA / games / 2;
  double get meanRankB => rankB / games / 2;
}

/// Two [a] bots against two [b] bots. Games come in pairs on the same walls
/// with the seats swapped (A B A B, then B A B A), which cancels most of the
/// luck of the deal. [first] offsets the game numbers to split a run.
MatchUp tournament(
  int games,
  BotLevel a,
  BotLevel b, {
  int seed = 1,
  int first = 0,
  Bot Function(int seed)? makeA,
  Bot Function(int seed)? makeB,
}) {
  final m = MatchUp(a, b);
  var pairA = 0.0, pairB = 0.0;
  for (var g = first; g < first + games; g++) {
    final aSeats = g.isEven ? const [0, 2] : const [1, 3];
    final bots = [
      for (var s = 0; s < 4; s++)
        if (aSeats.contains(s))
          (makeA ?? (x) => HeuristicBot(a, seed: x))(
            seed * 1000 + g ~/ 2 * 4 + s,
          )
        else
          (makeB ?? (x) => HeuristicBot(b, seed: x))(
            seed * 1000 + g ~/ 2 * 4 + s,
          ),
    ];
    final r = playGame(seed * 100000 + g ~/ 2, bots);
    final ranks = r.ranks;
    for (var s = 0; s < 4; s++) {
      if (aSeats.contains(s)) {
        pairA += ranks[s];
        m.rankA += ranks[s];
        m.pointsA += r.scores[s];
        m.statsA.add(r.stats[s]);
      } else {
        pairB += ranks[s];
        m.rankB += ranks[s];
        m.pointsB += r.scores[s];
        m.statsB.add(r.stats[s]);
      }
    }
    m.games++;
    if (g.isOdd) m.pairDiffs.add(pairA / 4 - pairB / 4);
    if (g.isOdd) pairA = pairB = 0;
  }
  return m;
}
