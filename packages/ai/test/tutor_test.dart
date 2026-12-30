import 'package:jantaku_ai/jantaku_ai.dart';
import 'package:jantaku_engine/jantaku_engine.dart';
import 'package:test/test.dart';

import 'bot_test.dart' show dealtView, discards;

void main() {
  final tutor = Tutor();

  test('efficient cut: the isolated guest wind, and why', () {
    final v = dealtView('23m456p678s1199s4z', '5m');
    final a = tutor.advise(v, discards(v));
    expect((a.best as Discard).tile.name, '4z');
    expect(a.hints, containsAll([Hint.efficiency, Hint.isolated]));
    expect(a.choices.first.discard.tile.name, '4z');
    expect(tutor.judge(a, a.best).grade, Grade.best);
  });

  test('breaking a finished set is a mistake', () {
    final v = dealtView('23m456p678s1199s4z', '5m');
    final a = tutor.advise(v, discards(v));
    final bad = discards(v)
        .cast<Discard>()
        .firstWhere((d) => d.tile.name == "5p");
    expect(tutor.judge(a, bad).grade, Grade.mistake);
  });

  test('tenpai: riichi on a good wait', () {
    final v = dealtView('23m456p678s11s789p', '4z');
    final a = tutor.advise(v, discards(v, riichi: true));
    expect(a.hints, containsAll([Hint.tenpai, Hint.riichi]));
    expect(a.choices.first.waits.map(kindName), ['1m', '4m']);
    final dama = Discard(0, (a.best as Discard).tile);
    expect(tutor.judge(a, dama).grade, Grade.inaccuracy);
  });

  test('a win is always the advice; skipping it is a mistake', () {
    final v = dealtView('123m456p789s1199s', '1s');
    final a = tutor.advise(v, [...discards(v), Tsumo(0)]);
    expect(a.best, Tsumo(0));
    expect(a.hints, [Hint.win]);
    expect(tutor.judge(a, discards(v).first).grade, Grade.mistake);
  });

  test('advises every move of whole bot games without throwing', () {
    final bots = [for (var s = 0; s < 4; s++) _Checked(tutor, s)];
    playGame(11, bots);
    expect(bots.every((b) => b.advised > 0), isTrue);
  });
}

/// Plays as the advanced bot while asking the tutor about each move.
class _Checked implements Bot {
  _Checked(this.tutor, int seed)
    : bot = HeuristicBot(BotLevel.advanced, seed: seed);
  final Tutor tutor;
  final HeuristicBot bot;
  var advised = 0;

  @override
  Command decide(TableView v, List<Command> legal) {
    final a = tutor.advise(v, legal);
    expect(legal, contains(a.best));
    final c = bot.decide(v, legal);
    expect(c, a.best, reason: 'tutor is the advanced bot');
    tutor.judge(a, c);
    advised++;
    return c;
  }
}
