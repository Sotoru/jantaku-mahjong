import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jantaku_ai/jantaku_ai.dart';
import 'package:jantaku_engine/jantaku_engine.dart';

import '../settings.dart';
import 'bot_runner.dart';

enum Phase { playing, handEnd, gameOver }

/// What the table shows: the human's redacted view plus what they may do.
class GameSnapshot {
  GameSnapshot({
    required this.view,
    required this.legal,
    required this.phase,
    required this.handsPlayed,
    this.end,
    this.finalScores,
  });

  final TableView view;

  /// The human's legal commands; empty while waiting for bots.
  final List<Command> legal;
  final Phase phase;
  final int handsPlayed;

  /// The [HandWon] or [ExhaustiveDraw] that closed the hand.
  final Event? end;
  final List<int>? finalScores;
}

/// Runs a solo game: the human at seat 0, bots at 1-3. The engine stays the
/// only source of truth; the human sees it through a redacted [TableView],
/// exactly as a LAN client will in phase 5.
class GameController extends Notifier<GameSnapshot?> {
  static const human = 0;

  late Game _game;
  late Kyoku _k;
  late List<TableView> _views;
  late List<HeuristicBot> _bots;
  late Rng _seeds;
  late Settings _settings;
  var _seen = 0;
  var _hands = 0;
  var _generation = 0;
  var _botBusy = false;
  Timer? _timer;

  /// Seat 0 is played by a bot too (tests, demo).
  bool autoplay = false;

  @override
  GameSnapshot? build() {
    ref.onDispose(() => _timer?.cancel());
    return null;
  }

  void start({int? seed, bool autoplay = false}) {
    _settings = ref.read(settingsProvider);
    this.autoplay = autoplay;
    final s = seed ?? DateTime.now().microsecondsSinceEpoch & 0x7fffffff;
    _seeds = Rng(s ^ 0x5bd1e995);
    _game = Game(seed: s, length: _settings.length);
    _bots = [
      for (var seat = 0; seat < 4; seat++)
        HeuristicBot(
          seat == human ? BotLevel.advanced : _settings.level,
          seed: _seeds.nextUint32(),
          length: _settings.length,
          budget: const Duration(milliseconds: 600),
        ),
    ];
    _hands = 0;
    _generation++;
    _nextHand();
  }

  void quit() {
    _generation++;
    _timer?.cancel();
    state = null;
  }

  /// The human's command; ignored unless legal right now.
  void act(Command c) {
    if (state?.phase != Phase.playing || !_k.legal(human).contains(c)) return;
    _k.apply(c);
    _feed();
    if (!_botBusy) _advance();
  }

  /// After the hand-end screen.
  void next() {
    if (state?.phase != Phase.handEnd) return;
    _game.finishKyoku(_k.result!);
    if (_game.over) {
      _emit(Phase.gameOver, finalScores: _game.scores);
    } else {
      _nextHand();
    }
  }

  void _nextHand() {
    _k = _game.nextKyoku();
    _hands++;
    _views = [for (var s = 0; s < 4; s++) TableView(s)];
    _seen = 0;
    _feed();
    _advance();
  }

  void _feed() {
    for (; _seen < _k.events.length; _seen++) {
      for (final v in _views) {
        v.apply(_k.events[_seen].toJson(viewer: v.seat));
      }
    }
  }

  void _advance() {
    if (_k.ended) {
      _emit(Phase.handEnd, end: _k.events.last);
      return;
    }
    final pending = _k.pendingSeats;
    final bots = pending.where((s) => s != human || autoplay).toList();
    if (bots.isNotEmpty) {
      final s = bots.first;
      final claim = _k.legal(s).any((c) => c is Pass);
      _emit(Phase.playing);
      _schedule(claim ? Duration.zero : _settings.speed.delay, () async {
        _botBusy = true;
        final gen = _generation;
        final legal = _k.legal(s);
        final cmd = await runBot(
          _bots[s],
          _views[s],
          legal,
          _seeds.nextUint32(),
        );
        _botBusy = false;
        if (gen != _generation) return;
        if (_k.legal(s).contains(cmd)) {
          _k.apply(cmd);
          _feed();
        }
        _advance();
      });
      return;
    }
    _emit(Phase.playing);
    final legal = _k.legal(human);
    // In riichi with nothing to decide, the drawn tile goes by itself.
    if (_views[human].isRiichi(human) &&
        legal.length == 1 &&
        legal.single is Discard) {
      _schedule(_settings.speed.delay, () async => act(legal.single));
    }
  }

  void _schedule(Duration d, Future<void> Function() f) {
    _timer?.cancel();
    final gen = _generation;
    _timer = Timer(d, () {
      if (gen == _generation) f();
    });
  }

  void _emit(Phase phase, {Event? end, List<int>? finalScores}) {
    state = GameSnapshot(
      view: _views[human],
      legal: phase == Phase.playing && !autoplay ? _k.legal(human) : const [],
      phase: phase,
      handsPlayed: _hands,
      end: end,
      finalScores: finalScores,
    );
  }
}

final gameProvider = NotifierProvider<GameController, GameSnapshot?>(
  GameController.new,
);
