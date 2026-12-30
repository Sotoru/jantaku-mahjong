// A/B: the expert heuristic with given switches against the advanced bot.
// `dart run tool/ab.dart <games> <playouts> <waitSamples> [placement] [seed]`
import 'dart:io';
import 'dart:isolate';

import 'package:jantaku_ai/jantaku_ai.dart';

Future<void> main(List<String> args) async {
  final games = int.parse(args[0]);
  final playouts = int.parse(args[1]);
  final samples = int.parse(args[2]);
  final flags = args.length > 3 ? args[3].split(',') : const <String>[];
  final placement = flags.contains('placement');
  final lookahead = flags.contains('lookahead');
  int intFlag(String k, int d) => int.parse(
    flags
        .firstWhere((f) => f.startsWith('$k='), orElse: () => '$k=$d')
        .split('=')[1],
  );
  final callShanten = intFlag('callShanten', 1);
  final callDora = intFlag('callDora', 2);
  final riichiRule = flags.contains('riichi');
  final riichiMinLive = intFlag('minLive', 1);
  final worlds = intFlag('worlds', 0);
  final worldCandidates = intFlag('cand', 3);
  final worldMargin = intFlag('margin', 150).toDouble();
  final pushFoldWorlds = intFlag('pf', 0);
  final pushFoldZ = intFlag('z', 20) / 10;
  final seed = args.length > 4 ? int.parse(args[4]) : 1;
  final workers = Platform.numberOfProcessors;
  final pairs = games ~/ 2;
  final parts = await Future.wait([
    for (var w = 0; w < workers; w++)
      Isolate.run(() {
        final from = pairs * w ~/ workers * 2;
        final to = pairs * (w + 1) ~/ workers * 2;
        return tournament(
          to - from,
          BotLevel.advanced,
          BotLevel.expert,
          seed: seed,
          first: from,
          makeB: (s) => HeuristicBot(
            BotLevel.expert,
            seed: s,
            playouts: playouts,
            params: BotParams(
              waitSamples: samples,
              placement: placement,
              lookahead: lookahead,
              callShanten: callShanten,
              callDora: callDora,
              riichiRule: riichiRule,
              riichiMinLive: riichiMinLive,
              worlds: worlds,
              worldCandidates: worldCandidates,
              worldMargin: worldMargin,
              pushFoldWorlds: pushFoldWorlds,
              pushFoldZ: pushFoldZ,
            ),
          ),
        );
      }),
  ]);
  final m = MatchUp(BotLevel.advanced, BotLevel.expert);
  for (final p in parts) {
    m.add(p);
  }
  print(m);
}
