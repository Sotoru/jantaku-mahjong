import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jantaku_mahjong/audio.dart';
import 'package:jantaku_mahjong/game/controller.dart';
import 'package:jantaku_mahjong/settings.dart';
import 'package:jantaku_mahjong/version.dart';

void main() {
  test('events map to sounds and voices', () {
    final c = cues([
      {'t': 'drew', 'seat': 0},
      {'t': 'drew', 'seat': 1},
      {'t': 'discarded', 'seat': 1, 'tile': 3},
      {'t': 'discarded', 'seat': 2, 'tile': 3, 'riichi': true},
      {
        't': 'called',
        'seat': 3,
        'meld': {'type': 'pon'},
      },
      {
        't': 'handWon',
        'wins': [
          {'seat': 0, 'from': 2},
          {'seat': 1},
        ],
      },
      {'t': 'exhaustiveDraw'},
    ], 0);
    expect(c, [
      Sfx.draw,
      Sfx.discard,
      (2, Voice.riichi),
      Sfx.riichi,
      (3, Voice.pon),
      Sfx.call,
      (0, Voice.ron),
      (1, Voice.tsumo),
      Sfx.win,
      Sfx.drawEnd,
    ]);
  });

  test('the clock ticks once a second through its last seconds', () {
    final now = DateTime(2026);
    expect(tickTimes(now, now.add(const Duration(seconds: 20))), [
      for (var s = 15; s <= 19; s++) Duration(seconds: s),
    ]);
    expect(tickTimes(now, now.add(const Duration(milliseconds: 2500))), [
      const Duration(milliseconds: 500),
      const Duration(milliseconds: 1500),
    ]);
    expect(tickTimes(now, now), isEmpty);
  });

  test('every sound has its asset', () {
    for (final s in Sfx.values) {
      final f = s == Sfx.drawEnd ? 'draw_end' : s.name;
      expect(File('assets/audio/sfx/$f.wav').existsSync(), isTrue, reason: f);
    }
    for (var seat = 0; seat < 4; seat++) {
      for (final v in Voice.values) {
        expect(
          File('assets/audio/voice/$seat/${v.name}.wav').existsSync(),
          isTrue,
        );
      }
    }
    expect(File('assets/audio/music/table.wav').existsSync(), isTrue);
  });

  test('volume settings survive a round trip and clamp', () {
    const s = Settings(sfx: 0.3, music: 0, voices: false, haptics: false);
    final back = Settings.fromJson(s.toJson());
    expect(
      (back.sfx, back.music, back.voices, back.haptics),
      (0.3, 0.0, false, false),
    );
    expect(Settings.fromJson({'sfx': 7, 'music': 'loud'}).sfx, 1.0);
    expect(Settings.fromJson({'music': 'loud'}).music, 0.5);
  });

  test('app version matches pubspec', () {
    final v = RegExp(
      r'^version: (\S+)\+',
      multiLine: true,
    ).firstMatch(File('pubspec.yaml').readAsStringSync())!.group(1);
    expect(appVersion, v);
  });

  test('a solo game plays sounds and music', () async {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    final audio = c.read(audioProvider) as SilentAudio;
    final g = c.read(gameProvider.notifier);
    g.startSolo(seed: 3, autoplay: true);
    for (var i = 0; i < 400; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 10));
      if (false ||
          audio.played.contains(Sfx.win) ||
          audio.played.contains(Sfx.drawEnd)) {
        break;
      }
    }
    expect(audio.played, contains('music on'));
    expect(audio.played, contains(Sfx.discard));
    expect(audio.played, contains(Sfx.draw));
    g.quit();
    expect(audio.played.last, 'music off');
  });

  test('a hosted room with a timer schedules the last-seconds ticks', () async {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    final g = c.read(gameProvider.notifier);
    await g.host(turnSeconds: 10);
    while ((c.read(gameProvider)?.seat ?? -1) < 0) {
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
    g.room!.start();
    for (var i = 0; i < 300 && g.pendingTicks == 0; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
    // Base 10 s plus the 20 s reserve: ticks for the final 5 seconds.
    expect(g.pendingTicks, warnFor.inSeconds);
    g.quit();
    expect(g.pendingTicks, 0);
  });
}
