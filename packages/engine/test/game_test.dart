import 'package:jantaku_engine/jantaku_engine.dart';
import 'package:test/test.dart';

void main() {
  const flat = [25000, 25000, 25000, 25000];

  test('dealer rotates on a non-dealer win, honba resets', () {
    final g = Game(seed: 1)..nextKyoku();
    g.finishKyoku(
      const KyokuResult(
        scores: flat,
        dealerKeeps: false,
        sticksTaken: true,
        riichiSticks: 0,
      ),
    );
    expect((g.dealer, g.honba, g.roundWind), (1, 0, 0));
  });

  test('renchan keeps the dealer and adds honba', () {
    final g = Game(seed: 1)..nextKyoku();
    g.finishKyoku(
      const KyokuResult(
        scores: flat,
        dealerKeeps: true,
        sticksTaken: false,
        riichiSticks: 0,
      ),
    );
    expect((g.dealer, g.honba), (0, 1));
  });

  test('draw with the dealer noten rotates and keeps honba and sticks', () {
    final g = Game(seed: 1)..nextKyoku();
    g.finishKyoku(
      const KyokuResult(
        scores: [24000, 25000, 25000, 25000],
        dealerKeeps: false,
        sticksTaken: false,
        riichiSticks: 1,
      ),
    );
    expect((g.dealer, g.honba, g.riichiSticks), (1, 1, 1));
  });

  test('tonpuusen ends after East 4, hanchan after South 4', () {
    for (final (len, hands) in [
      (GameLength.tonpuusen, 4),
      (GameLength.hanchan, 8),
    ]) {
      final g = Game(seed: 2, length: len);
      var n = 0;
      while (!g.over) {
        g.nextKyoku();
        g.finishKyoku(
          const KyokuResult(
            scores: flat,
            dealerKeeps: false,
            sticksTaken: true,
            riichiSticks: 0,
          ),
        );
        n++;
      }
      expect(n, hands);
    }
  });

  test('busting below zero ends the game', () {
    final g = Game(seed: 3)..nextKyoku();
    g.finishKyoku(
      const KyokuResult(
        scores: [-100, 50000, 25000, 25100],
        dealerKeeps: false,
        sticksTaken: true,
        riichiSticks: 0,
      ),
    );
    expect(g.over, isTrue);
  });

  test('hand seeds are derived from the game seed', () {
    final a = Game(seed: 9).nextKyoku().setup.seed;
    final b = Game(seed: 9).nextKyoku().setup.seed;
    expect(a, b);
  });
}
