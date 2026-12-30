import 'dart:math';

import 'package:jantaku_engine/jantaku_engine.dart';

import 'analysis.dart';
import 'bot.dart';

/// Replays the rest of the hand from the viewer's side for the best few
/// discards and keeps the one with the highest mean result.
///
/// Each playout deals the unseen tiles at random, draws for the viewer and
/// discards greedily (lowest shanten), and checks the three opponents'
/// discards for a ron. Every simulated discard pays its deal-in risk from
/// [riskByKind], so a fast but dangerous path is not overrated.
///
/// Opponents' own wins are a per-turn hazard ([endHazard]) that ends the
/// playout at 0, so slow-but-expensive paths are not overrated.
///
/// ponytail: opponents are a hazard rate, not simulated hands; simulate them
/// if the expert should read their tempo turn by turn.
Option refineWithPlayouts(
  TableView v,
  List<Option> ranked,
  List<Tile> unseen,
  Rng rng, {
  required int playouts,
  required List<double> riskByKind,
  required double endHazard,
  Duration? budget,
  int candidates = 4,
}) {
  final top = ranked.take(candidates).toList();
  // Far from tenpai the playouts mostly end at 0 and only add noise.
  if (top.length == 1 || top.first.shanten > 1) return top.first;
  final clock = Stopwatch()..start();
  final totals = List<double>.filled(top.length, 0);
  final runs = List<int>.filled(top.length, 0);
  final turns = max(0, v.tilesLeft ~/ 4);
  final pool = unseen.map((t) => t.id).toList();
  outer:
  for (var p = 0; p < playouts; p++) {
    for (final (i, o) in top.indexed) {
      if (budget != null && clock.elapsed > budget && p > 0) break outer;
      totals[i] += _playout(v, o, pool, turns, rng, riskByKind, endHazard);
      runs[i]++;
    }
  }
  var best = 0;
  double score(int i) =>
      totals[i] / max(1, runs[i]) - top[i].risk - top[i].futureRisk;
  for (var i = 1; i < top.length; i++) {
    if (score(i) > score(best)) best = i;
  }
  return top[best];
}

double _playout(
  TableView v,
  Option o,
  List<int> pool,
  int turns,
  Rng rng,
  List<double> risk,
  double hazard,
) {
  var paid = 0.0;
  final deck = [...pool];
  rng.shuffle(deck);
  var next = 0;
  final hand = [...o.hand13];
  final riichi = o.discard.riichi || v.isRiichi(v.seat);
  for (var t = 0; t < turns; t++) {
    if (rng.nextInt(1000) < hazard * 1000) return -paid;
    // Opponents' discards: a ron if one completes the hand.
    for (var opp = 0; opp < 3 && next < deck.length; opp++) {
      final tile = Tile(deck[next++]);
      final c = kindCounts([...hand, tile]);
      if (isAgari(c)) {
        final s = scoreAs(v, v.seat, hand, tile, riichi: riichi, tsumo: false);
        if (s.hasYaku) {
          return winPoints(v, v.seat, s.basePoints, tsumo: false) - paid;
        }
      }
    }
    if (next >= deck.length) break;
    final draw = Tile(deck[next++]);
    final c = kindCounts([...hand, draw]);
    if (isAgari(c)) {
      final s = scoreAs(v, v.seat, hand, draw, riichi: riichi, tsumo: true);
      if (s.hasYaku) {
        return winPoints(v, v.seat, s.basePoints, tsumo: true) - paid;
      }
    }
    // In riichi, or already tenpai, the draw goes straight out.
    if (riichi || shanten(kindCounts(hand)) == 0) {
      paid += risk[draw.kind];
      continue;
    }
    hand.add(draw);
    // Greedy: drop the kind that leaves the lowest shanten.
    final counts = kindCounts(hand);
    var bestS = 99;
    var drop = hand.first;
    for (final x in hand) {
      if (x != hand.firstWhere((y) => y.kind == x.kind)) continue;
      counts[x.kind]--;
      final s = shanten(counts);
      counts[x.kind]++;
      if (s < bestS ||
          s == bestS && risk[x.kind] < risk[drop.kind] ||
          s == bestS &&
              risk[x.kind] == risk[drop.kind] &&
              rng.nextInt(2) == 0) {
        bestS = s;
        drop = x;
      }
    }
    hand.remove(drop);
    paid += risk[drop.kind];
  }
  return -paid;
}
