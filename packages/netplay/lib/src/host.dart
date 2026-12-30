import 'dart:async';
import 'dart:math' show Random;

import 'package:jantaku_ai/jantaku_ai.dart';
import 'package:jantaku_engine/jantaku_engine.dart';

import 'link.dart';
import 'protocol.dart';

/// Room settings chosen by the host before the game starts.
class RoomConfig {
  const RoomConfig({
    this.length = GameLength.tonpuusen,
    this.rules = const Rules(),
    this.botLevel = BotLevel.advanced,
    this.code,
    this.turnSeconds,
    this.reserveSeconds = 20,
    this.claimDelayMs = (300, 900),
    this.botDelayMs = 500,
  });

  final GameLength length;
  final Rules rules;
  final BotLevel botLevel;

  /// 4-digit room code; null = open room.
  final String? code;

  /// Seconds per decision before the reserve starts; null = no timer.
  final int? turnSeconds;

  /// Extra seconds per game, used up by slow decisions.
  final int reserveSeconds;

  /// Every discard is followed by a random pause in this range, so nobody
  /// can tell from timing whether someone else could call.
  final (int, int) claimDelayMs;

  /// Pause before a bot's own-turn move, so humans can follow the table.
  final int botDelayMs;

  Map<String, Object?> toJson() => {
    'length': length.name,
    'rules': rules.toJson(),
    'botLevel': botLevel.name,
    'code': ?code,
    'turnSeconds': ?turnSeconds,
    'reserveSeconds': reserveSeconds,
    'claimDelayMs': [claimDelayMs.$1, claimDelayMs.$2],
    'botDelayMs': botDelayMs,
  };

  factory RoomConfig.fromJson(Map<String, Object?> j) {
    final cd = (j['claimDelayMs'] as List).cast<int>();
    return RoomConfig(
      length: GameLength.values.byName(j['length'] as String),
      rules: Rules.fromJson(j['rules'] as Map<String, Object?>),
      botLevel: BotLevel.values.byName(j['botLevel'] as String),
      code: j['code'] as String?,
      turnSeconds: j['turnSeconds'] as int?,
      reserveSeconds: j['reserveSeconds'] as int,
      claimDelayMs: (cd[0], cd[1]),
      botDelayMs: j['botDelayMs'] as int,
    );
  }
}

/// Decides for a bot; the app swaps in an isolate-backed runner.
typedef BotRunner = Future<Command> Function(
  HeuristicBot bot,
  TableView view,
  List<Command> legal,
);

Future<Command> _inline(HeuristicBot b, TableView v, List<Command> l) async =>
    b.decide(v, l);

class _Seat {
  _Seat(this.token);

  String name = '';
  final String token;

  /// Null for a bot seat or a dropped player (a bot plays meanwhile).
  Link? link;
  bool human = false;
  bool ready = false;
  int reserveMs = 0;

  /// Uses the tutor (announced by the client, shown to all).
  bool assist = false;

  /// Where this player's device would accept the room if the host goes
  /// (native apps only); null if it cannot host.
  Reach? reach;

  bool get connected => link != null;
}

enum RoomPhase { lobby, playing, handEnd, over }

/// LAN addresses and port a device can be reached at.
typedef Reach = ({List<String> addresses, int port});

Reach? reachFromJson(Object? j) => j is Map<String, Object?>
    ? (
        addresses: (j['addresses'] as List).cast<String>(),
        port: j['port'] as int,
      )
    : null;

Map<String, Object?> reachToJson(Reach r) => {
  'addresses': r.addresses,
  'port': r.port,
};

/// The authoritative room: owns the engine, seats humans and bots, sends
/// each link only what its seat may see, and keeps the full command log so
/// a game can be saved and resumed. Pure Dart; transports supply [Link]s.
class HostRoom {
  HostRoom(
    this.config, {
    int? seed,
    this.runBot = _inline,
    Random? random,
    Duration heartbeat = const Duration(seconds: 2),
  }) : seed = seed ?? Random().nextInt(1 << 31),
       _random = random ?? Random() {
    _seats = [for (var s = 0; s < 4; s++) _Seat(_newToken())];
    // Lets clients tell a silent host (Wi-Fi gone) from a quiet table.
    _beat = Timer.periodic(heartbeat, (_) => _broadcast({'t': 'beat'}));
  }

  final RoomConfig config;
  final int seed;
  final BotRunner runBot;
  final Random _random;

  late final List<_Seat> _seats;
  final _spectators = <Link>[];
  RoomPhase phase = RoomPhase.lobby;

  late Game _game;
  Kyoku? _k;
  late List<TableView> _views;
  late List<HeuristicBot> _bots;

  /// Commands of each finished hand, then the current one: a resumable log.
  final _history = <List<Map<String, Object?>>>[];

  /// Events sent to links so far (the rest are held by the claim delay).
  var _sent = 0;
  var _fed = 0;
  DateTime _holdUntil = DateTime.fromMillisecondsSinceEpoch(0);
  Timer? _flushTimer, _botTimer, _turnTimer, _stateTimer;
  late final Timer _beat;

  /// Seats that take over, in order, if this host goes. Both hold a copy of
  /// the room, so the chain survives the first of them dropping too.
  var _successors = const <int>[];

  /// Until then, dropped humans keep their seat from bots (after a migration
  /// they are reconnecting to the new host).
  DateTime _graceUntil = DateTime.fromMillisecondsSinceEpoch(0);
  int? _timedSeat;
  DateTime? _turnStarted;
  var _generation = 0;
  var _closed = false;

  final _changes = StreamController<void>.broadcast();

  /// Fires whenever lobby or game state changes (for the host's own UI).
  Stream<void> get changes => _changes.stream;

  List<({String name, bool human, bool connected})> get seats => [
    for (final s in _seats)
      (name: s.name, human: s.human, connected: s.connected),
  ];

  int get spectatorCount => _spectators.length;

  String _newToken() =>
      List.generate(16, (_) => _random.nextInt(16).toRadixString(16)).join();

  // --- connections ---------------------------------------------------------

  /// Takes a new connection; the first message must be `hello`.
  void accept(Link link) {
    late StreamSubscription<String> sub;
    var greeted = false;
    sub = link.incoming.listen(
      (raw) {
        final Map<String, Object?> m;
        try {
          m = Msg.decode(raw);
        } on FormatException {
          return;
        }
        if (!greeted) {
          greeted = _hello(link, m);
          if (!greeted) {
            sub.cancel();
            link.close();
          }
          return;
        }
        _onMessage(link, m);
      },
      onDone: () => _dropped(link),
      onError: (_) => _dropped(link),
    );
  }

  bool _hello(Link link, Map<String, Object?> m) {
    void reject(RejectReason r) =>
        link.send(Msg.encode({'t': 'reject', 'reason': r.name}));
    if (m['t'] != 'hello') return false;
    if (m['protocol'] != protocolVersion) {
      reject(RejectReason.protocol);
      return false;
    }
    final token = m['token'] as String?;
    final rejoin = token == null
        ? -1
        : _seats.indexWhere((s) => s.token == token && s.human);
    if (token != null && rejoin < 0) {
      reject(RejectReason.token);
      return false;
    }
    if (rejoin < 0 && config.code != null && m['code'] != config.code) {
      reject(RejectReason.code);
      return false;
    }
    if (m['spectate'] == true && rejoin < 0) {
      _spectators.add(link);
      _welcome(link, -1, null);
      _lobby();
      return true;
    }
    var seat = rejoin;
    if (seat < 0 && phase == RoomPhase.lobby) {
      seat = _seats.indexWhere((s) => !s.human);
    }
    if (seat < 0) {
      reject(RejectReason.full);
      return false;
    }
    final s = _seats[seat];
    s.link?.close();
    s
      ..link = link
      ..human = true
      ..reach = reachFromJson(m['reach'])
      ..name = (m['name'] as String? ?? '').trim();
    if (s.name.isEmpty) s.name = 'Player ${seat + 1}';
    if (s.name.length > 24) s.name = s.name.substring(0, 24);
    _welcome(link, seat, s.token);
    _lobby();
    if (phase != RoomPhase.lobby) _resync(seat, link);
    return true;
  }

  void _welcome(Link link, int seat, String? token) => link.send(
    Msg.encode({
      't': 'welcome',
      'seat': seat,
      'token': ?token,
      'config': config.toJson(),
      'phase': phase.name,
    }),
  );

  void _dropped(Link link) {
    // Closing the room drops every link; nobody is left to tell.
    if (_closed) return;
    if (_spectators.remove(link)) {
      _lobby();
      return;
    }
    final i = _seats.indexWhere((s) => identical(s.link, link));
    if (i < 0) return;
    final s = _seats[i];
    s.link = null;
    s.reach = null;
    if (phase == RoomPhase.lobby) s.human = false;
    if (!s.human) s.assist = false;
    _lobby();
    // A bot takes over until they rejoin with their token.
    if (phase == RoomPhase.playing) _advance();
    if (phase == RoomPhase.handEnd) _maybeNextHand();
  }

  void _onMessage(Link link, Map<String, Object?> m) {
    final seat = _seats.indexWhere((s) => identical(s.link, link));
    switch (m['t']) {
      case 'act' when seat >= 0 && phase == RoomPhase.playing:
        final Command c;
        try {
          c = Command.fromJson(m['cmd'] as Map<String, Object?>);
        } on Object {
          return;
        }
        if (c.seat != seat) return;
        _human(seat, c);
      case 'ready' when seat >= 0 && phase == RoomPhase.handEnd:
        _seats[seat].ready = true;
        _broadcast({'t': 'waiting', 'ready': _readyList()});
        _maybeNextHand();
      case 'assist' when seat >= 0:
        _seats[seat].assist = m['on'] == true;
        _lobby();
      case 'chat':
        final text = (m['text'] as String? ?? '').trim();
        if (text.isEmpty || text.length > 200) return;
        _broadcast({
          't': 'chat',
          'seat': seat,
          'name': seat >= 0 ? _seats[seat].name : '',
          'text': text,
        });
    }
  }

  // --- lobby ---------------------------------------------------------------

  void _lobby() {
    final next = _pickSuccessors();
    final changed = next.join(',') != _successors.join(',');
    _successors = next;
    _sendState(now: changed);
    _broadcast({
      't': 'lobby',
      'players': [
        for (final s in _seats)
          {
            'name': s.name,
            'human': s.human,
            'connected': s.connected,
            'assist': s.human && s.assist,
          },
      ],
      'spectators': _spectators.length,
      'phase': phase.name,
      'successors': [
        for (final i in next) {'seat': i, ...reachToJson(_seats[i].reach!)},
      ],
    });
    if (!_changes.isClosed) _changes.add(null);
  }

  // --- host migration ------------------------------------------------------

  /// The first two connected players whose devices can host.
  List<int> _pickSuccessors() => [
    for (final (i, s) in _seats.indexed)
      if (s.connected && s.reach != null) i,
  ].take(2).toList();

  /// Keeps the successor's copy of the room current. It is the only device
  /// besides the host that holds the secrets (wall, other hands).
  // ponytail: full snapshot, throttled; send command deltas if it ever
  // shows up on a slow network.
  void _sendState({bool now = false}) {
    if (_successors.isEmpty || phase == RoomPhase.lobby || _closed) return;
    void send() {
      _stateTimer = null;
      if (_closed) return;
      final m = Msg.encode({'t': 'state', 'room': save()});
      for (final s in _successors) {
        _seats[s].link?.send(m);
      }
    }

    if (now) {
      _stateTimer?.cancel();
      send();
    } else {
      _stateTimer ??= Timer(const Duration(milliseconds: 250), send);
    }
  }

  /// Fills empty seats with bots and deals the first hand.
  void start() {
    if (phase != RoomPhase.lobby) return;
    _game = Game(seed: seed, length: config.length, rules: config.rules);
    final botSeeds = Rng(seed ^ 0x2545f491);
    _bots = [
      for (var s = 0; s < 4; s++)
        HeuristicBot(
          _seats[s].human ? BotLevel.advanced : config.botLevel,
          seed: botSeeds.nextUint32(),
          length: config.length,
          budget: const Duration(milliseconds: 600),
        ),
    ];
    for (final (i, s) in _seats.indexed) {
      if (!s.human) s.name = 'Bot ${i + 1}';
      s.reserveMs = config.reserveSeconds * 1000;
    }
    _nextHand();
  }

  // --- game loop -----------------------------------------------------------

  bool _botPlays(int seat) {
    final s = _seats[seat];
    if (s.connected) return false;
    return !s.human || DateTime.now().isAfter(_graceUntil);
  }

  void _nextHand() {
    _generation++;
    phase = RoomPhase.playing;
    _k = _game.nextKyoku();
    _history.add([]);
    _views = [for (var s = 0; s < 4; s++) TableView(s)];
    _sent = 0;
    _fed = 0;
    for (final s in _seats) {
      s.ready = false;
    }
    _lobby();
    _feed();
    _flush();
    _advance();
  }

  void _apply(Command c) {
    final k = _k!;
    final before = k.events.length;
    k.apply(c);
    _history.last.add(c.toJson());
    _feed();
    _sendState();
    if (c is Discard &&
        k.events.length > before &&
        k.events[before] is Discarded) {
      final (lo, hi) = config.claimDelayMs;
      final ms = lo + (hi > lo ? _random.nextInt(hi - lo + 1) : 0);
      _holdUntil = DateTime.now().add(Duration(milliseconds: ms));
      _sendUpTo(before + 1);
    }
    _flush();
  }

  /// Bots see every event at once; links may lag behind by the claim delay.
  void _feed() {
    final k = _k!;
    for (; _fed < k.events.length; _fed++) {
      for (final v in _views) {
        v.apply(k.events[_fed].toJson(viewer: v.seat));
      }
    }
  }

  void _flush() {
    _flushTimer?.cancel();
    final wait = _holdUntil.difference(DateTime.now());
    if (wait > Duration.zero) {
      _flushTimer = Timer(wait, _flush);
      return;
    }
    _sendUpTo(_k!.events.length);
    _sendLegal();
  }

  void _sendUpTo(int end) {
    final k = _k!;
    for (; _sent < end; _sent++) {
      final e = k.events[_sent];
      for (final (i, s) in _seats.indexed) {
        s.link?.send(Msg.encode({'t': 'event', 'e': e.toJson(viewer: i)}));
      }
      final spect = Msg.encode({'t': 'event', 'e': e.toJson(viewer: -1)});
      for (final l in _spectators) {
        l.send(spect);
      }
    }
  }

  /// Each connected human gets their legal moves once the table has caught up.
  void _sendLegal() {
    if (_sent < _k!.events.length || phase != RoomPhase.playing) return;
    for (final (i, s) in _seats.indexed) {
      s.link?.send(
        Msg.encode({
          't': 'legal',
          'cmds': [for (final c in _k!.legal(i)) c.toJson()],
        }),
      );
    }
    _startTimer();
  }

  void _human(int seat, Command c) {
    final k = _k!;
    if (_sent < k.events.length || !k.legal(seat).contains(c)) return;
    _spendTimer(seat);
    _apply(c);
    _advance();
  }

  void _advance() {
    final k = _k;
    if (_closed || k == null || phase != RoomPhase.playing) return;
    if (k.ended) {
      _endHand();
      return;
    }
    final bots = k.pendingSeats.where(_botPlays).toList();
    if (bots.isEmpty) return;
    final s = bots.first;
    final claim = k.legal(s).any((c) => c is Pass);
    final gen = _generation;
    final appliedBefore = _history.last.length;
    _botTimer?.cancel();
    _botTimer = Timer(
      Duration(milliseconds: claim ? 0 : config.botDelayMs),
      () async {
        final legal = k.legal(s);
        if (legal.isEmpty) return;
        final cmd = await runBot(_bots[s], _views[s], legal);
        if (gen != _generation ||
            _history.last.length != appliedBefore ||
            !k.legal(s).contains(cmd) ||
            !_botPlays(s)) {
          _advance();
          return;
        }
        _apply(cmd);
        _advance();
      },
    );
  }

  void _endHand() {
    _turnTimer?.cancel();
    _timedSeat = null;
    phase = RoomPhase.handEnd;
    _flush();
    _game.finishKyoku(_k!.result!);
    _lobby();
    _maybeNextHand();
  }

  List<bool> _readyList() => [for (final s in _seats) s.ready || !s.connected];

  void _maybeNextHand() {
    if (phase != RoomPhase.handEnd) return;
    final anyHuman = _seats.any((s) => s.connected);
    // With nobody at the table the game waits for someone to rejoin.
    if (!anyHuman || !_readyList().every((r) => r)) return;
    if (_game.over) {
      phase = RoomPhase.over;
      _broadcast({'t': 'gameOver', 'scores': _game.scores});
      _lobby();
      return;
    }
    _nextHand();
  }

  // --- turn timer ----------------------------------------------------------

  void _startTimer() {
    final base = config.turnSeconds;
    _turnTimer?.cancel();
    _timedSeat = null;
    if (base == null) return;
    final k = _k!;
    final humans = [
      for (final s in k.pendingSeats)
        if (!_botPlays(s)) s,
    ];
    if (humans.isEmpty) return;
    // ponytail: one timer for the first waiting human; simultaneous claim
    // windows share it. Per-seat timers if anyone notices.
    final seat = humans.first;
    final total = base * 1000 + _seats[seat].reserveMs;
    _timedSeat = seat;
    _turnStarted = DateTime.now();
    _broadcast({
      't': 'timer',
      'seat': seat,
      'baseMs': base * 1000,
      'reserveMs': _seats[seat].reserveMs,
    });
    final gen = _generation;
    final applied = _history.last.length;
    _turnTimer = Timer(Duration(milliseconds: total), () {
      if (gen != _generation || _history.last.length != applied) return;
      _timeout(seat);
    });
  }

  void _spendTimer(int seat) {
    if (_timedSeat != seat || _turnStarted == null) return;
    final used = DateTime.now().difference(_turnStarted!).inMilliseconds;
    final over = used - config.turnSeconds! * 1000;
    if (over > 0) {
      final s = _seats[seat];
      s.reserveMs = (s.reserveMs - over).clamp(0, s.reserveMs);
    }
    _turnTimer?.cancel();
    _timedSeat = null;
  }

  /// Out of time: pass a call, or let the drawn tile go.
  void _timeout(int seat) {
    final legal = _k!.legal(seat);
    if (legal.isEmpty) return;
    _seats[seat].reserveMs = 0;
    final view = _views[seat];
    final draw = view.lastDraw;
    final c =
        legal.whereType<Pass>().firstOrNull ??
        legal
            .whereType<Discard>()
            .where((d) => !d.riichi && d.tile == draw)
            .firstOrNull ??
        legal.whereType<Discard>().where((d) => !d.riichi).firstOrNull ??
        legal.first;
    _timedSeat = null;
    _apply(c);
    _advance();
  }

  // --- rejoin, save and resume ----------------------------------------------

  void _resync(int seat, Link link) {
    final k = _k;
    if (k == null) return;
    link.send(
      Msg.encode({
        't': 'resync',
        'events': [
          for (var i = 0; i < _sent; i++) k.events[i].toJson(viewer: seat),
        ],
        'phase': phase.name,
        if (phase == RoomPhase.over) 'scores': _game.scores,
      }),
    );
    if (phase == RoomPhase.playing) _sendLegal();
    if (phase == RoomPhase.playing) _advance();
  }

  void _broadcast(Map<String, Object?> m) {
    final s = Msg.encode(m);
    for (final seat in _seats) {
      seat.link?.send(s);
    }
    for (final l in _spectators) {
      l.send(s);
    }
  }

  /// The current hand with nothing hidden, for a solo player's replay.
  List<Map<String, Object?>> get fullHandLog => [
    for (final e in _k?.events ?? const <Event>[]) e.toJson(),
  ];

  /// Every command of the current hand, in order.
  List<Map<String, Object?>> get handCommands =>
      _history.isEmpty ? const [] : [..._history.last];

  /// Everything needed to resume: config, seed, seats and every command.
  Map<String, Object?> save() => {
    'v': 1,
    'config': config.toJson(),
    'seed': seed,
    'phase': phase.name,
    'seats': [
      for (final s in _seats)
        {
          'name': s.name,
          'token': s.token,
          'human': s.human,
          'reserveMs': s.reserveMs,
        },
    ],
    'hands': _history,
  };

  /// Rebuilds a saved room by replaying every hand. Humans rejoin with their
  /// tokens; until then bots play their seats.
  static HostRoom restore(
    Map<String, Object?> j, {
    BotRunner runBot = _inline,
    Random? random,
    Duration heartbeat = const Duration(seconds: 2),
  }) {
    final r = HostRoom(
      RoomConfig.fromJson(j['config'] as Map<String, Object?>),
      seed: j['seed'] as int,
      runBot: runBot,
      random: random,
      heartbeat: heartbeat,
    );
    final seats = (j['seats'] as List).cast<Map<String, Object?>>();
    r._seats
      ..clear()
      ..addAll([
        for (final s in seats)
          _Seat(s['token'] as String)
            ..name = s['name'] as String
            ..human = s['human'] as bool
            ..reserveMs = s['reserveMs'] as int,
      ]);
    final hands = (j['hands'] as List).cast<List<Object?>>();
    if (hands.isEmpty) return r;
    final reserves = [for (final s in r._seats) s.reserveMs];
    r.start();
    for (var s = 0; s < 4; s++) {
      r._seats[s].reserveMs = reserves[s];
    }
    r._generation++;
    for (final (i, cmds) in hands.indexed) {
      if (i > 0) {
        r._k = r._game.nextKyoku();
        r._history.add([]);
        r._views = [for (var s = 0; s < 4; s++) TableView(s)];
        r._fed = 0;
      }
      for (final c in cmds.cast<Map<String, Object?>>()) {
        r._k!.apply(Command.fromJson(c));
        r._history.last.add(c);
      }
      r._feed();
      if (i < hands.length - 1) r._game.finishKyoku(r._k!.result!);
    }
    r._sent = r._k!.events.length;
    if (r._k!.ended) {
      r._game.finishKyoku(r._k!.result!);
      r.phase = r._game.over && j['phase'] == 'over'
          ? RoomPhase.over
          : RoomPhase.handEnd;
    } else {
      r.phase = RoomPhase.playing;
    }
    return r;
  }

  /// Resumes play after [restore]. Absent humans get [grace] to reconnect
  /// before bots play for them.
  void resume({Duration grace = Duration.zero}) {
    _graceUntil = DateTime.now().add(grace);
    if (grace > Duration.zero) {
      Timer(grace, () {
        _advance();
        if (phase == RoomPhase.handEnd) _maybeNextHand();
      });
    }
    if (phase == RoomPhase.playing) _advance();
  }

  Future<void> close() async {
    _closed = true;
    _generation++;
    _beat.cancel();
    _stateTimer?.cancel();
    _flushTimer?.cancel();
    _botTimer?.cancel();
    _turnTimer?.cancel();
    for (final s in _seats) {
      await s.link?.close();
    }
    for (final l in [..._spectators]) {
      await l.close();
    }
    await _changes.close();
  }

  bool get isClosed => _closed;
}
