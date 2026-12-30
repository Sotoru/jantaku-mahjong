import 'package:jantaku_engine/jantaku_engine.dart';

import 'bot.dart';

/// Final standing of one game.
class GameRecord {
  GameRecord(this.scores, this.hands, this.stats);

  final List<int> scores;
  final int hands;

  /// Per seat, summed over the game's hands.
  final List<SeatStats> stats;

  /// 1..4 per seat; ties go to the seat closer to the first dealer.
  List<int> get ranks {
    final order = [0, 1, 2, 3]
      ..sort((a, b) {
        final d = scores[b] - scores[a];
        return d != 0 ? d : a - b;
      });
    return [for (var s = 0; s < 4; s++) order.indexOf(s) + 1];
  }
}

/// Plays a whole game between four bots, each fed only its own redacted view.
GameRecord playGame(
  int seed,
  List<Bot> bots, {
  GameLength length = GameLength.tonpuusen,
  Rules rules = const Rules(),
}) {
  final game = Game(seed: seed, length: length, rules: rules);
  final stats = List.generate(4, (_) => SeatStats());
  var hands = 0;
  while (!game.over) {
    final k = game.nextKyoku();
    hands++;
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
    while (!k.ended) {
      for (final s in k.pendingSeats) {
        if (k.ended) break;
        final legal = k.legal(s);
        if (legal.isEmpty) continue;
        k.apply(bots[s].decide(views[s], legal));
        feed();
      }
      if (++steps > 2000) throw StateError('hand did not end, seed $seed');
    }
    for (final st in stats) {
      st.hands++;
    }
    for (final e in k.events) {
      switch (e) {
        case RiichiAccepted(:final seat):
          stats[seat].riichi++;
        case Called(:final seat, :final meld)
            when meld.isOpen && meld.type != MeldType.shouminkan:
          stats[seat].calls++;
        case HandWon(:final wins, :final deltas):
          for (final w in wins) {
            stats[w.seat].wins++;
            stats[w.seat].winPoints += deltas[w.seat];
            if (w.from case final f?) stats[f].dealIns++;
          }
        case ExhaustiveDraw(:final tenpaiHands):
          for (final s in tenpaiHands.keys) {
            stats[s].tenpaiAtDraw++;
          }
        default:
      }
    }
    game.finishKyoku(k.result!);
  }
  return GameRecord(game.scores, hands, stats);
}

class SeatStats {
  int hands = 0, wins = 0, dealIns = 0, riichi = 0, calls = 0;
  int tenpaiAtDraw = 0, winPoints = 0;

  void add(SeatStats o) {
    hands += o.hands;
    wins += o.wins;
    dealIns += o.dealIns;
    riichi += o.riichi;
    calls += o.calls;
    tenpaiAtDraw += o.tenpaiAtDraw;
    winPoints += o.winPoints;
  }

  String _pct(int n) => '${(100 * n / hands).toStringAsFixed(1)}%';

  @override
  String toString() =>
      'win ${_pct(wins)} (avg ${wins == 0 ? 0 : winPoints ~/ wins}), '
      'deal-in ${_pct(dealIns)}, riichi ${_pct(riichi)}, '
      'calls/hand ${(calls / hands).toStringAsFixed(2)}, '
      'tenpai at draw ${_pct(tenpaiAtDraw)}';
}
