import 'dart:async';

import 'package:jantaku_engine/jantaku_engine.dart';

import 'link.dart';
import 'protocol.dart';

class LobbySeat {
  const LobbySeat(this.name, {required this.human, required this.connected});

  final String name;
  final bool human, connected;
}

/// A player's (or spectator's) side of a room: rebuilds its [TableView] from
/// the host's redacted events and keeps what it may do next.
class RoomClient {
  RoomClient(this._link) {
    _sub = _link.incoming.listen(
      _onMessage,
      onDone: _onDone,
      onError: (_) => _onDone(),
    );
  }

  final Link _link;
  late final StreamSubscription<String> _sub;

  /// -1 for a spectator; null until welcomed.
  int? seat;

  /// Keep it to rejoin the same seat after a drop.
  String? token;
  Map<String, Object?>? config;
  String phase = 'lobby';
  String? rejected;
  bool disconnected = false;

  TableView? view;
  List<Command> legal = const [];
  List<LobbySeat> players = const [];
  int spectators = 0;
  List<int>? finalScores;
  final chat = <({int seat, String name, String text})>[];

  /// Seat being timed and when its time runs out (base, then reserve).
  ({int seat, DateTime baseEnd, DateTime end})? timer;

  final sync = SyncHash();
  final _changes = StreamController<void>.broadcast();

  /// Fires on every state change.
  Stream<void> get changes => _changes.stream;

  void hello({
    required String name,
    String? code,
    String? token,
    bool spectate = false,
  }) => _link.send(
    Msg.encode(
      Msg.hello(name: name, code: code, token: token, spectate: spectate),
    ),
  );

  void act(Command c) {
    if (!legal.contains(c)) return;
    legal = const [];
    _link.send(Msg.encode(Msg.act(c)));
    _changes.add(null);
  }

  void ready() => _link.send(Msg.encode({'t': 'ready'}));

  void say(String text) => _link.send(Msg.encode({'t': 'chat', 'text': text}));

  Future<void> close() async {
    await _sub.cancel();
    await _link.close();
    await _changes.close();
  }

  void _onDone() {
    disconnected = true;
    if (!_changes.isClosed) _changes.add(null);
  }

  void _apply(Map<String, Object?> e) {
    if (e['t'] == 'kyokuStarted') {
      view = TableView(seat ?? -1);
      legal = const [];
      timer = null;
    }
    view?.apply(e);
    sync.add(e);
    if (e['t'] == 'handWon' || e['t'] == 'exhaustiveDraw') {
      legal = const [];
      timer = null;
    }
  }

  void _onMessage(String raw) {
    final Map<String, Object?> m;
    try {
      m = Msg.decode(raw);
    } on FormatException {
      return;
    }
    switch (m['t']) {
      case 'welcome':
        seat = m['seat'] as int;
        token = m['token'] as String? ?? token;
        config = m['config'] as Map<String, Object?>;
        phase = m['phase'] as String;
      case 'reject':
        rejected = m['reason'] as String;
      case 'lobby':
        players = [
          for (final p in (m['players'] as List).cast<Map<String, Object?>>())
            LobbySeat(
              p['name'] as String,
              human: p['human'] as bool,
              connected: p['connected'] as bool,
            ),
        ];
        spectators = m['spectators'] as int;
        phase = m['phase'] as String;
      case 'event':
        _apply(m['e'] as Map<String, Object?>);
      case 'resync':
        view = null;
        for (final e in (m['events'] as List).cast<Map<String, Object?>>()) {
          _apply(e);
        }
        phase = m['phase'] as String;
        if (m['scores'] case final List s) finalScores = s.cast<int>();
      case 'legal':
        legal = [
          for (final c in (m['cmds'] as List).cast<Map<String, Object?>>())
            Command.fromJson(c),
        ];
      case 'timer':
        final now = DateTime.now();
        final base = now.add(Duration(milliseconds: m['baseMs'] as int));
        timer = (
          seat: m['seat'] as int,
          baseEnd: base,
          end: base.add(Duration(milliseconds: m['reserveMs'] as int)),
        );
      case 'gameOver':
        finalScores = (m['scores'] as List).cast<int>();
        phase = 'over';
      case 'chat':
        chat.add((
          seat: m['seat'] as int,
          name: m['name'] as String,
          text: m['text'] as String,
        ));
      default:
        return;
    }
    _changes.add(null);
  }
}
