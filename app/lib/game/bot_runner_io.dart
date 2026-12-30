import 'package:jantaku_ai/isolate.dart';
import 'package:jantaku_ai/jantaku_ai.dart';
import 'package:jantaku_engine/jantaku_engine.dart';

/// The expert's sampled worlds run in an isolate so the table never stalls;
/// the cheaper levels decide inline.
Future<Command> runBot(
  HeuristicBot bot,
  TableView v,
  List<Command> legal,
  int seed,
) async {
  if (bot.level != BotLevel.expert) return bot.decide(v, legal);
  return decideInBackground(bot.level, v.seat, seed, v.log, [
    for (final c in legal) c.toJson(),
  ]);
}
