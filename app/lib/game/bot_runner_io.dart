import 'package:jantaku_ai/isolate.dart';
import 'package:jantaku_ai/jantaku_ai.dart';
import 'package:jantaku_engine/jantaku_engine.dart';

var _seed = 1;

/// The expert's sampled worlds run in an isolate so the table never stalls;
/// the cheaper levels decide inline.
Future<Command> runBot(HeuristicBot bot, TableView v, List<Command> legal) {
  if (bot.level != BotLevel.expert) return Future.value(bot.decide(v, legal));
  return decideInBackground(bot.level, v.seat, _seed++, v.log, [
    for (final c in legal) c.toJson(),
  ]);
}
