import 'commands.dart';
import 'events.dart';
import 'meld.dart';
import 'rng.dart';
import 'game.dart';
import 'rules.dart';
import 'scoring.dart';
import 'shanten.dart';
import 'shape.dart';
import 'tile.dart';

/// One discard in a river.
class RiverTile {
  RiverTile(this.tile, {required this.tsumogiri, required this.riichi});

  final Tile tile;
  final bool tsumogiri;
  final bool riichi;

  /// Taken by another player's call; still counts for furiten.
  bool calledAway = false;
}

enum _ClaimKind { discard, chankan, kokushiAnkan }

class _Claim {
  _Claim(this.kind, this.from, this.tile);

  final _ClaimKind kind;
  final int from;
  final Tile tile;
  final options = <int, List<Command>>{};
  final responses = <int, Command>{};
}

/// One hand (kyoku), from the deal to a win or an exhaustive draw.
///
/// Event-sourced: `Kyoku(setup)` plus the same commands always produce the
/// same events, so `setup` + `commands` is a complete replay.
///
/// Wall layout: `wall[0..121]` is the live wall, drawn from the front;
/// `wall[122..135]` is the dead wall (rinshan from 135 down, dora indicators
/// at 131, 129, ..., ura indicators at 130, 128, ...).
class Kyoku {
  Kyoku(this.setup) {
    final w =
        setup.wall ?? (List.generate(136, (i) => i)..shuffleWith(setup.seed));
    if (w.length != 136 ||
        w.toSet().length != 136 ||
        w.any((id) => id < 0 || id > 135)) {
      throw ArgumentError('wall must be a permutation of 0..135');
    }
    _wall = [for (final id in w) Tile(id)];
    _scores = [...setup.scores];
    for (var i = 0; i < 4; i++) {
      hands[(setup.dealer + i) % 4].addAll(_wall.sublist(13 * i, 13 * i + 13));
    }
    for (final h in hands) {
      _sort(h);
    }
    _drawPtr = 52;
    _emit(
      KyokuStarted(setup, [
        for (final h in hands) [...h],
      ], doraIndicators.first),
    );
    _draw(setup.dealer, rinshan: false);
  }

  final KyokuSetup setup;

  /// A complete shape is a legal win only with at least one yaku.
  bool canWin(WinInfo w) => scoreWin(w, _context(w.seat, const [])).hasYaku;

  ScoreContext _context(int seat, List<Tile> ura) => ScoreContext(
    seatWind: (seat - setup.dealer) % 4,
    roundWind: setup.roundWind,
    doraIndicators: doraIndicators,
    uraIndicators: ura,
  );

  /// Outcome for the game flow; null until the hand ends.
  KyokuResult? result;

  late final List<Tile> _wall;
  late final List<int> _scores;
  final hands = List.generate(4, (_) => <Tile>[]);
  final melds = List.generate(4, (_) => <Meld>[]);
  final rivers = List.generate(4, (_) => <RiverTile>[]);
  final commands = <Command>[];
  final events = <Event>[];

  late int _drawPtr;
  int _kans = 0;
  int _rinshanDrawn = 0;
  int _doraCount = 1;
  bool _pendingDora = false;

  late int _turn;
  Tile? _lastDraw;
  bool _lastWasRinshan = false;
  bool _afterCall = false;
  List<int> _kuikae = const [];
  _Claim? _claim;
  bool _ended = false;

  final _riichi = List.filled(4, false);
  final _doubleRiichi = List.filled(4, false);
  final _ippatsu = List.filled(4, false);
  final _riichiFuriten = List.filled(4, false);
  final _tempFuriten = List.filled(4, false);
  final _hasDiscarded = List.filled(4, false);
  bool _interrupted = false;
  int? _pendingRiichi;

  int get turn => _turn;
  int get riichiSticks => setup.riichiSticks + _sticksThisHand;
  int _sticksThisHand = 0;
  bool get ended => _ended;
  List<int> get scores => List.unmodifiable(_scores);
  bool isRiichi(int seat) => _riichi[seat];

  int get _liveEnd => 122 - _kans;
  int get tilesLeft => _liveEnd - _drawPtr;

  List<Tile> get doraIndicators => [
    for (var i = 0; i < _doraCount; i++) _wall[131 - 2 * i],
  ];
  List<Tile> get _uraIndicators => [
    for (var i = 0; i < _doraCount; i++) _wall[130 - 2 * i],
  ];

  /// Seats that must act before the hand can continue.
  List<int> get pendingSeats => [
    for (var s = 0; s < 4; s++)
      if (legal(s).isNotEmpty) s,
  ];

  /// Legal commands for [seat], cached until the next [apply].
  List<Command> legal(int seat) => _legal[seat] ??= _computeLegal(seat);
  final _legal = List<List<Command>?>.filled(4, null);

  List<Command> _computeLegal(int seat) {
    if (_ended) return const [];
    final claim = _claim;
    if (claim != null) {
      return claim.responses.containsKey(seat)
          ? const []
          : claim.options[seat] ?? const [];
    }
    return seat == _turn ? _turnOptions(seat) : const [];
  }

  /// Applies a legal command and returns the events it produced.
  List<Event> apply(Command cmd) {
    if (!legal(cmd.seat).contains(cmd)) {
      throw ArgumentError('illegal command: $cmd');
    }
    commands.add(cmd);
    _legal.fillRange(0, 4, null);
    final start = events.length;
    if (_claim != null) {
      _respond(cmd);
    } else {
      switch (cmd) {
        case Discard():
          _discard(cmd);
        case Tsumo():
          _tsumo(cmd.seat);
        case Kan():
          _kan(cmd.seat, cmd.kind);
        default:
          throw StateError('unreachable');
      }
    }
    return events.sublist(start);
  }

  // --- own turn -----------------------------------------------------------

  List<Command> _turnOptions(int seat) {
    final hand = hands[seat];
    final out = <Command>[];
    if (_riichi[seat]) {
      out.add(Discard(seat, _lastDraw!));
    } else {
      for (final t in hand) {
        if (!_kuikae.contains(t.kind)) out.add(Discard(seat, t));
      }
      if (_canDeclareRiichi(seat) && shanten(kindCounts(hand)) <= 0) {
        final tenpaiAfter = <int, bool>{};
        for (final t in hand) {
          final ok = tenpaiAfter.putIfAbsent(
            t.kind,
            () => waitKinds(_bump(kindCounts(hand), t.kind, -1)).isNotEmpty,
          );
          if (ok) out.add(Discard(seat, t, riichi: true));
        }
      }
    }
    if (_afterCall) return out;
    if (isAgari(kindCounts(hand)) && canWin(_winInfo(seat, _lastDraw!, null))) {
      out.add(Tsumo(seat));
    }
    if (_kans < 4 && tilesLeft > 0) {
      final c = kindCounts(hand);
      for (var k = 0; k < 34; k++) {
        if (c[k] == 4 && (!_riichi[seat] || _riichiKanKeepsWaits(seat, k))) {
          out.add(Kan(seat, k));
        }
      }
      if (!_riichi[seat]) {
        for (final m in melds[seat]) {
          if (m.type == MeldType.pon && c[m.kind] > 0) {
            out.add(Kan(seat, m.kind));
          }
        }
      }
    }
    return out;
  }

  bool _canDeclareRiichi(int seat) =>
      melds[seat].every((m) => !m.isOpen) &&
      _scores[seat] >= 1000 &&
      tilesLeft >= 4;

  bool _riichiKanKeepsWaits(int seat, int kind) {
    if (_lastDraw!.kind != kind) return false;
    final before = _bump(kindCounts(hands[seat]), kind, -1);
    final after = _bump(kindCounts(hands[seat]), kind, -4);
    // ponytail: compares wait kinds only; strict rules also forbid changing the hand's reading.
    return _sameList(waitKinds(before), waitKinds(after));
  }

  void _discard(Discard cmd) {
    final seat = cmd.seat;
    final tsumogiri = _lastDraw == cmd.tile;
    hands[seat].remove(cmd.tile);
    final riichi = cmd.riichi;
    if (riichi) {
      _riichi[seat] = true;
      _doubleRiichi[seat] = !_hasDiscarded[seat] && !_interrupted;
      _pendingRiichi = seat;
    } else {
      _ippatsu[seat] = false;
    }
    if (_riichi[seat] &&
        !riichi &&
        isAgari(kindCounts([...hands[seat], cmd.tile]))) {
      _riichiFuriten[seat] = true; // passed on a tsumo in riichi
    }
    _hasDiscarded[seat] = true;
    _tempFuriten[seat] = false;
    rivers[seat].add(RiverTile(cmd.tile, tsumogiri: tsumogiri, riichi: riichi));
    _lastDraw = null;
    _afterCall = false;
    _kuikae = const [];
    _emit(Discarded(seat, cmd.tile, tsumogiri: tsumogiri, riichi: riichi));
    _flipPendingDora();
    _openClaim(_Claim(_ClaimKind.discard, seat, cmd.tile));
  }

  void _tsumo(int seat) {
    _flipPendingDora();
    _endWithWins([_winInfo(seat, _lastDraw!, null)]);
  }

  void _kan(int seat, int kind) {
    _flipPendingDora();
    final hand = hands[seat];
    final pon = melds[seat].where(
      (m) => m.type == MeldType.pon && m.kind == kind,
    );
    if (pon.isNotEmpty) {
      final old = pon.first;
      final added = hand.firstWhere((t) => t.kind == kind);
      hand.remove(added);
      final meld = Meld(
        MeldType.shouminkan,
        [...old.tiles, added]..sort((a, b) => a.id - b.id),
        called: old.called,
        from: old.from,
      );
      melds[seat][melds[seat].indexOf(old)] = meld;
      _registerKan(seat, meld);
      _pendingDora = true;
      _openClaim(_Claim(_ClaimKind.chankan, seat, added));
    } else {
      final tiles = hand.where((t) => t.kind == kind).toList();
      hand.removeWhere((t) => t.kind == kind);
      final meld = Meld(MeldType.ankan, tiles);
      melds[seat].add(meld);
      _registerKan(seat, meld);
      _revealDora();
      _openClaim(_Claim(_ClaimKind.kokushiAnkan, seat, tiles.first));
    }
  }

  void _registerKan(int seat, Meld meld) {
    _kans++;
    _lastDraw = null;
    _interrupted = true;
    _ippatsu.fillRange(0, 4, false);
    _emit(Called(seat, meld));
  }

  // --- claims --------------------------------------------------------------

  void _openClaim(_Claim claim) {
    final lastTile = tilesLeft == 0;
    for (var i = 1; i < 4; i++) {
      final s = (claim.from + i) % 4;
      final opts = <Command>[];
      if (_canRon(s, claim)) opts.add(Ron(s));
      if (claim.kind == _ClaimKind.discard && !lastTile && !_riichi[s]) {
        opts.addAll(_callOptions(s, claim.tile, chi: i == 1));
      }
      if (opts.isNotEmpty) claim.options[s] = [...opts, Pass(s)];
    }
    _claim = claim;
    if (claim.options.isEmpty) _resolveClaim();
  }

  bool _canRon(int seat, _Claim claim) {
    final c = kindCounts(hands[seat]);
    final k = claim.tile.kind;
    if (claim.kind == _ClaimKind.kokushiAnkan) {
      if (!isKokushi(_bump(c, k, 1))) return false;
    } else if (!isAgari(_bump(c, k, 1))) {
      return false;
    }
    if (_isFuriten(seat)) return false;
    return canWin(
      _winInfo(
        seat,
        claim.tile,
        claim.from,
        chankan: claim.kind == _ClaimKind.chankan,
      ),
    );
  }

  bool _isFuriten(int seat) {
    if (_riichiFuriten[seat] || _tempFuriten[seat]) return true;
    final waits = waitKinds(kindCounts(hands[seat]));
    return rivers[seat].any((r) => waits.contains(r.tile.kind));
  }

  List<Command> _callOptions(int seat, Tile tile, {required bool chi}) {
    final k = tile.kind;
    final byKind = <int, List<Tile>>{};
    for (final t in hands[seat]) {
      byKind.putIfAbsent(t.kind, () => []).add(t);
    }
    final same = byKind[k] ?? const <Tile>[];
    final out = <Command>[];
    if (same.length >= 2) {
      for (final pair in _variants(same, 2)) {
        if (_hasDiscardAfterCall(seat, pair, [k])) out.add(Pon(seat, pair));
      }
    }
    if (same.length == 3 && _kans < 4) out.add(Daiminkan(seat));
    if (chi && k < 27) {
      final pos = k % 9;
      for (final (a, b) in [(-2, -1), (-1, 1), (1, 2)]) {
        if (pos + a < 0 || pos + b > 8) continue;
        final ta = byKind[k + a], tb = byKind[k + b];
        if (ta == null || tb == null) continue;
        final banned = _kuikae4(k, [k + a, k + b]);
        for (final x in _variants(ta, 1)) {
          for (final y in _variants(tb, 1)) {
            final pair = [...x, ...y];
            if (_hasDiscardAfterCall(seat, pair, banned)) {
              out.add(Chi(seat, pair));
            }
          }
        }
      }
    }
    return out;
  }

  /// Distinct ways to pick [n] tiles of one kind: they differ only in red count.
  List<List<Tile>> _variants(List<Tile> tiles, int n) {
    final red = tiles.where((t) => t.isRed).toList();
    final plain = tiles.where((t) => !t.isRed).toList();
    return [
      for (var r = 0; r <= red.length && r <= n; r++)
        if (n - r <= plain.length) [...red.take(r), ...plain.take(n - r)],
    ];
  }

  bool _hasDiscardAfterCall(int seat, List<Tile> used, List<int> banned) =>
      hands[seat].any((t) => !used.contains(t) && !banned.contains(t.kind));

  void _respond(Command cmd) {
    final claim = _claim!;
    claim.responses[cmd.seat] = cmd;
    final ron = claim.responses.values.whereType<Ron>().isNotEmpty;
    final allIn = claim.options.keys.every(claim.responses.containsKey);
    // A ron outranks everything; with atamahane the first ronner settles it
    // once every seat before them has answered.
    if (allIn || (ron && _atamahaneDecided(claim))) _resolveClaim();
  }

  bool _atamahaneDecided(_Claim claim) {
    if (setup.rules.multiRon != MultiRon.atamahane) return false;
    for (var i = 1; i < 4; i++) {
      final s = (claim.from + i) % 4;
      if (!claim.options.containsKey(s)) continue;
      final r = claim.responses[s];
      if (r == null) return false;
      if (r is Ron) return true;
    }
    return false;
  }

  void _resolveClaim() {
    final claim = _claim!;
    _claim = null;
    final order = [for (var i = 1; i < 4; i++) (claim.from + i) % 4];
    final rons = [
      for (final s in order)
        if (claim.responses[s] is Ron) s,
    ];
    if (rons.isNotEmpty) {
      final winners = setup.rules.multiRon == MultiRon.atamahane
          ? rons.take(1)
          : rons;
      _endWithWins([
        for (final s in winners)
          _winInfo(
            s,
            claim.tile,
            claim.from,
            chankan: claim.kind == _ClaimKind.chankan,
          ),
      ]);
      return;
    }
    _markMissedWins(claim);
    if (claim.kind != _ClaimKind.discard) {
      _draw(claim.from, rinshan: true);
      return;
    }
    _acceptRiichi();
    final answers = [for (final s in order) claim.responses[s]];
    // Pon and kan outrank chi; only one seat can hold a pair of the tile.
    final caller =
        answers.firstWhere(
          (c) => c is Pon || c is Daiminkan,
          orElse: () => null,
        ) ??
        answers.firstWhere((c) => c is Chi, orElse: () => null);
    if (caller != null) {
      _call(caller, claim);
    } else if (tilesLeft == 0) {
      _exhaustiveDraw();
    } else {
      _draw((claim.from + 1) % 4, rinshan: false);
    }
  }

  /// Any seat whose hand this tile completes and that did not win becomes
  /// furiten until its next discard (for the rest of the hand in riichi),
  /// even when the win was illegal for lack of yaku.
  void _markMissedWins(_Claim claim) {
    for (var s = 0; s < 4; s++) {
      if (s == claim.from) continue;
      final c = _bump(kindCounts(hands[s]), claim.tile.kind, 1);
      final shape = claim.kind == _ClaimKind.kokushiAnkan
          ? isKokushi(c)
          : isAgari(c);
      if (!shape) continue;
      _tempFuriten[s] = true;
      if (_riichi[s]) _riichiFuriten[s] = true;
    }
  }

  void _acceptRiichi() {
    final s = _pendingRiichi;
    if (s == null) return;
    _pendingRiichi = null;
    _scores[s] -= 1000;
    _sticksThisHand++;
    _ippatsu[s] = true;
    _emit(RiichiAccepted(s));
  }

  void _call(Command cmd, _Claim claim) {
    final seat = cmd.seat;
    rivers[claim.from].last.calledAway = true;
    final used = switch (cmd) {
      Pon(:final tiles) || Chi(:final tiles) => tiles,
      _ => hands[seat].where((t) => t.kind == claim.tile.kind).toList(),
    };
    for (final t in used) {
      hands[seat].remove(t);
    }
    final type = switch (cmd) {
      Pon() => MeldType.pon,
      Chi() => MeldType.chi,
      _ => MeldType.daiminkan,
    };
    final meld = Meld(
      type,
      [...used, claim.tile]..sort((a, b) => a.id - b.id),
      called: claim.tile,
      from: claim.from,
    );
    melds[seat].add(meld);
    _interrupted = true;
    _ippatsu.fillRange(0, 4, false);
    _turn = seat;
    if (type == MeldType.daiminkan) {
      _kans++;
      _emit(Called(seat, meld));
      _pendingDora = true;
      _draw(seat, rinshan: true);
      return;
    }
    _emit(Called(seat, meld));
    _afterCall = true;
    _lastDraw = null;
    _kuikae = cmd is Chi
        ? _kuikae4(claim.tile.kind, [for (final t in cmd.tiles) t.kind])
        : [claim.tile.kind];
  }

  // --- drawing and ending --------------------------------------------------

  void _draw(int seat, {required bool rinshan}) {
    final Tile tile;
    if (rinshan) {
      tile = _wall[135 - _rinshanDrawn++];
    } else {
      tile = _wall[_drawPtr++];
    }
    _turn = seat;
    _lastDraw = tile;
    _lastWasRinshan = rinshan;
    _afterCall = false;
    hands[seat].add(tile);
    _sort(hands[seat]);
    _emit(Drew(seat, tile, rinshan: rinshan));
  }

  void _revealDora() {
    _doraCount++;
    _emit(DoraRevealed(doraIndicators.last));
  }

  // ponytail: open-kan dora flips on the next discard, kan or win (counts for rinshan tsumo).
  void _flipPendingDora() {
    if (!_pendingDora) return;
    _pendingDora = false;
    _revealDora();
  }

  WinInfo _winInfo(int seat, Tile tile, int? from, {bool chankan = false}) {
    final hand = from == null ? [...hands[seat]] : [...hands[seat], tile];
    _sort(hand);
    final noCalls = !_interrupted;
    return WinInfo(
      seat: seat,
      tile: tile,
      from: from,
      hand: hand,
      melds: [...melds[seat]],
      riichi: _riichi[seat] && !_doubleRiichi[seat],
      doubleRiichi: _doubleRiichi[seat],
      ippatsu: _ippatsu[seat],
      haitei: from == null && !_lastWasRinshan && tilesLeft == 0,
      houtei: from != null && !chankan && tilesLeft == 0,
      rinshan: from == null && _lastWasRinshan,
      chankan: chankan,
      tenhou:
          from == null &&
          noCalls &&
          !_hasDiscarded[seat] &&
          seat == setup.dealer,
      chiihou:
          from == null &&
          noCalls &&
          !_hasDiscarded[seat] &&
          seat != setup.dealer,
    );
  }

  void _endWithWins(List<WinInfo> wins) {
    _ended = true;
    final ura = wins.any((w) => w.riichi || w.doubleRiichi)
        ? _uraIndicators
        : <Tile>[];
    final scores = [for (final w in wins) scoreWin(w, _context(w.seat, ura))];
    final deltas = List<int>.filled(4, 0);
    for (final (i, w) in wins.indexed) {
      // With several rons, only the winner closest to the discarder's right
      // collects honba and sticks.
      final first = i == 0;
      final pay = payments(
        winner: w.seat,
        from: w.from,
        dealer: setup.dealer,
        basePoints: scores[i].basePoints,
        honba: first ? setup.honba : 0,
      );
      for (var s = 0; s < 4; s++) {
        deltas[s] -= pay[s];
        deltas[w.seat] += pay[s];
      }
      if (first) deltas[w.seat] += 1000 * riichiSticks;
    }
    _settle(
      deltas,
      dealerKeeps: wins.any((w) => w.seat == setup.dealer),
      sticksTaken: true,
    );
    _emit(HandWon(wins, scores, doraIndicators, ura, deltas));
  }

  void _exhaustiveDraw() {
    _ended = true;
    final tenpai = <int, List<Tile>>{
      for (var s = 0; s < 4; s++)
        if (waitKinds(kindCounts(hands[s])).isNotEmpty) s: [...hands[s]],
    };
    final nagashi = [
      for (var s = 0; s < 4; s++)
        if (rivers[s].isNotEmpty &&
            rivers[s].every(
              (r) => isTerminalOrHonor(r.tile.kind) && !r.calledAway,
            ))
          s,
    ];
    final deltas = List<int>.filled(4, 0);
    if (nagashi.isNotEmpty) {
      // Paid like a mangan tsumo, without honba; sticks stay on the table.
      for (final n in nagashi) {
        final pay = payments(
          winner: n,
          from: null,
          dealer: setup.dealer,
          basePoints: 2000,
          honba: 0,
        );
        for (var s = 0; s < 4; s++) {
          deltas[s] -= pay[s];
          deltas[n] += pay[s];
        }
      }
    } else if (tenpai.isNotEmpty && tenpai.length < 4) {
      final gain = 3000 ~/ tenpai.length, loss = 3000 ~/ (4 - tenpai.length);
      for (var s = 0; s < 4; s++) {
        deltas[s] = tenpai.containsKey(s) ? gain : -loss;
      }
    }
    _settle(
      deltas,
      dealerKeeps: tenpai.containsKey(setup.dealer),
      sticksTaken: false,
    );
    _emit(ExhaustiveDraw(tenpai, nagashi, deltas));
  }

  void _settle(
    List<int> deltas, {
    required bool dealerKeeps,
    required bool sticksTaken,
  }) {
    for (var s = 0; s < 4; s++) {
      _scores[s] += deltas[s];
    }
    result = KyokuResult(
      scores: [..._scores],
      dealerKeeps: dealerKeeps,
      sticksTaken: sticksTaken,
      riichiSticks: sticksTaken ? 0 : riichiSticks,
    );
  }

  void _emit(Event e) => events.add(e);
}

/// Kinds that may not be discarded right after calling [k] with [kinds]
/// (kuikae): the called kind, plus the other end when chi took an end tile
/// (4 called with 56 bans 7; 6 called with 45 bans 3).
List<int> _kuikae4(int k, List<int> kinds) {
  final pos = k % 9;
  return [
    k,
    if (kinds.every((x) => x > k) && pos <= 5) k + 3,
    if (kinds.every((x) => x < k) && pos >= 3) k - 3,
  ];
}

List<int> _bump(List<int> c, int k, int by) => c..[k] += by;

void _sort(List<Tile> h) => h.sort((a, b) => a.id - b.id);

bool _sameList(List<int> a, List<int> b) =>
    a.length == b.length &&
    [for (var i = 0; i < a.length; i++) a[i] == b[i]].every((x) => x);

extension on List<int> {
  void shuffleWith(int seed) => Rng(seed).shuffle(this);
}
