import 'package:jantaku_ai/jantaku_ai.dart';
import 'package:jantaku_engine/jantaku_engine.dart';

/// No isolates on the web: the bot runs inline, kept short by its budget.
Future<Command> runBot(
  HeuristicBot bot,
  TableView v,
  List<Command> legal,
  int seed,
) async => bot.decide(v, legal);
