@Tags(['ladder'])
library;

import 'package:jantaku_ai/jantaku_ai.dart';
import 'package:test/test.dart';

/// Each level must beat the one below it over many games (two of each,
/// seats alternated). Run with `dart test -P ladder`; slow, so CI runs it as
/// its own job.
void main() {
  for (final (lower, higher, games) in [
    (BotLevel.beginner, BotLevel.intermediate, 200),
    (BotLevel.intermediate, BotLevel.advanced, 400),
  ]) {
    test('${higher.name} beats ${lower.name}', () {
      final m = tournament(games, lower, higher);
      print(m);
      expect(m.meanRankB, lessThan(m.meanRankA));
    });
  }
}
