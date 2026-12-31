import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_soloud/flutter_soloud.dart';

import 'settings.dart';

enum Sfx { draw, discard, call, riichi, win, drawEnd, turn, tick }

enum Voice { riichi, pon, chi, kan, ron, tsumo }

/// What the game asks of the speakers. Tests swap in a silent one.
abstract class Audio {
  void sfx(Sfx s);
  void voice(int seat, Voice v);
  void music(bool on);
  void haptic();
  void apply(Settings s);
}

class SilentAudio implements Audio {
  final played = <Object>[];
  @override
  void sfx(Sfx s) => played.add(s);
  @override
  void voice(int seat, Voice v) => played.add((seat, v));
  @override
  void music(bool on) => played.add(on ? 'music on' : 'music off');
  @override
  void haptic() {}
  @override
  void apply(Settings s) {}
}

/// SoLoud starts on first use: browsers only allow audio after a gesture,
/// and every sound here follows one (starting a game, a tap).
class SoloudAudio implements Audio {
  final _sources = <String, AudioSource>{};
  Future<void>? _ready;
  Settings _s = const Settings();
  bool _wantMusic = false;
  SoundHandle? _musicHandle;

  Future<void> _init() => _ready ??= () async {
    try {
      await SoLoud.instance.init();
      final keys = [
        for (final s in Sfx.values) 'sfx/${_file(s.name)}',
        for (var seat = 0; seat < 4; seat++)
          for (final v in Voice.values) 'voice/$seat/${v.name}',
        'music/table',
      ];
      for (final k in keys) {
        _sources[k] = await SoLoud.instance.loadAsset('assets/audio/$k.wav');
      }
      if (_wantMusic) _startMusic();
    } catch (e) {
      // No audio device (CI, some VMs): the game plays silent.
      debugPrint('audio off: $e');
    }
  }();

  static String _file(String name) => name == 'drawEnd' ? 'draw_end' : name;

  void _play(String key, double volume) {
    if (volume <= 0) return;
    unawaited(
      _init().then((_) {
        final src = _sources[key];
        if (src != null) SoLoud.instance.play(src, volume: volume);
      }),
    );
  }

  void _startMusic() {
    final src = _sources['music/table'];
    if (src == null || _musicHandle != null || _s.music <= 0) return;
    _musicHandle = SoLoud.instance.play(src, volume: 0, looping: true);
    SoLoud.instance.fadeVolume(
      _musicHandle!,
      _s.music * 0.5,
      const Duration(seconds: 2),
    );
  }

  void _stopMusic() {
    final h = _musicHandle;
    if (h == null) return;
    _musicHandle = null;
    SoLoud.instance.fadeVolume(h, 0, const Duration(milliseconds: 600));
    SoLoud.instance.scheduleStop(h, const Duration(milliseconds: 600));
  }

  @override
  void sfx(Sfx s) => _play('sfx/${_file(s.name)}', _s.sfx);

  @override
  void voice(int seat, Voice v) {
    if (_s.voices) _play('voice/${seat % 4}/${v.name}', _s.sfx);
  }

  @override
  void music(bool on) {
    _wantMusic = on;
    if (!on) return _stopMusic();
    if (_s.music <= 0) return;
    unawaited(_init().then((_) => _wantMusic ? _startMusic() : null));
  }

  @override
  void haptic() {
    if (_s.haptics) unawaited(HapticFeedback.lightImpact());
  }

  @override
  void apply(Settings s) {
    final old = _s;
    _s = s;
    if (old.music == s.music || !SoLoud.instance.isInitialized) return;
    final h = _musicHandle;
    if (s.music <= 0) {
      _stopMusic();
    } else if (h == null) {
      if (_wantMusic) _startMusic();
    } else {
      SoLoud.instance.setVolume(h, s.music * 0.5);
    }
  }
}

/// Tests run without a sound device.
bool audioEnabled = true;

final audioProvider = Provider<Audio>((ref) {
  final a = audioEnabled ? SoloudAudio() : SilentAudio();
  ref.listen(settingsProvider, (_, s) => a.apply(s), fireImmediately: true);
  return a;
});

/// The sounds new table events make, heard from [me]'s seat.
List<Object> cues(Iterable<Map<String, Object?>> events, int me) => [
  for (final e in events)
    ...switch (e['t']) {
      'drew' when e['seat'] == me => [Sfx.draw],
      'discarded' when e['riichi'] == true => [
        (e['seat'] as int, Voice.riichi),
        Sfx.riichi,
      ],
      'discarded' => [Sfx.discard],
      'called' => [
        (
          e['seat'] as int,
          switch ((e['meld'] as Map)['type']) {
            'chi' => Voice.chi,
            'pon' => Voice.pon,
            _ => Voice.kan,
          },
        ),
        Sfx.call,
      ],
      'handWon' => [
        for (final w in (e['wins'] as List).cast<Map<String, Object?>>())
          (w['seat'] as int, w['from'] == null ? Voice.tsumo : Voice.ron),
        Sfx.win,
      ],
      'exhaustiveDraw' => [Sfx.drawEnd],
      _ => const <Object>[],
    },
];

extension PlayCues on Audio {
  void playAll(List<Object> cues) {
    for (final c in cues) {
      switch (c) {
        case Sfx s:
          sfx(s);
        case (int seat, Voice v):
          voice(seat, v);
      }
    }
  }
}

/// How long before the turn runs out the clock starts ticking.
const warnFor = Duration(seconds: 5);

/// When to tick, one per second, for a turn ending at [end].
List<Duration> tickTimes(DateTime now, DateTime end) => [
  for (var s = warnFor.inSeconds; s >= 1; s--)
    if (end.subtract(Duration(seconds: s)).isAfter(now))
      end.subtract(Duration(seconds: s)).difference(now),
];
