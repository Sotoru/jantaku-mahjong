import 'events.dart';
import 'kyoku.dart';
import 'rng.dart';
import 'rules.dart';

enum GameLength {
  /// East round only.
  tonpuusen(1),

  /// East and South rounds.
  hanchan(2);

  const GameLength(this.rounds);
  final int rounds;
}

/// Result of one hand as far as the game flow cares; payments come from
/// scoring (phase 2) and are applied by [Game.finishKyoku].
class KyokuResult {
  const KyokuResult({
    required this.scores,
    required this.dealerKeeps,
    required this.sticksTaken,
  });

  final List<int> scores;

  /// Renchan: the dealer won or was tenpai at the draw.
  final bool dealerKeeps;

  /// A winner collected the riichi sticks on the table.
  final bool sticksTaken;
}

/// The sequence of hands that makes a game: dealer rotation, honba, round
/// wind and the end condition. Each hand's seed comes from the game seed.
class Game {
  Game({
    required this.seed,
    this.length = GameLength.tonpuusen,
    this.rules = const Rules(),
  }) : _seeds = Rng(seed);

  final int seed;
  final GameLength length;
  final Rules rules;
  final Rng _seeds;

  int dealer = 0;
  int roundWind = 0;
  int honba = 0;
  int riichiSticks = 0;
  List<int> scores = const [25000, 25000, 25000, 25000];
  bool over = false;
  final kyokuSetups = <KyokuSetup>[];

  /// Starts the next hand. The caller plays it and reports with [finishKyoku].
  Kyoku nextKyoku({bool Function(WinInfo)? canWin}) {
    if (over) throw StateError('game over');
    final setup = KyokuSetup(
      seed: _seeds.nextUint32(),
      dealer: dealer,
      roundWind: roundWind,
      honba: honba,
      riichiSticks: riichiSticks,
      scores: scores,
      rules: rules,
    );
    kyokuSetups.add(setup);
    return canWin == null ? Kyoku(setup) : Kyoku(setup, canWin: canWin);
  }

  void finishKyoku(KyokuResult r) {
    scores = [...r.scores];
    riichiSticks = r.sticksTaken ? 0 : riichiSticks + _sticksPlacedLastHand(r);
    if (r.dealerKeeps) {
      honba++;
    } else {
      honba = r.sticksTaken ? 0 : honba + 1;
      dealer = (dealer + 1) % 4;
      if (dealer == 0) roundWind++;
    }
    // ponytail: no sudden-death extension (West round) when nobody reaches 30000; add as a rule flag.
    over = scores.any((s) => s < 0) || roundWind >= length.rounds;
  }

  int _sticksPlacedLastHand(KyokuResult r) {
    final before = kyokuSetups.last.scores.fold(0, (a, b) => a + b);
    final after = r.scores.fold(0, (a, b) => a + b);
    return (before - after) ~/ 1000;
  }
}
