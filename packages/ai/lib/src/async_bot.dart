import 'dart:isolate';

import 'package:jantaku_engine/jantaku_engine.dart';

import 'bot.dart';

/// Runs [bot.decide] off the caller's isolate so the UI never stalls on an
/// expert's playouts. The view crosses as its event log, which the worker
/// replays into its own [TableView].
///
/// On the web there are no isolates: `Isolate.run` is unsupported there, so
/// the app falls back to calling the bot directly with a short budget.
Future<Command> decideInBackground(
  BotLevel level,
  int seat,
  int seed,
  List<Map<String, Object?>> seenEvents,
  List<Map<String, Object?>> legal, {
  Duration budget = const Duration(milliseconds: 800),
}) async {
  final json = await Isolate.run(() {
    final v = TableView(seat);
    for (final e in seenEvents) {
      v.apply(e);
    }
    final bot = HeuristicBot(level, seed: seed, budget: budget);
    return bot.decide(v, [for (final c in legal) Command.fromJson(c)]).toJson();
  });
  return Command.fromJson(json);
}
