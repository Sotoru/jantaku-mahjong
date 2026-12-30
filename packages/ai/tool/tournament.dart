// Bot-vs-bot games: `dart run tool/tournament.dart <games> <levelA> <levelB>`
// seats two A bots against two B bots, rotating seats, and prints the mean
// rank and points of each level.
import 'package:jantaku_ai/jantaku_ai.dart';

void main(List<String> args) {
  final games = int.parse(args[0]);
  final a = BotLevel.values.byName(args[1]);
  final b = BotLevel.values.byName(args[2]);
  final r = tournament(games, a, b);
  print(r);
}
