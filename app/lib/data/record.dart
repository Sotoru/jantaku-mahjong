import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:jantaku_ai/jantaku_ai.dart';
import 'package:jantaku_engine/jantaku_engine.dart';

import 'db.dart';
import 'store.dart';

/// Hand key in a game: the same after a resume or a host migration.
int handIndex(Map<String, Object?> kyokuStarted) {
  final s = kyokuStarted['setup'] as Map<String, Object?>;
  return (s['roundWind'] as int) * 1000 +
      (s['dealer'] as int) * 100 +
      (s['honba'] as int);
}

/// What one finished hand meant for [seat], from its event log.
({
  HandResult result,
  int delta,
  bool tenpai,
  int? han,
  int? fu,
  List<String> yaku,
})
handOutcome(List<Map<String, Object?>> log, int seat) {
  final end = log.last;
  final delta = (end['deltas'] as List)[seat] as int;
  if (end['t'] == 'exhaustiveDraw') {
    final tenpai = (end['tenpai'] as Map).containsKey('$seat');
    return (
      result: HandResult.draw,
      delta: delta,
      tenpai: tenpai,
      han: null,
      fu: null,
      yaku: const [],
    );
  }
  final wins = (end['wins'] as List).cast<Map<String, Object?>>();
  final scores = (end['scores'] as List).cast<Map<String, Object?>>();
  final mine = wins.indexWhere((w) => w['seat'] == seat);
  if (mine >= 0) {
    final s = scores[mine];
    return (
      result: wins[mine]['from'] == null ? HandResult.tsumo : HandResult.ron,
      delta: delta,
      tenpai: true,
      han: s['han'] as int,
      fu: s['fu'] as int,
      yaku: [
        for (final y in (s['yaku'] as List).cast<Map<String, Object?>>())
          y['name'] as String,
      ],
    );
  }
  return (
    result: wins.any((w) => w['from'] == seat)
        ? HandResult.dealIn
        : HandResult.otherWin,
    delta: delta,
    tenpai: false,
    han: null,
    fu: null,
    yaku: const [],
  );
}

/// Writes one game to the history while it is played: the game row as soon
/// as the seat is known (updated at the end), one row per finished hand
/// with its log and the player's decisions.
class Recorder {
  Recorder(this._store, {String? uid}) : uid = uid ?? Store.newUid();

  final Store _store;
  final String uid;
  final _started = DateTime.now();

  /// Writes in order, one after the other.
  Future<void> _queue = Future.value();
  void _then(Future<void> Function() f) =>
      _queue = _queue.then((_) => f()).catchError((Object _) {});

  /// Done writing (tests).
  Future<void> get flushed => _queue;

  String? _lastGame;
  Object? _lastHand;
  Object? _decisionsView;
  final _decisions = <Map<String, Object?>>[];

  void game({
    required String mode,
    required int seat,
    required List<String> names,
    required String length,
    required String botLevel,
    int? stage,
    List<int>? finalScores,
  }) {
    final key = jsonEncode([seat, names, finalScores]);
    if (key == _lastGame) return;
    _lastGame = key;
    int? rank;
    if (finalScores != null) {
      rank =
          1 +
          [
            for (var s = 0; s < 4; s++)
              if (finalScores[s] > finalScores[seat] ||
                  finalScores[s] == finalScores[seat] && s < seat)
                s,
          ].length;
    }
    _then(() async {
      final owner = await _store.player();
      await _store.putGame(
        GamesCompanion.insert(
          uid: uid,
          owner: owner,
          started: _started,
          mode: mode,
          length: length,
          botLevel: botLevel,
          stage: Value(stage),
          seat: seat,
          names: jsonEncode(names),
          finalScores: Value(
            finalScores == null ? null : jsonEncode(finalScores),
          ),
          rank: Value(rank),
        ),
      );
    });
  }

  /// The player chose [played] among [legal] with [v] as they saw it.
  void decided(TableView v, List<Command> legal, Command played) {
    if (!identical(v, _decisionsView)) {
      _decisionsView = v;
      _decisions.clear();
    }
    _decisions.add({
      'at': v.log.length,
      'legal': [for (final c in legal) c.toJson()],
      'played': played.toJson(),
    });
  }

  /// [v] has just ended. [fullLog] is the hand with nothing hidden, when
  /// this device ran it.
  void hand(
    TableView v, {
    List<Map<String, Object?>>? fullLog,
    List<Verdict> verdicts = const [],
  }) {
    if (identical(v, _lastHand) || v.log.isEmpty) return;
    _lastHand = v;
    final seat = v.seat;
    final o = handOutcome(v.log, seat);
    final log = fullLog != null && fullLog.length == v.log.length
        ? fullLog
        : v.log;
    final decisions = identical(v, _decisionsView)
        ? [..._decisions]
        : const <Map<String, Object?>>[];
    final grades = verdicts.isEmpty
        ? null
        : [
            for (final g in Grade.values)
              verdicts.where((x) => x.grade == g).length,
          ];
    _then(
      () => _store.putHand(
        HandsCompanion.insert(
          game: uid,
          idx: handIndex(v.log.first),
          result: o.result.name,
          delta: o.delta,
          riichi: v.isRiichi(seat),
          opened: v.melds[seat].any((m) => m.type != MeldType.ankan),
          tenpai: o.tenpai,
          han: Value(o.han),
          fu: Value(o.fu),
          yaku: jsonEncode(o.yaku),
          log: jsonEncode(log),
          decisions: jsonEncode(decisions),
          grades: Value(grades == null ? null : jsonEncode(grades)),
        ),
      ),
    );
  }
}

/// [log] as [seat] saw it: a full log (solo or hosted games) hides the
/// other hands, the draws and the seed again; a seat's own log is unchanged.
List<Map<String, Object?>> redact(List<Map<String, Object?>> log, int seat) => [
  for (final e in log)
    switch (e['t']) {
      'kyokuStarted' => {
        ...e,
        'setup': {...(e['setup'] as Map<String, Object?>)}
          ..remove('seed')
          ..remove('wall'),
        'hands': [
          for (final (i, h) in (e['hands'] as List).indexed)
            i == seat ? h : null,
        ],
      },
      'drew' when e['seat'] != seat => {...e}..remove('tile'),
      _ => e,
    },
];

/// Seat [seat]'s table after the first [upTo] events of [log].
TableView viewAt(List<Map<String, Object?>> log, int seat, int upTo) {
  final v = TableView(seat);
  for (final e in log.take(upTo)) {
    v.apply(e);
  }
  return v;
}

/// The tutor's take on every recorded decision of a hand, in order.
List<Verdict> review(HandRow h, int seat) {
  final log = redact(
    (jsonDecode(h.log) as List).cast<Map<String, Object?>>(),
    seat,
  );
  final tutor = Tutor();
  return [
    for (final d
        in (jsonDecode(h.decisions) as List).cast<Map<String, Object?>>())
      tutor.judge(
        tutor.advise(viewAt(log, seat, d['at'] as int), [
          for (final c in (d['legal'] as List).cast<Map<String, Object?>>())
            Command.fromJson(c),
        ]),
        Command.fromJson(d['played'] as Map<String, Object?>),
      ),
  ];
}
