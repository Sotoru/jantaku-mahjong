import 'meld.dart';
import 'rules.dart';
import 'scoring.dart';
import 'tile.dart';

/// Something that happened. `toJson(viewer: seat)` hides what that seat may
/// not see; `viewer: -1` is a spectator; no viewer is the full replay log.
sealed class Event {
  const Event();

  String get type;
  Map<String, Object?> fields(int? viewer);

  Map<String, Object?> toJson({int? viewer}) => {'t': type, ...fields(viewer)};
}

List<int> _ids(Iterable<Tile> t) => [for (final x in t) x.id];

class KyokuStarted extends Event {
  const KyokuStarted(this.setup, this.hands, this.doraIndicator);

  final KyokuSetup setup;
  final List<List<Tile>> hands;
  final Tile doraIndicator;

  @override
  String get type => 'kyokuStarted';

  @override
  Map<String, Object?> fields(int? viewer) => {
    'setup': setup.toJson(secret: viewer == null),
    'hands': [
      for (var s = 0; s < 4; s++)
        viewer == null || viewer == s ? _ids(hands[s]) : null,
    ],
    'dora': doraIndicator.id,
  };
}

class Drew extends Event {
  const Drew(this.seat, this.tile, {required this.rinshan});

  final int seat;
  final Tile tile;
  final bool rinshan;

  @override
  String get type => 'drew';

  @override
  Map<String, Object?> fields(int? viewer) => {
    'seat': seat,
    if (viewer == null || viewer == seat) 'tile': tile.id,
    if (rinshan) 'rinshan': true,
  };
}

class Discarded extends Event {
  const Discarded(
    this.seat,
    this.tile, {
    required this.tsumogiri,
    required this.riichi,
  });

  final int seat;
  final Tile tile;
  final bool tsumogiri;
  final bool riichi;

  @override
  String get type => 'discarded';

  @override
  Map<String, Object?> fields(int? viewer) => {
    'seat': seat,
    'tile': tile.id,
    if (tsumogiri) 'tsumogiri': true,
    if (riichi) 'riichi': true,
  };
}

class RiichiAccepted extends Event {
  const RiichiAccepted(this.seat);

  final int seat;

  @override
  String get type => 'riichiAccepted';

  @override
  Map<String, Object?> fields(int? viewer) => {'seat': seat};
}

/// Chi, pon, any kan. Shouminkan carries the upgraded meld.
class Called extends Event {
  const Called(this.seat, this.meld);

  final int seat;
  final Meld meld;

  @override
  String get type => 'called';

  @override
  Map<String, Object?> fields(int? viewer) => {
    'seat': seat,
    'meld': meld.toJson(),
  };
}

class DoraRevealed extends Event {
  const DoraRevealed(this.indicator);

  final Tile indicator;

  @override
  String get type => 'doraRevealed';

  @override
  Map<String, Object?> fields(int? viewer) => {'indicator': indicator.id};
}

/// Everything scoring needs about one winner.
class WinInfo {
  const WinInfo({
    required this.seat,
    required this.tile,
    required this.from,
    required this.hand,
    required this.melds,
    required this.riichi,
    required this.doubleRiichi,
    required this.ippatsu,
    required this.haitei,
    required this.houtei,
    required this.rinshan,
    required this.chankan,
    required this.tenhou,
    required this.chiihou,
  });

  final int seat;
  final Tile tile;

  /// Discarder; null for tsumo.
  final int? from;

  /// Concealed tiles including the winning tile.
  final List<Tile> hand;
  final List<Meld> melds;
  final bool riichi, doubleRiichi, ippatsu, haitei, houtei;
  final bool rinshan, chankan, tenhou, chiihou;

  bool get tsumo => from == null;

  Map<String, Object?> toJson() => {
    'seat': seat,
    'tile': tile.id,
    if (from != null) 'from': from,
    'hand': _ids(hand),
    'melds': [for (final m in melds) m.toJson()],
    for (final (k, v) in [
      ('riichi', riichi),
      ('doubleRiichi', doubleRiichi),
      ('ippatsu', ippatsu),
      ('haitei', haitei),
      ('houtei', houtei),
      ('rinshan', rinshan),
      ('chankan', chankan),
      ('tenhou', tenhou),
      ('chiihou', chiihou),
    ])
      if (v) k: true,
  };
}

class HandWon extends Event {
  const HandWon(
    this.wins,
    this.scores,
    this.doraIndicators,
    this.uraIndicators,
    this.deltas,
  );

  final List<WinInfo> wins;

  /// Score of each win, same order as [wins].
  final List<Score> scores;
  final List<Tile> doraIndicators;

  /// Empty unless a winner was in riichi.
  final List<Tile> uraIndicators;

  /// Point change per seat, honba and riichi sticks included.
  final List<int> deltas;

  @override
  String get type => 'handWon';

  @override
  Map<String, Object?> fields(int? viewer) => {
    'wins': [for (final w in wins) w.toJson()],
    'scores': [for (final s in scores) s.toJson()],
    'dora': _ids(doraIndicators),
    'ura': _ids(uraIndicators),
    'deltas': deltas,
  };
}

class ExhaustiveDraw extends Event {
  const ExhaustiveDraw(this.tenpaiHands, this.nagashi, this.deltas);

  /// Revealed hands of the seats in tenpai.
  final Map<int, List<Tile>> tenpaiHands;

  /// Seats paid nagashi mangan (which replaces the noten payments).
  final List<int> nagashi;

  /// Point change per seat.
  final List<int> deltas;

  @override
  String get type => 'exhaustiveDraw';

  @override
  Map<String, Object?> fields(int? viewer) => {
    'tenpai': {for (final e in tenpaiHands.entries) '${e.key}': _ids(e.value)},
    'nagashi': nagashi,
    'deltas': deltas,
  };
}

/// Rebuilds a [HandWon] or [ExhaustiveDraw] from its JSON (the same for
/// every viewer, it hides nothing), so a remote client can show the full
/// hand-end breakdown. Null for any other event.
Event? handEndFromJson(Map<String, Object?> j) {
  List<int> ints(Object? x) => (x as List).cast<int>();
  switch (j['t']) {
    case 'handWon':
      final yakuByName = Yaku.values.asNameMap();
      return HandWon(
        [
          for (final w in (j['wins'] as List).cast<Map<String, Object?>>())
            WinInfo(
              seat: w['seat'] as int,
              tile: Tile(w['tile'] as int),
              from: w['from'] as int?,
              hand: tilesFromJson(w['hand']),
              melds: [
                for (final m
                    in (w['melds'] as List).cast<Map<String, Object?>>())
                  Meld.fromJson(m),
              ],
              riichi: w['riichi'] == true,
              doubleRiichi: w['doubleRiichi'] == true,
              ippatsu: w['ippatsu'] == true,
              haitei: w['haitei'] == true,
              houtei: w['houtei'] == true,
              rinshan: w['rinshan'] == true,
              chankan: w['chankan'] == true,
              tenhou: w['tenhou'] == true,
              chiihou: w['chiihou'] == true,
            ),
        ],
        [
          for (final s in (j['scores'] as List).cast<Map<String, Object?>>())
            Score(
              yaku: [
                for (final y
                    in (s['yaku'] as List).cast<Map<String, Object?>>())
                  YakuHan(
                    y['name'] as String,
                    y['han'] as int,
                    yaku: yakuByName[y['name']],
                  ),
              ],
              han: s['han'] as int,
              fu: s['fu'] as int,
              fuItems: [
                for (final f
                    in (s['fuItems'] as List).cast<Map<String, Object?>>())
                  FuItem(f['reason'] as String, f['fu'] as int),
              ],
              yakumanLevel: s['yakuman'] as int,
              basePoints: s['base'] as int,
              limit: s['limit'] as String? ?? '',
            ),
        ],
        tilesFromJson(j['dora']),
        tilesFromJson(j['ura']),
        ints(j['deltas']),
      );
    case 'exhaustiveDraw':
      return ExhaustiveDraw(
        {
          for (final e in (j['tenpai'] as Map<String, Object?>).entries)
            int.parse(e.key): tilesFromJson(e.value),
        },
        ints(j['nagashi']),
        ints(j['deltas']),
      );
  }
  return null;
}
