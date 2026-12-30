import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jantaku_ai/jantaku_ai.dart';
import 'package:jantaku_engine/jantaku_engine.dart';

enum Lang { system, it, en }

/// Tutor help: none; coach (hand status, verdict on each move, advice on
/// request); guided (advice always shown, the suggested tile marked).
enum Assist { off, coach, guided }

enum BotSpeed {
  fast(Duration(milliseconds: 150)),
  normal(Duration(milliseconds: 500)),
  slow(Duration(milliseconds: 1000));

  const BotSpeed(this.delay);
  final Duration delay;
}

/// In-memory for now; persisted with the profile in phase 9.
class Settings {
  const Settings({
    this.lang = Lang.system,
    this.kanji = true,
    this.level = BotLevel.advanced,
    this.length = GameLength.tonpuusen,
    this.speed = BotSpeed.normal,
    this.reduceMotion = false,
    this.assist = Assist.off,
  });

  final Lang lang;
  final bool kanji;
  final BotLevel level;
  final GameLength length;
  final BotSpeed speed;
  final bool reduceMotion;
  final Assist assist;

  Settings copyWith({
    Lang? lang,
    bool? kanji,
    BotLevel? level,
    GameLength? length,
    BotSpeed? speed,
    bool? reduceMotion,
    Assist? assist,
  }) => Settings(
    lang: lang ?? this.lang,
    kanji: kanji ?? this.kanji,
    level: level ?? this.level,
    length: length ?? this.length,
    speed: speed ?? this.speed,
    reduceMotion: reduceMotion ?? this.reduceMotion,
    assist: assist ?? this.assist,
  );
}

class SettingsController extends Notifier<Settings> {
  @override
  Settings build() => const Settings();

  void update(Settings Function(Settings) f) => state = f(state);
}

final settingsProvider = NotifierProvider<SettingsController, Settings>(
  SettingsController.new,
);
