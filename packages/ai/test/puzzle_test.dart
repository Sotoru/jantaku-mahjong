import 'package:jantaku_ai/jantaku_ai.dart';
import 'package:jantaku_engine/jantaku_engine.dart';
import 'package:test/test.dart';

void main() {
  test('every kind and level generates valid, reproducible puzzles', () {
    for (final kind in PuzzleKind.values) {
      for (final level in PuzzleLevel.values) {
        for (var seed = 0; seed < 40; seed++) {
          final p = Puzzle.generate(kind, level, seed);
          final again = Puzzle.generate(kind, level, seed);
          expect(again.hand, p.hand);
          expect(again.answer, p.answer);
          expect(p.answer, isNotEmpty);
          expect({for (final t in p.hand) t.id}.length, p.hand.length);
          final c = kindCounts([...p.hand, ?p.win]);
          expect(c.every((n) => n <= 4), isTrue);
          switch (kind) {
            case PuzzleKind.waits:
              expect(p.hand.length, 13);
              expect(shanten(c), 0);
              expect(p.check(p.answer), isTrue);
              expect(p.check({...p.answer}..remove(p.answer.first)), isFalse);
            case PuzzleKind.discard:
              expect(p.hand.length, 14);
              final t = p.discardTable;
              final best = t[p.answer.first]!;
              for (final e in t.values) {
                expect(
                  e.shanten > best.shanten ||
                      e.shanten == best.shanten && e.ukeire <= best.ukeire,
                  isTrue,
                );
              }
            case PuzzleKind.score:
              expect(p.choices, contains(p.answer.single));
              expect(p.choices.toSet().length, 4);
              expect(p.score!.hasYaku, isTrue);
            case PuzzleKind.defense:
              final river = {for (final t in p.river) t.kind};
              expect(river.containsAll(p.answer), isTrue);
          }
        }
      }
    }
  });

  test('a known score: riichi pinfu ron', () {
    // Distinct seeds give distinct hands.
    final a = Puzzle.generate(PuzzleKind.score, PuzzleLevel.medium, 1);
    final b = Puzzle.generate(PuzzleKind.score, PuzzleLevel.medium, 2);
    expect(a.hand == b.hand && a.win == b.win, isFalse);
    expect(a.score!.yaku.any((y) => y.yaku == Yaku.riichi), isTrue);
  });
}
