// Coordinate search over BotParams: the expert's heuristic (no playouts)
// against the default advanced bot, on paired games over every core.
// `dart run tool/tune.dart <games per eval> <rounds> [seed]`
import 'dart:io';
import 'dart:isolate';

import 'package:jantaku_ai/jantaku_ai.dart';

Future<double> eval(List<double> x, int games, int seed) async {
  final workers = Platform.numberOfProcessors;
  final pairs = games ~/ 2;
  final parts = await Future.wait([
    for (var w = 0; w < workers; w++)
      Isolate.run(() {
        final from = pairs * w ~/ workers * 2;
        final to = pairs * (w + 1) ~/ workers * 2;
        final params = BotParams.fromList(x);
        return tournament(
          to - from,
          BotLevel.expert,
          BotLevel.advanced,
          seed: seed,
          first: from,
          makeA: (s) => HeuristicBot(
            BotLevel.expert,
            seed: s,
            playouts: 0,
            params: params,
          ),
        );
      }),
  ]);
  final m = MatchUp(BotLevel.expert, BotLevel.advanced);
  for (final p in parts) {
    m.add(p);
  }
  return m.meanRankA - m.meanRankB; // negative = expert better
}

Future<void> main(List<String> args) async {
  final games = int.parse(args[0]);
  final rounds = int.parse(args[1]);
  final seed = args.length > 2 ? int.parse(args[2]) : 7;
  var x = const BotParams().toList();
  var step = 0.3;
  for (var r = 0; r < rounds; r++) {
    var base = await eval(x, games, seed + r);
    stdout.writeln('round $r base $base');
    for (var i = 0; i < x.length; i++) {
      for (final f in [1 + step, 1 / (1 + step)]) {
        final y = <double>[...x];
        y[i] = i == 13 || x[i] == 0
            ? (x[i] + (f > 1 ? 1 : -1)).clamp(0, 4).toDouble()
            : x[i] * f;
        if (y[i] == x[i]) continue;
        final d = await eval(y, games, seed + r);
        stdout.writeln(
          'r$r ${BotParams.names[i]} ${x[i].toStringAsFixed(3)} -> '
          '${y[i].toStringAsFixed(3)}: $d vs $base',
        );
        // Require a clear gain on the same games.
        if (d < base - 0.02) {
          x = y;
          base = d;
          stdout.writeln('  accepted');
          break;
        }
      }
    }
    step *= 0.7;
    stdout.writeln('after round $r: ${BotParams.fromList(x)}');
  }
  final check = await eval(x, games * 2, 999);
  print('final on fresh games: $check\n${BotParams.fromList(x)}');
}
