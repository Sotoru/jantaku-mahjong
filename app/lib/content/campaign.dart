import 'package:jantaku_ai/jantaku_ai.dart';
import 'package:jantaku_engine/jantaku_engine.dart';

/// One step of the dan ladder: a solo game to finish at [needRank] or better.
class Stage {
  const Stage(this.rank, this.level, this.length, this.needRank);

  /// Kyu/dan title, also the stage id.
  final String rank;
  final BotLevel level;
  final GameLength length;
  final int needRank;
}

const campaign = <Stage>[
  Stage('10 kyū', BotLevel.beginner, GameLength.tonpuusen, 2),
  Stage('8 kyū', BotLevel.beginner, GameLength.tonpuusen, 1),
  Stage('6 kyū', BotLevel.intermediate, GameLength.tonpuusen, 2),
  Stage('4 kyū', BotLevel.intermediate, GameLength.tonpuusen, 1),
  Stage('2 kyū', BotLevel.advanced, GameLength.tonpuusen, 2),
  Stage('1 kyū', BotLevel.advanced, GameLength.tonpuusen, 1),
  Stage('Shodan 初段', BotLevel.expert, GameLength.tonpuusen, 2),
  Stage('Nidan 二段', BotLevel.expert, GameLength.tonpuusen, 1),
  Stage('Sandan 三段', BotLevel.expert, GameLength.hanchan, 2),
  Stage('Yondan 四段', BotLevel.expert, GameLength.hanchan, 1),
];
