import 'package:jantaku_engine/jantaku_engine.dart';

import 'analysis.dart';

enum PuzzleKind {
  /// 13 tiles in tenpai: pick every winning kind.
  waits,

  /// 14 tiles: pick the most efficient discard.
  discard,

  /// A finished hand won by ron: pick what it is worth.
  score,

  /// An opponent is in riichi: pick a tile that cannot deal in.
  defense,
}

enum PuzzleLevel { easy, medium, hard }

/// One exercise, built from a seed so it can be shared or replayed. The
/// answer is checked here; the app only renders it.
class Puzzle {
  Puzzle._(
    this.kind,
    this.level,
    this.seed, {
    required this.hand,
    this.win,
    this.river = const [],
    this.dealer = false,
    this.riichi = false,
    this.dora = const [],
    this.choices = const [],
    required this.answer,
    this.score,
  });

  final PuzzleKind kind;
  final PuzzleLevel level;
  final int seed;

  /// Sorted; for [PuzzleKind.score] without the winning tile.
  final List<Tile> hand;
  final Tile? win;

  /// [PuzzleKind.defense]: the riichi player's discards, the last sideways.
  final List<Tile> river;

  /// [PuzzleKind.score]: context of the win.
  final bool dealer, riichi;
  final List<Tile> dora;

  /// [PuzzleKind.score]: points to choose from.
  final List<int> choices;

  /// Correct kinds ([waits], [discard], [defense]) or points ([score]).
  /// [waits] needs exactly this set; the others accept any one of it.
  final Set<int> answer;

  /// [PuzzleKind.score]: the full breakdown, for the explanation.
  final Score? score;

  bool check(Set<int> picked) => kind == PuzzleKind.waits
      ? picked.length == answer.length && picked.containsAll(answer)
      : picked.length == 1 && answer.contains(picked.single);

  /// [PuzzleKind.discard]: shanten and useful tiles after each kind cut.
  Map<int, ({int shanten, int ukeire})> get discardTable {
    final c = kindCounts(hand);
    final unseen = [for (var k = 0; k < 34; k++) 4 - c[k]];
    return {
      for (final k in {for (final t in hand) t.kind})
        k: () {
          c[k]--;
          final s = shanten(c);
          final r = (shanten: s, ukeire: ukeire(c, unseen, s));
          c[k]++;
          return r;
        }(),
    };
  }

  factory Puzzle.generate(PuzzleKind kind, PuzzleLevel level, int seed) {
    final r = Rng(seed * 4 + kind.index);
    for (var attempt = 0; ; attempt++) {
      final p = switch (kind) {
        PuzzleKind.waits => _waits(level, seed, r),
        PuzzleKind.discard => _discard(level, seed, r),
        PuzzleKind.score => _score(level, seed, r),
        PuzzleKind.defense => _defense(level, seed, r),
      };
      if (p != null) return p;
      if (attempt > 20000) throw StateError('no puzzle for $kind $seed');
    }
  }

  // --- generators ----------------------------------------------------------

  /// Waits get harder with fewer suits: hard hands are one suit (chinitsu
  /// shapes with many waits).
  static Puzzle? _waits(PuzzleLevel level, int seed, Rng r) {
    final suits = switch (level) {
      PuzzleLevel.easy => [0, 1, 2],
      PuzzleLevel.medium => [r.nextInt(3), r.nextInt(3)],
      PuzzleLevel.hard => [r.nextInt(3)],
    };
    final full = _completeHand(r, suits, honors: level == PuzzleLevel.easy);
    if (full == null) return null;
    full.removeAt(r.nextInt(14));
    final waits = waitKinds(kindCounts(full));
    final want = switch (level) {
      PuzzleLevel.easy => waits.length <= 2,
      PuzzleLevel.medium => waits.length >= 2 && waits.length <= 3,
      PuzzleLevel.hard => waits.length >= 3,
    };
    if (waits.isEmpty || !want) return null;
    return Puzzle._(
      PuzzleKind.waits,
      level,
      seed,
      hand: full..sort(_byId),
      answer: waits.toSet(),
    );
  }

  /// Near-tenpai hand where one cut is clearly best: lowest shanten, then
  /// most useful tiles (all tiles not in hand count as unseen).
  static Puzzle? _discard(PuzzleLevel level, int seed, Rng r) {
    final suits = level == PuzzleLevel.hard
        ? [r.nextInt(3), r.nextInt(3)]
        : [0, 1, 2];
    final full = _completeHand(r, suits, honors: true);
    if (full == null) return null;
    // Swap one or two tiles for random ones: 1-2 shanten with a choice.
    final pool = _poolWithout(full);
    final swaps = level == PuzzleLevel.easy ? 2 : 3;
    for (var i = 0; i < swaps; i++) {
      full[r.nextInt(14)] = pool.removeAt(r.nextInt(pool.length));
    }
    final p = Puzzle._(
      PuzzleKind.discard,
      level,
      seed,
      hand: full..sort(_byId),
      answer: const {},
    );
    final table = p.discardTable;
    final s = table.values
        .map((e) => e.shanten)
        .reduce((a, b) => a < b ? a : b);
    if (s > 2) return null;
    final atS = {
      for (final e in table.entries)
        if (e.value.shanten == s) e.key: e.value.ukeire,
    };
    final top = atS.values.reduce((a, b) => a > b ? a : b);
    final best = {
      for (final e in atS.entries)
        if (e.value == top) e.key,
    };
    // A puzzle needs a lesson: some other cut must look plausible.
    final runnerUp = atS.values
        .where((u) => u < top)
        .fold(0, (a, b) => a > b ? a : b);
    final gap = top - runnerUp;
    final want = switch (level) {
      PuzzleLevel.easy => gap >= 8,
      PuzzleLevel.medium => gap >= 4,
      PuzzleLevel.hard => gap >= 2 && gap <= 8,
    };
    if (best.length > 2 || atS.length < 3 || !want) return null;
    return Puzzle._(
      PuzzleKind.discard,
      level,
      seed,
      hand: p.hand,
      answer: best,
    );
  }

  /// A closed hand won by ron, with riichi on medium and hard, and dealer on
  /// hard. Distractors are other plausible values.
  static Puzzle? _score(PuzzleLevel level, int seed, Rng r) {
    final full = _completeHand(r, [0, 1, 2], honors: true);
    if (full == null) return null;
    final win = full.removeAt(r.nextInt(14));
    final riichi = level != PuzzleLevel.easy;
    final dealer = level == PuzzleLevel.hard;
    final pool = _poolWithout([...full, win]);
    final dora = [pool[r.nextInt(pool.length)]];
    final s = scoreWin(
      WinInfo(
        seat: dealer ? 0 : 1,
        tile: win,
        from: dealer ? 1 : 0,
        hand: [...full, win]..sort(_byId),
        melds: const [],
        riichi: riichi,
        doubleRiichi: false,
        ippatsu: false,
        haitei: false,
        houtei: false,
        rinshan: false,
        chankan: false,
        tenhou: false,
        chiihou: false,
      ),
      ScoreContext(
        seatWind: dealer ? 0 : 1,
        roundWind: 0,
        doraIndicators: dora,
      ),
    );
    if (!s.hasYaku || s.yakumanLevel > 0) return null;
    if (level == PuzzleLevel.easy && s.han > 3) return null;
    int ron(int base) => payments(
      winner: dealer ? 0 : 1,
      from: dealer ? 1 : 0,
      dealer: 0,
      basePoints: base,
      honba: 0,
    )[dealer ? 1 : 0];
    final right = ron(s.basePoints);
    final wrong = <int>{
      for (final (h, f) in [
        (s.han - 1, s.fu),
        (s.han + 1, s.fu),
        (s.han, s.fu + 10),
        (s.han, s.fu - 10),
        (s.han + 2, s.fu),
      ])
        if (h >= 1 && f >= 20) ron(basePoints(h, f).$1),
      // Paid as the other kind of seat.
      payments(
        winner: dealer ? 1 : 0,
        from: 2,
        dealer: 0,
        basePoints: s.basePoints,
        honba: 0,
      )[2],
    }..remove(right);
    if (wrong.length < 3) return null;
    final rest = wrong.toList();
    r.shuffle(rest);
    final options = [right, ...rest.take(3)];
    r.shuffle(options);
    return Puzzle._(
      PuzzleKind.score,
      level,
      seed,
      hand: full..sort(_byId),
      win: win,
      dealer: dealer,
      riichi: riichi,
      dora: dora,
      choices: options,
      answer: {right},
      score: s,
    );
  }

  /// The riichi river holds some of our tiles (genbutsu). Hard puzzles have
  /// a single safe kind among many tempting ones.
  static Puzzle? _defense(PuzzleLevel level, int seed, Rng r) {
    final deck = [for (var i = 0; i < 136; i++) Tile(i)];
    r.shuffle(deck);
    final hand = deck.sublist(0, 14)..sort(_byId);
    final riverLen = 6 + r.nextInt(6);
    final river = deck.sublist(14, 14 + riverLen);
    final safe = {for (final t in river) t.kind}
        .intersection({for (final t in hand) t.kind});
    final want = switch (level) {
      PuzzleLevel.easy => safe.length >= 2 && safe.length <= 4,
      PuzzleLevel.medium => safe.length == 2,
      PuzzleLevel.hard => safe.length == 1,
    };
    if (!want) return null;
    return Puzzle._(
      PuzzleKind.defense,
      level,
      seed,
      hand: hand,
      river: river,
      answer: safe,
    );
  }

  // --- helpers -------------------------------------------------------------

  static int _byId(Tile a, Tile b) => a.id - b.id;

  static List<Tile> _poolWithout(List<Tile> used) {
    final ids = {for (final t in used) t.id};
    return [
      for (var i = 0; i < 136; i++)
        if (!ids.contains(i)) Tile(i),
    ];
  }

  /// Four sets and a pair from [suits] (and honors), real tiles, no kind
  /// over four copies; null when the draw runs out.
  static List<Tile>? _completeHand(
    Rng r,
    List<int> suits, {
    required bool honors,
  }) {
    final left = List.filled(34, 4);
    final kinds = <int>[];
    bool allowed(int k) => k >= 27 ? honors : suits.contains(k ~/ 9);
    int? pick(bool Function(int) ok) {
      for (var t = 0; t < 60; t++) {
        final k = r.nextInt(34);
        if (allowed(k) && ok(k)) return k;
      }
      return null;
    }

    final pair = pick((k) => left[k] >= 2);
    if (pair == null) return null;
    left[pair] -= 2;
    kinds.addAll([pair, pair]);
    for (var s = 0; s < 4; s++) {
      if (r.nextInt(3) > 0) {
        final k = pick(
          (k) =>
              k < 27 &&
              k % 9 <= 6 &&
              left[k] > 0 &&
              left[k + 1] > 0 &&
              left[k + 2] > 0,
        );
        if (k != null) {
          for (var d = 0; d < 3; d++) {
            left[k + d]--;
            kinds.add(k + d);
          }
          continue;
        }
      }
      final k = pick((k) => left[k] >= 3);
      if (k == null) return null;
      left[k] -= 3;
      kinds.addAll([k, k, k]);
    }
    // Real copies: plain ones first, a red five now and then.
    final used = <int>{};
    return [
      for (final k in kinds)
        () {
          final copies = k < 27 && k % 9 == 4 && r.nextInt(4) == 0
              ? [0, 1, 2, 3]
              : [1, 2, 3, 0];
          final c = copies.firstWhere((c) => !used.contains(k * 4 + c));
          used.add(k * 4 + c);
          return Tile(k * 4 + c);
        }(),
    ];
  }
}
