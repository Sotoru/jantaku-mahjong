import 'dart:math';

import 'package:jantaku_engine/jantaku_engine.dart';

import 'analysis.dart';
import 'danger.dart';
import 'monte_carlo.dart';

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

  /// [advanced] with Monte Carlo playouts for the top discards.
  expert,
}

abstract interface class Bot {
  Command decide(TableView view, List<Command> legal);
}

/// One bot for every level: the level switches features on.
class HeuristicBot implements Bot {
  HeuristicBot(this.level, {int seed = 0, this.playouts = 96, this.budget})
    : _rng = Rng(seed);

  final BotLevel level;

  /// Expert only: playouts per candidate discard.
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
    final danger = Danger(v, unseenK);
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

    if (_ev) _pushOrFold(v, options, danger);
    options.sort((a, b) => b.score.compareTo(a.score));
    if (level == BotLevel.expert) {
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
    final risk = danger.risk(d.tile.kind);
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
      winP = hitChance(tp.live, pool, turns * (riichi ? 2.0 : 2.2));
      value = tp.anyYaku ? tp.value : (closed ? tp.value * 0.3 : 0);
      if (o.discard.riichi) {
        // No folding after riichi: pay for every risky turn still to come.
        o.futureRisk = danger.totalThreat * 600 * min(1.0, turns / 6);
      }
    } else if (o.shanten < 6) {
      final perStep = hitChance(o.ukeire, pool, turns / o.shanten);
      winP = pow(perStep, o.shanten) * 0.45;
      final yaku = closed || _openYakuPath(v, o.hand13);
      final base = 1300 + 1200 * doraCount(o.hand13, dora);
      value = yaku ? base * (v.seat == v.dealer ? 1.5 : 1) : 0;
    }
    o.winP = winP;
    o.value = value;
    final threat = danger.totalThreat;
    // Each turn we stay in, the tile we must let go carries some risk.
    final staying = o.shanten <= 1 ? 0.0 : threat * 400 * o.shanten;
    return winP * value - o.risk - o.futureRisk - staying;
  }

  /// Attack score: speed first (shanten, then live tiles), then value.
  double _pushScore(TableView v, Option o) {
    var x = -o.shanten * 1000.0 + o.ukeire * 8;
    if (o.shanten == 0) {
      // Tenpai: rank waits by expected win, riichi only when it pays.
      x += o.winP * o.value / 20;
      if (o.discard.riichi) x -= o.futureRisk / 20;
    } else {
      x += o.value / 100;
    }
    return x - o.risk / 10;
  }

  /// Against a likely tenpai opponent, a hand that is slow or cheap folds:
  /// every option is re-scored by deal-in risk alone.
  void _pushOrFold(TableView v, List<Option> options, Danger danger) {
    final threat = danger.totalThreat;
    final strongest = [for (var o = 0; o < 4; o++) danger.threat(o)]
        .reduce(max);
    if (strongest < 0.6) return;
    final best = options.reduce((a, b) => a.score >= b.score ? a : b);
    final attack = best.winP * best.value;
    final defend = threat * 0.12 * 6000;
    final fold = switch (best.shanten) {
      0 => attack < defend * 0.4,
      1 => attack < defend * 1.2,
      _ => true,
    };
    if (!fold) return;
    for (final o in options) {
      o.score = -o.risk * 10 - o.shanten * 0.1 + o.ukeire * 0.001;
    }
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
                  s <= 1 &&
                      _openYakuPath(v, rest, extra: [...used, called]) &&
                      (v.melds[v.seat].any((m) => m.isOpen) ||
                          doraCount([...v.hand, called], doraKinds(v)) >= 2)),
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
  double score = 0;
}
