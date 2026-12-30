// Bot-vs-bot games on every core:
// `dart run tool/tournament.dart <games> <levelA> <levelB> [seed]`.
// Two A bots meet two B bots; each wall is played twice with seats swapped.
import 'dart:io';
import 'dart:isolate';

import 'package:jantaku_ai/jantaku_ai.dart';

Future<void> main(List<String> args) async {
  final games = int.parse(args[0]) ~/ 2 * 2;
  final a = BotLevel.values.byName(args[1]);
  final b = BotLevel.values.byName(args[2]);
  final seed = args.length > 3 ? int.parse(args[3]) : 1;
  final workers = Platform.numberOfProcessors;
  final pairs = games ~/ 2;
  final parts = await Future.wait([
    for (var w = 0; w < workers; w++)
      if (pairs * w ~/ workers < pairs * (w + 1) ~/ workers)
        Isolate.run(() {
          final from = pairs * w ~/ workers * 2;
          final to = pairs * (w + 1) ~/ workers * 2;
          return tournament(to - from, a, b, seed: seed, first: from);
        }),
  ]);
  final total = MatchUp(a, b);
  for (final p in parts) {
    total.add(p);
  }
  print(total);
}
