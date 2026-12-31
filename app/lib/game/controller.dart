import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jantaku_ai/jantaku_ai.dart';
import 'package:jantaku_engine/jantaku_engine.dart';
import 'package:jantaku_netplay/jantaku_netplay.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../audio.dart';
import '../net/host_server.dart';
import '../net/ws_link.dart';
import '../content/campaign.dart';
import '../data/record.dart';
import '../data/store.dart';
import '../profile.dart';
import '../settings.dart';
import 'bot_runner.dart';

enum Phase { lobby, playing, handEnd, gameOver }

/// What the table shows: this player's redacted view plus what they may do.
class GameSnapshot {
  GameSnapshot({
    required this.client,
    required this.phase,
    this.end,
    this.migrating = false,
    this.advice,
    this.verdicts = const [],
  });

  /// The tutor's advice for the current decision, when assist is on.
  final Advice? advice;

  /// Judged moves of this hand, newest last.
  final List<Verdict> verdicts;

  /// The host went away and the room is moving to another device.
  final bool migrating;

  final RoomClient client;
  final Phase phase;

  /// The [HandWon] or [ExhaustiveDraw] that closed the hand.
  final Event? end;

  TableView? get view => client.view;
  List<Command> get legal => client.legal;
  int get seat => client.seat ?? -1;
  List<int>? get finalScores => client.finalScores;
  List<LobbySeat> get players => client.players;
}

/// How this device is in the room.
enum Role { solo, host, guest }

/// Every game, solo included, runs through a [HostRoom]: solo and host keep
/// it on this device, a guest reaches someone else's over a WebSocket. The
/// table always reads a [RoomClient], so it shows exactly what this seat may
/// see whichever way the game is played.
class GameController extends Notifier<GameSnapshot?> {
  HostRoom? room;
  HostServer? server;
  RoomClient? _client;
  StreamSubscription<void>? _sub;
  Role role = Role.solo;

  /// A bot plays this seat too (tests, demo).
  HeuristicBot? _autoplay;

  final _tutor = Tutor();
  Advice? _advice;
  List<Command> _advisedFor = const [];
  final _verdicts = <Verdict>[];
  Object? _verdictView;

  /// Sounds already played for the current view's log.
  Object? _heardView;
  int _heard = 0;
  bool _myTurn = false;
  late Audio _audio;

  /// The turn clock being warned about, and its pending ticks.
  Object? _warnedFor;
  final _ticks = <Timer>[];

  /// Clock ticks still to play on this turn.
  int get pendingTicks => _ticks.where((t) => t.isActive).length;

  @override
  GameSnapshot? build() {
    _audio = ref.read(audioProvider);
    ref.onDispose(_teardown);
    ref.listen(settingsProvider.select((s) => s.assist), (_, a) {
      _client?.setAssist(a != Assist.off);
      _emit();
    });
    return null;
  }

  bool get _assist => ref.read(settingsProvider).assist != Assist.off;

  RoomConfig _config({
    String? code,
    int? turnSeconds,
    BotLevel? level,
    GameLength? length,
  }) {
    final s = ref.read(settingsProvider);
    return RoomConfig(
      length: length ?? s.length,
      botLevel: level ?? s.level,
      code: code,
      turnSeconds: turnSeconds,
      botDelayMs: s.speed.delay.inMilliseconds,
      claimDelayMs: role == Role.solo ? (0, 0) : (300, 900),
    );
  }

  /// Campaign stage being played, recorded when the game ends.
  int? stage;
  bool _stageRecorded = false;

  /// A solo game against three bots, started right away. A campaign [stage]
  /// fixes the bot level and length.
  void startSolo({int? seed, bool autoplay = false, int? stage}) {
    _teardown();
    role = Role.solo;
    this.stage = stage;
    _stageRecorded = false;
    _newRecorder();
    final st = stage == null ? null : campaign[stage];
    final r = room = HostRoom(
      _config(level: st?.level, length: st?.length),
      seed: seed,
      runBot: runBot,
    );
    _joinLocal(autoplay: autoplay);
    // Deal once our own hello has seated us.
    late final StreamSubscription<void> once;
    once = _client!.changes.listen((_) {
      if (_client?.seat != null) {
        once.cancel();
        r.start();
      }
    });
  }

  static final _prefs = SharedPreferencesAsync();
  static const _savedKey = 'savedGame';
  Timer? _saveTimer;

  /// Whether a solo or hosted game was left unfinished on this device.
  static Future<bool> hasSaved() => _prefs.containsKey(_savedKey);

  /// Rebuilds the last unfinished game and sits this device back at its seat.
  /// A hosted game reopens the room so guests rejoin with their tokens.
  Future<void> resumeSaved() async {
    final raw = await _prefs.getString(_savedKey);
    if (raw == null) return;
    final j = jsonDecode(raw) as Map<String, Object?>;
    _teardown();
    role = Role.values.byName(j['role'] as String);
    stage = j['stage'] as int?;
    _stageRecorded = false;
    _newRecorder(uid: j['uid'] as String?);
    final r = room = HostRoom.restore(
      j['room'] as Map<String, Object?>,
      runBot: runBot,
    );
    final name = j['name'] as String?;
    if (role == Role.host) server = await HostServer.start(r, name: name);
    _joinLocal(code: r.config.code, name: name, token: j['token'] as String?);
    late final StreamSubscription<void> once;
    once = _client!.changes.listen((_) {
      if (_client?.seat != null) {
        once.cancel();
        r.resume();
      }
    });
  }

  void _scheduleSave() {
    if (role == Role.guest || room == null) return;
    _saveTimer ??= Timer(const Duration(milliseconds: 500), () {
      _saveTimer = null;
      final r = room;
      final c = _client;
      if (r == null || c == null || c.token == null) return;
      if (r.phase == RoomPhase.over) {
        _prefs.remove(_savedKey);
        return;
      }
      if (r.phase == RoomPhase.lobby) return;
      _prefs.setString(
        _savedKey,
        jsonEncode({
          'role': role.name,
          'name': r.seats[c.seat!].name,
          'token': c.token,
          'stage': ?stage,
          'uid': _recorder?.uid,
          'room': r.save(),
        }),
      );
    });
  }

  /// Opens a LAN room on this device; [start] deals once players are in.
  Future<void> host({String? code, int? turnSeconds, String? name}) async {
    _teardown();
    role = Role.host;
    _newRecorder();
    room = HostRoom(
      _config(code: code, turnSeconds: turnSeconds),
      runBot: runBot,
    );
    server = await HostServer.start(room!, name: name);
    _joinLocal(code: code, name: name);
  }

  /// Joins someone else's room. Throws if the host cannot be reached.
  Future<void> join(
    Uri uri, {
    required String name,
    String? code,
    String? token,
    bool spectate = false,
  }) async {
    _teardown();
    role = Role.guest;
    if (!spectate) _newRecorder();
    _name = name;
    _reach = spectate ? null : await HostServer.reach();
    final link = await WsLink.connect(uri);
    _attach(RoomClient(link, silence: _silence));
    _client!.hello(
      name: name,
      code: code,
      token: token,
      spectate: spectate,
      reach: _reach,
    );
  }

  /// A host not heard from for this long is gone (it beats every 2 s).
  static const _silence = Duration(seconds: 7);
  String _name = '';
  Reach? _reach;

  /// True while looking for the room after the host went away.
  bool migrating = false;

  /// The host went away mid-game: follow the room to its successor, or
  /// become the host if this device is next in line.
  Future<void> _migrate(RoomClient lost) async {
    if (migrating) return;
    migrating = true;
    _emit();
    final link = await failover(
      lost,
      dial: (r) async {
        for (final a in r.addresses) {
          try {
            return await WsLink.connect(
              Uri(scheme: 'ws', host: a, port: r.port, path: '/ws'),
            );
          } on Object {
            continue;
          }
        }
        throw StateError('no answer');
      },
      takeOver: HostServer.supported ? _takeOver : null,
    );
    migrating = false;
    if (!identical(_client, lost)) return;
    if (link == null) {
      _emit();
      return;
    }
    _sub?.cancel();
    _attach(rejoin(lost, link, name: _name, reach: _reach, silence: _silence));
  }

  Future<Link> _takeOver(Map<String, Object?> state) async {
    final r = room = HostRoom.restore(state, runBot: runBot);
    role = Role.host;
    server = await HostServer.start(r, name: _name);
    // Others need a few seconds to notice and reconnect before bots play.
    r.resume(grace: const Duration(seconds: 12));
    final (mine, theirs) = memoryLinks();
    r.accept(theirs);
    return mine;
  }

  void _joinLocal({
    bool autoplay = false,
    String? code,
    String? name,
    String? token,
  }) {
    final (mine, theirs) = memoryLinks();
    room!.accept(theirs);
    if (autoplay) _autoplay = HeuristicBot(BotLevel.advanced, seed: 1);
    _attach(RoomClient(mine));
    _client!.hello(name: name ?? 'You', code: code, token: token);
  }

  bool _assistSent = false;

  void _attach(RoomClient c) {
    _client = c;
    _assistSent = false;
    _sub = c.changes.listen((_) => _emit());
    _emit();
  }

  /// Host only: fills empty seats with bots and deals.
  void start() => room?.start();

  /// This player's command; ignored unless legal right now.
  void act(Command c) {
    final cl = _client;
    if (cl == null || !cl.legal.contains(c)) return;
    final a = _advice;
    if (a != null) _verdicts.add(_tutor.judge(a, c));
    _recorder?.decided(cl.view!, cl.legal, c);
    cl.act(c);
  }

  /// Writes this game to the history as it goes.
  Recorder? _recorder;

  void _newRecorder({String? uid}) =>
      _recorder = Recorder(ref.read(storeProvider), uid: uid);

  /// Done with the hand-end screen.
  void next() => _client?.ready();

  void quit() {
    _teardown();
    state = null;
  }

  void _teardown() {
    stage = null;
    _saveTimer?.cancel();
    _saveTimer = null;
    _sub?.cancel();
    _client?.close();
    server?.stop();
    room?.close();
    _sub = null;
    _client = null;
    server = null;
    room = null;
    _autoplay = null;
    _recorder = null;
    _advice = null;
    _advisedFor = const [];
    _verdicts.clear();
    _heardView = null;
    _heard = 0;
    _warnedFor = null;
    _stopTicks();
    _audio.music(false);
  }

  void _emit() {
    final c = _client;
    if (c == null) return;
    if (c.disconnected && role == Role.guest && !migrating) {
      scheduleMicrotask(() => _migrate(c));
    }
    final v = c.view;
    final phase = switch (c.phase) {
      'over' => Phase.gameOver,
      'lobby' => Phase.lobby,
      _ when v == null => Phase.lobby,
      _ when v.ended => Phase.handEnd,
      _ => Phase.playing,
    };
    final end = v != null && v.ended ? handEndFromJson(v.log.last) : null;
    if (c.seat != null && c.seat! >= 0 && !_assistSent) {
      _assistSent = true;
      if (_assist) c.setAssist(true);
    }
    if (!identical(v, _verdictView)) {
      _verdictView = v;
      _verdicts.clear();
    }
    if (!_assist || v == null || c.legal.isEmpty || c.seat! < 0) {
      _advice = null;
      _advisedFor = const [];
    } else if (!identical(c.legal, _advisedFor)) {
      _advisedFor = c.legal;
      _advice = _tutor.advise(v, c.legal);
    }
    _record(c, phase);
    _sound(c, phase);
    state = GameSnapshot(
      client: c,
      phase: phase,
      end: end,
      migrating: migrating,
      advice: _advice,
      verdicts: List.unmodifiable(_verdicts),
    );
    _scheduleSave();
    final st = stage;
    if (st != null && phase == Phase.gameOver && !_stageRecorded) {
      _stageRecorded = true;
      final scores = c.finalScores!;
      final me = c.seat!;
      final rank =
          1 +
          [
            for (var s = 0; s < 4; s++)
              if (scores[s] > scores[me] || scores[s] == scores[me] && s < me)
                s,
          ].length;
      ref.read(profileProvider.notifier).stagePlayed(st, rank);
    }
    final bot = _autoplay;
    if (bot != null && v != null && c.legal.isNotEmpty) {
      final cmd = bot.decide(v, c.legal);
      scheduleMicrotask(() {
        if (identical(_client, c)) act(cmd);
      });
    }
    _autoDiscardInRiichi(c);
  }

  void _record(RoomClient c, Phase phase) {
    final rec = _recorder;
    final v = c.view;
    if (rec == null || v == null || c.seat == null || c.seat! < 0) return;
    final s = ref.read(settingsProvider);
    final st = stage == null ? null : campaign[stage!];
    rec.game(
      mode: stage != null
          ? 'campaign'
          : role == Role.solo
          ? 'solo'
          : role.name,
      seat: c.seat!,
      names: [for (final p in c.players) p.name],
      length: (st?.length ?? s.length).name,
      botLevel: (room?.config.botLevel ?? st?.level ?? s.level).name,
      stage: stage,
      finalScores: phase == Phase.gameOver ? c.finalScores : null,
    );
    if (v.ended) {
      rec.hand(
        v,
        fullLog: role == Role.guest ? null : room?.fullHandLog,
        verdicts: _verdicts,
      );
    }
  }

  void _sound(RoomClient c, Phase phase) {
    final a = _audio;
    final v = c.view;
    a.music(phase == Phase.playing || phase == Phase.handEnd);
    if (v == null) return;
    if (!identical(v, _heardView)) {
      _heardView = v;
      // A view rebuilt mid-hand (resume, reconnect) replays its log at once.
      _heard = v.log.length > 3 ? v.log.length : 0;
    }
    if (v.log.length > _heard) {
      a.playAll(cues(v.log.skip(_heard), c.seat ?? -1));
      _heard = v.log.length;
    }
    final mine = c.legal.isNotEmpty && !v.ended;
    if (mine && !_myTurn) a.haptic();
    _myTurn = mine;
    _warn(c, mine);
  }

  /// Ticks through the last seconds of this player's own turn clock.
  void _warn(RoomClient c, bool mine) {
    final t = c.timer;
    final clock = mine && t != null && t.seat == c.seat ? t : null;
    if (identical(clock, _warnedFor)) return;
    _warnedFor = clock;
    _stopTicks();
    if (clock == null) return;
    for (final d in tickTimes(DateTime.now(), clock.end)) {
      _ticks.add(Timer(d, () => _audio.sfx(Sfx.tick)));
    }
  }

  void _stopTicks() {
    for (final t in _ticks) {
      t.cancel();
    }
    _ticks.clear();
  }

  /// In riichi with nothing to decide, the drawn tile goes by itself.
  void _autoDiscardInRiichi(RoomClient c) {
    final v = c.view;
    final legal = c.legal;
    if (v == null || !v.isRiichi(v.seat) || legal.length != 1) return;
    final only = legal.single;
    if (only is! Discard) return;
    final delay = ref.read(settingsProvider).speed.delay;
    Timer(delay, () {
      if (identical(_client, c)) c.act(only);
    });
  }
}

final gameProvider = NotifierProvider<GameController, GameSnapshot?>(
  GameController.new,
);
