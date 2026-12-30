import 'dart:math';

import 'package:jantaku_engine/jantaku_engine.dart';

import 'analysis.dart';
import 'bot.dart';
import 'danger.dart';

/// Why the tutor suggests a move. Data only: the app turns hints into
/// sentences in the player's language.
enum Hint {
  /// A win is on the table: take it.
  win,

  /// The best discard reaches tenpai.
  tenpai,

  /// The best discard keeps the most tiles that improve the hand.
  efficiency,

  /// The tile to cut has no neighbours to build with.
  isolated,

  /// Tenpai, but a wait is in our own river: ron is impossible.
  furiten,

  /// Tenpai with no yaku: only riichi (closed) or a tsumo-only yaku wins.
  noYaku,

  /// Declare riichi on this discard.
  riichi,

  /// Stay dama: the hand is worth enough, the wait is poor or the wall
  /// nearly gone.
  dama,

  /// Someone is likely tenpai and our hand is slow or cheap: defend.
  fold,

  /// Someone is likely tenpai but our hand is worth pushing.
  push,

  /// The suggested tile cannot deal in to any riichi (genbutsu).
  genbutsu,

  /// The suggested tile is suji against a riichi.
  suji,

  /// Call: a yakuhai pon gives a yaku.
  callYakuhai,

  /// Call: it keeps a yaku and brings the hand closer to tenpai.
  callSpeed,

  /// Pass: the call would leave the hand without a yaku.
  passNoYaku,

  /// Pass: the call does not speed the hand up enough.
  passSlow,

  /// Pass: a riichi is out and the hand is too slow to open.
  passDefend,

  /// A kan that keeps the hand as fast.
  kan,
}

/// One own-turn discard as the tutor rates it.
class Choice {
  Choice(
    this.discard, {
    required this.shanten,
    required this.ukeire,
    required this.waits,
    required this.dealIn,
  });

  final Discard discard;

  /// Shanten after the discard (0 = tenpai).
  final int shanten;

  /// Unseen tiles that would improve the hand.
  final int ukeire;

  /// Winning kinds when [shanten] is 0.
  final List<int> waits;

  /// Rough chance, 0..1, this tile deals in to someone likely tenpai.
  final double dealIn;
}

/// What the tutor would do now, and why.
class Advice {
  Advice({
    required this.best,
    required this.hints,
    required this.choices,
    required this.shanten,
    required this.threats,
  });

  final Command best;
  final List<Hint> hints;

  /// Own turn: every distinct discard, best first. Empty on a claim.
  final List<Choice> choices;

  /// Shanten of the hand as it stands (before this move).
  final int shanten;

  /// Opponents in riichi.
  final List<int> threats;

  Choice? choiceFor(Discard d) =>
      choices.where((c) => c.discard.tile.kind == d.tile.kind).firstOrNull;
}

enum Grade { best, good, inaccuracy, mistake }

/// How a played move compares with the tutor's advice.
class Verdict {
  Verdict(this.grade, this.played, this.advice);

  final Grade grade;
  final Command played;
  final Advice advice;
}

/// Explains moves from a player's own [TableView] only, so it is fair to use
/// in LAN games too.
// ponytail: advises as the advanced bot, which is deterministic and whose
// heuristics can be put into words; the expert's sampled worlds cannot.
class Tutor {
  final _bot = HeuristicBot(BotLevel.advanced);

  Advice advise(TableView v, List<Command> legal) {
    final threats = [
      for (var s = 0; s < 4; s++)
        if (s != v.seat && v.isRiichi(s)) s,
    ];
    final best = _bot.decide(v, legal);
    if (legal.any((c) => c is Pass)) return _claim(v, legal, best, threats);

    final (:options, :folded) = _bot.rank(v, legal);
    final danger = Danger(v, kindCounts(unseenTiles(v)));
    final choices = _distinct(v, options, danger);
    final now = shanten(kindCounts(v.hand));
    final hints = <Hint>[];
    if (best is Tsumo) {
      hints.add(Hint.win);
    } else if (best is Kan) {
      hints.add(Hint.kan);
    } else if (best is Discard) {
      final c = choices.firstWhere(
        (c) => c.discard.tile.kind == best.tile.kind,
      );
      if (threats.isNotEmpty || danger.totalThreat >= 1) {
        hints.add(folded ? Hint.fold : Hint.push);
      }
      if (folded || threats.isNotEmpty) {
        if (_genbutsu(danger, threats, best.tile.kind)) {
          hints.add(Hint.genbutsu);
        } else if (_suji(danger, threats, best.tile.kind)) {
          hints.add(Hint.suji);
        }
      }
      if (!folded) {
        if (c.shanten == 0) {
          hints.add(Hint.tenpai);
          if (_furiten(v, c.waits)) hints.add(Hint.furiten);
          final hand13 = [...v.hand]..remove(best.tile);
          final dama = Tenpai.of(v, hand13, unseenTiles(v), riichi: false);
          if (!dama.anyYaku && !v.isRiichi(v.seat)) hints.add(Hint.noYaku);
          final canRiichi = legal.any((x) => x is Discard && x.riichi);
          if (canRiichi) hints.add(best.riichi ? Hint.riichi : Hint.dama);
        } else {
          hints.add(Hint.efficiency);
        }
        if (_isolated(v.hand, best.tile.kind)) hints.add(Hint.isolated);
      }
    }
    return Advice(
      best: best,
      hints: hints,
      choices: choices,
      shanten: now,
      threats: threats,
    );
  }

  Verdict judge(Advice a, Command played) {
    final best = a.best;
    Grade grade;
    if (played == best) {
      grade = Grade.best;
    } else if (best is Tsumo || best is Ron) {
      grade = Grade.mistake;
    } else if (played is Discard && best is Discard) {
      grade = _gradeDiscard(a, played, best);
    } else {
      // Calls, passes and kans are judgement calls: a different one is
      // worth a second look, not a scolding.
      grade = Grade.inaccuracy;
    }
    return Verdict(grade, played, a);
  }

  Grade _gradeDiscard(Advice a, Discard played, Discard best) {
    final p = a.choiceFor(played), b = a.choiceFor(best);
    if (p == null || b == null) return Grade.inaccuracy;
    if (played.tile.kind == best.tile.kind) {
      // Same tile, riichi or not differs.
      return played.riichi == best.riichi ? Grade.best : Grade.inaccuracy;
    }
    if (a.hints.contains(Hint.fold)) {
      if (p.dealIn <= b.dealIn + 0.01) return Grade.good;
      return p.dealIn > b.dealIn + 0.05 ? Grade.mistake : Grade.inaccuracy;
    }
    if (p.shanten > b.shanten) return Grade.mistake;
    if (a.threats.isNotEmpty && p.dealIn > b.dealIn + 0.08) {
      return Grade.inaccuracy;
    }
    if (p.ukeire >= b.ukeire * 0.85) return Grade.good;
    return p.ukeire >= b.ukeire * 0.6 ? Grade.inaccuracy : Grade.mistake;
  }

  Advice _claim(
    TableView v,
    List<Command> legal,
    Command best,
    List<int> threats,
  ) {
    final now = shanten(kindCounts(v.hand));
    final hints = <Hint>[];
    final called = v.discards.last.tile;
    if (best is Ron) {
      hints.add(Hint.win);
    } else if (best is Pon && isYakuhai(v, v.seat, called.kind)) {
      hints.add(Hint.callYakuhai);
    } else if (best is Pon || best is Chi) {
      hints.add(Hint.callSpeed);
    } else if (legal.any((c) => c is Pon || c is Chi)) {
      final call = legal.firstWhere((c) => c is Pon || c is Chi);
      final used = switch (call) {
        Pon(:final tiles) || Chi(:final tiles) => tiles,
        _ => const <Tile>[],
      };
      final rest = [...v.hand];
      for (final t in used) {
        rest.remove(t);
      }
      if (threats.isNotEmpty && now >= 2) {
        hints.add(Hint.passDefend);
      } else if (!openYakuPath(v, rest, extra: [...used, called])) {
        hints.add(Hint.passNoYaku);
      } else {
        hints.add(Hint.passSlow);
      }
    }
    return Advice(
      best: best,
      hints: hints,
      choices: const [],
      shanten: now,
      threats: threats,
    );
  }

  /// One choice per kind, riichi or not, in the bot's order.
  List<Choice> _distinct(TableView v, List<Option> ranked, Danger danger) {
    final seen = <int>{};
    final out = <Choice>[];
    for (final o in ranked) {
      if (!seen.add(o.discard.tile.kind)) continue;
      final k = o.discard.tile.kind;
      var safe = 1.0;
      for (var s = 0; s < 4; s++) {
        if (s == v.seat) continue;
        safe *= 1 - danger.threat(s) * danger.dealIn(s, k);
      }
      out.add(
        Choice(
          o.discard,
          shanten: o.shanten,
          ukeire: o.ukeire,
          waits: o.shanten == 0 ? waitKinds(kindCounts(o.hand13)) : const [],
          dealIn: max(0, 1 - safe),
        ),
      );
    }
    return out;
  }

  bool _genbutsu(Danger d, List<int> threats, int kind) =>
      threats.isNotEmpty &&
      threats.every((s) => d.safeAgainst(s).contains(kind));

  bool _suji(Danger d, List<int> threats, int kind) {
    if (kind >= 27 || threats.isEmpty) return false;
    final pos = kind % 9;
    return threats.every((s) {
      final safe = d.safeAgainst(s);
      final low = pos >= 3 && safe.contains(kind - 3);
      final high = pos <= 5 && safe.contains(kind + 3);
      return pos <= 2 ? high : (pos >= 6 ? low : low && high);
    });
  }

  bool _furiten(TableView v, List<int> waits) {
    final mine = {for (final d in v.river(v.seat)) d.tile.kind};
    return waits.any(mine.contains);
  }

  /// No copy of the kind besides this one, and nothing within two in suit.
  bool _isolated(List<Tile> hand, int kind) {
    final c = kindCounts(hand);
    if (c[kind] > 1) return false;
    if (kind >= 27) return true;
    final pos = kind % 9;
    for (final d in [-2, -1, 1, 2]) {
      final n = pos + d;
      if (n >= 0 && n <= 8 && c[kind + d] > 0) return false;
    }
    return true;
  }
}
