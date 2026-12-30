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
      '  ${a.name}: $statsA\n'
      '  ${b.name}: $statsB';

  double get meanRankA => rankA / games / 2;
  double get meanRankB => rankB / games / 2;
}

/// Two [a] bots against two [b] bots, alternating seats A B A B / B A B A.
MatchUp tournament(int games, BotLevel a, BotLevel b, {int seed = 1}) {
  final m = MatchUp(a, b);
  for (var g = 0; g < games; g++) {
    final aSeats = g.isEven ? const [0, 2] : const [1, 3];
    final bots = [
      for (var s = 0; s < 4; s++)
        HeuristicBot(aSeats.contains(s) ? a : b, seed: seed * 1000 + g * 4 + s),
    ];
    final r = playGame(seed * 100000 + g, bots);
    final ranks = r.ranks;
    for (var s = 0; s < 4; s++) {
      if (aSeats.contains(s)) {
        m.rankA += ranks[s];
        m.pointsA += r.scores[s];
        m.statsA.add(r.stats[s]);
      } else {
        m.rankB += ranks[s];
        m.pointsB += r.scores[s];
        m.statsB.add(r.stats[s]);
      }
    }
    m.games++;
  }
  return m;
}
