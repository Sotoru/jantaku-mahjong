import 'dart:math';

import 'package:jantaku_engine/jantaku_engine.dart';

import 'analysis.dart';
import 'bot.dart';
import 'danger.dart';
import 'world.dart';

/// Plays [k] to the end with fast policies: everyone takes wins and never
/// calls; a seat that is not tenpai while someone else is in riichi folds
/// ([safestDiscard]); otherwise [fastPolicy]. [seat] folds from the start
/// when [fold] is set. Returns the final scores.
List<int> rollout(Kyoku k, int seat, Rng rng, {bool fold = false}) {
  var steps = 0;
  while (!k.ended && steps++ < 400) {
    final s = k.pendingSeats.first;
    final legal = k.legal(s);
    final win = legal.where((c) => c is Tsumo || c is Ron);
    if (win.isNotEmpty) {
      k.apply(win.first);
      continue;
    }
    if (legal.first is! Discard && legal.any((c) => c is Pass)) {
      k.apply(legal.firstWhere((c) => c is Pass));
      continue;
    }
    final threatened = [
      for (var o = 0; o < 4; o++)
        if (o != s && k.isRiichi(o)) o,
    ];
    final defend =
        (s == seat && fold) ||
        threatened.isNotEmpty &&
            !k.isRiichi(s) &&
            shanten(kindCounts(k.hands[s])) >= 1;
    k.apply(
      defend && threatened.isNotEmpty
          ? safestDiscard(k, s, legal, threatened)
          : fastPolicy(legal, k.hands[s], rng),
    );
  }
  return k.scores;
}

/// Genbutsu against every riichi seat first, then honors and terminals.
Command safestDiscard(Kyoku k, int s, List<Command> legal, List<int> against) {
  final safe = <int>{};
  for (final (i, o) in against.indexed) {
    final mine = {for (final r in k.rivers[o]) r.tile.kind};
    if (i == 0) {
      safe.addAll(mine);
    } else {
      safe.retainAll(mine);
    }
  }
  Command? best;
  var bestScore = -1;
  for (final c in legal) {
    if (c is! Discard || c.riichi) continue;
    final kind = c.tile.kind;
    final score = safe.contains(kind)
        ? 3
        : kind >= 27
        ? 2
        : isTerminalOrHonor(kind)
        ? 1
        : 0;
    if (score > bestScore) {
      bestScore = score;
      best = c;
    }
  }
  return best ?? legal.first;
}

Command fastPolicy(List<Command> legal, List<Tile> hand, Rng rng) {
  for (final c in legal) {
    if (c is Tsumo || c is Ron) return c;
  }
  for (final c in legal) {
    if (c is Pass) return c;
  }
  for (final c in legal) {
    if (c is Discard && c.riichi) return c;
  }
  final counts = kindCounts(hand);
  Command? best;
  var bestS = 99;
  var ties = 0;
  for (final c in legal) {
    if (c is! Discard) continue;
    counts[c.tile.kind]--;
    final s = shanten(counts);
    counts[c.tile.kind]++;
    if (s < bestS) {
      bestS = s;
      best = c;
      ties = 1;
    } else if (s == bestS && rng.nextInt(++ties) == 0) {
      best = c;
    }
  }
  return best ?? legal.first;
}

/// Mean [value] of the final scores for each candidate over [samples]
/// sampled worlds; every candidate sees the same worlds and rollout seeds.
/// A candidate is a discard, optionally followed by folding ([foldAfter]).
List<double> evaluateByRollouts(
  TableView v,
  List<Discard> candidates,
  Rng rng, {
  required int samples,
  required double Function(List<int> scores) value,
  List<bool>? foldAfter,
  Duration? budget,
}) {
  final totals = List<double>.filled(candidates.length, 0);
  var n = 0;
  final clock = Stopwatch()..start();
  for (var i = 0; i < samples * 3 && n < samples; i++) {
    if (budget != null && n > 0 && clock.elapsed > budget) break;
    final w = sampleWorld(v, rng);
    if (w == null) continue;
    final seed = rng.nextUint32();
    final results = <double>[];
    for (final (c, d) in candidates.indexed) {
      final k = w.build();
      if (k == null || !k.legal(v.seat).contains(d)) break;
      k.apply(d);
      final fold = foldAfter?[c] ?? false;
      results.add(value(rollout(k, v.seat, Rng(seed), fold: fold)));
    }
    if (results.length != candidates.length) continue;
    for (var c = 0; c < results.length; c++) {
      totals[c] += results[c];
    }
    n++;
  }
  return [for (final t in totals) n == 0 ? 0 : t / n];
}

/// Plays [k] to the end with real bots, each fed its own redacted view.
/// Returns the final scores.
List<int> rolloutWithBots(Kyoku k, List<Bot> bots) {
  final views = [for (var s = 0; s < 4; s++) TableView(s)];
  var seen = 0;
  void feed() {
    for (; seen < k.events.length; seen++) {
      for (final v in views) {
        v.apply(k.events[seen].toJson(viewer: v.seat));
      }
    }
  }

  feed();
  var steps = 0;
  while (!k.ended && steps++ < 400) {
    final s = k.pendingSeats.first;
    k.apply(bots[s].decide(views[s], k.legal(s)));
    feed();
  }
  return k.scores;
}

/// Takes wins, passes on calls, otherwise discards the tile with the lowest
/// estimated deal-in risk.
class FoldBot implements Bot {
  @override
  Command decide(TableView v, List<Command> legal) {
    for (final c in legal) {
      if (c is Tsumo || c is Ron) return c;
    }
    for (final c in legal) {
      if (c is Pass) return c;
    }
    final danger = Danger(v, kindCounts(unseenTiles(v)));
    Command? best;
    var low = double.infinity;
    for (final c in legal) {
      if (c is! Discard || c.riichi) continue;
      final r = danger.risk(c.tile.kind);
      if (r < low) {
        low = r;
        best = c;
      }
    }
    return best ?? legal.first;
  }
}

/// Compares discards by playing the hand out in sampled worlds with real
/// bots: [continuation] plays our seat after each candidate, [others] play
/// the rest. Same worlds for every candidate; returns one row of [value]s
/// per world, one entry per candidate.
List<List<double>> evaluateWithBots(
  TableView v,
  List<Discard> candidates,
  List<Bot Function()> continuation,
  Bot Function(int seat) others,
  Rng rng, {
  required int samples,
  required double Function(List<int> scores) value,
  Duration? budget,
}) {
  final rows = <List<double>>[];
  final clock = Stopwatch()..start();
  for (var i = 0; i < samples * 3 && rows.length < samples; i++) {
    if (budget != null && rows.isNotEmpty && clock.elapsed > budget) break;
    final w = sampleWorld(v, rng);
    if (w == null) continue;
    final results = <double>[];
    for (final (c, d) in candidates.indexed) {
      final k = w.build();
      if (k == null || !k.legal(v.seat).contains(d)) break;
      k.apply(d);
      final bots = [
        for (var s = 0; s < 4; s++) s == v.seat ? continuation[c]() : others(s),
      ];
      results.add(value(rolloutWithBots(k, bots)));
    }
    if (results.length == candidates.length) rows.add(results);
  }
  return rows;
}

/// Index of the candidate to play: [incumbent] unless another beats it on
/// the same worlds by more than [z] standard errors of the paired difference.
int pickPaired(List<List<double>> rows, int incumbent, {double z = 2}) {
  if (rows.length < 2) return incumbent;
  var best = incumbent;
  var bestMean = 0.0;
  for (var c = 0; c < rows.first.length; c++) {
    if (c == incumbent) continue;
    final d = [for (final r in rows) r[c] - r[incumbent]];
    final mean = d.reduce((a, b) => a + b) / d.length;
    final varr =
        d.map((x) => (x - mean) * (x - mean)).reduce((a, b) => a + b) /
        (d.length - 1);
    final se = sqrt(varr / d.length);
    if (mean > z * se && mean > bestMean) {
      best = c;
      bestMean = mean;
    }
  }
  return best;
}
