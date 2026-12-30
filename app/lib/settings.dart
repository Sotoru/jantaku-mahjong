import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jantaku_ai/jantaku_ai.dart';
import 'package:jantaku_engine/jantaku_engine.dart';

import 'data/store.dart';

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

/// Stored in the database; each device keeps its own.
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

  Map<String, Object?> toJson() => {
    'lang': lang.name,
    'kanji': kanji,
    'level': level.name,
    'length': length.name,
    'speed': speed.name,
    'reduceMotion': reduceMotion,
    'assist': assist.name,
  };

  /// Unknown or missing values fall back to the defaults, so older or newer
  /// files still load.
  factory Settings.fromJson(Map<String, Object?> j) {
    T pick<T extends Enum>(List<T> values, Object? name, T fallback) =>
        values.asNameMap()[name] ?? fallback;
    const d = Settings();
    return Settings(
      lang: pick(Lang.values, j['lang'], d.lang),
      kanji: j['kanji'] as bool? ?? d.kanji,
      level: pick(BotLevel.values, j['level'], d.level),
      length: pick(GameLength.values, j['length'], d.length),
      speed: pick(BotSpeed.values, j['speed'], d.speed),
      reduceMotion: j['reduceMotion'] as bool? ?? d.reduceMotion,
      assist: pick(Assist.values, j['assist'], d.assist),
    );
  }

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
  bool _touched = false;

  @override
  Settings build() {
    reload();
    return const Settings();
  }

  Future<void> reload() async {
    final j = await ref.read(storeProvider).doc('settings');
    // A change made while loading wins over the stored value.
    if (j != null && !_touched) state = Settings.fromJson(j);
  }

  void update(Settings Function(Settings) f) {
    _touched = true;
    state = f(state);
    ref.read(storeProvider).putDoc('settings', state.toJson());
  }
}

final settingsProvider = NotifierProvider<SettingsController, Settings>(
  SettingsController.new,
);
