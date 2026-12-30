import 'dart:convert';
import 'dart:math';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'db.dart';

export 'db.dart' show GameRow, HandRow;

/// How one hand ended for the player.
enum HandResult { tsumo, ron, dealIn, otherWin, draw }

/// Totals over a set of games, from this player's seat.
class Stats {
  Stats(List<GameRow> games, List<HandRow> hands) {
    final done = games.where((g) => g.rank != null).toList();
    this.games = done.length;
    for (final g in done) {
      ranks[g.rank! - 1]++;
      final s = (jsonDecode(g.finalScores!) as List).cast<int>();
      points += s[g.seat];
    }
    this.hands = hands.length;
    for (final h in hands) {
      final r = HandResult.values.byName(h.result);
      switch (r) {
        case HandResult.tsumo || HandResult.ron:
          wins++;
          if (r == HandResult.tsumo) tsumo++;
          winPoints += h.delta;
          for (final y in (jsonDecode(h.yaku) as List).cast<String>()) {
            yaku[y] = (yaku[y] ?? 0) + 1;
          }
        case HandResult.dealIn:
          dealIns++;
          dealInPoints -= h.delta;
        case HandResult.draw:
          draws++;
          if (h.tenpai) drawTenpai++;
        case HandResult.otherWin:
      }
      if (h.riichi) riichi++;
      if (h.opened) opened++;
      if (h.grades case final g?) {
        final n = (jsonDecode(g) as List).cast<int>();
        for (var i = 0; i < 4; i++) {
          grades[i] += n[i];
        }
      }
    }
  }

  late final int games;
  final ranks = [0, 0, 0, 0];
  int points = 0;
  late final int hands;
  int wins = 0, tsumo = 0, dealIns = 0, draws = 0, drawTenpai = 0;
  int riichi = 0, opened = 0;
  int winPoints = 0, dealInPoints = 0;

  /// Tutor grades over every hand played with help.
  final grades = [0, 0, 0, 0];

  /// Times each yaku (or dora) was in one of the player's wins.
  final yaku = <String, int>{};

  double get avgRank => games == 0
      ? 0
      : [for (var i = 0; i < 4; i++) ranks[i] * (i + 1)]
                .reduce((a, b) => a + b) /
            games;
  double rate(int n) => hands == 0 ? 0 : n / hands;
  int get avgWin => wins == 0 ? 0 : winPoints ~/ wins;
  int get avgDealIn => dealIns == 0 ? 0 : dealInPoints ~/ dealIns;
}

/// Everything kept on this device: games with their hands (stats and
/// replays), progress and settings. Export, import and LAN sync all go
/// through [exportAll] / [importAll], which merge without duplicates.
class Store {
  Store(this.db);

  final AppDb db;

  static const format = 'jantaku-data';
  static const version = 1;

  static String newUid() {
    final r = Random.secure();
    return [
      for (var i = 0; i < 16; i++)
        r.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ].join();
  }

  /// This device's player id, made on first use. Games carry it as owner,
  /// so stats stay per person after a sync with someone else's device.
  Future<String> player() async {
    final p = await doc('player');
    if (p != null) return p['id'] as String;
    final id = newUid();
    await putDoc('player', {'id': id});
    return id;
  }

  // --- documents ---------------------------------------------------------

  Future<Map<String, Object?>?> doc(String key) async {
    final row = await (db.select(
      db.kv,
    )..where((t) => t.key.equals(key))).getSingleOrNull();
    return row == null ? null : jsonDecode(row.value) as Map<String, Object?>;
  }

  Future<void> putDoc(String key, Map<String, Object?> value) => db
      .into(db.kv)
      .insertOnConflictUpdate(
        KvCompanion.insert(key: key, value: jsonEncode(value)),
      );

  /// Phase 8 kept progress in shared_preferences: move it here once.
  Future<void> migrateFromPrefs() async {
    final prefs = SharedPreferencesAsync();
    final old = await prefs.getString('profile');
    if (old == null) return;
    if (await doc('profile') == null) {
      await putDoc('profile', jsonDecode(old) as Map<String, Object?>);
    }
    await prefs.remove('profile');
  }

  // --- games and hands -----------------------------------------------------

  Future<void> putGame(GamesCompanion g) =>
      db.into(db.games).insertOnConflictUpdate(g);

  /// A hand is written once, when it ends; a resumed game seeing the same
  /// end again keeps the first, complete row.
  Future<void> putHand(HandsCompanion h) =>
      db.into(db.hands).insert(h, mode: InsertMode.insertOrIgnore);

  Future<List<GameRow>> games() => (db.select(
    db.games,
  )..orderBy([(t) => OrderingTerm.desc(t.started)])).get();

  Future<List<HandRow>> handsOf(String game) =>
      (db.select(db.hands)
            ..where((t) => t.game.equals(game))
            ..orderBy([(t) => OrderingTerm.asc(t.idx)]))
          .get();

  /// Stats of [owner] (this device's player by default), optionally of one
  /// mode only.
  Future<Stats> stats({String? owner, String? mode}) async {
    final who = owner ?? await player();
    final picked = [
      for (final g in await games())
        if (g.owner == who && (mode == null || g.mode == mode)) g,
    ];
    final ids = {for (final g in picked) g.uid};
    final hs = await db.select(db.hands).get();
    return Stats(picked, [
      for (final h in hs)
        if (ids.contains(h.game)) h,
    ]);
  }

  Future<void> deleteGame(String uid) => db.transaction(() async {
    await (db.delete(db.hands)..where((t) => t.game.equals(uid))).go();
    await (db.delete(db.games)..where((t) => t.uid.equals(uid))).go();
  });

  // --- export / import -----------------------------------------------------

  Future<Map<String, Object?>> exportAll() async {
    final hs = await db.select(db.hands).get();
    return {
      'format': format,
      'version': version,
      'player': await player(),
      'exported': DateTime.now().toUtc().toIso8601String(),
      'profile': ?await doc('profile'),
      'settings': ?await doc('settings'),
      'games': [for (final g in await games()) g.toJson()],
      'hands': [for (final h in hs) h.toJson()],
    };
  }

  /// Merges another device's or a backup's data into this one: games and
  /// hands are added (same uid = same game, kept once). With [samePlayer]
  /// the data is this player's own (a backup, their other device): its games
  /// become theirs here and progress is the union of both. Otherwise it is
  /// someone else's and only their games come in, under their name.
  /// Settings are taken only with [settings]. Returns how many games were new.
  Future<int> importAll(
    Map<String, Object?> j, {
    required bool samePlayer,
    bool settings = false,
  }) async {
    if (j['format'] != format) {
      throw const FormatException('not a Jantaku file');
    }
    if ((j['version'] as int) > version) {
      throw const FormatException('made by a newer version');
    }
    final me = await player();
    final them = j['player'] as String?;
    final known = {for (final g in await games()) g.uid: g};
    var added = 0;
    await db.transaction(() async {
      for (final g in (j['games'] as List).cast<Map<String, Object?>>()) {
        var row = GameRow.fromJson(g);
        if (samePlayer && row.owner == them) row = row.copyWith(owner: me);
        final have = known[row.uid];
        if (have == null) {
          added++;
          await putGame(row.toCompanion(false));
        } else if (have.rank == null && row.rank != null) {
          // Finished on the other device after this one stopped following.
          await putGame(row.copyWith(owner: have.owner).toCompanion(false));
        }
      }
      for (final h in (j['hands'] as List).cast<Map<String, Object?>>()) {
        await db
            .into(db.hands)
            .insert(
              HandRow.fromJson(h).toCompanion(false),
              mode: InsertMode.insertOrIgnore,
            );
      }
      if (j['profile'] case final Map<String, Object?> p when samePlayer) {
        final mine = await doc('profile');
        await putDoc('profile', mine == null ? p : mergeProfiles(mine, p));
      }
      if (j['settings'] case final Map<String, Object?> s when settings) {
        await putDoc('settings', s);
      }
    });
    return added;
  }

  /// Union of two progress documents: every lesson, the larger puzzle
  /// counters, the better rank per stage.
  static Map<String, Object?> mergeProfiles(
    Map<String, Object?> a,
    Map<String, Object?> b,
  ) {
    Map<String, Object?> m(Object? x) =>
        (x as Map? ?? const {}).cast<String, Object?>();
    final puzzles = {...m(a['puzzles'])};
    m(b['puzzles']).forEach((k, v) {
      final x = (v as List).cast<int>();
      final y = (puzzles[k] as List?)?.cast<int>();
      puzzles[k] = y == null
          ? x
          : [for (var i = 0; i < x.length; i++) max(x[i], y[i])];
    });
    final campaign = {...m(a['campaign'])};
    m(b['campaign']).forEach((k, v) {
      final y = campaign[k] as int?;
      campaign[k] = y == null ? v : min(y, v as int);
    });
    return {
      'lessons': {
        ...(a['lessons'] as List? ?? const []),
        ...(b['lessons'] as List? ?? const []),
      }.toList(),
      'puzzles': puzzles,
      'campaign': campaign,
    };
  }
}

/// Opened once; [AppDb.open] decides where (a file, IndexedDB/OPFS on the
/// web, memory in tests).
final storeProvider = Provider<Store>((ref) {
  final s = Store(AppDb());
  ref.onDispose(s.db.close);
  return s;
});
