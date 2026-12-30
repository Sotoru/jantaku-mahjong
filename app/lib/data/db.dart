import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'db.g.dart';

/// One game this device took part in (as a player, not as a spectator).
@DataClassName('GameRow')
class Games extends Table {
  /// Random id, so games merged from another device are not counted twice.
  TextColumn get uid => text()();

  /// Player id ([Store.player]) whose seat this is: data synced from
  /// someone else keeps theirs, so stats stay per person.
  TextColumn get owner => text()();

  DateTimeColumn get started => dateTime()();

  /// solo, campaign, host or guest.
  TextColumn get mode => text()();
  TextColumn get length => text()();
  TextColumn get botLevel => text()();
  IntColumn get stage => integer().nullable()();

  /// The seat this player had and every seat's name, as a JSON list.
  IntColumn get seat => integer()();
  TextColumn get names => text()();

  /// Set when the game is over.
  TextColumn get finalScores => text().nullable()();
  IntColumn get rank => integer().nullable()();

  @override
  Set<Column> get primaryKey => {uid};
}

/// One hand of a game, seen from the player's seat, with its event log for
/// the replay.
@DataClassName('HandRow')
class Hands extends Table {
  TextColumn get game => text().references(Games, #uid)();

  /// roundWind * 1000 + dealer * 100 + honba: unique in a game, and the
  /// same after a resume or a host migration.
  IntColumn get idx => integer()();

  /// tsumo, ron, dealIn, otherWin or draw.
  TextColumn get result => text()();
  IntColumn get delta => integer()();
  BoolColumn get riichi => boolean()();
  BoolColumn get opened => boolean()();

  /// In tenpai when the wall ran out.
  BoolColumn get tenpai => boolean()();
  IntColumn get han => integer().nullable()();
  IntColumn get fu => integer().nullable()();

  /// Yaku names of this player's win, as a JSON list.
  TextColumn get yaku => text()();

  /// Every event of the hand as JSON: the full log when this device ran the
  /// room (solo or host), else what this seat saw.
  TextColumn get log => text()();

  /// The player's decisions as JSON: `{at, legal, played}`, where `at` is
  /// how many events of [log] they had seen. Enough for the tutor to go
  /// over the hand afterwards, whoever hosted it.
  TextColumn get decisions => text()();

  /// Tutor grades counted live (best, good, inaccuracy, mistake), when the
  /// player had help on.
  TextColumn get grades => text().nullable()();

  @override
  Set<Column> get primaryKey => {game, idx};
}

/// Small JSON documents: profile (progress) and settings.
@DataClassName('KvRow')
class Kv extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

@DriftDatabase(tables: [Games, Hands, Kv])
class AppDb extends _$AppDb {
  AppDb([QueryExecutor? e]) : super(e ?? open());

  /// Tests swap this for an in-memory database.
  static QueryExecutor Function() open = () => driftDatabase(
    name: 'jantaku',
    web: DriftWebOptions(
      sqlite3Wasm: Uri.parse('sqlite3.wasm'),
      driftWorker: Uri.parse('drift_worker.js'),
    ),
  );

  @override
  int get schemaVersion => 1;
}
