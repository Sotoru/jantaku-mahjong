import 'dart:math';

import 'package:jantaku_engine/jantaku_engine.dart';

import 'analysis.dart';
import 'danger.dart';
import 'monte_carlo.dart';
import 'placement.dart';
import 'rollout.dart';

/// Strength of a bot. Every level only reads its own [TableView].
enum BotLevel {
  /// Plays toward tenpai with frequent mistakes, calls anything, no defence.
  beginner,

  /// Efficient discards, riichi when tenpai, yakuhai calls, folds to riichi
  /// when far from tenpai.
  intermediate,

  /// Expected-value play: hand value, dora, yaku-aware calls, push/fold and
  /// riichi-or-dama from win chance against deal-in risk.
  advanced,

  /// [advanced] that plays for placement and, facing a riichi, checks its
  /// push-or-fold call by playing the hand out in sampled worlds.
  expert,
}

abstract interface class Bot {
  Command decide(TableView view, List<Command> legal);
}

/// One bot for every level: the level switches features on.
class HeuristicBot implements Bot {
  HeuristicBot(
    this.level, {
    int seed = 0,
    this.playouts = 0,
    this.budget,
    this.length = GameLength.tonpuusen,
    BotParams? params,
  }) : _rng = Rng(seed),
       p =
           params ??
           (level == BotLevel.expert ? BotParams.expert : const BotParams());

  final BotLevel level;

  /// Weights of the expected-value levels (advanced and expert).
  final BotParams p;

  /// Game length, for placement-aware play.
  final GameLength length;

  /// Set per decision; 1/1 unless [BotParams.placement] is on.
  double _gain = 1, _loss = 1;

  /// Expert only: hazard playouts per candidate discard (0 = off; they did
  /// not beat the plain heuristic).
  final int playouts;

  /// Expert only: wall-clock cap for all playouts of one decision. Null keeps
  /// the bot deterministic (CI, replays).
  final Duration? budget;

  final Rng _rng;

  bool get _ev => level.index >= BotLevel.advanced.index;

  @override
  Command decide(TableView v, List<Command> legal) {
    if (legal.length == 1) return legal.single;
    final win = legal.where((c) => c is Tsumo || c is Ron);
    // ponytail: always takes a win; an all-last placement check belongs here.
    if (win.isNotEmpty) return win.first;
    if (legal.any((c) => c is Pass)) return _claim(v, legal);
    return _turn(v, legal);
  }

  // --- own turn ------------------------------------------------------------

  Command _turn(TableView v, List<Command> legal) {
    final unseen = unseenTiles(v);
    final unseenK = kindCounts(unseen);
    if (p.placement && v.scores.length == 4) {
      final ps = PlacementScale(v, length);
      _gain = ps.gain.clamp(0.05, 4);
      _loss = ps.loss.clamp(0.05, 4);
    }
    final danger = level == BotLevel.expert && p.waitSamples > 0
        ? Danger(v, unseenK, rng: _rng, samples: p.waitSamples)
        : Danger(v, unseenK);
    final discards = _distinctDiscards(legal);
    final options = [
      for (final d in discards) _evaluate(v, d, unseen, unseenK, danger),
    ];

    final kan = _kan(v, legal, options, danger);
    if (kan != null) return kan;

    if (level == BotLevel.beginner && _rng.nextInt(100) < 30) {
      final plain = options.where((o) => !o.discard.riichi).toList();
      return plain[_rng.nextInt(plain.length)].discard;
    }

    final attack = options.reduce((a, b) => a.score >= b.score ? a : b);
    final folded = _ev && _pushOrFold(v, options, danger);
    if (level == BotLevel.expert && p.pushFoldWorlds > 0) {
      final d = _pushOrFoldByWorlds(v, options, attack, danger, folded);
      if (d != null) return d;
    }
    options.sort((a, b) => b.score.compareTo(a.score));
    if (level == BotLevel.expert && !folded && p.lookahead) {
      _lookahead(v, options, unseen, unseenK);
    }
    if (level == BotLevel.expert && !folded && p.riichiRule) {
      final r = _riichiRule(v, options, unseen);
      if (r != null) return r;
    }
    if (level == BotLevel.expert && p.worlds > 0) {
      return _byWorlds(v, options);
    }
    if (level == BotLevel.expert && !folded && playouts > 0) {
      return refineWithPlayouts(
        v,
        options,
        unseen,
        _rng,
        playouts: playouts,
        riskByKind: [for (var k = 0; k < 34; k++) danger.risk(k)],
        // Roughly a quarter of hands end in a draw over ~18 turns; the rest
        // is shared by four players, more so with someone in tenpai.
        endHazard: 0.03 + 0.04 * danger.totalThreat,
        budget: budget,
      ).discard;
    }
    return options.first.discard;
  }

  /// One discard per (kind, riichi); red fives are kept when a plain copy
  /// can go instead.
  List<Discard> _distinctDiscards(List<Command> legal) {
    final best = <(int, bool), Discard>{};
    for (final d in legal.whereType<Discard>()) {
      final key = (d.tile.kind, d.riichi);
      final cur = best[key];
      if (cur == null || cur.tile.isRed && !d.tile.isRed) best[key] = d;
    }
    return best.values.toList();
  }

  Option _evaluate(
    TableView v,
    Discard d,
    List<Tile> unseen,
    List<int> unseenK,
    Danger danger,
  ) {
    final hand13 = [...v.hand]..remove(d.tile);
    final c = kindCounts(hand13);
    final s = shanten(c);
    final uk = ukeire(c, unseenK, s);
    final keep = -_keepValue(v, d.tile.kind, kindCounts(v.hand));
    final risk = danger.risk(d.tile.kind) * _loss;
    final o = Option(d, hand13, s, uk, risk);

    switch (level) {
      case BotLevel.beginner:
        o.score = -s * 100.0 + keep + (d.riichi ? 1 : 0);
      case BotLevel.intermediate:
        o.score = -s * 1000.0 + uk * 10 + keep + (d.riichi ? 5 : 0);
        // Fold to a riichi when two or more away: safest tile first.
        if (s >= 2 && v.riichiAt.any((r) => r != null)) {
          o.score = -risk * 100 + keep * 0.01;
        }
      case BotLevel.advanced || BotLevel.expert:
        if (p.followWeight > 0 && s >= 1 && s <= 3) {
          o.ukeire2 = ukeire2(c, unseenK, s);
        }
        _expectedValue(v, o, unseen, danger);
        o.score = _pushScore(v, o) + keep;
    }
    return o;
  }

  /// Expected points of keeping [o.hand13]: rough win chance times value,
  /// minus the deal-in risk of this discard and of the turns still to come.
  double _expectedValue(
    TableView v,
    Option o,
    List<Tile> unseen,
    Danger danger,
  ) {
    final turns = max(0.0, v.tilesLeft / 4);
    final pool = unseen.length;
    final closed = v.melds[v.seat].every((m) => !m.isOpen);
    final dora = doraKinds(v);
    var winP = 0.0, value = 0.0;
    if (o.shanten == 0) {
      final riichi = o.discard.riichi || v.isRiichi(v.seat);
      final tp = Tenpai.of(v, o.hand13, unseen, riichi: riichi);
      // Draws plus the discards of three opponents (riichi makes them fold).
      winP = hitChance(
        tp.live,
        pool,
        turns * (riichi ? p.riichiDraws : p.damaDraws),
      );
      value = tp.anyYaku ? tp.value : (closed ? tp.value * 0.3 : 0);
      if (o.discard.riichi) {
        // No folding after riichi: pay for every risky turn still to come.
        o.futureRisk =
            danger.totalThreat *
            p.riichiFutureRisk *
            min(1.0, turns / 6) *
            _loss;
      }
    } else if (o.shanten < 6) {
      final perStep = hitChance(o.ukeire, pool, turns / o.shanten);
      winP = pow(perStep, o.shanten) * 0.45;
      final yaku = closed || _openYakuPath(v, o.hand13);
      final base = 1300 + 1200 * doraCount(o.hand13, dora);
      value = yaku ? base * (v.seat == v.dealer ? 1.5 : 1) : 0;
    }
    o.winP = winP;
    o.value = value * _gain;
    final threat = danger.totalThreat;
    // Each turn we stay in, the tile we must let go carries some risk.
    final staying = o.shanten <= 1
        ? 0.0
        : threat * p.stayRisk * o.shanten * _loss;
    return winP * value - o.risk - o.futureRisk - staying;
  }

  /// Expert, facing a likely tenpai opponent: decides between the best
  /// attacking discard (then normal play) and the safest one (then folding)
  /// by playing the hand out with advanced bots in sampled worlds.
  Discard? _pushOrFoldByWorlds(
    TableView v,
    List<Option> options,
    Option attack,
    Danger danger,
    bool folded,
  ) {
    final strongest = [for (var o = 0; o < 4; o++) danger.threat(o)]
        .reduce(max);
    // Only against a riichi: sampled worlds give a riichi seat a real tenpai,
    // non-furiten hand, while open hands get random tiles and would look
    // harmless, biasing the rollouts toward pushing.
    final riichi = [for (var o = 0; o < 4; o++) o != v.seat && v.isRiichi(o)];
    if (!riichi.contains(true) || v.isRiichi(v.seat)) return null;
    if (strongest < p.foldThreat) return null;
    if (attack.shanten > 2) return null;
    final safe = options
        .where((o) => !o.discard.riichi)
        .reduce((a, b) => a.risk <= b.risk ? a : b);
    if (safe.discard.tile.kind == attack.discard.tile.kind) return null;
    // Middle ground: the safest discard that keeps the attack's shanten.
    final careful = options
        .where((o) => !o.discard.riichi && o.shanten == attack.shanten)
        .reduce((a, b) => a.risk <= b.risk ? a : b);
    final candidates = [
      attack.discard,
      safe.discard,
      if (careful.discard.tile.kind != attack.discard.tile.kind &&
          careful.discard.tile.kind != safe.discard.tile.kind)
        careful.discard,
    ];
    final left = handsLeft(v, length) - 1;
    final rows = evaluateWithBots(
      v,
      candidates,
      [
        () => HeuristicBot(BotLevel.advanced, seed: _rng.nextUint32()),
        FoldBot.new,
        () => HeuristicBot(BotLevel.advanced, seed: _rng.nextUint32()),
      ],
      (s) => HeuristicBot(BotLevel.advanced, seed: _rng.nextUint32()),
      _rng,
      samples: p.pushFoldWorlds,
      value: (scores) => -expectedRank(scores, v.seat, left),
      budget: budget,
    );
    // The heuristic's own call stays unless the worlds clearly disagree.
    return candidates[pickPaired(rows, folded ? 1 : 0, z: p.pushFoldZ)];
  }

  /// Expert: plays the hand out in sampled worlds for the heuristic's top
  /// choices and keeps the heuristic's pick unless another is clearly better
  /// on the same worlds.
  Discard _byWorlds(TableView v, List<Option> ranked) {
    final top = ranked.take(p.worldCandidates).map((o) => o.discard).toList();
    if (top.length == 1) return top.single;
    final left = handsLeft(v, length) - 1;
    // Lower expected final rank is better; scaled to points for the margin.
    final ev = evaluateByRollouts(
      v,
      top,
      _rng,
      samples: p.worlds,
      value: (scores) => -expectedRank(scores, v.seat, left) * 10000,
      budget: budget,
    );
    var best = 0;
    for (var i = 1; i < top.length; i++) {
      if (ev[i] > ev[best] + p.worldMargin) best = i;
    }
    return top[best];
  }

  /// Expert, one step from tenpai: re-ranks the best discards by the value
  /// of the tenpai each useful draw leads to. For every unseen kind that
  /// reaches tenpai, the best follow-up discard is scored with its real waits
  /// and yaku (riichi or dama, whichever is worth more), so shapes that lead
  /// to cheap, yakuless or dead waits lose to ones that lead to good ones.
  void _lookahead(
    TableView v,
    List<Option> options,
    List<Tile> unseen,
    List<int> unseenK,
  ) {
    final top = options.first;
    if (top.shanten != 1) return;
    final group = options
        .take(5)
        .where((o) => o.shanten == 1 && !o.discard.riichi)
        .toList();
    if (group.length < 2) return;
    final turns = max(0.0, v.tilesLeft / 4);
    final closed = v.melds[v.seat].every((m) => !m.isOpen);
    final pick = <int, Tile>{};
    for (final t in unseen) {
      pick.putIfAbsent(t.kind, () => t);
    }
    for (final o in group) {
      final c = kindCounts(o.hand13);
      var outs = 0;
      var sum = 0.0;
      for (final MapEntry(key: k, value: drawn) in pick.entries) {
        c[k]++;
        if (shanten(c) == 0) {
          final rest = [...unseen]..remove(drawn);
          var best = 0.0;
          for (var d = 0; d < 34; d++) {
            if (c[d] == 0) continue;
            c[d]--;
            if (waitKinds(c).isNotEmpty) {
              final hand = [...o.hand13, drawn];
              hand.remove(hand.firstWhere((t) => t.kind == d));
              for (final riichi in closed ? [false, true] : [false]) {
                final tp = Tenpai.of(v, hand, rest, riichi: riichi);
                if (!tp.anyYaku) continue;
                final draws =
                    turns * 0.6 * (riichi ? p.riichiDraws : p.damaDraws);
                final ev = hitChance(tp.live, rest.length, draws) * tp.value;
                if (ev > best) best = ev;
              }
            }
            c[d]++;
          }
          outs += unseenK[k];
          sum += unseenK[k] * best;
        }
        c[k]--;
      }
      final reach = hitChance(outs, unseen.length, turns);
      o.lookahead = outs == 0 ? 0 : reach * sum / outs * _gain;
    }
    for (final o in group) {
      o.score = top.score + 1 + o.lookahead! - o.risk;
    }
    options.sort((a, b) => b.score.compareTo(a.score));
  }

  /// Expert: once tenpai on a closed hand, riichi on the best tenpai discard
  /// unless dama already scores a mangan, the wait is nearly dead, or the
  /// wall is almost gone; a yakuless tenpai always riichis.
  Discard? _riichiRule(TableView v, List<Option> options, List<Tile> unseen) {
    final tenpai = options.where((o) => o.shanten == 0 && !o.discard.riichi);
    if (tenpai.isEmpty) return null;
    final best = tenpai.reduce((a, b) => a.score >= b.score ? a : b);
    final r = options.where(
      (o) => o.discard.riichi && o.discard.tile.kind == best.discard.tile.kind,
    );
    if (r.isEmpty) return null;
    final dama = Tenpai.of(v, best.hand13, unseen, riichi: false);
    if (dama.live <= p.riichiMinLive) return null;
    if (v.tilesLeft < 8) return null;
    final mangan = 8000 * (v.seat == v.dealer ? 1.5 : 1);
    if (dama.anyYaku && dama.value >= mangan) return best.discard;
    return r.first.discard;
  }

  /// Attack score: speed first (shanten, then live tiles), then value.
  double _pushScore(TableView v, Option o) {
    // Two-step acceptance as the mean follow-up per improving tile, so it
    // refines the one-step count without outweighing a shanten step.
    final follow = o.ukeire2 == null || o.ukeire == 0
        ? 0.0
        : o.ukeire2! / o.ukeire;
    final speed = o.ukeire * p.ukeireWeight + follow * p.followWeight;
    var x = -o.shanten * 1000.0 + speed;
    if (o.shanten == 0) {
      // Tenpai: rank waits by expected win, riichi only when it pays.
      x += o.winP * o.value * p.tenpaiValueWeight;
      if (o.discard.riichi) x -= o.futureRisk * p.tenpaiValueWeight;
    } else {
      x += o.value * p.valueWeight;
    }
    return x - o.risk * p.riskWeight;
  }

  /// Against a likely tenpai opponent, a hand that is slow or cheap folds:
  /// every option is re-scored by deal-in risk alone. Returns whether it did.
  bool _pushOrFold(TableView v, List<Option> options, Danger danger) {
    final threat = danger.totalThreat;
    final strongest = [for (var o = 0; o < 4; o++) danger.threat(o)]
        .reduce(max);
    if (strongest < p.foldThreat) return false;
    final best = options.reduce((a, b) => a.score >= b.score ? a : b);
    final attack = best.winP * best.value;
    final defend = threat * p.foldCost * _loss;
    final fold = switch (best.shanten) {
      0 => attack < defend * p.foldTenpai,
      1 => attack < defend * p.foldOneAway,
      _ => true,
    };
    if (!fold) return false;
    for (final o in options) {
      o.score = -o.risk * 10 - o.shanten * 0.1 + o.ukeire * 0.001;
    }
    return true;
  }

  /// Higher = keep. Breaks ties: isolated guest winds go first, dora last.
  double _keepValue(TableView v, int k, List<int> c) {
    var x = 0.0;
    if (k >= 27) {
      x = isYakuhai(v, v.seat, k) ? 0.6 : 0.1;
      if (c[k] >= 2) x += 1;
    } else {
      final pos = k % 9;
      x = (pos == 0 || pos == 8) ? 0.3 : (pos == 1 || pos == 7 ? 0.5 : 0.7);
      for (final d in [-2, -1, 1, 2]) {
        final n = pos + d;
        if (n >= 0 && n <= 8 && c[k + d] > 0) x += d.abs() == 1 ? 0.3 : 0.15;
      }
      if (c[k] >= 2) x += 0.4;
    }
    if (doraKinds(v).contains(k)) x += 0.8;
    return x;
  }

  /// Ankan and shouminkan when they keep the hand as fast and nobody threatens.
  Command? _kan(
    TableView v,
    List<Command> legal,
    List<Option> options,
    Danger danger,
  ) {
    final kans = legal.whereType<Kan>().toList();
    if (kans.isEmpty || level == BotLevel.beginner) return null;
    final bestS = options.map((o) => o.shanten).reduce(min);
    for (final k in kans) {
      final c = kindCounts(v.hand);
      final shouminkan = v.melds[v.seat].any(
        (m) => m.type == MeldType.pon && m.kind == k.kind,
      );
      if (shouminkan) {
        c[k.kind]--;
        if (!_ev || danger.totalThreat > 0.5) continue;
      } else {
        c[k.kind] -= 4;
      }
      if (v.isRiichi(v.seat) || shanten(c) <= bestS) return k;
    }
    return null;
  }

  // --- claims --------------------------------------------------------------

  Command _claim(TableView v, List<Command> legal) {
    final pass = legal.firstWhere((c) => c is Pass);
    final calls = legal
        .where((c) => c is Pon || c is Chi || c is Daiminkan)
        .toList();
    if (calls.isEmpty) return pass;
    final c13 = kindCounts(v.hand);
    final before = shanten(c13);
    final riichiOut = v.riichiAt.any((r) => r != null);
    final called = v.discards.last.tile;

    Command? best;
    var bestS = before;
    for (final call in calls) {
      if (call is Daiminkan) continue; // ponytail: bots never daiminkan
      final used = switch (call) {
        Pon(:final tiles) || Chi(:final tiles) => tiles,
        _ => const <Tile>[],
      };
      final rest = [...v.hand];
      for (final t in used) {
        rest.remove(t);
      }
      // Best shanten after the forced discard.
      var s = 99;
      for (final t in rest.toSet()) {
        final r = [...rest]..remove(t);
        s = min(s, shanten(kindCounts(r)));
      }
      final yakuhaiPon = call is Pon && isYakuhai(v, v.seat, called.kind);
      final ok = switch (level) {
        BotLevel.beginner => s < before && _rng.nextInt(2) == 0,
        BotLevel.intermediate => yakuhaiPon,
        // Yakuhai pon, or a call that keeps a yaku and gets close to tenpai
        // on a hand worth it (dora, or already open), unless a riichi is out
        // and the hand is still slow.
        _ =>
          s < before &&
              !(riichiOut && s >= 1) &&
              (yakuhaiPon ||
                  s <= p.callShanten &&
                      _openYakuPath(v, rest, extra: [...used, called]) &&
                      (v.melds[v.seat].any((m) => m.isOpen) ||
                          doraCount([...v.hand, called], doraKinds(v)) >=
                              p.callDora)),
      };
      if (ok && s <= bestS) {
        best = call;
        bestS = s;
      }
    }
    return best ?? pass;
  }

  /// Whether an open hand made of [tiles] (+ [extra] about to be melded) and
  /// the seat's melds can still have a yaku: tanyao, yakuhai, honitsu/chinitsu
  /// or toitoi.
  bool _openYakuPath(
    TableView v,
    List<Tile> tiles, {
    List<Tile> extra = const [],
  }) {
    final melds = v.melds[v.seat];
    final all = [...tiles, ...extra, for (final m in melds) ...m.tiles];
    final kinds = all.map((t) => t.kind).toList();
    if (kinds.every((k) => !isTerminalOrHonor(k))) return true;
    final c = kindCounts(all);
    for (var k = 27; k < 34; k++) {
      if (isYakuhai(v, v.seat, k) && c[k] >= 2) return true;
    }
    final suits = {
      for (final k in kinds)
        if (k < 27) k ~/ 9,
    };
    if (suits.length <= 1) return true;
    final pairsOrBetter = c.where((n) => n >= 2).length;
    final noRuns = melds.every((m) => m.type != MeldType.chi);
    return noRuns && pairsOrBetter >= 4;
  }
}

/// A candidate discard and how the bot rated it.
class Option {
  Option(this.discard, this.hand13, this.shanten, this.ukeire, this.risk);

  final Discard discard;
  final List<Tile> hand13;
  final int shanten;
  final int ukeire;
  final double risk;
  double futureRisk = 0;
  double winP = 0;
  double value = 0;

  /// Expert only: two-step acceptance, see [ukeire2].
  int? ukeire2;

  /// Expert only: expected points via the next tenpai, see `_lookahead`.
  double? lookahead;
  double score = 0;
}

/// Tunable weights of the expected-value bots. [BotParams.expert] comes from
/// `tool/tune.dart` (self-play coordinate search against the defaults).
class BotParams {
  const BotParams({
    this.riichiDraws = 2.0,
    this.damaDraws = 2.2,
    this.riichiFutureRisk = 600,
    this.stayRisk = 400,
    this.ukeireWeight = 8,
    this.followWeight = 0,
    this.tenpaiValueWeight = 0.05,
    this.valueWeight = 0.01,
    this.riskWeight = 0.1,
    this.foldThreat = 0.6,
    this.foldCost = 720,
    this.foldTenpai = 0.4,
    this.foldOneAway = 1.2,
    this.callDora = 2,
    this.waitSamples = 0,
    this.placement = false,
    this.lookahead = false,
    this.callShanten = 1,
    this.riichiRule = false,
    this.riichiMinLive = 1,
    this.worlds = 0,
    this.worldCandidates = 3,
    this.worldMargin = 150,
    this.pushFoldWorlds = 0,
    this.pushFoldZ = 2,
  });

  /// Tiles seen per remaining turn that could hit the wait, in riichi or dama.
  final double riichiDraws, damaDraws;

  /// Cost per threat of being locked into riichi.
  final double riichiFutureRisk;

  /// Cost per threat and shanten of staying in with a slow hand.
  final double stayRisk;

  /// Attack score weights.
  final double ukeireWeight, followWeight, tenpaiValueWeight, valueWeight;
  final double riskWeight;

  /// Folding: minimum threat of one opponent, expected loss per unit of
  /// total threat, and the attack/defence ratios below which we fold.
  final double foldThreat, foldCost, foldTenpai, foldOneAway;

  /// Dora needed to open a hand without yakuhai.
  final int callDora;

  /// Expert only: sampled tenpai hands per threatening opponent (0 = the
  /// suji/kabe table).
  final int waitSamples;

  /// Scale win values and deal-in costs by their effect on the final rank
  /// ([PlacementScale]) instead of raw points.
  final bool placement;

  /// Expert only: value-aware ranking one step from tenpai.
  final bool lookahead;

  /// Highest shanten after a non-yakuhai call that still makes it worth it.
  final int callShanten;

  /// Expert: riichi by rule instead of by the EV estimate ([HeuristicBot]).
  final bool riichiRule;

  /// Live wait tiles at or below which the rule stays dama.
  final int riichiMinLive;

  /// Expert: sampled worlds per decision for full rollouts (0 = off), how
  /// many of the heuristic's best discards they compare, and the points by
  /// which another discard must beat the heuristic's pick.
  final int worlds, worldCandidates;
  final double worldMargin;

  /// Expert: sampled worlds for push-or-fold decisions (0 = heuristic).
  final int pushFoldWorlds;

  /// Standard errors by which the worlds must beat the heuristic's call.
  final double pushFoldZ;

  /// Measured best against advanced: +0.030 ± 0.014 mean rank over 4000
  /// paired games (docs/EXPERT_BOT.md).
  static const expert = BotParams(
    placement: true,
    pushFoldWorlds: 24,
    pushFoldZ: 1.5,
  );

  static const names = [
    'riichiDraws',
    'damaDraws',
    'riichiFutureRisk',
    'stayRisk',
    'ukeireWeight',
    'followWeight',
    'tenpaiValueWeight',
    'valueWeight',
    'riskWeight',
    'foldThreat',
    'foldCost',
    'foldTenpai',
    'foldOneAway',
    'callDora',
  ];

  List<double> toList() => [
    riichiDraws,
    damaDraws,
    riichiFutureRisk,
    stayRisk,
    ukeireWeight,
    followWeight,
    tenpaiValueWeight,
    valueWeight,
    riskWeight,
    foldThreat,
    foldCost,
    foldTenpai,
    foldOneAway,
    callDora.toDouble(),
  ];

  factory BotParams.fromList(List<double> x) => BotParams(
    riichiDraws: x[0],
    damaDraws: x[1],
    riichiFutureRisk: x[2],
    stayRisk: x[3],
    ukeireWeight: x[4],
    followWeight: x[5],
    tenpaiValueWeight: x[6],
    valueWeight: x[7],
    riskWeight: x[8],
    foldThreat: x[9],
    foldCost: x[10],
    foldTenpai: x[11],
    foldOneAway: x[12],
    callDora: x[13].round(),
  );

  @override
  String toString() =>
      [for (final (i, n) in names.indexed) '$n: ${toList()[i]}'].join(', ');
}
