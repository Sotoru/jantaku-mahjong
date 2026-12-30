// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'db.dart';

// ignore_for_file: type=lint
class $GamesTable extends Games with TableInfo<$GamesTable, GameRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GamesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _uidMeta = const VerificationMeta('uid');
  @override
  late final GeneratedColumn<String> uid = GeneratedColumn<String>(
    'uid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ownerMeta = const VerificationMeta('owner');
  @override
  late final GeneratedColumn<String> owner = GeneratedColumn<String>(
    'owner',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startedMeta = const VerificationMeta(
    'started',
  );
  @override
  late final GeneratedColumn<DateTime> started = GeneratedColumn<DateTime>(
    'started',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modeMeta = const VerificationMeta('mode');
  @override
  late final GeneratedColumn<String> mode = GeneratedColumn<String>(
    'mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lengthMeta = const VerificationMeta('length');
  @override
  late final GeneratedColumn<String> length = GeneratedColumn<String>(
    'length',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _botLevelMeta = const VerificationMeta(
    'botLevel',
  );
  @override
  late final GeneratedColumn<String> botLevel = GeneratedColumn<String>(
    'bot_level',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stageMeta = const VerificationMeta('stage');
  @override
  late final GeneratedColumn<int> stage = GeneratedColumn<int>(
    'stage',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _seatMeta = const VerificationMeta('seat');
  @override
  late final GeneratedColumn<int> seat = GeneratedColumn<int>(
    'seat',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _namesMeta = const VerificationMeta('names');
  @override
  late final GeneratedColumn<String> names = GeneratedColumn<String>(
    'names',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _finalScoresMeta = const VerificationMeta(
    'finalScores',
  );
  @override
  late final GeneratedColumn<String> finalScores = GeneratedColumn<String>(
    'final_scores',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rankMeta = const VerificationMeta('rank');
  @override
  late final GeneratedColumn<int> rank = GeneratedColumn<int>(
    'rank',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    uid,
    owner,
    started,
    mode,
    length,
    botLevel,
    stage,
    seat,
    names,
    finalScores,
    rank,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'games';
  @override
  VerificationContext validateIntegrity(
    Insertable<GameRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('uid')) {
      context.handle(
        _uidMeta,
        uid.isAcceptableOrUnknown(data['uid']!, _uidMeta),
      );
    } else if (isInserting) {
      context.missing(_uidMeta);
    }
    if (data.containsKey('owner')) {
      context.handle(
        _ownerMeta,
        owner.isAcceptableOrUnknown(data['owner']!, _ownerMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerMeta);
    }
    if (data.containsKey('started')) {
      context.handle(
        _startedMeta,
        started.isAcceptableOrUnknown(data['started']!, _startedMeta),
      );
    } else if (isInserting) {
      context.missing(_startedMeta);
    }
    if (data.containsKey('mode')) {
      context.handle(
        _modeMeta,
        mode.isAcceptableOrUnknown(data['mode']!, _modeMeta),
      );
    } else if (isInserting) {
      context.missing(_modeMeta);
    }
    if (data.containsKey('length')) {
      context.handle(
        _lengthMeta,
        length.isAcceptableOrUnknown(data['length']!, _lengthMeta),
      );
    } else if (isInserting) {
      context.missing(_lengthMeta);
    }
    if (data.containsKey('bot_level')) {
      context.handle(
        _botLevelMeta,
        botLevel.isAcceptableOrUnknown(data['bot_level']!, _botLevelMeta),
      );
    } else if (isInserting) {
      context.missing(_botLevelMeta);
    }
    if (data.containsKey('stage')) {
      context.handle(
        _stageMeta,
        stage.isAcceptableOrUnknown(data['stage']!, _stageMeta),
      );
    }
    if (data.containsKey('seat')) {
      context.handle(
        _seatMeta,
        seat.isAcceptableOrUnknown(data['seat']!, _seatMeta),
      );
    } else if (isInserting) {
      context.missing(_seatMeta);
    }
    if (data.containsKey('names')) {
      context.handle(
        _namesMeta,
        names.isAcceptableOrUnknown(data['names']!, _namesMeta),
      );
    } else if (isInserting) {
      context.missing(_namesMeta);
    }
    if (data.containsKey('final_scores')) {
      context.handle(
        _finalScoresMeta,
        finalScores.isAcceptableOrUnknown(
          data['final_scores']!,
          _finalScoresMeta,
        ),
      );
    }
    if (data.containsKey('rank')) {
      context.handle(
        _rankMeta,
        rank.isAcceptableOrUnknown(data['rank']!, _rankMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {uid};
  @override
  GameRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GameRow(
      uid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uid'],
      )!,
      owner: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner'],
      )!,
      started: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}started'],
      )!,
      mode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mode'],
      )!,
      length: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}length'],
      )!,
      botLevel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bot_level'],
      )!,
      stage: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}stage'],
      ),
      seat: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seat'],
      )!,
      names: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}names'],
      )!,
      finalScores: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}final_scores'],
      ),
      rank: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rank'],
      ),
    );
  }

  @override
  $GamesTable createAlias(String alias) {
    return $GamesTable(attachedDatabase, alias);
  }
}

class GameRow extends DataClass implements Insertable<GameRow> {
  /// Random id, so games merged from another device are not counted twice.
  final String uid;

  /// Player id ([Store.player]) whose seat this is: data synced from
  /// someone else keeps theirs, so stats stay per person.
  final String owner;
  final DateTime started;

  /// solo, campaign, host or guest.
  final String mode;
  final String length;
  final String botLevel;
  final int? stage;

  /// The seat this player had and every seat's name, as a JSON list.
  final int seat;
  final String names;

  /// Set when the game is over.
  final String? finalScores;
  final int? rank;
  const GameRow({
    required this.uid,
    required this.owner,
    required this.started,
    required this.mode,
    required this.length,
    required this.botLevel,
    this.stage,
    required this.seat,
    required this.names,
    this.finalScores,
    this.rank,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['uid'] = Variable<String>(uid);
    map['owner'] = Variable<String>(owner);
    map['started'] = Variable<DateTime>(started);
    map['mode'] = Variable<String>(mode);
    map['length'] = Variable<String>(length);
    map['bot_level'] = Variable<String>(botLevel);
    if (!nullToAbsent || stage != null) {
      map['stage'] = Variable<int>(stage);
    }
    map['seat'] = Variable<int>(seat);
    map['names'] = Variable<String>(names);
    if (!nullToAbsent || finalScores != null) {
      map['final_scores'] = Variable<String>(finalScores);
    }
    if (!nullToAbsent || rank != null) {
      map['rank'] = Variable<int>(rank);
    }
    return map;
  }

  GamesCompanion toCompanion(bool nullToAbsent) {
    return GamesCompanion(
      uid: Value(uid),
      owner: Value(owner),
      started: Value(started),
      mode: Value(mode),
      length: Value(length),
      botLevel: Value(botLevel),
      stage: stage == null && nullToAbsent
          ? const Value.absent()
          : Value(stage),
      seat: Value(seat),
      names: Value(names),
      finalScores: finalScores == null && nullToAbsent
          ? const Value.absent()
          : Value(finalScores),
      rank: rank == null && nullToAbsent ? const Value.absent() : Value(rank),
    );
  }

  factory GameRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GameRow(
      uid: serializer.fromJson<String>(json['uid']),
      owner: serializer.fromJson<String>(json['owner']),
      started: serializer.fromJson<DateTime>(json['started']),
      mode: serializer.fromJson<String>(json['mode']),
      length: serializer.fromJson<String>(json['length']),
      botLevel: serializer.fromJson<String>(json['botLevel']),
      stage: serializer.fromJson<int?>(json['stage']),
      seat: serializer.fromJson<int>(json['seat']),
      names: serializer.fromJson<String>(json['names']),
      finalScores: serializer.fromJson<String?>(json['finalScores']),
      rank: serializer.fromJson<int?>(json['rank']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'uid': serializer.toJson<String>(uid),
      'owner': serializer.toJson<String>(owner),
      'started': serializer.toJson<DateTime>(started),
      'mode': serializer.toJson<String>(mode),
      'length': serializer.toJson<String>(length),
      'botLevel': serializer.toJson<String>(botLevel),
      'stage': serializer.toJson<int?>(stage),
      'seat': serializer.toJson<int>(seat),
      'names': serializer.toJson<String>(names),
      'finalScores': serializer.toJson<String?>(finalScores),
      'rank': serializer.toJson<int?>(rank),
    };
  }

  GameRow copyWith({
    String? uid,
    String? owner,
    DateTime? started,
    String? mode,
    String? length,
    String? botLevel,
    Value<int?> stage = const Value.absent(),
    int? seat,
    String? names,
    Value<String?> finalScores = const Value.absent(),
    Value<int?> rank = const Value.absent(),
  }) => GameRow(
    uid: uid ?? this.uid,
    owner: owner ?? this.owner,
    started: started ?? this.started,
    mode: mode ?? this.mode,
    length: length ?? this.length,
    botLevel: botLevel ?? this.botLevel,
    stage: stage.present ? stage.value : this.stage,
    seat: seat ?? this.seat,
    names: names ?? this.names,
    finalScores: finalScores.present ? finalScores.value : this.finalScores,
    rank: rank.present ? rank.value : this.rank,
  );
  GameRow copyWithCompanion(GamesCompanion data) {
    return GameRow(
      uid: data.uid.present ? data.uid.value : this.uid,
      owner: data.owner.present ? data.owner.value : this.owner,
      started: data.started.present ? data.started.value : this.started,
      mode: data.mode.present ? data.mode.value : this.mode,
      length: data.length.present ? data.length.value : this.length,
      botLevel: data.botLevel.present ? data.botLevel.value : this.botLevel,
      stage: data.stage.present ? data.stage.value : this.stage,
      seat: data.seat.present ? data.seat.value : this.seat,
      names: data.names.present ? data.names.value : this.names,
      finalScores: data.finalScores.present
          ? data.finalScores.value
          : this.finalScores,
      rank: data.rank.present ? data.rank.value : this.rank,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GameRow(')
          ..write('uid: $uid, ')
          ..write('owner: $owner, ')
          ..write('started: $started, ')
          ..write('mode: $mode, ')
          ..write('length: $length, ')
          ..write('botLevel: $botLevel, ')
          ..write('stage: $stage, ')
          ..write('seat: $seat, ')
          ..write('names: $names, ')
          ..write('finalScores: $finalScores, ')
          ..write('rank: $rank')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    uid,
    owner,
    started,
    mode,
    length,
    botLevel,
    stage,
    seat,
    names,
    finalScores,
    rank,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GameRow &&
          other.uid == this.uid &&
          other.owner == this.owner &&
          other.started == this.started &&
          other.mode == this.mode &&
          other.length == this.length &&
          other.botLevel == this.botLevel &&
          other.stage == this.stage &&
          other.seat == this.seat &&
          other.names == this.names &&
          other.finalScores == this.finalScores &&
          other.rank == this.rank);
}

class GamesCompanion extends UpdateCompanion<GameRow> {
  final Value<String> uid;
  final Value<String> owner;
  final Value<DateTime> started;
  final Value<String> mode;
  final Value<String> length;
  final Value<String> botLevel;
  final Value<int?> stage;
  final Value<int> seat;
  final Value<String> names;
  final Value<String?> finalScores;
  final Value<int?> rank;
  final Value<int> rowid;
  const GamesCompanion({
    this.uid = const Value.absent(),
    this.owner = const Value.absent(),
    this.started = const Value.absent(),
    this.mode = const Value.absent(),
    this.length = const Value.absent(),
    this.botLevel = const Value.absent(),
    this.stage = const Value.absent(),
    this.seat = const Value.absent(),
    this.names = const Value.absent(),
    this.finalScores = const Value.absent(),
    this.rank = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GamesCompanion.insert({
    required String uid,
    required String owner,
    required DateTime started,
    required String mode,
    required String length,
    required String botLevel,
    this.stage = const Value.absent(),
    required int seat,
    required String names,
    this.finalScores = const Value.absent(),
    this.rank = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : uid = Value(uid),
       owner = Value(owner),
       started = Value(started),
       mode = Value(mode),
       length = Value(length),
       botLevel = Value(botLevel),
       seat = Value(seat),
       names = Value(names);
  static Insertable<GameRow> custom({
    Expression<String>? uid,
    Expression<String>? owner,
    Expression<DateTime>? started,
    Expression<String>? mode,
    Expression<String>? length,
    Expression<String>? botLevel,
    Expression<int>? stage,
    Expression<int>? seat,
    Expression<String>? names,
    Expression<String>? finalScores,
    Expression<int>? rank,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (uid != null) 'uid': uid,
      if (owner != null) 'owner': owner,
      if (started != null) 'started': started,
      if (mode != null) 'mode': mode,
      if (length != null) 'length': length,
      if (botLevel != null) 'bot_level': botLevel,
      if (stage != null) 'stage': stage,
      if (seat != null) 'seat': seat,
      if (names != null) 'names': names,
      if (finalScores != null) 'final_scores': finalScores,
      if (rank != null) 'rank': rank,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GamesCompanion copyWith({
    Value<String>? uid,
    Value<String>? owner,
    Value<DateTime>? started,
    Value<String>? mode,
    Value<String>? length,
    Value<String>? botLevel,
    Value<int?>? stage,
    Value<int>? seat,
    Value<String>? names,
    Value<String?>? finalScores,
    Value<int?>? rank,
    Value<int>? rowid,
  }) {
    return GamesCompanion(
      uid: uid ?? this.uid,
      owner: owner ?? this.owner,
      started: started ?? this.started,
      mode: mode ?? this.mode,
      length: length ?? this.length,
      botLevel: botLevel ?? this.botLevel,
      stage: stage ?? this.stage,
      seat: seat ?? this.seat,
      names: names ?? this.names,
      finalScores: finalScores ?? this.finalScores,
      rank: rank ?? this.rank,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (uid.present) {
      map['uid'] = Variable<String>(uid.value);
    }
    if (owner.present) {
      map['owner'] = Variable<String>(owner.value);
    }
    if (started.present) {
      map['started'] = Variable<DateTime>(started.value);
    }
    if (mode.present) {
      map['mode'] = Variable<String>(mode.value);
    }
    if (length.present) {
      map['length'] = Variable<String>(length.value);
    }
    if (botLevel.present) {
      map['bot_level'] = Variable<String>(botLevel.value);
    }
    if (stage.present) {
      map['stage'] = Variable<int>(stage.value);
    }
    if (seat.present) {
      map['seat'] = Variable<int>(seat.value);
    }
    if (names.present) {
      map['names'] = Variable<String>(names.value);
    }
    if (finalScores.present) {
      map['final_scores'] = Variable<String>(finalScores.value);
    }
    if (rank.present) {
      map['rank'] = Variable<int>(rank.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GamesCompanion(')
          ..write('uid: $uid, ')
          ..write('owner: $owner, ')
          ..write('started: $started, ')
          ..write('mode: $mode, ')
          ..write('length: $length, ')
          ..write('botLevel: $botLevel, ')
          ..write('stage: $stage, ')
          ..write('seat: $seat, ')
          ..write('names: $names, ')
          ..write('finalScores: $finalScores, ')
          ..write('rank: $rank, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $HandsTable extends Hands with TableInfo<$HandsTable, HandRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HandsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _gameMeta = const VerificationMeta('game');
  @override
  late final GeneratedColumn<String> game = GeneratedColumn<String>(
    'game',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES games (uid)',
    ),
  );
  static const VerificationMeta _idxMeta = const VerificationMeta('idx');
  @override
  late final GeneratedColumn<int> idx = GeneratedColumn<int>(
    'idx',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _resultMeta = const VerificationMeta('result');
  @override
  late final GeneratedColumn<String> result = GeneratedColumn<String>(
    'result',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deltaMeta = const VerificationMeta('delta');
  @override
  late final GeneratedColumn<int> delta = GeneratedColumn<int>(
    'delta',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _riichiMeta = const VerificationMeta('riichi');
  @override
  late final GeneratedColumn<bool> riichi = GeneratedColumn<bool>(
    'riichi',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("riichi" IN (0, 1))',
    ),
  );
  static const VerificationMeta _openedMeta = const VerificationMeta('opened');
  @override
  late final GeneratedColumn<bool> opened = GeneratedColumn<bool>(
    'opened',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("opened" IN (0, 1))',
    ),
  );
  static const VerificationMeta _tenpaiMeta = const VerificationMeta('tenpai');
  @override
  late final GeneratedColumn<bool> tenpai = GeneratedColumn<bool>(
    'tenpai',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("tenpai" IN (0, 1))',
    ),
  );
  static const VerificationMeta _hanMeta = const VerificationMeta('han');
  @override
  late final GeneratedColumn<int> han = GeneratedColumn<int>(
    'han',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fuMeta = const VerificationMeta('fu');
  @override
  late final GeneratedColumn<int> fu = GeneratedColumn<int>(
    'fu',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _yakuMeta = const VerificationMeta('yaku');
  @override
  late final GeneratedColumn<String> yaku = GeneratedColumn<String>(
    'yaku',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _logMeta = const VerificationMeta('log');
  @override
  late final GeneratedColumn<String> log = GeneratedColumn<String>(
    'log',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _decisionsMeta = const VerificationMeta(
    'decisions',
  );
  @override
  late final GeneratedColumn<String> decisions = GeneratedColumn<String>(
    'decisions',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _gradesMeta = const VerificationMeta('grades');
  @override
  late final GeneratedColumn<String> grades = GeneratedColumn<String>(
    'grades',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    game,
    idx,
    result,
    delta,
    riichi,
    opened,
    tenpai,
    han,
    fu,
    yaku,
    log,
    decisions,
    grades,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'hands';
  @override
  VerificationContext validateIntegrity(
    Insertable<HandRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('game')) {
      context.handle(
        _gameMeta,
        game.isAcceptableOrUnknown(data['game']!, _gameMeta),
      );
    } else if (isInserting) {
      context.missing(_gameMeta);
    }
    if (data.containsKey('idx')) {
      context.handle(
        _idxMeta,
        idx.isAcceptableOrUnknown(data['idx']!, _idxMeta),
      );
    } else if (isInserting) {
      context.missing(_idxMeta);
    }
    if (data.containsKey('result')) {
      context.handle(
        _resultMeta,
        result.isAcceptableOrUnknown(data['result']!, _resultMeta),
      );
    } else if (isInserting) {
      context.missing(_resultMeta);
    }
    if (data.containsKey('delta')) {
      context.handle(
        _deltaMeta,
        delta.isAcceptableOrUnknown(data['delta']!, _deltaMeta),
      );
    } else if (isInserting) {
      context.missing(_deltaMeta);
    }
    if (data.containsKey('riichi')) {
      context.handle(
        _riichiMeta,
        riichi.isAcceptableOrUnknown(data['riichi']!, _riichiMeta),
      );
    } else if (isInserting) {
      context.missing(_riichiMeta);
    }
    if (data.containsKey('opened')) {
      context.handle(
        _openedMeta,
        opened.isAcceptableOrUnknown(data['opened']!, _openedMeta),
      );
    } else if (isInserting) {
      context.missing(_openedMeta);
    }
    if (data.containsKey('tenpai')) {
      context.handle(
        _tenpaiMeta,
        tenpai.isAcceptableOrUnknown(data['tenpai']!, _tenpaiMeta),
      );
    } else if (isInserting) {
      context.missing(_tenpaiMeta);
    }
    if (data.containsKey('han')) {
      context.handle(
        _hanMeta,
        han.isAcceptableOrUnknown(data['han']!, _hanMeta),
      );
    }
    if (data.containsKey('fu')) {
      context.handle(_fuMeta, fu.isAcceptableOrUnknown(data['fu']!, _fuMeta));
    }
    if (data.containsKey('yaku')) {
      context.handle(
        _yakuMeta,
        yaku.isAcceptableOrUnknown(data['yaku']!, _yakuMeta),
      );
    } else if (isInserting) {
      context.missing(_yakuMeta);
    }
    if (data.containsKey('log')) {
      context.handle(
        _logMeta,
        log.isAcceptableOrUnknown(data['log']!, _logMeta),
      );
    } else if (isInserting) {
      context.missing(_logMeta);
    }
    if (data.containsKey('decisions')) {
      context.handle(
        _decisionsMeta,
        decisions.isAcceptableOrUnknown(data['decisions']!, _decisionsMeta),
      );
    } else if (isInserting) {
      context.missing(_decisionsMeta);
    }
    if (data.containsKey('grades')) {
      context.handle(
        _gradesMeta,
        grades.isAcceptableOrUnknown(data['grades']!, _gradesMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {game, idx};
  @override
  HandRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HandRow(
      game: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}game'],
      )!,
      idx: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}idx'],
      )!,
      result: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}result'],
      )!,
      delta: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}delta'],
      )!,
      riichi: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}riichi'],
      )!,
      opened: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}opened'],
      )!,
      tenpai: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}tenpai'],
      )!,
      han: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}han'],
      ),
      fu: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}fu'],
      ),
      yaku: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}yaku'],
      )!,
      log: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}log'],
      )!,
      decisions: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}decisions'],
      )!,
      grades: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}grades'],
      ),
    );
  }

  @override
  $HandsTable createAlias(String alias) {
    return $HandsTable(attachedDatabase, alias);
  }
}

class HandRow extends DataClass implements Insertable<HandRow> {
  final String game;

  /// roundWind * 1000 + dealer * 100 + honba: unique in a game, and the
  /// same after a resume or a host migration.
  final int idx;

  /// tsumo, ron, dealIn, otherWin or draw.
  final String result;
  final int delta;
  final bool riichi;
  final bool opened;

  /// In tenpai when the wall ran out.
  final bool tenpai;
  final int? han;
  final int? fu;

  /// Yaku names of this player's win, as a JSON list.
  final String yaku;

  /// Every event of the hand as JSON: the full log when this device ran the
  /// room (solo or host), else what this seat saw.
  final String log;

  /// The player's decisions as JSON: `{at, legal, played}`, where `at` is
  /// how many events of [log] they had seen. Enough for the tutor to go
  /// over the hand afterwards, whoever hosted it.
  final String decisions;

  /// Tutor grades counted live (best, good, inaccuracy, mistake), when the
  /// player had help on.
  final String? grades;
  const HandRow({
    required this.game,
    required this.idx,
    required this.result,
    required this.delta,
    required this.riichi,
    required this.opened,
    required this.tenpai,
    this.han,
    this.fu,
    required this.yaku,
    required this.log,
    required this.decisions,
    this.grades,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['game'] = Variable<String>(game);
    map['idx'] = Variable<int>(idx);
    map['result'] = Variable<String>(result);
    map['delta'] = Variable<int>(delta);
    map['riichi'] = Variable<bool>(riichi);
    map['opened'] = Variable<bool>(opened);
    map['tenpai'] = Variable<bool>(tenpai);
    if (!nullToAbsent || han != null) {
      map['han'] = Variable<int>(han);
    }
    if (!nullToAbsent || fu != null) {
      map['fu'] = Variable<int>(fu);
    }
    map['yaku'] = Variable<String>(yaku);
    map['log'] = Variable<String>(log);
    map['decisions'] = Variable<String>(decisions);
    if (!nullToAbsent || grades != null) {
      map['grades'] = Variable<String>(grades);
    }
    return map;
  }

  HandsCompanion toCompanion(bool nullToAbsent) {
    return HandsCompanion(
      game: Value(game),
      idx: Value(idx),
      result: Value(result),
      delta: Value(delta),
      riichi: Value(riichi),
      opened: Value(opened),
      tenpai: Value(tenpai),
      han: han == null && nullToAbsent ? const Value.absent() : Value(han),
      fu: fu == null && nullToAbsent ? const Value.absent() : Value(fu),
      yaku: Value(yaku),
      log: Value(log),
      decisions: Value(decisions),
      grades: grades == null && nullToAbsent
          ? const Value.absent()
          : Value(grades),
    );
  }

  factory HandRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HandRow(
      game: serializer.fromJson<String>(json['game']),
      idx: serializer.fromJson<int>(json['idx']),
      result: serializer.fromJson<String>(json['result']),
      delta: serializer.fromJson<int>(json['delta']),
      riichi: serializer.fromJson<bool>(json['riichi']),
      opened: serializer.fromJson<bool>(json['opened']),
      tenpai: serializer.fromJson<bool>(json['tenpai']),
      han: serializer.fromJson<int?>(json['han']),
      fu: serializer.fromJson<int?>(json['fu']),
      yaku: serializer.fromJson<String>(json['yaku']),
      log: serializer.fromJson<String>(json['log']),
      decisions: serializer.fromJson<String>(json['decisions']),
      grades: serializer.fromJson<String?>(json['grades']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'game': serializer.toJson<String>(game),
      'idx': serializer.toJson<int>(idx),
      'result': serializer.toJson<String>(result),
      'delta': serializer.toJson<int>(delta),
      'riichi': serializer.toJson<bool>(riichi),
      'opened': serializer.toJson<bool>(opened),
      'tenpai': serializer.toJson<bool>(tenpai),
      'han': serializer.toJson<int?>(han),
      'fu': serializer.toJson<int?>(fu),
      'yaku': serializer.toJson<String>(yaku),
      'log': serializer.toJson<String>(log),
      'decisions': serializer.toJson<String>(decisions),
      'grades': serializer.toJson<String?>(grades),
    };
  }

  HandRow copyWith({
    String? game,
    int? idx,
    String? result,
    int? delta,
    bool? riichi,
    bool? opened,
    bool? tenpai,
    Value<int?> han = const Value.absent(),
    Value<int?> fu = const Value.absent(),
    String? yaku,
    String? log,
    String? decisions,
    Value<String?> grades = const Value.absent(),
  }) => HandRow(
    game: game ?? this.game,
    idx: idx ?? this.idx,
    result: result ?? this.result,
    delta: delta ?? this.delta,
    riichi: riichi ?? this.riichi,
    opened: opened ?? this.opened,
    tenpai: tenpai ?? this.tenpai,
    han: han.present ? han.value : this.han,
    fu: fu.present ? fu.value : this.fu,
    yaku: yaku ?? this.yaku,
    log: log ?? this.log,
    decisions: decisions ?? this.decisions,
    grades: grades.present ? grades.value : this.grades,
  );
  HandRow copyWithCompanion(HandsCompanion data) {
    return HandRow(
      game: data.game.present ? data.game.value : this.game,
      idx: data.idx.present ? data.idx.value : this.idx,
      result: data.result.present ? data.result.value : this.result,
      delta: data.delta.present ? data.delta.value : this.delta,
      riichi: data.riichi.present ? data.riichi.value : this.riichi,
      opened: data.opened.present ? data.opened.value : this.opened,
      tenpai: data.tenpai.present ? data.tenpai.value : this.tenpai,
      han: data.han.present ? data.han.value : this.han,
      fu: data.fu.present ? data.fu.value : this.fu,
      yaku: data.yaku.present ? data.yaku.value : this.yaku,
      log: data.log.present ? data.log.value : this.log,
      decisions: data.decisions.present ? data.decisions.value : this.decisions,
      grades: data.grades.present ? data.grades.value : this.grades,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HandRow(')
          ..write('game: $game, ')
          ..write('idx: $idx, ')
          ..write('result: $result, ')
          ..write('delta: $delta, ')
          ..write('riichi: $riichi, ')
          ..write('opened: $opened, ')
          ..write('tenpai: $tenpai, ')
          ..write('han: $han, ')
          ..write('fu: $fu, ')
          ..write('yaku: $yaku, ')
          ..write('log: $log, ')
          ..write('decisions: $decisions, ')
          ..write('grades: $grades')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    game,
    idx,
    result,
    delta,
    riichi,
    opened,
    tenpai,
    han,
    fu,
    yaku,
    log,
    decisions,
    grades,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HandRow &&
          other.game == this.game &&
          other.idx == this.idx &&
          other.result == this.result &&
          other.delta == this.delta &&
          other.riichi == this.riichi &&
          other.opened == this.opened &&
          other.tenpai == this.tenpai &&
          other.han == this.han &&
          other.fu == this.fu &&
          other.yaku == this.yaku &&
          other.log == this.log &&
          other.decisions == this.decisions &&
          other.grades == this.grades);
}

class HandsCompanion extends UpdateCompanion<HandRow> {
  final Value<String> game;
  final Value<int> idx;
  final Value<String> result;
  final Value<int> delta;
  final Value<bool> riichi;
  final Value<bool> opened;
  final Value<bool> tenpai;
  final Value<int?> han;
  final Value<int?> fu;
  final Value<String> yaku;
  final Value<String> log;
  final Value<String> decisions;
  final Value<String?> grades;
  final Value<int> rowid;
  const HandsCompanion({
    this.game = const Value.absent(),
    this.idx = const Value.absent(),
    this.result = const Value.absent(),
    this.delta = const Value.absent(),
    this.riichi = const Value.absent(),
    this.opened = const Value.absent(),
    this.tenpai = const Value.absent(),
    this.han = const Value.absent(),
    this.fu = const Value.absent(),
    this.yaku = const Value.absent(),
    this.log = const Value.absent(),
    this.decisions = const Value.absent(),
    this.grades = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  HandsCompanion.insert({
    required String game,
    required int idx,
    required String result,
    required int delta,
    required bool riichi,
    required bool opened,
    required bool tenpai,
    this.han = const Value.absent(),
    this.fu = const Value.absent(),
    required String yaku,
    required String log,
    required String decisions,
    this.grades = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : game = Value(game),
       idx = Value(idx),
       result = Value(result),
       delta = Value(delta),
       riichi = Value(riichi),
       opened = Value(opened),
       tenpai = Value(tenpai),
       yaku = Value(yaku),
       log = Value(log),
       decisions = Value(decisions);
  static Insertable<HandRow> custom({
    Expression<String>? game,
    Expression<int>? idx,
    Expression<String>? result,
    Expression<int>? delta,
    Expression<bool>? riichi,
    Expression<bool>? opened,
    Expression<bool>? tenpai,
    Expression<int>? han,
    Expression<int>? fu,
    Expression<String>? yaku,
    Expression<String>? log,
    Expression<String>? decisions,
    Expression<String>? grades,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (game != null) 'game': game,
      if (idx != null) 'idx': idx,
      if (result != null) 'result': result,
      if (delta != null) 'delta': delta,
      if (riichi != null) 'riichi': riichi,
      if (opened != null) 'opened': opened,
      if (tenpai != null) 'tenpai': tenpai,
      if (han != null) 'han': han,
      if (fu != null) 'fu': fu,
      if (yaku != null) 'yaku': yaku,
      if (log != null) 'log': log,
      if (decisions != null) 'decisions': decisions,
      if (grades != null) 'grades': grades,
      if (rowid != null) 'rowid': rowid,
    });
  }

  HandsCompanion copyWith({
    Value<String>? game,
    Value<int>? idx,
    Value<String>? result,
    Value<int>? delta,
    Value<bool>? riichi,
    Value<bool>? opened,
    Value<bool>? tenpai,
    Value<int?>? han,
    Value<int?>? fu,
    Value<String>? yaku,
    Value<String>? log,
    Value<String>? decisions,
    Value<String?>? grades,
    Value<int>? rowid,
  }) {
    return HandsCompanion(
      game: game ?? this.game,
      idx: idx ?? this.idx,
      result: result ?? this.result,
      delta: delta ?? this.delta,
      riichi: riichi ?? this.riichi,
      opened: opened ?? this.opened,
      tenpai: tenpai ?? this.tenpai,
      han: han ?? this.han,
      fu: fu ?? this.fu,
      yaku: yaku ?? this.yaku,
      log: log ?? this.log,
      decisions: decisions ?? this.decisions,
      grades: grades ?? this.grades,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (game.present) {
      map['game'] = Variable<String>(game.value);
    }
    if (idx.present) {
      map['idx'] = Variable<int>(idx.value);
    }
    if (result.present) {
      map['result'] = Variable<String>(result.value);
    }
    if (delta.present) {
      map['delta'] = Variable<int>(delta.value);
    }
    if (riichi.present) {
      map['riichi'] = Variable<bool>(riichi.value);
    }
    if (opened.present) {
      map['opened'] = Variable<bool>(opened.value);
    }
    if (tenpai.present) {
      map['tenpai'] = Variable<bool>(tenpai.value);
    }
    if (han.present) {
      map['han'] = Variable<int>(han.value);
    }
    if (fu.present) {
      map['fu'] = Variable<int>(fu.value);
    }
    if (yaku.present) {
      map['yaku'] = Variable<String>(yaku.value);
    }
    if (log.present) {
      map['log'] = Variable<String>(log.value);
    }
    if (decisions.present) {
      map['decisions'] = Variable<String>(decisions.value);
    }
    if (grades.present) {
      map['grades'] = Variable<String>(grades.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HandsCompanion(')
          ..write('game: $game, ')
          ..write('idx: $idx, ')
          ..write('result: $result, ')
          ..write('delta: $delta, ')
          ..write('riichi: $riichi, ')
          ..write('opened: $opened, ')
          ..write('tenpai: $tenpai, ')
          ..write('han: $han, ')
          ..write('fu: $fu, ')
          ..write('yaku: $yaku, ')
          ..write('log: $log, ')
          ..write('decisions: $decisions, ')
          ..write('grades: $grades, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $KvTable extends Kv with TableInfo<$KvTable, KvRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $KvTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'kv';
  @override
  VerificationContext validateIntegrity(
    Insertable<KvRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  KvRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return KvRow(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $KvTable createAlias(String alias) {
    return $KvTable(attachedDatabase, alias);
  }
}

class KvRow extends DataClass implements Insertable<KvRow> {
  final String key;
  final String value;
  const KvRow({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  KvCompanion toCompanion(bool nullToAbsent) {
    return KvCompanion(key: Value(key), value: Value(value));
  }

  factory KvRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return KvRow(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  KvRow copyWith({String? key, String? value}) =>
      KvRow(key: key ?? this.key, value: value ?? this.value);
  KvRow copyWithCompanion(KvCompanion data) {
    return KvRow(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('KvRow(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is KvRow && other.key == this.key && other.value == this.value);
}

class KvCompanion extends UpdateCompanion<KvRow> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const KvCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  KvCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<KvRow> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  KvCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return KvCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('KvCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDb extends GeneratedDatabase {
  _$AppDb(QueryExecutor e) : super(e);
  $AppDbManager get managers => $AppDbManager(this);
  late final $GamesTable games = $GamesTable(this);
  late final $HandsTable hands = $HandsTable(this);
  late final $KvTable kv = $KvTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [games, hands, kv];
}

typedef $$GamesTableCreateCompanionBuilder = GamesCompanion Function({
  required String uid,
  required String owner,
  required DateTime started,
  required String mode,
  required String length,
  required String botLevel,
  Value<int?> stage,
  required int seat,
  required String names,
  Value<String?> finalScores,
  Value<int?> rank,
  Value<int> rowid,
});
typedef $$GamesTableUpdateCompanionBuilder = GamesCompanion Function({
  Value<String> uid,
  Value<String> owner,
  Value<DateTime> started,
  Value<String> mode,
  Value<String> length,
  Value<String> botLevel,
  Value<int?> stage,
  Value<int> seat,
  Value<String> names,
  Value<String?> finalScores,
  Value<int?> rank,
  Value<int> rowid,
});

final class $$GamesTableReferences
    extends BaseReferences<_$AppDb, $GamesTable, GameRow> {
  $$GamesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$HandsTable, List<HandRow>> _handsRefsTable(
    _$AppDb db,
  ) => MultiTypedResultKey.fromTable(
    db.hands,
    aliasName: 'games__uid__hands__game',
  );

  $$HandsTableProcessedTableManager get handsRefs {
    final manager = $$HandsTableTableManager(
      $_db,
      $_db.hands,
    ).filter((f) => f.game.uid.sqlEquals($_itemColumn<String>('uid')!));

    final cache = $_typedResult.readTableOrNull(_handsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$GamesTableFilterComposer extends Composer<_$AppDb, $GamesTable> {
  $$GamesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get uid => $composableBuilder(
    column: $table.uid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get owner => $composableBuilder(
    column: $table.owner,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get started => $composableBuilder(
    column: $table.started,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get length => $composableBuilder(
    column: $table.length,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get botLevel => $composableBuilder(
    column: $table.botLevel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get stage => $composableBuilder(
    column: $table.stage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get seat => $composableBuilder(
    column: $table.seat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get names => $composableBuilder(
    column: $table.names,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get finalScores => $composableBuilder(
    column: $table.finalScores,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rank => $composableBuilder(
    column: $table.rank,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> handsRefs(
    Expression<bool> Function($$HandsTableFilterComposer f) f,
  ) {
    final $$HandsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.uid,
      referencedTable: $db.hands,
      getReferencedColumn: (t) => t.game,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HandsTableFilterComposer(
            $db: $db,
            $table: $db.hands,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$GamesTableOrderingComposer extends Composer<_$AppDb, $GamesTable> {
  $$GamesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get uid => $composableBuilder(
    column: $table.uid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get owner => $composableBuilder(
    column: $table.owner,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get started => $composableBuilder(
    column: $table.started,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get length => $composableBuilder(
    column: $table.length,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get botLevel => $composableBuilder(
    column: $table.botLevel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get stage => $composableBuilder(
    column: $table.stage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get seat => $composableBuilder(
    column: $table.seat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get names => $composableBuilder(
    column: $table.names,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get finalScores => $composableBuilder(
    column: $table.finalScores,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rank => $composableBuilder(
    column: $table.rank,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$GamesTableAnnotationComposer extends Composer<_$AppDb, $GamesTable> {
  $$GamesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get uid =>
      $composableBuilder(column: $table.uid, builder: (column) => column);

  GeneratedColumn<String> get owner =>
      $composableBuilder(column: $table.owner, builder: (column) => column);

  GeneratedColumn<DateTime> get started =>
      $composableBuilder(column: $table.started, builder: (column) => column);

  GeneratedColumn<String> get mode =>
      $composableBuilder(column: $table.mode, builder: (column) => column);

  GeneratedColumn<String> get length =>
      $composableBuilder(column: $table.length, builder: (column) => column);

  GeneratedColumn<String> get botLevel =>
      $composableBuilder(column: $table.botLevel, builder: (column) => column);

  GeneratedColumn<int> get stage =>
      $composableBuilder(column: $table.stage, builder: (column) => column);

  GeneratedColumn<int> get seat =>
      $composableBuilder(column: $table.seat, builder: (column) => column);

  GeneratedColumn<String> get names =>
      $composableBuilder(column: $table.names, builder: (column) => column);

  GeneratedColumn<String> get finalScores => $composableBuilder(
    column: $table.finalScores,
    builder: (column) => column,
  );

  GeneratedColumn<int> get rank =>
      $composableBuilder(column: $table.rank, builder: (column) => column);

  Expression<T> handsRefs<T extends Object>(
    Expression<T> Function($$HandsTableAnnotationComposer a) f,
  ) {
    final $$HandsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.uid,
      referencedTable: $db.hands,
      getReferencedColumn: (t) => t.game,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HandsTableAnnotationComposer(
            $db: $db,
            $table: $db.hands,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$GamesTableTableManager
    extends
        RootTableManager<
          _$AppDb,
          $GamesTable,
          GameRow,
          $$GamesTableFilterComposer,
          $$GamesTableOrderingComposer,
          $$GamesTableAnnotationComposer,
          $$GamesTableCreateCompanionBuilder,
          $$GamesTableUpdateCompanionBuilder,
          (GameRow, $$GamesTableReferences),
          GameRow,
          PrefetchHooks Function({bool handsRefs})
        > {
  $$GamesTableTableManager(_$AppDb db, $GamesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GamesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GamesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GamesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> uid = const Value.absent(),
                Value<String> owner = const Value.absent(),
                Value<DateTime> started = const Value.absent(),
                Value<String> mode = const Value.absent(),
                Value<String> length = const Value.absent(),
                Value<String> botLevel = const Value.absent(),
                Value<int?> stage = const Value.absent(),
                Value<int> seat = const Value.absent(),
                Value<String> names = const Value.absent(),
                Value<String?> finalScores = const Value.absent(),
                Value<int?> rank = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GamesCompanion(
                uid: uid,
                owner: owner,
                started: started,
                mode: mode,
                length: length,
                botLevel: botLevel,
                stage: stage,
                seat: seat,
                names: names,
                finalScores: finalScores,
                rank: rank,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String uid,
                required String owner,
                required DateTime started,
                required String mode,
                required String length,
                required String botLevel,
                Value<int?> stage = const Value.absent(),
                required int seat,
                required String names,
                Value<String?> finalScores = const Value.absent(),
                Value<int?> rank = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GamesCompanion.insert(
                uid: uid,
                owner: owner,
                started: started,
                mode: mode,
                length: length,
                botLevel: botLevel,
                stage: stage,
                seat: seat,
                names: names,
                finalScores: finalScores,
                rank: rank,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$GamesTable, GameRow>(table),
                  $$GamesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({handsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (handsRefs) db.hands],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (handsRefs)
                    await $_getPrefetchedDataByColumns<
                      GameRow,
                      $GamesTable,
                      HandRow,
                      $HandsTable
                    >(
                      currentTable: table,
                      referencedTable: $$GamesTableReferences._handsRefsTable(
                        db,
                      ),
                      managerFromTypedResult: (p0) =>
                          $$GamesTableReferences(db, table, p0).handsRefs,
                      currentColumn: 'uid',
                      referencedColumn: 'game',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$GamesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDb,
      $GamesTable,
      GameRow,
      $$GamesTableFilterComposer,
      $$GamesTableOrderingComposer,
      $$GamesTableAnnotationComposer,
      $$GamesTableCreateCompanionBuilder,
      $$GamesTableUpdateCompanionBuilder,
      (GameRow, $$GamesTableReferences),
      GameRow,
      PrefetchHooks Function({bool handsRefs})
    >;
typedef $$HandsTableCreateCompanionBuilder = HandsCompanion Function({
  required String game,
  required int idx,
  required String result,
  required int delta,
  required bool riichi,
  required bool opened,
  required bool tenpai,
  Value<int?> han,
  Value<int?> fu,
  required String yaku,
  required String log,
  required String decisions,
  Value<String?> grades,
  Value<int> rowid,
});
typedef $$HandsTableUpdateCompanionBuilder = HandsCompanion Function({
  Value<String> game,
  Value<int> idx,
  Value<String> result,
  Value<int> delta,
  Value<bool> riichi,
  Value<bool> opened,
  Value<bool> tenpai,
  Value<int?> han,
  Value<int?> fu,
  Value<String> yaku,
  Value<String> log,
  Value<String> decisions,
  Value<String?> grades,
  Value<int> rowid,
});

final class $$HandsTableReferences
    extends BaseReferences<_$AppDb, $HandsTable, HandRow> {
  $$HandsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $GamesTable _gameTable(_$AppDb db) =>
      db.games.createAlias('hands__game__games__uid');

  $$GamesTableProcessedTableManager get game {
    final $_column = $_itemColumn<String>('game')!;

    final manager = $$GamesTableTableManager(
      $_db,
      $_db.games,
    ).filter((f) => f.uid.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_gameTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$HandsTableFilterComposer extends Composer<_$AppDb, $HandsTable> {
  $$HandsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get idx => $composableBuilder(
    column: $table.idx,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get result => $composableBuilder(
    column: $table.result,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get delta => $composableBuilder(
    column: $table.delta,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get riichi => $composableBuilder(
    column: $table.riichi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get opened => $composableBuilder(
    column: $table.opened,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get tenpai => $composableBuilder(
    column: $table.tenpai,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get han => $composableBuilder(
    column: $table.han,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fu => $composableBuilder(
    column: $table.fu,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get yaku => $composableBuilder(
    column: $table.yaku,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get log => $composableBuilder(
    column: $table.log,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get decisions => $composableBuilder(
    column: $table.decisions,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get grades => $composableBuilder(
    column: $table.grades,
    builder: (column) => ColumnFilters(column),
  );

  $$GamesTableFilterComposer get game {
    final $$GamesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.game,
      referencedTable: $db.games,
      getReferencedColumn: (t) => t.uid,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GamesTableFilterComposer(
            $db: $db,
            $table: $db.games,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$HandsTableOrderingComposer extends Composer<_$AppDb, $HandsTable> {
  $$HandsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get idx => $composableBuilder(
    column: $table.idx,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get result => $composableBuilder(
    column: $table.result,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get delta => $composableBuilder(
    column: $table.delta,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get riichi => $composableBuilder(
    column: $table.riichi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get opened => $composableBuilder(
    column: $table.opened,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get tenpai => $composableBuilder(
    column: $table.tenpai,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get han => $composableBuilder(
    column: $table.han,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fu => $composableBuilder(
    column: $table.fu,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get yaku => $composableBuilder(
    column: $table.yaku,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get log => $composableBuilder(
    column: $table.log,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get decisions => $composableBuilder(
    column: $table.decisions,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get grades => $composableBuilder(
    column: $table.grades,
    builder: (column) => ColumnOrderings(column),
  );

  $$GamesTableOrderingComposer get game {
    final $$GamesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.game,
      referencedTable: $db.games,
      getReferencedColumn: (t) => t.uid,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GamesTableOrderingComposer(
            $db: $db,
            $table: $db.games,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$HandsTableAnnotationComposer extends Composer<_$AppDb, $HandsTable> {
  $$HandsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get idx =>
      $composableBuilder(column: $table.idx, builder: (column) => column);

  GeneratedColumn<String> get result =>
      $composableBuilder(column: $table.result, builder: (column) => column);

  GeneratedColumn<int> get delta =>
      $composableBuilder(column: $table.delta, builder: (column) => column);

  GeneratedColumn<bool> get riichi =>
      $composableBuilder(column: $table.riichi, builder: (column) => column);

  GeneratedColumn<bool> get opened =>
      $composableBuilder(column: $table.opened, builder: (column) => column);

  GeneratedColumn<bool> get tenpai =>
      $composableBuilder(column: $table.tenpai, builder: (column) => column);

  GeneratedColumn<int> get han =>
      $composableBuilder(column: $table.han, builder: (column) => column);

  GeneratedColumn<int> get fu =>
      $composableBuilder(column: $table.fu, builder: (column) => column);

  GeneratedColumn<String> get yaku =>
      $composableBuilder(column: $table.yaku, builder: (column) => column);

  GeneratedColumn<String> get log =>
      $composableBuilder(column: $table.log, builder: (column) => column);

  GeneratedColumn<String> get decisions =>
      $composableBuilder(column: $table.decisions, builder: (column) => column);

  GeneratedColumn<String> get grades =>
      $composableBuilder(column: $table.grades, builder: (column) => column);

  $$GamesTableAnnotationComposer get game {
    final $$GamesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.game,
      referencedTable: $db.games,
      getReferencedColumn: (t) => t.uid,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GamesTableAnnotationComposer(
            $db: $db,
            $table: $db.games,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$HandsTableTableManager
    extends
        RootTableManager<
          _$AppDb,
          $HandsTable,
          HandRow,
          $$HandsTableFilterComposer,
          $$HandsTableOrderingComposer,
          $$HandsTableAnnotationComposer,
          $$HandsTableCreateCompanionBuilder,
          $$HandsTableUpdateCompanionBuilder,
          (HandRow, $$HandsTableReferences),
          HandRow,
          PrefetchHooks Function({bool game})
        > {
  $$HandsTableTableManager(_$AppDb db, $HandsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HandsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HandsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HandsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> game = const Value.absent(),
                Value<int> idx = const Value.absent(),
                Value<String> result = const Value.absent(),
                Value<int> delta = const Value.absent(),
                Value<bool> riichi = const Value.absent(),
                Value<bool> opened = const Value.absent(),
                Value<bool> tenpai = const Value.absent(),
                Value<int?> han = const Value.absent(),
                Value<int?> fu = const Value.absent(),
                Value<String> yaku = const Value.absent(),
                Value<String> log = const Value.absent(),
                Value<String> decisions = const Value.absent(),
                Value<String?> grades = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HandsCompanion(
                game: game,
                idx: idx,
                result: result,
                delta: delta,
                riichi: riichi,
                opened: opened,
                tenpai: tenpai,
                han: han,
                fu: fu,
                yaku: yaku,
                log: log,
                decisions: decisions,
                grades: grades,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String game,
                required int idx,
                required String result,
                required int delta,
                required bool riichi,
                required bool opened,
                required bool tenpai,
                Value<int?> han = const Value.absent(),
                Value<int?> fu = const Value.absent(),
                required String yaku,
                required String log,
                required String decisions,
                Value<String?> grades = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HandsCompanion.insert(
                game: game,
                idx: idx,
                result: result,
                delta: delta,
                riichi: riichi,
                opened: opened,
                tenpai: tenpai,
                han: han,
                fu: fu,
                yaku: yaku,
                log: log,
                decisions: decisions,
                grades: grades,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$HandsTable, HandRow>(table),
                  $$HandsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({game = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (game) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.game,
                        referencedTable: $$HandsTableReferences._gameTable(db),
                        referencedColumn: $$HandsTableReferences
                            ._gameTable(db)
                            .uid,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$HandsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDb,
      $HandsTable,
      HandRow,
      $$HandsTableFilterComposer,
      $$HandsTableOrderingComposer,
      $$HandsTableAnnotationComposer,
      $$HandsTableCreateCompanionBuilder,
      $$HandsTableUpdateCompanionBuilder,
      (HandRow, $$HandsTableReferences),
      HandRow,
      PrefetchHooks Function({bool game})
    >;
typedef $$KvTableCreateCompanionBuilder = KvCompanion Function({
  required String key,
  required String value,
  Value<int> rowid,
});
typedef $$KvTableUpdateCompanionBuilder = KvCompanion Function({
  Value<String> key,
  Value<String> value,
  Value<int> rowid,
});

class $$KvTableFilterComposer extends Composer<_$AppDb, $KvTable> {
  $$KvTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$KvTableOrderingComposer extends Composer<_$AppDb, $KvTable> {
  $$KvTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$KvTableAnnotationComposer extends Composer<_$AppDb, $KvTable> {
  $$KvTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$KvTableTableManager
    extends
        RootTableManager<
          _$AppDb,
          $KvTable,
          KvRow,
          $$KvTableFilterComposer,
          $$KvTableOrderingComposer,
          $$KvTableAnnotationComposer,
          $$KvTableCreateCompanionBuilder,
          $$KvTableUpdateCompanionBuilder,
          (KvRow, BaseReferences<_$AppDb, $KvTable, KvRow>),
          KvRow,
          PrefetchHooks Function()
        > {
  $$KvTableTableManager(_$AppDb db, $KvTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$KvTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$KvTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$KvTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => KvCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback: ({
            required String key,
            required String value,
            Value<int> rowid = const Value.absent(),
          }) => KvCompanion.insert(key: key, value: value, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$KvTable, KvRow>(table),
                  BaseReferences<_$AppDb, $KvTable, KvRow>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$KvTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDb,
      $KvTable,
      KvRow,
      $$KvTableFilterComposer,
      $$KvTableOrderingComposer,
      $$KvTableAnnotationComposer,
      $$KvTableCreateCompanionBuilder,
      $$KvTableUpdateCompanionBuilder,
      (KvRow, BaseReferences<_$AppDb, $KvTable, KvRow>),
      KvRow,
      PrefetchHooks Function()
    >;

class $AppDbManager {
  final _$AppDb _db;
  $AppDbManager(this._db);
  $$GamesTableTableManager get games =>
      $$GamesTableTableManager(_db, _db.games);
  $$HandsTableTableManager get hands =>
      $$HandsTableTableManager(_db, _db.hands);
  $$KvTableTableManager get kv => $$KvTableTableManager(_db, _db.kv);
}
