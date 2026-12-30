import 'package:jantaku_ai/jantaku_ai.dart';
import 'package:jantaku_engine/jantaku_engine.dart';

import '../l10n/app_localizations.dart';

const windKanji = ['東', '南', '西', '北'];

String windName(AppLocalizations l, int w, {bool kanji = false}) {
  final name = [l.wind0, l.wind1, l.wind2, l.wind3][w];
  return kanji ? '${windKanji[w]} $name' : name;
}

String seatName(AppLocalizations l, int seat) =>
    seat == 0 ? l.you : l.bot(seat);

String levelName(AppLocalizations l, BotLevel b) => switch (b) {
  BotLevel.beginner => l.levelBeginner,
  BotLevel.intermediate => l.levelIntermediate,
  BotLevel.advanced => l.levelAdvanced,
  BotLevel.expert => l.levelExpert,
};

/// Yaku names stay Japanese (romaji, optional kanji) in every language.
String yakuName(YakuHan y, {bool kanji = false}) {
  final yaku = y.yaku;
  if (yaku == null) {
    return switch (y.name) {
      'dora' => kanji ? 'Dora ドラ' : 'Dora',
      'aka' => kanji ? 'Aka dora 赤ドラ' : 'Aka dora',
      'ura' => kanji ? 'Ura dora 裏ドラ' : 'Ura dora',
      _ => y.name,
    };
  }
  return kanji ? '${yaku.en} ${yaku.kanji}' : yaku.en;
}

const limitKanji = {
  'mangan': '満貫',
  'haneman': '跳満',
  'baiman': '倍満',
  'sanbaiman': '三倍満',
  'kazoe yakuman': '数え役満',
  'yakuman': '役満',
};

String limitName(String limit, {bool kanji = false}) {
  if (limit.isEmpty) return '';
  final name = limit[0].toUpperCase() + limit.substring(1);
  final k = limitKanji[limit];
  return kanji && k != null ? '$name $k' : name;
}
