import 'meld.dart';
import 'tile.dart';

/// One discard as a player sees it.
class SeenDiscard {
  SeenDiscard(this.seat, this.tile, {required this.tsumogiri});

  final int seat;
  final Tile tile;
  final bool tsumogiri;

  /// Taken by a call; the tile now sits in that meld.
  bool calledAway = false;
}

/// A hand as seen by one seat, rebuilt only from events redacted for that
/// seat (`Event.toJson(viewer: seat)`). Bots and network clients both use it,
/// so neither can see more than a player at the table.
class TableView {
  TableView(this.seat);

  /// The viewer; -1 for a spectator.
  final int seat;

  int dealer = 0;
  int roundWind = 0;
  int honba = 0;
  int riichiSticks = 0;
  List<int> scores = const [];

  /// The viewer's concealed tiles, sorted; empty for a spectator.
  final hand = <Tile>[];
  final melds = List.generate(4, (_) => <Meld>[]);

  /// Every discard in table order.
  final discards = <SeenDiscard>[];
  final doraIndicators = <Tile>[];

  /// Index in [discards] of each seat's riichi tile; null if not in riichi.
  final riichiAt = List<int?>.filled(4, null);
  final riichiAccepted = List.filled(4, false);

  int turn = 0;
  Tile? lastDraw;
  int tilesLeft = 0;
  bool ended = false;
  List<int>? deltas;

  int _kans = 0;
  int _liveDraws = 0;

  List<SeenDiscard> river(int s) => [
    for (final d in discards)
      if (d.seat == s) d,
  ];

  bool isRiichi(int s) => riichiAt[s] != null;

  /// 0 East .. 3 North for [s].
  int seatWind(int s) => (s - dealer) % 4;

  /// Every event applied so far, as received.
  final log = <Map<String, Object?>>[];

  void apply(Map<String, Object?> e) {
    log.add(e);
    switch (e['t']) {
      case 'kyokuStarted':
        final setup = e['setup'] as Map<String, Object?>;
        dealer = setup['dealer'] as int;
        roundWind = setup['roundWind'] as int;
        honba = setup['honba'] as int;
        riichiSticks = setup['riichiSticks'] as int;
        scores = [for (final s in setup['scores'] as List) s as int];
        final hands = e['hands'] as List;
        if (seat >= 0) hand.addAll(tilesFromJson(hands[seat]));
        _sort();
        doraIndicators.add(Tile(e['dora'] as int));
      case 'drew':
        turn = e['seat'] as int;
        if (e['rinshan'] != true) _liveDraws++;
        tilesLeft = 122 - _kans - 52 - _liveDraws;
        final id = e['tile'] as int?;
        lastDraw = id == null ? null : Tile(id);
        if (turn == seat) {
          hand.add(lastDraw!);
          _sort();
        }
      case 'discarded':
        final s = e['seat'] as int;
        final t = Tile(e['tile'] as int);
        if (s == seat) hand.remove(t);
        if (e['riichi'] == true) riichiAt[s] = discards.length;
        discards.add(SeenDiscard(s, t, tsumogiri: e['tsumogiri'] == true));
        lastDraw = null;
      case 'riichiAccepted':
        final s = e['seat'] as int;
        riichiAccepted[s] = true;
        scores = [...scores]..[s] -= 1000;
        riichiSticks++;
      case 'called':
        _called(
          e['seat'] as int,
          Meld.fromJson(e['meld'] as Map<String, Object?>),
        );
      case 'doraRevealed':
        doraIndicators.add(Tile(e['indicator'] as int));
      case 'handWon' || 'exhaustiveDraw':
        ended = true;
        deltas = [for (final d in e['deltas'] as List) d as int];
        scores = [for (var s = 0; s < 4; s++) scores[s] + deltas![s]];
    }
  }

  void _called(int s, Meld m) {
    turn = s;
    lastDraw = null;
    if (m.isKan) _kans++;
    tilesLeft = 122 - _kans - 52 - _liveDraws;
    final own = melds[s];
    if (m.type == MeldType.shouminkan) {
      final i = own.indexWhere(
        (x) => x.type == MeldType.pon && x.kind == m.kind,
      );
      final added = m.tiles.firstWhere((t) => !own[i].tiles.contains(t));
      own[i] = m;
      if (s == seat) hand.remove(added);
      return;
    }
    own.add(m);
    if (m.called != null) {
      discards.lastWhere((d) => d.seat == m.from).calledAway = true;
    }
    if (s == seat) {
      for (final t in m.tiles) {
        if (t != m.called) hand.remove(t);
      }
    }
  }

  void _sort() => hand.sort((a, b) => a.id - b.id);
}
